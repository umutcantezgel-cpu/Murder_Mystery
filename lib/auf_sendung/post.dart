import 'dart:math' as math;

import 'regie.dart';
import 'stueck.dart';

/// Was die Hörer nach einer Sendung schreiben: zuerst immer jemand zur Folge selbst,
/// dann zu dem, was danebenging, und zuletzt, wer sich auskennt.
List<Brief> hoererpost(List<Brief> alle, Vorgang r, {int hoechstens = 3}) {
  if (r.folge.kurz) hoechstens = 2;
  final z = math.Random(r.folge.nr * 97 + r.wertungen.fold(0, (s, w) => s * 3 + w.guete) % 9973);
  final gelegenheiten = [
    r.folge.kurz ? 'kurz' : 'folge:${r.folge.nr}',
    for (final w in r.wertungen) ...[
      if (w.statt case final d? when w.zeile.art != Einsatzart.still) 'statt:$d',
      if (w.zeile.art == Einsatzart.still && w.daneben) 'still',
      if (w.abgebrochen) 'abbruch:${w.zeile.ding}',
      if (w.fehlt && w.zeile.ding.isNotEmpty) 'fehlt:${w.zeile.ding}',
    ],
    if (!r.richtig) 'taeter',
    if (r.wertungen.any((w) => w.fehlt)) 'fehlt',
    if (r.wertungen.any((w) => w.zuviel)) 'zuviel',
    if (r.lacher >= 3) 'lacher',
    if (r.gelungen >= 0.97) 'perfekt',
    if (r.richtig) 'richtig',
    'immer',
  ];
  final da = <Brief>[];
  for (final g in gelegenheiten) {
    if (da.length >= hoechstens) break;
    final passt = [for (final b in alle) if (b.wann == g && !da.contains(b)) b];
    if (passt.isNotEmpty) da.add(passt[z.nextInt(passt.length)]);
  }
  return da;
}
