import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'models.dart';

class Mutation {
  Mutation({required this.id, required this.type, required this.entityId,
    required this.baseVersion, required this.payload});
  factory Mutation.fromJson(Json j) => Mutation(
        id: j['id'] as String, type: j['type'] as String,
        entityId: j['entityId'] as String,
        baseVersion: (j['baseVersion'] as num).toInt(),
        payload: (j['payload'] as Json?) ?? {});
  final String id, type, entityId;
  final int baseVersion;
  final Json payload;
  Json toJson() => {'id': id, 'type': type, 'entityId': entityId,
      'baseVersion': baseVersion, 'payload': payload};
}

class SyncConflict {
  SyncConflict({required this.entityId, required this.reason});
  final String entityId, reason;
}

/// App state: session in secure storage, route cache + offline mutation
/// queue in shared preferences (works on Android and web). Edits made
/// offline apply locally at once and sync later; conflicts stay visible.
class AppState extends ChangeNotifier {
  AppState({Api? api}) : api = api ?? Api();
  final Api api;
  final _secure = const FlutterSecureStorage();

  User? user;
  Company? company;
  List<WorkOrder> route = [];
  List<Client> clients = [];
  List<Part> parts = [];
  List<Quote> quotes = [];
  List<Charge> charges = [];
  List<User> team = [];
  List<Mutation> queue = [];
  List<SyncConflict> conflicts = [];
  bool loading = false;
  bool online = true;
  String? error;
  String localeCode = 'pt';

  bool get signedIn => user != null;
  int get pendingCount => queue.length;

  static String newLocalId() {
    final random = Random.secure();
    return List.generate(16, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    localeCode = prefs.getString('locale') ?? 'pt';
    final queueJson = prefs.getString('queue');
    if (queueJson != null) {
      queue = (jsonDecode(queueJson) as List)
          .map((e) => Mutation.fromJson(e as Json)).toList();
    }
    final routeJson = prefs.getString('routeCache');
    if (routeJson != null) {
      route = (jsonDecode(routeJson) as List)
          .map((e) => WorkOrder.fromJson(e as Json)).toList();
    }
    try {
      api.token = await _secure.read(key: 'orvik_token');
    } on Exception {
      api.token = null;
    }
    if (api.token != null) {
      try {
        final me = await api.get('/api/me');
        user = User.fromJson(me['user'] as Json);
        company = me['company'] == null
            ? null : Company.fromJson(me['company'] as Json);
        await refreshAll();
      } on Exception {
        user = null;
        api.token = null;
      }
    }
    notifyListeners();
  }

  Future<void> setLocale(String code) async {
    localeCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', code);
    notifyListeners();
  }

  Future<void> _persistQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('queue', jsonEncode(queue.map((m) => m.toJson()).toList()));
    await prefs.setString(
        'routeCache', jsonEncode(route.map((o) => o.toJson()).toList()));
  }

  Future<void> _afterAuth(({User user, Company? company, String token}) session) async {
    user = session.user;
    company = session.company;
    try {
      await _secure.write(key: 'orvik_token', value: session.token);
    } on Exception {
      // Web without secure storage keeps the HttpOnly cookie session.
    }
    await refreshAll();
    notifyListeners();
  }

  Future<void> register(String companyName, String name, String email, String password) =>
      api.register(companyName, name, email, password).then(_afterAuth);

  Future<void> login(String email, String password) =>
      api.login(email, password).then(_afterAuth);

  Future<void> logout() async {
    await api.logout();
    try {
      await _secure.delete(key: 'orvik_token');
    } on Exception {
      // Nothing else to clear locally.
    }
    user = null;
    company = null;
    route = [];
    notifyListeners();
  }

