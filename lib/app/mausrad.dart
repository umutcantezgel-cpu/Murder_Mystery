import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../stil/widgets/roll_flaeche.dart';

/// Das Mausrad rollt die Seite, auch wenn der Zeiger neben ihr steht. Am PC liegen Titel und Knöpfe oft links und das
/// Blatt rechts: Ohne das hier täte das Rad über der linken Hälfte nichts, und die Seite wirkte wie eingefroren.
///
/// Wer das Rad selbst braucht (Lupe, Zahlenschloss, Liste unter dem Zeiger), meldet sich vorher beim
/// `pointerSignalResolver`. Der Erste gewinnt, und dieser hier liegt ganz außen: Er kommt immer zuletzt.
class Mausrad extends StatefulWidget {
  const Mausrad({super.key, required this.child});
  final Widget child;

  @override
  State<Mausrad> createState() => _MausradState();
}

class _MausradState extends State<Mausrad> {
  // Ein Dreh am Rad meldet sich viele Male. Gesucht wird nur am Anfang, danach gilt dieselbe Seite.
  static const _pause = Duration(milliseconds: 250);
  ScrollableState? _seite;
  Duration _zuletzt = Duration.zero;
  Offset _ort = Offset.infinite;

  void _rad(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || e.scrollDelta.dy.abs() <= e.scrollDelta.dx.abs()) return;
    if (_seite?.mounted != true || e.position != _ort || e.timeStamp - _zuletzt > _pause) _seite = RollFlaeche.neben(context, e.position, e.viewId);
    _ort = e.position;
    _zuletzt = e.timeStamp;
    final p = _seite?.position, vor = p?.axisDirection == AxisDirection.left ? -e.scrollDelta.dy : e.scrollDelta.dy;
    if (p == null || (p.pixels + vor).clamp(p.minScrollExtent, p.maxScrollExtent) == p.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) => p.pointerScroll(vor));
  }

  /// Zwei Finger auf dem Tastfeld meldet die PC-Fassung nicht als Rad, sondern als Ziehen. Eine Liste unter dem Zeiger
  /// liegt weiter innen und greift zuerst zu.
  Drag? _zug;

  void _greife(DragStartDetails d) {
    final p = RollFlaeche.neben(context, d.globalPosition, View.of(context).viewId)?.position;
    if (p?.axis == Axis.vertical) _zug = p!.drag(d, () => _zug = null);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerSignal: _rad,
    child: RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: {
        VerticalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
          () => VerticalDragGestureRecognizer(supportedDevices: const {PointerDeviceKind.trackpad}),
          (z) => z
            ..onStart = _greife
            ..onUpdate = ((d) => _zug?.update(d))
            ..onEnd = ((d) => _zug?.end(d))
            ..onCancel = (() => _zug?.cancel()),
        ),
      },
      child: widget.child,
    ),
  );
}
