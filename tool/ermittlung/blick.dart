// Was an einem Bild nicht stimmt; für die Werkzeuge, die durch das ganze Spiel gehen.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/beweiskarte.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/wand.dart';

/// Größen, in denen geprüft wird.
const geraeteMasse = {'handy': Size(390, 844), 'klein': Size(360, 640), 'quer': Size(844, 390), 'laptop': Size(1280, 720), 'pc': Size(1600, 900)};

/// Fehler beim Aufbau, Text mit Auslassungspunkten und Text über den Rand hinaus.
Set<String> blicke(WidgetTester t, RenderObject wurzel) {
  final schlecht = <String>{};
  for (Object? f = t.takeException(); f != null; f = t.takeException()) {
    schlecht.add('Fehler: ${'$f'.split('\n').take(2).join(' ')}');
  }
  final schirm = Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
  void sieh(RenderObject r) {
    if (r is RenderOpacity && r.opacity == 0 || r is RenderAnimatedOpacity && r.opacity.value == 0 || r is RenderOffstage && r.offstage) return;
    if (r is RenderParagraph && r.hasSize && r.attached) {
      final text = r.text.toPlainText(includePlaceholders: false).trim();
      if (text.length > 1 && !_gewollt(r)) {
        if (r.didExceedMaxLines) schlecht.add('abgeschnitten „$text“');
        final o = MatrixUtils.transformRect(r.getTransformTo(null), Offset.zero & r.size);
        if (o.overlaps(schirm) && (o.left < -2 || o.right > schirm.right + 2) && !_rolltQuer(r)) schlecht.add('ragt hinaus „$text“ ${o.left.round()}…${o.right.round()}');
      }
    }
    r.visitChildren(sieh);
  }

  sieh(wurzel);
  return schlecht;
}

/// Karten und kleine Blätter zeigen nur den Anfang ihres Textes, der Fächer und der Plan gehen über den Rand, und die
/// Zeile von vorhin steht verkürzt über der neuen.
bool _gewollt(RenderParagraph r) {
  final e = (r.debugCreator as DebugCreator?)?.element;
  if (e == null) return false;
  var ja = false;
  e.visitAncestorElements((a) {
    final w = a.widget;
    ja = w is Beweiskarte || w is Beweispapier || w is OrteFenster || w is Fallwand || (w is Lesung && r.maxLines == 1) || (w is FaktKarte && r.maxLines == 5);
    return !ja;
  });
  return ja;
}

bool _rolltQuer(RenderObject r) {
  for (RenderObject? p = r.parent; p != null; p = p.parent) {
    if (p is RenderAbstractViewport && p is RenderBox && (p as dynamic).axis == Axis.horizontal) return true;
  }
  return false;
}