  String get today => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> refreshAll() async {
    loading = true;
    notifyListeners();
    try {
      final routeRes = await api.get('/api/route?date=$today');
      route = ((routeRes['stops'] as List?) ?? [])
          .map((e) => WorkOrder.fromJson(e as Json)).toList();
      final clientsRes = await api.get('/api/clients');
      clients = ((clientsRes['clients'] as List?) ?? [])
          .map((e) => Client.fromJson(e as Json)).toList();
      final partsRes = await api.get('/api/parts');
      parts = ((partsRes['parts'] as List?) ?? [])
          .map((e) => Part.fromJson(e as Json)).toList();
      if (user?.isManager ?? true) {
        final quotesRes = await api.get('/api/quotes');
        quotes = ((quotesRes['quotes'] as List?) ?? [])
            .map((e) => Quote.fromJson(e as Json)).toList();
        final chargesRes = await api.get('/api/charges');
        charges = ((chargesRes['charges'] as List?) ?? [])
            .map((e) => Charge.fromJson(e as Json)).toList();
      }
      final usersRes = await api.get('/api/users');
      team = ((usersRes['users'] as List?) ?? [])
          .map((e) => User.fromJson(e as Json)).toList();
      online = true;
      error = null;
      await _persistQueue();
    } on Exception {
      online = false; // cached route stays on screen
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<List<WorkOrder>> agendaFor(String date) async {
    final res = await api.get('/api/work-orders?date=$date');
    return ((res['orders'] as List?) ?? [])
        .map((e) => WorkOrder.fromJson(e as Json)).toList();
  }

  /// Applies an order edit locally; tries the server, queues when offline.
  Future<bool> updateOrder(WorkOrder order, Json patch) async {
    if (patch['status'] is String) order.status = patch['status'] as String;
    if (patch['travelMinutes'] is int) order.travelMinutes = patch['travelMinutes'] as int;
    if (patch['executionMinutes'] is int) {
      order.executionMinutes = patch['executionMinutes'] as int;
    }
    notifyListeners();
    try {
      final res = await api.patch('/api/work-orders/${order.id}', patch);
      _replaceOrder(WorkOrder.fromJson(res['order'] as Json));
      online = true;
      await _persistQueue();
      notifyListeners();
      return true;
    } on Exception {
      online = false;
      queue.add(Mutation(
        id: newLocalId(), type: 'work_order.update', entityId: order.id,
        baseVersion: order.version, payload: patch));
      await _persistQueue();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleChecklist(WorkOrder order, ChecklistItem item, bool done) async {
    item.done = done;
    notifyListeners();
    try {
      final res = await api.patch(
          '/api/work-orders/${order.id}/checklist/${item.id}', {'done': done});
      _replaceOrder(WorkOrder.fromJson(res['order'] as Json));
      notifyListeners();
      return true;
    } on Exception {
      online = false;
      queue.add(Mutation(
        id: newLocalId(), type: 'checklist.toggle', entityId: item.id,
        baseVersion: order.version, payload: {'done': done}));
      await _persistQueue();
      notifyListeners();
      return false;
    }
  }

  void _replaceOrder(WorkOrder fresh) {
    final index = route.indexWhere((o) => o.id == fresh.id);
    if (index >= 0) route[index] = fresh;
  }

  /// Resolves a version conflict without losing what was typed on the device:
  /// keepMine rebases the queued edits on the server version and resends them;
  /// otherwise the queued edits for that order are dropped and the note cleared.
  Future<bool> resolveConflict(WorkOrder order, {required bool keepMine}) async {
    final itemIds = order.checklist.map((i) => i.id).toSet();
    await refreshAll();
    if (!online) return false;
    final fresh = route.firstWhere((o) => o.id == order.id, orElse: () => order);
    if (keepMine) {
      queue = queue.map((m) => m.type == 'work_order.update' && m.entityId == order.id
          ? Mutation(id: m.id, type: m.type, entityId: m.entityId,
              baseVersion: fresh.version, payload: m.payload)
          : m).toList();
    } else {
      queue = queue
          .where((m) => m.entityId != order.id && !itemIds.contains(m.entityId))
          .toList();
      try {
        await api.patch('/api/work-orders/${order.id}', {'status': fresh.status});
      } on Exception {
        online = false;
        notifyListeners();
        return false;
      }
    }
    conflicts = conflicts.where((c) => c.entityId != order.id).toList();
    await _persistQueue();
    await syncNow();
    return online;
  }

  Future<void> syncNow() async {
    if (queue.isEmpty) {
      await refreshAll();
      return;
    }
    final Json res;
    try {
      res = await api.post('/api/sync', {
        'mutations': queue.map((m) => m.toJson()).toList(),
      });
    } on Exception {
      online = false; // queue stays on the device
      notifyListeners();
      return;
    }
    final applied = ((res['applied'] as List?) ?? []).cast<String>().toSet();
    final found = ((res['conflicts'] as List?) ?? []).map((e) {
      final c = e as Json;
      return SyncConflict(
          entityId: c['entityId'] as String, reason: c['reason'] as String);
    }).toList();
    conflicts = found;
    queue = queue.where((m) => !applied.contains(m.id)).toList();
    online = true;
    await _persistQueue();
    await refreshAll();
    notifyListeners();
  }
}
