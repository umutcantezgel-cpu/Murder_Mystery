import 'package:flutter/material.dart';

import '../ermittlung/zitat.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import 'bande.dart';
import 'jagd.dart';
import 'netz.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichenbild.dart';

String richtungsname(L l, int r) => [l.els_nord, l.els_nordost, l.els_ost, l.els_suedost, l.els_sued, l.els_suedwest, l.els_west, l.els_nordwest][r];

/// Was in einer Notiz steht: zuerst, wie es kam, dann der Satz, auf den es ankommt.
({String vorweg, String satz}) notiztext(L l, Elsternvorrat v, Notiz n) => switch (n.art) {
  Notizart.satz when n.a < 0 => (vorweg: '', satz: v.rede('danke', 0, {'danke': v.staedte[n.wort]!.danke})),
  Notizart.satz => (vorweg: v.rede('wohin', n.b), satz: v.staedte[n.wort]!.fakten[n.a].satz),
  Notizart.zeichen => (vorweg: '', satz: v.rede('${Zeichen.values[n.a].name} ${Zeichen.values[n.a].werte[n.b]}', n.c)),
  Notizart.richtung => (
    vorweg: '',
    satz: [
      v.rede('richtung', n.a + n.c, {'richtung': richtungsname(l, n.a)}),
      if (n.b == 1) v.rede('schiff', 0),
      v.rede('vorsprung', 0, {'stunden': l.els_stunden(n.c)}),
    ].join(' '),
  ),
  Notizart.niemand => (vorweg: '', satz: v.rede('niemand', n.a)),
  Notizart.eben => (vorweg: '', satz: v.rede('eben', n.a)),
  Notizart.gleis => (vorweg: '', satz: v.rede('da', 0, {'gleis': '${n.b}', 'zeit': Uhr.schreibe(n.a)})),
  Notizart.abteil => (vorweg: '', satz: l.els_schild(v.staedte[n.wort]!.name)),
};

/// Dasselbe zum Hören, Stück für Stück, wie es aufgenommen ist (`werkstatt/stimme.py elstern`). Gleis, Uhrzeit und das
/// fremde Wort für Danke liest man selbst.
List<String> notizstimme(L l, Elsternvorrat v, Notiz n) => switch (n.art) {
  Notizart.richtung => [v.rede('richtung', n.a + n.c, {'richtung': richtungsname(l, n.a)}), if (n.b == 1) v.rede('schiff', 0), v.rede('vorsprung', 0, {'stunden': l.els_stunden(n.c).replaceAll('\u00a0', ' ')})],
  Notizart.gleis || Notizart.abteil => const [],
  Notizart.satz when n.a < 0 => const [],
  _ => [for (final t in [notiztext(l, v, n)]) ...[if (t.vorweg.isNotEmpty) t.vorweg, t.satz]],
};

/// Ein Satz im Notizbuch. Von wem man weiß, dass er schwindelt, ist durchgestrichen.
class Notizzettel extends StatelessWidget {
  const Notizzettel(this.notiz, {super.key, required this.vorrat, this.gelogen = false, this.mitOrt = false});
  final Notiz notiz;
  final Elsternvorrat vorrat;
  final bool gelogen, mitOrt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = notiztext(l, vorrat, notiz), s = papierschrift(context), strich = gelogen ? TextDecoration.lineThrough : null;
    final zeichen = notiz.art == Notizart.zeichen ? Zeichen.values[notiz.a] : null;
    return Semantics(
      label: gelogen ? l.els_gelogen : null,
      child: Blatt(
        rand: gelogen ? Bahn.rot : (zeichen != null ? Bahn.gold : Bahn.blau),
        child: Row(
          children: [
            if (zeichen != null) ...[Zeichenbild(zeichen, notiz.b, groesse: 48), const SizedBox(width: 12)] else if (notiz.art == Notizart.richtung) ...[Transform.rotate(angle: notiz.a * 0.7853981, child: const Icon(Icons.navigation_rounded, color: Bahn.rot, size: 40)), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mitOrt) Text(vorrat.staedte[notiz.stadt]!.name, style: s.copyWith(fontSize: s.fontSize! - 2.5, fontWeight: FontWeight.w800, color: const Color(0xFF8A6A2E))),
                  if (t.vorweg.isNotEmpty) Text(t.vorweg, style: s.copyWith(fontSize: s.fontSize! - 1.5, color: const Color(0xFF5B5140), decoration: strich)),
                  Text(notiz.art == Notizart.satz && notiz.a >= 0 ? zitat(l, t.satz) : t.satz, style: s.copyWith(fontWeight: notiz.art == Notizart.satz ? FontWeight.w700 : null, decoration: strich)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Die drei Taschen des Mantels. Wer eine antippt, liest nach, was darin steckt, und kann es vielleicht benutzen.
class Taschen extends StatelessWidget {
  const Taschen({super.key, required this.jagd, required this.vorrat, required this.wahl, required this.onWahl, this.unten});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final Sache? wahl;
  final ValueChanged<Sache?> onWahl;

  /// Was man mit der gewählten Sache hier tun kann.
  final Widget? unten;

  static IconData icon(Sache s) => switch (s) {
    Sache.kanne => Icons.coffee_rounded,
    Sache.pfeife => Icons.sports_rounded,
    Sache.vierkant => Icons.key_rounded,
    Sache.telegramm => Icons.outgoing_mail,
    Sache.heizer => Icons.local_fire_department_rounded,
    Sache.brot => Icons.lunch_dining_rounded,
    Sache.lupe => Icons.search_rounded,
    Sache.gueter => Icons.local_shipping_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 18 : 15.5, height: 1.25);
    final w = jagd.sachen.contains(wahl) ? wahl : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(jagd.sachen.isEmpty ? l.els_taschen_leer : l.els_taschen, style: s.copyWith(fontWeight: FontWeight.w700))),
            for (var i = 0; i < Jagd.taschen; i++)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: i >= jagd.sachen.length
                    ? Container(width: 48, height: 48, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: f.linie, width: 1.4)))
                    : () {
                        final x = jagd.sachen[i], an = x == w;
                        void tu() => onWahl(an ? null : x);
                        return Semantics(
                          button: true,
                          selected: an,
                          label: '${vorrat.sachen[x]!.name}. ${vorrat.sachen[x]!.text}',
                          excludeSemantics: true,
                          onTap: tu,
                          child: MTipp(
                            key: ValueKey('els-tasche-$i'),
                            onTap: tu,
                            child: Container(width: 48, height: 48, decoration: BoxDecoration(color: an ? Bahn.gold : Bahn.papier, borderRadius: BorderRadius.circular(8), border: Border.all(color: Bahn.gold, width: 2)), child: Icon(icon(x), size: 28, color: Bahn.tinte)),
                          ),
                        );
                      }(),
              ),
          ],
        ),
        if (w != null) ...[
          const SizedBox(height: 8),
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Text(vorrat.sachen[w]!.name, style: papierschrift(context).copyWith(fontWeight: FontWeight.w800)), Text(vorrat.sachen[w]!.text, style: papierschrift(context)), if (unten case final u?) ...[const SizedBox(height: 8), u]],
            ),
          ),
        ],
      ],
    );
  }
}
