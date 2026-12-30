import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/teile.dart' show Tischseite;
import '../app/theme.dart' show hexColor;
import '../butler/pinsel.dart' hide Gast;
import '../ermittlung/zitat.dart';
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Bildzeile, Blatt, papierschrift;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'bild.dart';
import 'stand.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'waffe.dart';

TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);
TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);

Widget _saalbild(BuildContext context, String beschreibung) => ClipRRect(
  borderRadius: BorderRadius.circular(8),
  child: Malfeld(masse: const Size(400, 190), beschreibung: beschreibung, male: (c) => maleSaal(c, const Rect.fromLTWH(0, 0, 400, 225))),
);

/// Der Fechtsaal: zwölf Beleidigte, einer nach dem anderen.
class Clubseite extends StatelessWidget {
  const Clubseite({super.key, required this.vorrat, required this.stand, required this.onZu, required this.onGegner, required this.onBeweise, required this.onVerdacht});
  final Handschuhvorrat vorrat;
  final Handschuhstand stand;
  final VoidCallback onZu, onBeweise, onVerdacht;
  final ValueChanged<Clubmitglied> onGegner;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = vorrat, st = stand, breit = MRahmen.doppelseite(context);
    final besiegt = v.club.where((m) => st.besiegt(m.id) > 0).length, elf = v.club.length - 1, reif = besiegt >= elf && !st.geloest;
    final naechster = v.club.where((m) => st.besiegt(m.id) == 0).firstOrNull;
    bool offen(Clubmitglied m) => m == v.meisterin ? st.geloest : m.platz <= besiegt;
    return Tischseite(
      key: const ValueKey('hand-club-seite'),
      marke: l.hand_titel,
      titel: v.worte('club').first,
      text: v.worte('club')[1],
      onZu: onZu,
      knoepfe: [
        if (besiegt > 0 && !st.geloest) MKnopf(key: const ValueKey('hand-beweise'), text: l.hand_briefe_knopf(math.min(besiegt, elf), elf), art: MKnopfArt.zweit, icon: Icons.mail_rounded, onPressed: onBeweise),
        if (reif)
          MKnopf(key: const ValueKey('hand-verdacht'), text: l.hand_wer_wars, icon: Icons.gavel_rounded, gross: true, onPressed: onVerdacht)
        else if (naechster != null)
          MKnopf(key: const ValueKey('hand-naechster'), text: l.hand_naechster, icon: Icons.back_hand_rounded, gross: true, onPressed: () => onGegner(naechster)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _saalbild(context, v.worte('club').first),
          const SizedBox(height: MMass.s16),
          if (besiegt == 0) ...[
            Blatt(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final (i, z) in v.worte('anfang').indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 8), child: Text(z, style: papierschrift(context)))],
              ),
            ),
            const SizedBox(height: MMass.s16),
          ],
          for (final m in v.club)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: offen(m)
                  ? Bildzeile(
                      key: ValueKey('hand-gegner-${m.id}'),
                      bild: m.ruestung && st.besiegt(m.id) == 0 ? SizedBox.square(dimension: 58, child: Malfeld(masse: const Size(100, 100), male: maleHelm)) : Brustbild(m.look, breite: 58, hoehe: 58, stimmung: st.besiegt(m.id) == 0 ? PortraitStimmung.aergerlich : PortraitStimmung.freundlich),
                      titel: m.name,
                      text: m.amt,
                      hinten: st.besiegt(m.id) == 0 ? null : Sterne(st.besiegt(m.id), groesse: breit ? 26 : 20),
                      gewaehlt: st.besiegt(m.id) == 0,
                      onTap: () => onGegner(m),
                    )
                  : Bildzeile.icon(Icons.lock_rounded, l.hand_wartet_draussen, l.hand_wartet_draussen_text, leise: true),
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Wer da so beleidigt ist und warum.
class Gegnerseite extends StatelessWidget {
  const Gegnerseite({super.key, required this.vorrat, required this.wer, required this.stand, required this.staerke, required this.onStaerke, required this.onLos, required this.onAufgeben, required this.onZu});
  final Handschuhvorrat vorrat;
  final Clubmitglied wer;
  final Handschuhstand stand;
  final int staerke;
  final ValueChanged<int> onStaerke;
  final VoidCallback onLos, onAufgeben, onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), m = wer, war = stand.besiegt(m.id), laeuft = stand.imClub(m.id), g = breit ? 230.0 : 150.0, zu = m.ruestung && war == 0;
    final schwach = [for (final w in Waffe.values) if (stand.kenntSchwaeche(m.id, w)) w];
    return Tischseite(
      key: ValueKey('hand-gegner-seite-${m.id}'),
      marke: vorrat.worte('club').first,
      titel: m.name,
      text: m.amt,
      onZu: onZu,
      knoepfe: [
        if (laeuft != null) MKnopf(key: const ValueKey('hand-neu-anfangen'), text: l.hand_neu_anfangen, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: onAufgeben),
        MKnopf(key: const ValueKey('hand-planche'), text: laeuft == null ? l.hand_planche : l.hand_weiterfechten, icon: Icons.back_hand_rounded, gross: true, onPressed: onLos),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: zu
                ? Container(
                    width: g,
                    height: g,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.5)),
                    child: Malfeld(masse: const Size(100, 100), male: maleHelm, beschreibung: m.name),
                  )
                : Brustbild(m.look, breite: g, hoehe: g, stimmung: war == 0 ? PortraitStimmung.aergerlich : PortraitStimmung.freundlich),
          ),
          const SizedBox(height: MMass.s16),
          Blatt(child: Text(zitat(l, m.wort(war == 0 ? 'grund' : 'rueck')), style: papierschrift(context))),
          const SizedBox(height: MMass.s16),
          if (laeuft != null)
            Text(l.hand_laeuft(laeuft.duell.siege(0), laeuft.duell.siege(1)), textAlign: TextAlign.center, style: _text(context))
          else if (war > 0) ...[
            Text(l.hand_staerke, style: _ueber(context)),
            const SizedBox(height: MMass.s8),
            Row(
              children: [
                for (var s = 1; s <= 3; s++) ...[
                  if (s > 1) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: s == staerke,
                      label: [l.hand_staerke_1, l.hand_staerke_2, l.hand_staerke_3][s - 1],
                      excludeSemantics: true,
                      child: MTipp(
                        key: ValueKey('hand-staerke-$s'),
                        onTap: s > war + 1 ? null : () => onStaerke(s),
                        child: Opacity(
                          opacity: s > war + 1 ? 0.4 : 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                            decoration: BoxDecoration(color: s == staerke ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: s == staerke ? f.akzent : f.linieStark, width: s == staerke ? 2.4 : 1.2)),
                            child: Column(
                              children: [
                                Sterne(s, groesse: breit ? 24 : 18),
                                const SizedBox(height: 4),
                                FittedBox(fit: BoxFit.scaleDown, child: Text([l.hand_staerke_1, l.hand_staerke_2, l.hand_staerke_3][s - 1], style: _text(context).copyWith(fontWeight: FontWeight.w700))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (schwach.isNotEmpty) ...[
            const SizedBox(height: MMass.s16),
            Row(
              children: [
                for (final w in schwach) Waffenbild(w, groesse: 46),
                const SizedBox(width: 10),
                Expanded(child: Text(l.hand_schwach_text, style: _text(context))),
              ],
            ),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Der Brief, um den es ging, und was daran auffällt.
class Briefseite extends StatelessWidget {
  const Briefseite({super.key, required this.vorrat, required this.wer, required this.name, required this.nr, required this.onZu});
  final Handschuhvorrat vorrat;
  final Clubmitglied wer;

  /// In diesem Namen wurde geschrieben.
  final String name;
  final int nr;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Tischseite(
      key: ValueKey('hand-brief-${wer.id}'),
      marke: l.hand_briefe(nr, vorrat.club.length - 1),
      titel: l.hand_brief_an(wer.name),
      onZu: onZu,
      knoepfe: [MKnopf(key: const ValueKey('hand-brief-zu'), text: l.hand_in_den_club, icon: Icons.arrow_forward_rounded, gross: true, onPressed: onZu)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: MMass.s8),
          Schmaehbrief(text: wer.wort('brief'), unterschrift: name),
          const SizedBox(height: MMass.s24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.search_rounded, size: 34, color: MFarben.von(context).akzent),
              const SizedBox(width: 12),
              Expanded(child: Text(wer.wort('fund'), style: _text(context))),
            ],
          ),
          if (nr == 1) ...[const SizedBox(height: MMass.s16), Blatt(child: Text(vorrat.worte('briefe').first, style: papierschrift(context)))],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Alle Funde untereinander.
class _Funde extends StatelessWidget {
  const _Funde(this.vorrat, this.stand);
  final Handschuhvorrat vorrat;
  final Handschuhstand stand;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final m in vorrat.club.take(vorrat.club.length - 1))
        if (stand.besiegt(m.id) > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Brustbild(m.look, breite: 48, hoehe: 48),
                  const SizedBox(width: 12),
                  Expanded(child: Text(m.wort('fund'), style: _text(context))),
                ],
              ),
            ),
          ),
    ],
  );
}

class Beweisseite extends StatelessWidget {
  const Beweisseite({super.key, required this.vorrat, required this.stand, required this.onZu});
  final Handschuhvorrat vorrat;
  final Handschuhstand stand;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('hand-beweise-seite'),
      marke: vorrat.worte('club').first,
      titel: l.hand_beweise,
      text: vorrat.worte('briefe').first,
      onZu: onZu,
      knoepfe: [MKnopf(key: const ValueKey('hand-beweise-zu'), text: l.hand_in_den_club, icon: Icons.arrow_back_rounded, gross: true, onPressed: onZu)],
      child: Padding(padding: const EdgeInsets.only(bottom: MMass.s24), child: _Funde(vorrat, stand)),
    );
  }
}

/// Zwölf Leute im Kreis, und eine Person davon hat eine Feder im Ärmel.
class Verdachtseite extends StatefulWidget {
  const Verdachtseite({super.key, required this.vorrat, required this.stand, required this.onRichtig, required this.onZu});
  final Handschuhvorrat vorrat;
  final Handschuhstand stand;
  final VoidCallback onRichtig, onZu;

  @override
  State<Verdachtseite> createState() => _VerdachtseiteState();
}

class _VerdachtseiteState extends State<Verdachtseite> {
  Clubmitglied? _wahl;

  /// Wer schon beteuert hat, dass es jemand anderes war.
  final _nein = <Clubmitglied>[];

  void _sag() {
    final m = _wahl!;
    if (m == widget.vorrat.meisterin) return widget.onRichtig();
    Klang.instanz.spiele('eigen_seufzt', laut: 0.7);
    setState(() {
      _nein
        ..remove(m)
        ..insert(0, m);
      _wahl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), v = widget.vorrat, breit = MRahmen.doppelseite(context);
    return Tischseite(
      key: const ValueKey('hand-verdacht-seite'),
      marke: v.worte('club').first,
      titel: v.worte('wer').first,
      text: v.worte('verdacht')[1],
      onZu: widget.onZu,
      knoepfe: [MKnopf(key: const ValueKey('hand-beschuldigen'), text: _wahl == null ? l.hand_beschuldigen : l.hand_beschuldigen_wen(_wahl!.name), icon: Icons.gavel_rounded, gross: true, onPressed: _wahl == null ? null : _sag)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_nein.firstOrNull case final m?) ...[Sprechzeile(key: ValueKey('nein-${m.id}'), look: m.look, name: m.name, text: m.wort('nein'), stimmung: PortraitStimmung.aergerlich), const SizedBox(height: MMass.s16)],
          LayoutBuilder(
            builder: (context, box) {
              final n = breit ? 6 : 4, b = (box.maxWidth - (n - 1) * 8) / n;
              return Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final m in v.club)
                    Semantics(
                      button: true,
                      selected: m == _wahl,
                      child: MTipp(
                        key: ValueKey('hand-verdaechtig-${m.id}'),
                        onTap: _nein.contains(m) ? null : () => setState(() => _wahl = m),
                        child: Opacity(
                          opacity: _nein.contains(m) ? 0.4 : 1,
                          child: Container(
                            width: b,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(color: m == _wahl ? f.akzent : null, borderRadius: BorderRadius.circular(MMass.r6 + 2)),
                            child: Column(
                              children: [
                                Brustbild(m.look, breite: b - 6, hoehe: b - 6, stimmung: PortraitStimmung.ruhig),
                                const SizedBox(height: 3),
                                Text(m.name, textAlign: TextAlign.center, maxLines: 2, style: _text(context).copyWith(fontSize: breit ? 15 : 12.5, height: 1.1, fontWeight: FontWeight.w700, color: m == _wahl ? f.akzentAuf : null)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
          Text(l.hand_beweise, style: _ueber(context)),
          const SizedBox(height: MMass.s12),
          _Funde(v, widget.stand),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }
}

/// Ein Stück Geschichte, Absatz für Absatz. Ohne [look] hängen oben die Handschuhpaare.
class Geschichtsseite extends StatelessWidget {
  const Geschichtsseite({super.key, required this.vorrat, required this.titel, required this.zeilen, this.look, required this.knopf, required this.onWeiter, required this.onZu});
  final Handschuhvorrat vorrat;
  final String titel, knopf;
  final List<String> zeilen;
  final LookDef? look;
  final VoidCallback onWeiter, onZu;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), g = breit ? 240.0 : 160.0;
    return Tischseite(
      marke: vorrat.worte('club').first,
      titel: titel,
      onZu: onZu,
      knoepfe: [MKnopf(key: const ValueKey('hand-geschichte-weiter'), text: knopf, icon: Icons.arrow_forward_rounded, gross: true, onPressed: onWeiter)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (look case final x?) Center(child: Brustbild(x, breite: g, hoehe: g)) else ClipRRect(borderRadius: BorderRadius.circular(8), child: Malfeld(masse: const Size(400, 230), male: (c) => malePaare(c, [for (final m in vorrat.club) hexColor(m.look.coat)]))),
          const SizedBox(height: MMass.s16),
          for (final z in zeilen) Padding(padding: const EdgeInsets.only(bottom: 10), child: Blatt(child: Text(z, style: papierschrift(context)))),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Zwölf Paar Handschuhe an der Leine. Rechts hängt der eigene, links einer von jemand anderem.
void malePaare(Canvas c, List<Color> farben) {
  maleSaal(c, const Rect.fromLTWH(0, 0, 400, 330));
  c.kasten(const Rect.fromLTWH(0, 0, 400, 230), const Color(0x55101A2E));
  for (var reihe = 0; reihe < 2; reihe++) {
    final y = 26.0 + reihe * 104;
    double leine(double x) => y + 12 * math.sin(math.pi * x / 400);
    c.zug(
      Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(200, y + 24, 400, y),
      2,
      const Color(0xFFE9DDBF),
    );
    for (var i = 0; i < 6; i++) {
      final nr = reihe * 6 + i, x = 36.0 + i * 65.6;
      for (final links in const [true, false]) {
        final wo = x + (links ? -14 : 14), farbe = farben[(links ? nr + 5 : nr) % farben.length], hell = Color.lerp(farbe, const Color(0xFFFFFFFF), 0.42)!;
        c.um(Offset(wo, leine(wo) + 26), math.pi, gross: 0.33, spiegel: links, () {
          c.saveLayer(const Rect.fromLTWH(-80, -110, 160, 200), Paint()..colorFilter = ColorFilter.mode(hell, BlendMode.modulate));
          maleFehdehandschuh(c, Offset.zero);
          c.restore();
        });
        c.kasten(Rect.fromCenter(center: Offset(wo, leine(wo) + 2), width: 4, height: 11), Bunt.holzHell, 1.5);
      }
    }
  }
}
