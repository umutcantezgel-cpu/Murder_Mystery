import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Rollt wie überall, nur kommen waagerechte Reihen auch mit der Maus voran: Das Rad bewegt sie seitwärts, und
/// man kann sie mit gedrückter Taste ziehen. Von Haus aus ginge beides nur mit Umschalttaste oder Finger.
class MRollen extends MaterialScrollBehavior {
  const MRollen();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    final fertig = super.buildOverscrollIndicator(context, child, details);
    final rolle = details.controller;
    return rolle == null || axisDirectionToAxis(details.direction) == Axis.vertical ? fertig : _Querreihe(rolle: rolle, child: fertig);
  }
}

class _Querreihe extends StatefulWidget {
  const _Querreihe({required this.rolle, required this.child});
  final ScrollController rolle;
  final Widget child;

  @override
  State<_Querreihe> createState() => _QuerreiheState();
}

class _QuerreiheState extends State<_Querreihe> {
  Drag? _zug;
  bool _blaettert = false;

  /// Die Reihe, wenn es in ihr etwas zu rollen gibt.
  ScrollPosition? get _reihe {
    final r = widget.rolle;
    if (r.positions.length != 1) return null;
    final p = r.position;
    return p.hasContentDimensions && p.physics.shouldAcceptUserOffset(p) ? p : null;
  }

  /// Rollt die Seite ringsum selbst, gehört ihr das Rad. Sonst bliebe man beim Hinunterrollen an jeder Reihe hängen.
  bool get _seiteRollt {
    final seite = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    return seite != null && seite.hasContentDimensions && seite.maxScrollExtent > seite.minScrollExtent;
  }

  void _rad(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || e.scrollDelta.dx != 0 || e.scrollDelta.dy == 0) return;
    final p = _reihe;
    if (p == null || _seiteRollt) return;
    final vor = p.axisDirection == AxisDirection.right ? e.scrollDelta.dy : -e.scrollDelta.dy;
    if ((p.pixels + vor).clamp(p.minScrollExtent, p.maxScrollExtent) == p.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) => _rolle(p, vor));
  }

  Future<void> _rolle(ScrollPosition p, double vor) async {
    final r = widget.rolle;
    if (r is! PageController) return p.pointerScroll(vor);
    // Seiten blättert das Rad einzeln um; was beim Umblättern noch nachkommt, zählt nicht.
    if (_blaettert) return;
    _blaettert = true;
    const dauer = Duration(milliseconds: 220);
    await (vor > 0 ? r.nextPage(duration: dauer, curve: Curves.easeOutCubic) : r.previousPage(duration: dauer, curve: Curves.easeOutCubic));
    _blaettert = false;
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _rad,
    child: RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        _Mauszug: GestureRecognizerFactoryWithHandlers<_Mauszug>(
          () => _Mauszug(() => _reihe != null),
          (z) => z
            ..onStart = ((d) => _zug = _reihe?.drag(d, () => _zug = null))
            ..onUpdate = ((d) => _zug?.update(d))
            ..onEnd = ((d) => _zug?.end(d))
            ..onCancel = (() => _zug?.cancel()),
        ),
      },
      child: widget.child,
    ),
  );
}

/// Zieht nur mit der Maus und nur, wo es etwas zu rollen gibt: Finger und Stift kennt die Reihe schon selbst.
class _Mauszug extends HorizontalDragGestureRecognizer {
  _Mauszug(this.darf) : super(supportedDevices: const {PointerDeviceKind.mouse});
  final bool Function() darf;

  @override
  bool isPointerAllowed(PointerEvent event) => darf() && super.isPointerAllowed(event);
}

/// Nimmt das Mausrad für sich, wenn es niemand weiter innen braucht. Danach rollt die Seite ringsum nicht zusätzlich mit.
void nimmRad(PointerSignalEvent e, void Function(PointerScrollEvent e) tu) {
  if (e is PointerScrollEvent) GestureBinding.instance.pointerSignalResolver.register(e, (_) => tu(e));
}
