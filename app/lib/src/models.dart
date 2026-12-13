typedef Json = Map<String, dynamic>;

String _s(Json j, String k) => (j[k] as String?) ?? '';
int _i(Json j, String k) => (j[k] as num?)?.toInt() ?? 0;

class User {
  User({required this.id, required this.name, required this.email, required this.role});
  factory User.fromJson(Json j) =>
      User(id: _s(j, 'id'), name: _s(j, 'name'), email: _s(j, 'email'), role: _s(j, 'role'));
  final String id, name, email, role;
  bool get isManager => role == 'gestor';
}

class Company {
  Company({required this.id, required this.name, this.logoPath, this.phone = '',
    this.email = '', this.address = '', this.document = ''});
  factory Company.fromJson(Json j) => Company(
        id: _s(j, 'id'), name: _s(j, 'name'), logoPath: j['logoPath'] as String?,
        phone: _s(j, 'phone'), email: _s(j, 'email'), address: _s(j, 'address'),
        document: _s(j, 'document'));
  final String id, name, phone, email, address, document;
  final String? logoPath;
}

class Client {
  Client({required this.id, required this.name, this.address = '', this.phone = '',
    this.email = '', this.photoPath, this.version = 1});
  factory Client.fromJson(Json j) => Client(
        id: _s(j, 'id'), name: _s(j, 'name'), address: _s(j, 'address'),
        phone: _s(j, 'phone'), email: _s(j, 'email'),
        photoPath: j['photoPath'] as String?, version: _i(j, 'version'));
  final String id, name, address, phone, email;
  final String? photoPath;
  final int version;
  Json toJson() => {'id': id, 'name': name, 'address': address, 'phone': phone,
      'email': email, 'photoPath': photoPath, 'version': version};
}

class Equipment {
  Equipment({required this.id, required this.clientId, required this.name, this.brand = '',
    this.model = '', this.serial = '', this.photoPath});
  factory Equipment.fromJson(Json j) => Equipment(
        id: _s(j, 'id'), clientId: _s(j, 'clientId'), name: _s(j, 'name'),
        brand: _s(j, 'brand'), model: _s(j, 'model'), serial: _s(j, 'serial'),
        photoPath: j['photoPath'] as String?);
  final String id, clientId, name, brand, model, serial;
  final String? photoPath;
}

class Part {
  Part({required this.id, required this.name, this.sku = '', this.stock = 0,
    this.minStock = 0, this.priceCents = 0, this.photoPath});
  factory Part.fromJson(Json j) => Part(
        id: _s(j, 'id'), name: _s(j, 'name'), sku: _s(j, 'sku'), stock: _i(j, 'stock'),
        minStock: _i(j, 'minStock'), priceCents: _i(j, 'priceCents'),
        photoPath: j['photoPath'] as String?);
  final String id, name, sku;
  final int stock, minStock, priceCents;
  final String? photoPath;
  bool get low => stock <= minStock;
}

class ChecklistItem {
  ChecklistItem({required this.id, required this.label, required this.done});
  factory ChecklistItem.fromJson(Json j) => ChecklistItem(
      id: _s(j, 'id'), label: _s(j, 'label'), done: _i(j, 'done') == 1 || j['done'] == true);
  final String id, label;
  bool done;
  Json toJson() => {'id': id, 'label': label, 'done': done ? 1 : 0};
}

class OrderPhoto {
  OrderPhoto({required this.id, required this.kind, required this.path});
  factory OrderPhoto.fromJson(Json j) =>
      OrderPhoto(id: _s(j, 'id'), kind: _s(j, 'kind'), path: _s(j, 'path'));
  final String id, kind, path;
}

class OrderPart {
  OrderPart({required this.partId, required this.partName, required this.quantity,
    required this.unitPriceCents});
  factory OrderPart.fromJson(Json j) => OrderPart(
        partId: _s(j, 'partId'), partName: _s(j, 'partName'),
        quantity: _i(j, 'quantity'), unitPriceCents: _i(j, 'unitPriceCents'));
  final String partId, partName;
  final int quantity, unitPriceCents;
}

class WorkOrder {
  WorkOrder({
    required this.id, required this.code, required this.clientId, required this.title,
    this.description = '', this.status = 'agendada', this.priority = 'normal',
    required this.scheduledDate, this.scheduledTime = '08:00', this.routeOrder = 0,
    this.address = '', this.clientName = '', this.clientPhoto, this.clientAddress = '',
    this.equipmentName, this.equipmentPhoto, this.technicianName, this.travelMinutes,
    this.executionMinutes, this.signaturePath, this.signedBy = '', this.conflictNote,
    this.mapUrl, this.version = 1, List<ChecklistItem>? checklist,
    List<OrderPhoto>? photos, List<OrderPart>? parts,
  })  : checklist = checklist ?? [],
        photos = photos ?? [],
        parts = parts ?? [];

