import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class SignatureBlock extends StatefulWidget {
  const SignatureBlock({super.key, required this.state, required this.order, required this.onSigned});
  final AppState state;
  final WorkOrder order;
  final ValueChanged<WorkOrder> onSigned;
  @override
  State<SignatureBlock> createState() => SignatureBlockState();
}

class SignatureBlockState extends State<SignatureBlock> {
  final _points = <Offset?>[];
  final _boundaryKey = GlobalKey();
  final _signedBy = TextEditingController();

  @override
  void dispose() {
    _signedBy.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final boundary = _boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null || !mounted) return;
    final res = await widget.state.api.post(
        '/api/work-orders/${widget.order.id}/signature', {
      'imageBase64': 'data:image/png;base64,${base64Encode(bytes.buffer.asUint8List())}',
      'signedBy': _signedBy.text,
    });
    if (mounted) widget.onSigned(WorkOrder.fromJson(res['order'] as Json));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.order.signaturePath != null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: OrvikColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: OrvikColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Image.network(widget.state.api.mediaUrl(widget.order.signaturePath),
              height: 90, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.verified_outlined, color: OrvikColors.ok, size: 18),
            const SizedBox(width: 7),
            Text('${l10n.signedBy}: ${widget.order.signedBy}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ]),
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: GestureDetector(
            onPanStart: (d) => setState(() => _points.add(d.localPosition)),
            onPanUpdate: (d) => setState(() => _points.add(d.localPosition)),
            onPanEnd: (_) => _points.add(null),
            child: Container(
              height: 150, width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: OrvikColors.line),
              ),
              child: CustomPaint(
                painter: SignaturePainter(_points),
                child: _points.isEmpty
                    ? Center(child: Text(l10n.signHere,
                        style: const TextStyle(color: OrvikColors.inkSoft)))
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        OrvikField(label: l10n.signedBy, controller: _signedBy),
        Row(children: [
          OrvikButton(label: l10n.clear, filled: false,
              onPressed: () => setState(_points.clear)),
          const SizedBox(width: 10),
          OrvikButton(label: l10n.save, icon: Icons.draw_outlined,
              onPressed: _points.isEmpty ? null : _save),
        ]),
      ]),
    );
  }
}

class SignaturePainter extends CustomPainter {
  SignaturePainter(this.points);
  final List<Offset?> points;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = OrvikColors.ink
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i]; final b = points[i + 1];
      if (a != null && b != null) canvas.drawLine(a, b, paint);
    }
  }

  @override
  bool shouldRepaint(SignaturePainter old) => old.points.length != points.length;
}

