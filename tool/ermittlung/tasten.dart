// Spielt wie jemand am Controller: Es gibt nur Pfeile, Eingabe, Escape, L und N (siehe lib/app/steuergeraet.dart).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart' show Lesung;
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:mordakte/stil/mappe/schreibmaschine.dart';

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

/// Wie weit alles um [c] herum gerollt ist; eine Reihe zum Blättern steckt oft in einer Seite, die selbst rollt. Ein Knopf
/// in der Fußleiste rollt die Liste darüber, dort zählen alle.
int _rollstand(WidgetTester t, BuildContext c) {
  var stand = 0;
  void dazu(ScrollableState r) => stand = (stand * 65537 + (r.position.hasPixels ? r.position.pixels.round() : 0)) & 0x3fffffffffff;
  for (var r = Scrollable.maybeOf(c); r != null; r = Scrollable.maybeOf(r.context)) {
    dazu(r);
  }
  if (Scrollable.maybeOf(c) == null) t.stateList<ScrollableState>(find.byType(Scrollable)).forEach(dazu);
  return stand;
}

/// Wie oft [geheZu] zuletzt gedrückt hat.
var gedrueckt = 0;

/// Der Weg dorthin: jeder Druck und das Feld, das danach gewählt war.
final wegBeschreibung = <String>[];

/// Geht mit den Pfeilen zu [ziel]. Falsch, wenn man dort nicht hinkommt. Mit [zeilenZuerst] immer erst senkrecht, etwa zu
/// einem Knopf unter einer langen Liste.
Future<bool> geheZu(WidgetTester t, Finder ziel, {bool zeilenZuerst = false}) async {
  final versucht = <(FocusNode?, int, LogicalKeyboardKey), int>{};
  wegBeschreibung.clear();
  for (var n = 0; n < 90; n++) {
    gedrueckt = n;
    final e = ziel.evaluate().lastOrNull;
    if (e == null) return false;
    if (_gewaehlt(t, e)) return true;
    final k = primaryFocus;
    if (k != null && MFokus.inSzene(k)) {
      await taste(t, LogicalKeyboardKey.keyL);
      wegBeschreibung.add('L ${primaryFocus?.debugLabel ?? 'Knopf'}');
      if (primaryFocus == k) return false;
      continue;
    }
    final box = e.renderObject! as RenderBox, weg = box.localToGlobal(box.size.center(Offset.zero)) - (k is FocusScopeNode || k == null ? Offset.zero : k.rect.center);
    // Erst in die Richtung, in der das Ziel liegt; was von hier schon versucht ist, kommt zuletzt.
    final ort = _rollstand(t, k?.context ?? e);
    int oft(LogicalKeyboardKey p) => versucht[(k, ort, p)] ?? 0;
    // In einer Liste erst zur richtigen Zeile: Seitwärts führt der Druck sonst weit weg, wenn dort nichts steht.
    final zeile = weg.dy.abs() > 30 && (zeilenZuerst || weg.dx.abs() < 300);
    double nutzen(LogicalKeyboardKey p) => weg.dx * _pfeile[p]!.dx * (zeile ? 0.1 : 1) + weg.dy * _pfeile[p]!.dy;
    final p = _pfeile.keys.reduce((a, b) => oft(a) != oft(b) ? (oft(a) < oft(b) ? a : b) : (nutzen(a) >= nutzen(b) ? a : b));
    versucht[(k, ort, p)] = oft(p) + 1;
    await taste(t, p);
    final feld = primaryFocus?.rect;
    wegBeschreibung.add('${p.keyLabel.split(' ').last} ${feld != null && feld.isFinite ? '${feld.left.round()},${feld.top.round()} ${feld.width.round()}x${feld.height.round()}' : 'aus dem Bild'}');
  }
  return false;
}

/// Was sich antippen, aber mit keiner Taste wählen lässt: Flächen mit `onTap`, in denen und um die herum kein Knopf steht.
Set<String> nurZumTippen(WidgetTester t, Finder bereich) {
  final bild = t.view.physicalSize / t.view.devicePixelRatio, funde = <String>{};
  for (final e in find.descendant(of: bereich, matching: find.byType(GestureDetector)).hitTestable().evaluate()) {
    final g = e.widget as GestureDetector;
    if (g.onTap == null && g.onTapUp == null) continue;
    // Ein zweiter Weg zu etwas, das auch als Knopf dasteht; in einer Szene schlägt Pfeil hoch auf, was vorhin gesagt wurde,
    // und getippter Text ist auch ohne Antippen gleich fertig.
    if (g.excludeFromSemantics || g.child is ExcludeSemantics || e.findAncestorWidgetOfExactType<Lesung>() != null || e.findAncestorWidgetOfExactType<MSchreibmaschine>() != null) continue;
    final box = e.renderObject! as RenderBox;
    // Wer irgendwohin tippt, um etwas zu schließen, nimmt am Controller B.
    if (box.size.width * box.size.height > bild.width * bild.height * 0.4) continue;
    var waehlbar = false;
    bool knopf(Element x) => x.widget is Focus && (Focus.maybeOf(x, scopeOk: true, createDependency: false) != null) && _knoten(x);
    e.visitAncestorElements((x) {
      if (x.widget is FocusScope) return false;
      if (knopf(x)) waehlbar = true;
      return !waehlbar;
    });
    void innen(Element x) {
      if (waehlbar) return;
      if (knopf(x)) {
        waehlbar = true;
      } else {
        x.visitChildren(innen);
      }
    }

    e.visitChildren(innen);
    if (waehlbar) continue;
    String? text;
    void lies(Element x) {
      if (x.widget case final Text w when text == null) text = w.data ?? w.textSpan?.toPlainText();
      if (text == null) x.visitChildren(lies);
    }

    lies(e);
    final ort = box.localToGlobal(Offset.zero);
    funde.add('nur zum Antippen: „${text ?? '${g.key ?? 'Fläche ${box.size.width.round()} mal ${box.size.height.round()} bei ${ort.dx.round()}, ${ort.dy.round()}'}'}“');
  }
  return funde;
}

/// Ist dieser Bereich selbst ein Ziel für die Pfeile?
bool _knoten(Element e) {
  FocusNode? k;
  // Der eigene Knoten steht am Fokus-Marker direkt darunter.
  void suche(Element x) {
    if (k != null) return;
    if (x.widget is InheritedNotifier<FocusNode>) {
      k = (x.widget as InheritedNotifier<FocusNode>).notifier;
    } else {
      x.visitChildren(suche);
    }
  }

  suche(e);
  return k != null && k is! FocusScopeNode && k!.canRequestFocus && !k!.skipTraversal && !MFokus.inSzene(k!);
}
