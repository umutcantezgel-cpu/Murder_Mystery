import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../alibi/auftritt.dart' show Bedenkzeit;
import '../../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../klang/durchsage.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../baukasten.dart';
import '../fahrt.dart';
import '../gesicht.dart';
import '../zugbild.dart';
import 'seite.dart' show ZeugenrundeTischState;
import 'tisch.dart';

/// „Der Augenzeuge“ auf dem großen Bildschirm: der leere Bahnsteig, solange nur eine Person etwas sieht, dann ihre Regel und
/// die Uhr, und zum Schluss alle Bilder an der Wand.
class Zeugensaal extends StatelessWidget {
  const Zeugensaal(this.a, {super.key});
  final ZeugenrundeTischState a;
  Zeugentisch get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.zeuge_titel, unter: l.zeuge_jeder_text, mindestens: Zeugentisch.mindestens, schritte: [l.zeuge_j_1, l.zeuge_j_2, l.zeuge_j_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.zeuge_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.zeuge_ruht_text);
    return switch (t.phase) {
      Zeugenphase.zug => _zug(context),
      Zeugenphase.bauen => _bauen(context),
      Zeugenphase.galerie => _galerie(context),
      Zeugenphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {required String key, required String titel, String? text, Widget? ecke, required Widget child}) {
    final fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-$key-${t.runde}'),
      marke: a.neben?.marke ?? L.of(context).kab_turnier_runde(t.runde + 1, t.reihe.length),
      titel: titel,
      text: text,
      ecke: ecke,
      reihe: a.saalreihe(
        [for (final m in t.leute) (m.id, m.name)],
        dran: t.phase == Zeugenphase.galerie ? const {} : {?t.platz(t.zeuge)},
        fertig: t.phase == Zeugenphase.zug ? const {} : {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i) && !(t.phase == Zeugenphase.bauen && t.leute[i].id == t.zeuge)) i},
        dazu: t.zuZweit ? null : (i) => '${t.leute[i].punkte}',
      ),
      child: child,
    );
  }

  /// Hier fährt kein Zug: Wer darin saß, sieht nur eine Person, und zwar am eigenen Handy.
  Widget _zug(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'zug',
      titel: l.zeuge_j_sieht(a.nameVon(t.zeuge)),
      text: t.gegangen == null ? l.saal_zeuge_schaut(a.nameVon(t.zeuge)) : l.zeuge_j_gegangen(t.gegangen!),
      child: Row(
        children: [
          FittedBox(child: a.kopfVon(t.zeuge, 330)),
          const SizedBox(width: 50),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(MMass.r6),
              child: LayoutBuilder(builder: (context, box) => Bahnuebergang(zug: Zugart.bummel, fenster: const [], faehrt: false, onVorbei: () {}, breite: box.maxWidth, hoehe: box.maxHeight)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bauen(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'bauen',
      titel: l.zeuge_j_beschreibt(a.nameVon(t.zeuge)),
      text: l.saal_zeuge_bauen,
      child: Row(
        children: [
          FittedBox(child: a.kopfVon(t.zeuge, 300)),
          const SizedBox(width: 44),
          Expanded(child: Lupe(faktor: 2, alignment: Alignment.center, child: Vorgabezettel(a.vorrat.vorgaben[t.vorgabe], gross: true))),
          const SizedBox(width: 44),
          // Abgegeben wird am Handy, auch wenn die Zeit um ist.
          Bedenkzeit(key: ValueKey('saal-uhr-${t.runde}'), sekunden: t.sekunden, groesse: 270, haelt: false),
        ],
      ),
    );
  }

  Widget _galerie(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), r = t.album.last, grund = a.gesuchtwegen(r);
    final bilder = r.bilder.entries.toList()..sort((x, y) => x.value.treffer(r.ziel) - y.value.treffer(r.ziel)), beste = bilder.last.value.treffer(r.ziel);
    return _seite(
      context,
      key: 'galerie',
      titel: l.zeuge_j_galerie,
      text: l.zeuge_j_beschrieb(a.nameVon(r.zeuge), a.vorrat.vorgaben[r.vorgabe]),
      child: Row(
        children: [
          SizedBox(
            width: 330,
            child: FittedBox(
              child: SizedBox(
                width: 330,
                child: Column(
                  children: [
                    Entwicklung(r.ziel, stand: a.foto, breite: 300, zeile: l.zeuge_echt, dreh: -0.012),
                    const SizedBox(height: 12),
                    Durchsage(zeilen: [('schaffner', '${l.zeuge_gesucht}: $grund')], child: Text('${l.zeuge_gesucht}: $grund', textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 24, color: f.akzentHell))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 50),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final spalten = bilder.length > 4 ? (bilder.length + 1) ~/ 2 : math.max(2, bilder.length), b = math.min(310.0, (box.maxWidth - 18 * (spalten - 1)) / spalten);
                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: box.maxWidth,
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [
                          // Das genaueste Bild hängt zuletzt.
                          for (final (i, MapEntry(key: id, value: g)) in bilder.indexed)
                            Auftauchend(
                              nach: 3 + i * 2,
                              child: Abzug(g, breite: b, zeile: '${a.nameVon(id)}  ${g.treffer(r.ziel)} / ${Gesicht.hoechstens}', dreh: i.isEven ? 0.014 : -0.018, akzent: g.treffer(r.ziel) == beste && beste > 0 && bilder.length > 1 ? const Color(0xFFE2B34B) : null),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    final (:auge, :zunge) = a.ehren;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.zeuge_titel,
        titel: t.zuZweit ? l.zeuge_punkte(a.gemeinsam, t.album.length * Gesicht.hoechstens) : l.kab_turnier_sieg(rang.first.name),
        podest: !t.zuZweit,
        rang: [
          for (final m in rang)
            (platz: (look: a.lookVon(m.id), name: m.name), farbe: a.stiftVon(m.id), punkte: m.punkte, ehren: [if (m == auge) l.zeuge_ehre_auge, if (m == zunge) l.zeuge_ehre_zunge]),
        ],
      ),
    );
  }
}
