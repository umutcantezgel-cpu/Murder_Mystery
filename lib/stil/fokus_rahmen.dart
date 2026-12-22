import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Messingrahmen um das Element, das gerade den Fokus hat, über allen
/// Bildschirmen und Dialogen. Er erscheint nur, solange jemand mit Tastatur oder
/// Controller bedient, und verschwindet bei der nächsten Mausbewegung oder
/// Berührung.
class FokusRahmen extends StatefulWidget {
  const FokusRahmen({super.key, required this.child});

  final Widget child;

  static final ValueNotifier<bool> _an = ValueNotifier(false);

  /// Ab jetzt sichtbar (eine Pfeil- oder Tabtaste wurde gedrückt).
  static void zeigen() => _an.value = true;

  static void verbergen() => _an.value = false;

  /// Bedient gerade jemand mit Tastatur oder Controller?
  static bool get sichtbar => _an.value;

  @override
  State<FokusRahmen> createState() => _FokusRahmenState();
}

class _FokusRahmenState extends State<FokusRahmen> {
  final _flaeche = GlobalKey();
  Rect? _ort;
  bool _geplant = false;

  @override
  void initState() {
    super.initState();
    FokusRahmen._an.addListener(_plane);
    FocusManager.instance.addListener(_plane);
    HardwareKeyboard.instance.addHandler(_taste);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_zeiger);
  }

  @override
  void dispose() {
    FokusRahmen._an.removeListener(_plane);
    FocusManager.instance.removeListener(_plane);
    HardwareKeyboard.instance.removeHandler(_taste);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_zeiger);
    super.dispose();
  }

  bool _taste(KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.tab) FokusRahmen.zeigen();
    return false;
  }

  void _zeiger(PointerEvent e) {
    if (e is PointerDownEvent || (e is PointerHoverEvent && e.delta.distanceSquared > 4)) FokusRahmen.verbergen();
  }

  /// Misst nach dem nächsten Bild; solange der Rahmen steht, nach jedem Bild, das
  /// ohnehin entsteht (Rollen, Animationen). Er selbst fordert keine Bilder an.
  void _plane() {
    if (_geplant || !mounted) return;
    _geplant = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _geplant = false;
      if (!mounted) return;
      final neu = _messen();
      if (neu != _ort) setState(() => _ort = neu);
      if (FokusRahmen._an.value) _plane();
    });
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) SchedulerBinding.instance.ensureVisualUpdate();
  }

  Rect? _messen() {
    if (!FokusRahmen._an.value) return null;
    final knoten = FocusManager.instance.primaryFocus;
    // Der Knopf kann schon weg sein, während sein Fokus noch gilt (Fenster zu, Karte gewechselt).
    final ort = knoten?.context;
    if (ort == null || !ort.mounted) return null;
    final feld = ort.findRenderObject();
    final eigen = _flaeche.currentContext?.findRenderObject();
    if (knoten == null || knoten is FocusScopeNode || feld is! RenderBox || eigen is! RenderBox || !feld.attached || !feld.hasSize) return null;
    final r = MatrixUtils.transformRect(feld.getTransformTo(eigen), Offset.zero & feld.size);
    // Die Karte und ganze Seiten brauchen keinen Rahmen.
    if (r.width > eigen.size.width * 0.9 && r.height > eigen.size.height * 0.6) return null;
    if (r.isEmpty || !r.overlaps(Offset.zero & eigen.size)) return null;
    return Rect.fromLTRB(r.left.roundToDouble(), r.top.roundToDouble(), r.right.roundToDouble(), r.bottom.roundToDouble()).inflate(5);
  }

  @override
  Widget build(BuildContext context) {
    final ort = _ort;
    return Stack(
      key: _flaeche,
      fit: StackFit.expand,
      children: [
        widget.child,
        if (ort != null)
          AnimatedPositioned.fromRect(
            key: const ValueKey('fokusrahmen'),
            rect: ort,
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 110),
            curve: Curves.easeOutCubic,
            child: const IgnorePointer(child: ExcludeSemantics(child: CustomPaint(painter: _RahmenMaler()))),
          ),
      ],
    );
  }
}

/// Feiner Messingrahmen mit kräftigen Ecken und warmem Schein.
class _RahmenMaler extends CustomPainter {
  const _RahmenMaler();

  @override
  void paint(Canvas canvas, Size size) {
    final feld = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8));
    canvas.drawRRect(
      feld,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = MRoh.akzent.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      feld,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = MRoh.messingHell.withValues(alpha: 0.9),
    );
    final l = (size.shortestSide * 0.32).clamp(8.0, 22.0);
    final ecke = Path()
      ..moveTo(0, l)
      ..lineTo(0, 8)
      ..arcToPoint(const Offset(8, 0), radius: const Radius.circular(8))
      ..lineTo(l, 0);
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = MRoh.messingHell;
    for (final (x, y) in const [(false, false), (true, false), (false, true), (true, true)]) {
      canvas.save();
      canvas.translate(x ? size.width : 0, y ? size.height : 0);
      canvas.scale(x ? -1 : 1, y ? -1 : 1);
      canvas.drawPath(ecke, stift);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RahmenMaler alt) => false;
}