  factory WorkOrder.fromJson(Json j) => WorkOrder(
        id: _s(j, 'id'), code: _s(j, 'code'), clientId: _s(j, 'clientId'),
        title: _s(j, 'title'), description: _s(j, 'description'),
        status: _s(j, 'status').isEmpty ? 'agendada' : _s(j, 'status'),
        priority: _s(j, 'priority').isEmpty ? 'normal' : _s(j, 'priority'),
        scheduledDate: _s(j, 'scheduledDate'), scheduledTime: _s(j, 'scheduledTime'),
        routeOrder: _i(j, 'routeOrder'), address: _s(j, 'address'),
        clientName: _s(j, 'clientName'), clientPhoto: j['clientPhoto'] as String?,
        clientAddress: _s(j, 'clientAddress'),
        equipmentName: j['equipmentName'] as String?,
        equipmentPhoto: j['equipmentPhoto'] as String?,
        technicianName: j['technicianName'] as String?,
        travelMinutes: (j['travelMinutes'] as num?)?.toInt(),
        executionMinutes: (j['executionMinutes'] as num?)?.toInt(),
        signaturePath: j['signaturePath'] as String?, signedBy: _s(j, 'signedBy'),
        conflictNote: j['conflictNote'] as String?, mapUrl: j['mapUrl'] as String?,
        version: _i(j, 'version') == 0 ? 1 : _i(j, 'version'),
        checklist: ((j['checklist'] as List?) ?? [])
            .map((e) => ChecklistItem.fromJson(e as Json)).toList(),
        photos: ((j['photos'] as List?) ?? [])
            .map((e) => OrderPhoto.fromJson(e as Json)).toList(),
        parts: ((j['parts'] as List?) ?? [])
            .map((e) => OrderPart.fromJson(e as Json)).toList(),
      );

  final String id, code, clientId, title, scheduledDate;
  String description, status, priority, scheduledTime, address;
  int routeOrder, version;
  final String clientName, clientAddress, signedBy;
  final String? clientPhoto, equipmentName, equipmentPhoto, technicianName;
  final String? signaturePath, conflictNote, mapUrl;
  int? travelMinutes, executionMinutes;
  final List<ChecklistItem> checklist;
  final List<OrderPhoto> photos;
  final List<OrderPart> parts;

  String get effectiveAddress => address.isNotEmpty ? address : clientAddress;
  int get partsTotalCents =>
      parts.fold(0, (sum, p) => sum + p.quantity * p.unitPriceCents);

  Json toJson() => {
        'id': id, 'code': code, 'clientId': clientId, 'title': title,
        'description': description, 'status': status, 'priority': priority,
        'scheduledDate': scheduledDate, 'scheduledTime': scheduledTime,
        'routeOrder': routeOrder, 'address': address, 'clientName': clientName,
        'clientPhoto': clientPhoto, 'clientAddress': clientAddress,
        'equipmentName': equipmentName, 'equipmentPhoto': equipmentPhoto,
        'technicianName': technicianName, 'travelMinutes': travelMinutes,
        'executionMinutes': executionMinutes, 'signaturePath': signaturePath,
        'signedBy': signedBy, 'conflictNote': conflictNote, 'mapUrl': mapUrl,
        'version': version,
        'checklist': checklist.map((e) => e.toJson()).toList(),
        'photos': photos.map((e) => {'id': e.id, 'kind': e.kind, 'path': e.path}).toList(),
        'parts': parts.map((e) => {'partId': e.partId, 'partName': e.partName,
            'quantity': e.quantity, 'unitPriceCents': e.unitPriceCents}).toList(),
      };
}

class Quote {
  Quote({required this.id, required this.title, required this.totalCents,
    required this.status, this.clientName = ''});
  factory Quote.fromJson(Json j) => Quote(
        id: _s(j, 'id'), title: _s(j, 'title'), totalCents: _i(j, 'totalCents'),
        status: _s(j, 'status'), clientName: _s(j, 'clientName'));
  final String id, title, status, clientName;
  final int totalCents;
}

class Charge {
  Charge({required this.id, required this.description, required this.amountCents,
    required this.paidCents, required this.installments, required this.method,
    required this.status, this.clientName = '', this.checkoutUrl, this.pixPayload});
  factory Charge.fromJson(Json j) => Charge(
        id: _s(j, 'id'), description: _s(j, 'description'),
        amountCents: _i(j, 'amountCents'), paidCents: _i(j, 'paidCents'),
        installments: _i(j, 'installments') == 0 ? 1 : _i(j, 'installments'),
        method: _s(j, 'method'), status: _s(j, 'status'),
        clientName: _s(j, 'clientName'), checkoutUrl: j['checkoutUrl'] as String?,
        pixPayload: j['pixPayload'] as String?);
  final String id, description, method, status, clientName;
  final int amountCents, paidCents, installments;
  final String? checkoutUrl, pixPayload;
  int get remainingCents => amountCents - paidCents;
}
