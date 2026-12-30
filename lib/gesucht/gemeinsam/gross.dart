import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../grosse_buehne/uhr.dart';
import '../../l10n/lookup.dart';
import '../../stammrunde/melden.dart' show spitze;
import '../../stil/stil.dart';
import '../teile.dart';
import '../vorrat.dart';
import 'buehne.dart';
import 'seite.dart' show FahndungsrundeTischState;
import 'tisch.dart';

/// „Gesucht!“ auf dem großen Bildschirm. Wer rät, schaut mit hinauf. Darum steht das Wort dort erst, wenn es vorbei ist.
class Gesuchtsaal extends StatelessWidget {
  const Gesuchtsaal(this.a, {super.key});
  final FahndungsrundeTischState a;
  Fahndungstisch get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.gesucht_titel, unter: l.fahnd_unter, mindestens: Fahndungstisch.mindestens, schritte: [l.fahnd_1, l.fahnd_2, l.fahnd_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.gesucht_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.fahnd_ruht_text);
    return switch (t.phase) {
      Fahndungsphase.fach => _fach(context),
      Fahndungsphase.raten => _raten(context),
      Fahndungsphase.stern => _stern(context),
      Fahndungsphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {required String key, required String titel, String? text, Widget? ecke, bool vorhang = true, required Widget child}) => a.saal(
    context,
    key: ValueKey('saal-$key-${t.schritt}'),
    marke: a.marke,
    titel: titel,
    text: text,
    ecke: ecke,
    vorhang: vorhang,
    reihe: a.saalreihe([for (final m in t.leute) (m.id, m.name)], dran: {if (t.laeuft) t.raet}, dazu: (i) => '${t.leute[i].punkte}'),
    child: child,
  );

  Widget _foto(int i, double breite, {String? dazu, double dreh = 0}) => Fahndungsfoto(look: a.lookVon(t.leute[i].id), name: t.leute[i].name, farbe: a.stiftVon(t.leute[i].id), breite: breite, dazu: dazu, dreh: dreh);

  /// Wer rät, sucht gerade am Handy eine Schublade aus. Hier sehen alle, was zur Wahl steht.
  Widget _fach(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), wer = t.leute[t.raet].name;
    return _seite(
      context,
      key: 'fach',
      titel: l.fahnd_raet(wer),
      text: l.saal_gesucht_fach(wer),
      child: Row(
        children: [
          FittedBox(child: _foto(t.raet, 330, dreh: -0.03)),
          const SizedBox(width: 60),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (t.letzterStern case final p?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 26),
                    child: Row(children: [const Icon(Icons.star_rounded, size: 50, color: Color(0xFFFFCF66)), const SizedBox(width: 14), Flexible(child: Text(l.fahnd_stern_ging(t.leute[p].name), style: s.ueber))]),
                  ),
                for (final i in t.angebot)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: _Fachschild(a.vorrat.faecher[i])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _raten(BuildContext context) {
    final f = a.vorrat.faecher[t.fach];
    return Ratebuehne(
      key: ValueKey('fahnd-raten-${t.schritt}'),
      marke: a.marke,
      fach: f,
      begriff: t.begriff,
      treffer: t.treffer,
      raet: false,
      wer: t.leute[t.raet].name,
      sekunden: t.sekunden,
      gesperrt: true,
      onWort: (_, _) {},
      // Das Ende melden die Handys.
      onUm: () {},
      onRaus: a.raus,
      saal: (context, stand) => _uhr(context, f, stand),
    );
  }

  Widget _uhr(BuildContext context, Fach fach, Ratestand stand) {
    final l = L.of(context), s = Saalschrift.von(context), b = fachbild(fach.id), schau = fach.art == Fachart.vormachen || fach.art == Fachart.mienen, wer = t.leute[t.raet].name;
    final Widget mitte = switch (stand) {
      (zaehlt: final n?, rest: _, aus: _, blitz: _) => SizedBox(key: ValueKey('zaehlt-$n'), height: 360, child: Riesenwort('$n')),
      (blitz: final x?, rest: _, aus: _, zaehlt: _) => Container(
        key: ValueKey('blitz-${t.treffer.length}'),
        width: double.infinity,
        height: 330,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: x.richtig ? const Color(0xFF2E7D3C) : const Color(0xFFB4641A), borderRadius: BorderRadius.circular(22)),
        child: Column(
          children: [
            Icon(x.richtig ? Icons.check_circle_rounded : Icons.redo_rounded, size: 78, color: const Color(0xFFFFF8E8)),
            Expanded(child: Riesenwort(fach.begriffe[x.nr])),
          ],
        ),
      ),
      _ when stand.aus => SizedBox(key: const ValueKey('aus'), height: 330, child: Riesenwort(l.gesucht_zeitum)),
      _ => Row(
        key: const ValueKey('uhr'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Saaluhr(rest: stand.rest, ganz: t.sekunden, groesse: 360),
          const SizedBox(width: 54),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${t.richtige}', key: const ValueKey('saal-treffer'), style: MRohSchrift.titel.copyWith(fontSize: 210, height: 0.95, color: const Color(0xFF9FE08A))),
              Text(l.saal_erraten, style: s.ueber),
            ],
          ),
        ],
      ),
    };
    return _seite(
      context,
      key: 'raten',
      titel: l.fahnd_raet(wer),
      text: schau ? l.saal_gesucht_augen(wer) : l.saal_gesucht_ohren(wer),
      ecke: _Fachschild(fach, klein: true),
      child: Row(
        children: [
          FittedBox(
            child: Column(
              children: [
                _foto(t.raet, 300, dreh: -0.03),
                const SizedBox(height: 18),
                Icon(schau ? Icons.visibility_rounded : Icons.hearing_rounded, size: 96, color: Color.lerp(b.farbe, Colors.white, 0.55)),
              ],
            ),
          ),
          const SizedBox(width: 50),
          Expanded(child: Center(child: AnimatedSwitcher(duration: const Duration(milliseconds: 160), child: mitte))),
          const SizedBox(width: 40),
          SizedBox(
            width: 330,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final x in t.treffer.reversed.where((x) => x.richtig).take(6)) _Wort(fach.begriffe[x.nr], true)],
            ),
          ),
        ],
      ),
    );
  }

  /// Die Zeit ist um: alle Wörter liegen auf dem Tisch, und jede heimliche Vorschrift kommt heraus.
  Widget _stern(BuildContext context) {
    final l = L.of(context), wer = t.leute[t.raet].name, f = a.vorrat.faecher[t.fach], n = t.redner.length;
    return _seite(
      context,
      key: 'stern',
      titel: '$wer: ${l.gesucht_treffer(t.richtige)}',
      text: t.sternlos ? l.fahnd_woerter : l.fahnd_stern_andere(wer),
      child: Column(
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 4, children: [for (final x in t.treffer) _Wort(f.begriffe[x.nr], x.richtig)]),
          if (!t.sternlos) ...[
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (k, i) in t.redner.indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Auftauchend(nach: k * 2, child: _foto(i, math.min(300, box.maxWidth / n - 28), dreh: k.isEven ? -0.02 : 0.02, dazu: switch (t.vorschriften[i]) { final v? when f.art == Fachart.erklaeren => a.vorrat.vorschriften[v], _ => null })),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge, ohren = spitze(rang, (m) => m.erraten), sterne = spitze(rang, (m) => m.sterne), gleichauf = rang.length > 1 && rang[0].punkte == rang[1].punkte;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.gesucht_titel,
        titel: gleichauf ? l.gesucht_ende : l.kab_turnier_sieg(rang.first.name),
        rang: [
          for (final (i, m) in rang.indexed)
            (platz: (look: a.lookVon(m.id), name: m.name), farbe: a.stiftVon(m.id), punkte: m.punkte, ehren: [if (ohren.contains(i)) l.fahnd_ehre_ohr, if (sterne.contains(i)) l.fahnd_ehre_stern]),
        ],
      ),
    );
  }
}

