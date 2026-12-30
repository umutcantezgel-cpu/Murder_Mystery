import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../alibi/auftritt.dart' show Bedenkzeit;
import '../../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../buehne.dart';
import 'hauben.dart';
import 'lauf.dart';
import 'seite.dart' show EmpfangTischState, Streichmaler;
import 'tisch.dart';

/// „Großer Empfang“ auf dem großen Bildschirm: links das Haus, in dem es klingelt, rechts für alle eine silberne Haube.
/// Gehen sie hoch, sieht das ganze Zimmer, wer es geschafft hat.
class Empfangssaal extends StatelessWidget {
  const Empfangssaal(this.a, {super.key});
  final EmpfangTischState a;
  Empfangstisch get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.emp_titel, unter: l.emp_unter, mindestens: Empfangstisch.mindestens, schritte: [l.emp_1, l.emp_2, l.emp_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.emp_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.emp_ruht_text);
    return switch (t.phase) {
      Empfangsphase.gang => _gang(context),
      // Beide Seiten behalten ihren Platz, darum gehen dieselben Hauben hoch, die eben noch zu waren.
      Empfangsphase.klingel || Empfangsphase.hauben => _dienst(context),
      Empfangsphase.streich => _streich(context),
      Empfangsphase.ende => _ende(context),
    };
  }

  Widget _reihe({Set<int> dran = const {}}) => a.saalreihe([for (final d in t.leute) (d.id, d.name)], dran: dran, da: (id) => t.sitzt(id) && !(t.diener(id)?.schlaeft ?? true), dazu: (i) => '${t.leute[i].punkte}');

  Widget _gang(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), wer = t.waehler;
    return a.saal(
      context,
      key: ValueKey('saal-gang-${t.gang}'),
      marke: t.haupt ? l.emp_titel : l.emp_gang_von(t.gang + 1, t.gaenge),
      titel: gangname(l, t),
      text: wer == null ? l.emp_haupt_text : l.emp_waehlt(a.nameVon(wer)),
      reihe: _reihe(dran: {?t.platz(wer ?? '')}),
      child: wer == null
          ? const Center(child: FittedBox(child: Haubenbild(farbe: Color(0xFFE3B346), breite: 420)))
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, z) in t.zurWahl.indexed)
                  Expanded(
                    child: Auftauchend(
                      nach: i,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          children: [
                            Expanded(child: Center(child: AspectRatio(aspectRatio: 1.05, child: Zimmerbild(z, beschreibung: t.vorrat.zimmername(z))))),
                            const SizedBox(height: 10),
                            FittedBox(fit: BoxFit.scaleDown, child: Text(t.vorrat.zimmername(z), style: s.ueber)),
                          ],
                        ),
                      ),
                    ),
                  ),
                SizedBox(
                  width: 210,
                  child: Center(child: Bedenkzeit(key: ValueKey('saal-uhr-${t.schritt}'), sekunden: t.frist.round(), groesse: 180, haelt: false)),
                ),
              ],
            ),
    );
  }

  Widget _dienst(BuildContext context) {
    final l = L.of(context), klingelt = t.phase == Empfangsphase.klingel, w = klingelt ? a.dienst(l) : a.gedient, viele = t.leute.length > 4;
    return a.saal(
      context,
      key: ValueKey('saal-klingel-${t.nr}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: viele ? 8 : 10,
            child: Center(
              child: AspectRatio(
                aspectRatio: 1.06,
                child: ClipRRect(borderRadius: BorderRadius.circular(26), child: w == null ? const SizedBox.shrink() : Butlerblick(key: ObjectKey(w), werk: w)),
              ),
            ),
          ),
          const SizedBox(width: 30),
          Expanded(flex: viele ? 13 : 10, child: _hauben(context, klingelt)),
        ],
      ),
    );
  }

  /// Zuletzt geht die Haube hoch, unter der am meisten liegt.
  Widget _hauben(BuildContext context, bool klingelt) {
    final n = t.leute.length, reihenfolge = [...t.leute]..sort((x, y) => (x.dazu ?? -1) - (y.dazu ?? -1));
    return LayoutBuilder(
      builder: (context, box) {
        // So viele nebeneinander, dass die Hauben am größten werden.
        double mass(int s) => math.min(box.maxWidth / s / _Haubenplatz.groesse.width, box.maxHeight / (n / s).ceil() / _Haubenplatz.groesse.height);
        final spalten = [for (var s = 1; s <= n; s++) s].reduce((a, b) => mass(b) > mass(a) ? b : a), b = (box.maxWidth - 1) / spalten, h = box.maxHeight / (n / spalten).ceil();
        return Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final (i, d) in t.leute.indexed)
              SizedBox(
                width: b,
                height: h,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(child: _Haubenplatz(a, d, i, offen: !klingelt, nach: reihenfolge.indexOf(d))),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _streich(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), wer = t.schelm ?? '';
    return a.saal(
      context,
      key: ValueKey('saal-streich-${t.nr}'),
      marke: t.haupt ? l.emp_titel : l.emp_gang_von(t.gang + 1, t.gaenge),
      titel: l.emp_heckt(a.nameVon(wer)),
      text: l.emp_heckt_saal,
      reihe: _reihe(dran: {?t.platz(wer)}),
      child: Row(
        children: [
          FittedBox(child: a.kopfVon(wer, 320)),
          const SizedBox(width: 40),
          for (final (i, x) in t.streichwahl.indexed)
            Expanded(
              child: Auftauchend(
                nach: i + 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: Streichmaler(x, f.akzent)))),
                      const SizedBox(height: 12),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(l.emp_streich_name(x.name), style: s.ueber)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.emp_titel,
        titel: l.kab_turnier_sieg(rang.first.name),
        rang: [for (final d in rang) (platz: (look: a.lookVon(d.id), name: d.name), farbe: a.stiftVon(d.id), punkte: d.punkte, ehren: a.ehren(l, d))],
      ),
    );
  }
}

/// Eine Haube auf der Anrichte, darunter Gesicht, Name und Punkte.
class _Haubenplatz extends StatelessWidget {
  const _Haubenplatz(this.a, this.d, this.i, {required this.offen, required this.nach});
  final EmpfangTischState a;
  final Diener d;
  final int i, nach;
  final bool offen;

  static const groesse = Size(330, 398);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), t = a.tisch, r = offen ? t.abrechnung[d.id] : null, da = t.sitzt(d.id) && !d.schlaeft;
    final fertig = !offen && t.ergebnisse.containsKey(d.id), warten = Duration(milliseconds: 350 + 330 * nach);
    // Den eigenen Streich sieht man auch oben: Wen es trifft, dem hängt er über der Haube.
    final trifft = !offen && t.anschlag?.wen == d.id ? t.anschlag!.was : null;
    final grund = r == null ? null : [if (r.flink) l.emp_plus_flink, if (r.standhaft) l.emp_plus_standhaft, if (r.hereingelegt) l.emp_plus_gelungen].join(', ');
    return SizedBox.fromSize(
      size: groesse,
      child: Column(
        children: [
          SizedBox(
            height: 294,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Opacity(
                  opacity: da ? 1 : 0.4,
                  child: Haubenbild(key: ValueKey('saal-haube-${d.id}-${t.nr}-$offen'), auf: r != null, gut: r?.geschafft, krone: r?.flink ?? false, farbe: a.stiftVon(d.id), breite: 318, nach: warten),
                ),
                if (fertig) Positioned(right: 40, top: 60, child: Icon(Icons.check_circle_rounded, key: ValueKey('saal-fertig-${d.id}'), size: 78, color: f.akzentHell)),
                if (trifft != null) Positioned(left: 20, top: 34, width: 108, height: 108, child: CustomPaint(painter: Streichmaler(trifft, f.akzent))),
                if (r != null && (d.dazu ?? 0) > 0)
                  Positioned(left: 26, top: 30, child: Auftauchend(nach: 2 + nach, child: Text('+${d.dazu}', style: s.titel.copyWith(fontSize: 96, color: f.akzentHell)))),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              a.kopfVon(d.id, 64),
              const SizedBox(width: 12),
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 176), child: FittedBox(fit: BoxFit.scaleDown, child: Text(d.name, style: s.ueber.copyWith(fontSize: 34)))),
              const SizedBox(width: 14),
              Text('${d.punkte}', style: s.ueber.copyWith(color: f.akzentHell)),
            ],
          ),
          SizedBox(
            height: 38,
            child: grund == null || grund.isEmpty ? null : Auftauchend(nach: 2 + nach, child: FittedBox(fit: BoxFit.scaleDown, child: Text(grund, style: s.text.copyWith(fontSize: 28)))),
          ),
        ],
      ),
    );
  }

}
