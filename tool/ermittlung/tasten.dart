// Spielt wie jemand am Controller: Es gibt nur Pfeile, Eingabe, Escape, L und N (siehe lib/app/steuergeraet.dart).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';

final _pfeile = {
  LogicalKeyboardKey.arrowUp: const Offset(0, -1),
  LogicalKeyboardKey.arrowDown: const Offset(0, 1),
  LogicalKeyboardKey.arrowLeft: const Offset(-1, 0),
  LogicalKeyboardKey.arrowRight: const Offset(1, 0),
};

Future<void> taste(WidgetTester t, LogicalKeyboardKey k) async {
  await t.sendKeyEvent(k);
  await t.pump(const Duration(milliseconds: 16));
  // Der Rahmen rollt sein Ziel in 180 Millisekunden ins Bild.
  await t.pump(const Duration(milliseconds: 220));
}

/// Liegt [innen] unter [aussen] im Baum?
bool _unter(Element innen, Element aussen) {
  var ja = false;
  innen.visitAncestorElements((a) => !(ja = a == aussen));
  return ja;
}

/// Steht die Auswahl auf dem Knopf, zu dem [ziel] gehört?
bool _gewaehlt(WidgetTester t, Element ziel) {
  final k = primaryFocus, e = k?.context;
  if (k == null || e is! Element || k is FocusScopeNode || MFokus.inSzene(k)) return false;
  if (e == ziel || _unter(e, ziel)) return true;
  // Ein Bereich, der das halbe Bild füllt, ist kein Knopf.
  final bild = t.view.physicalSize / t.view.devicePixelRatio, r = k.rect;
  return r.width * r.height < bild.width * bild.height * 0.4 && _unter(ziel, e);
}

/// Geht mit den Pfeilen zu [ziel]. Falsch, wenn man dort nicht hinkommt.
Future<bool> geheZu(WidgetTester t, Finder ziel) async {
  final versucht = <(FocusNode?, int, LogicalKeyboardKey)>{};
  for (var n = 0; n < 90; n++) {
    final e = ziel.evaluate().lastOrNull;
    if (e == null) return false;
    if (_gewaehlt(t, e)) return true;
    final k = primaryFocus;
    if (k != null && MFokus.inSzene(k)) {
      await taste(t, LogicalKeyboardKey.keyL);
      if (primaryFocus == k) return false;
      continue;
    }
    final box = e.renderObject! as RenderBox, weg = box.localToGlobal(box.size.center(Offset.zero)) - (k is FocusScopeNode || k == null ? Offset.zero : k.rect.center);
    // Erst in die Richtung, in der das Ziel liegt; was von hier schon versucht ist, kommt zuletzt.
    final ort = Scrollable.maybeOf(k?.context ?? e)?.position.pixels.round() ?? 0;
    int oft(LogicalKeyboardKey p) => versucht.contains((k, ort, p)) ? 1 : 0;
    double nutzen(LogicalKeyboardKey p) => weg.dx * _pfeile[p]!.dx + weg.dy * _pfeile[p]!.dy;
    final p = _pfeile.keys.reduce((a, b) => oft(a) != oft(b) ? (oft(a) < oft(b) ? a : b) : (nutzen(a) >= nutzen(b) ? a : b));
    if (oft(p) == 1) versucht.clear();
    versucht.add((k, ort, p));
    await taste(t, p);
  }
  return false;
}