/// Eine Schublade als Schild: ihr Zeichen, ihr Name und was man darin tut.
class _Fachschild extends StatelessWidget {
  const _Fachschild(this.fach, {this.klein = false});
  final Fach fach;
  final bool klein;

  @override
  Widget build(BuildContext context) {
    final b = fachbild(fach.id), g = klein ? 0.74 : 1.0, hell = Color.lerp(b.farbe, Colors.white, 0.12)!;
    return Container(
      width: klein ? null : double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 26 * g, vertical: 14 * g),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [hell, Color.lerp(b.farbe, Colors.black, 0.3)!]),
        borderRadius: BorderRadius.circular(MMass.r6),
        border: Border.all(color: const Color(0xFFE3B346), width: 2.5),
      ),
      child: Row(
        mainAxisSize: klein ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Icon(b.bild, size: 60 * g, color: const Color(0xFFFFF1D2)),
          SizedBox(width: 22 * g),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fach.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MRohSchrift.titel.copyWith(fontSize: 46 * g, height: 1.05)),
                Text(artname(L.of(context), fach.art), style: Saalschrift.von(context).text.copyWith(fontSize: 26 * g + 2, height: 1.15, color: const Color(0xFFFFE6B8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Wort extends StatelessWidget {
  const _Wort(this.wort, this.gut);
  final String wort;
  final bool gut;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 5),
    padding: const EdgeInsets.fromLTRB(12, 6, 20, 8),
    decoration: BoxDecoration(color: gut ? const Color(0xFF2E7D3C) : const Color(0x40000000), borderRadius: BorderRadius.circular(27), border: Border.all(color: gut ? const Color(0xFF9FE08A) : const Color(0x59FFFFFF), width: 2)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(gut ? Icons.check_rounded : Icons.redo_rounded, size: 30, color: const Color(0xFFFFF8E8)),
        const SizedBox(width: 8),
        Flexible(child: Text(wort, maxLines: 1, overflow: TextOverflow.ellipsis, style: Saalschrift.von(context).fett.copyWith(fontSize: 28, height: 1.15, color: const Color(0xFFFFF8E8)))),
      ],
    ),
  );
}
