import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kabinett/siegerehrung.dart' show Brustbild;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'pokal.dart';
import 'stand.dart';
import 'vorrat.dart';

const _schildzeichen = {
  Tuerschild.spuernase: Icons.search_rounded,
  Tuerschild.unschuld: Icons.sentiment_satisfied_rounded,
  Tuerschild.pech: Icons.umbrella_rounded,
  Tuerschild.auge: Icons.visibility_rounded,
  Tuerschild.zunge: Icons.record_voice_over_rounded,
  Tuerschild.feder: Icons.draw_rounded,
  Tuerschild.geheim: Icons.lock_rounded,
  Tuerschild.buehne: Icons.theater_comedy_rounded,
  Tuerschild.beliebt: Icons.campaign_rounded,
  Tuerschild.flink: Icons.bolt_rounded,
  Tuerschild.sauber: Icons.auto_awesome_rounded,
  Tuerschild.treu: Icons.event_seat_rounded,
  Tuerschild.wacht: Icons.shield_rounded,
  Tuerschild.reise: Icons.explore_rounded,
};

/// Ein Schild aus Messing.
class Messingschild extends StatelessWidget {
  const Messingschild({super.key, required this.schild, required this.titel, this.leer = false});
  final Tuerschild schild;
  final String titel;
  final bool leer;

  static const _tinte = Color(0xFF3A2608);

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), farbe = leer ? f.papier.withValues(alpha: 0.62) : _tinte;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: leer ? null : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF6DC97), Color(0xFFDDAE4C), Color(0xFFB07F2B)]),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: leer ? f.linieStark : const Color(0xFF7A5516), width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_schildzeichen[schild], size: 19, color: farbe),
            const SizedBox(width: 7),
            Flexible(child: Text(titel, style: MSchrift.von(context).text.copyWith(fontSize: 16, height: 1.15, fontWeight: FontWeight.w700, color: farbe))),
          ],
        ),
      ),
    );
  }
}

/// Alle, die dazugehören, mit ihren Türschildern. Darunter, was noch zu haben ist.
class Leutewand extends StatelessWidget {
  const Leutewand({super.key, required this.stand, required this.vorrat, required this.spielname, required this.onRuhe});
  final Stammrundenstand stand;
  final Stammrundenvorrat vorrat;
  final String Function(String spiel) spielname;
  final ValueChanged<Mitglied> onRuhe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), schilder = stand.lauf.schilder, text = s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.28);
    final alle = [...stand.aktive, for (final m in stand.mitglieder) if (m.ruht) m], frei = [for (final t in Tuerschild.values) if (!schilder.containsKey(t)) t];
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth >= 760 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 14) / spalten;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Zwei Spalten für sich: Wer viele Schilder hat, reißt der anderen Seite kein Loch.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var sp = 0; sp < spalten; sp++) ...[
                  if (sp > 0) const SizedBox(width: 14),
                  SizedBox(
                    width: b,
                    child: Column(
                      children: [
                        for (final (i, m) in alle.indexed)
                          if (i % spalten == sp) Padding(padding: const EdgeInsets.only(bottom: 14), child: _karte(context, m, text, [for (final MapEntry(:key, :value) in schilder.entries) if (value.$1 == m.id) key])),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (frei.isNotEmpty) ...[
              const SizedBox(height: MMass.s12),
              Text(l.stamm_schild_frei, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23)),
              const SizedBox(height: MMass.s8),
              for (final t in frei)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [Messingschild(schild: t, titel: vorrat.schild(t).titel, leer: true), Text(vorrat.schild(t).wofuer, style: text)],
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _karte(BuildContext context, Mitglied m, TextStyle text, List<Tuerschild> schilder) {
    final l = L.of(context), f = MFarben.von(context), lauf = stand.lauf, spiele = lauf.spiele[m.id] ?? 0, gegner = lauf.angstgegner(m.id), hat = lauf.halter == m.id;
    return Opacity(
      opacity: m.ruht ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: hat ? f.akzent : f.linieStark, width: hat ? 2 : 1.2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Brustbild(m.look, breite: 92, hoehe: 92),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: 26, height: 1.1)),
                      const SizedBox(height: 3),
                      Text(m.ruht ? l.stamm_ruht : '${l.stamm_spiele(spiele)}, ${l.stamm_siege(lauf.siege[m.id] ?? 0)}', style: text.copyWith(fontWeight: FontWeight.w700)),
                      Text(l.stamm_pokale(lauf.pokale[m.id] ?? 0), style: text),
                      if (lauf.lieblingsspiel(m.id) case final was? when spiele > 2) Text(l.stamm_gern(spielname(was)), style: text),
                      if (gegner != null && gegner.$2 > 1) Text(l.stamm_gegner(stand.nameVon(gegner.$1)), style: text),
                    ],
                  ),
                ),
                if (hat) Pokalbild(dinge: lauf.dinge, breite: 52),
              ],
            ),
            if (schilder.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final t in schilder)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Messingschild(schild: t, titel: vorrat.schild(t).titel), Text(vorrat.schild(t).wofuer, style: text)],
                  ),
                ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: MKnopf(text: m.ruht ? l.stamm_ruht_da(m.name) : l.stamm_ruht_tun(m.name), art: MKnopfArt.leise, onPressed: () => onRuhe(m)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Die Vorhaben: abgehakt oder offen, und was dafür ins Zimmer kommt.
class Vorhabenwand extends StatelessWidget {
  const Vorhabenwand({super.key, required this.lauf, required this.vorrat});
  final Rundenlauf lauf;
  final Stammrundenvorrat vorrat;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final spalten = box.maxWidth >= 760 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 14) / spalten;
      return Wrap(spacing: 14, runSpacing: 12, children: [for (final v in Vorhaben.values) SizedBox(width: b, child: _zettel(context, v))]);
    },
  );

  Widget _zettel(BuildContext context, Vorhaben v) {
    final l = L.of(context), t = vorrat.vorhaben(v), da = lauf.geschafft.containsKey(v), geheim = v == Vorhaben.stuhl && !da, breit = MRahmen.doppelseite(context);
    final text = MDruckSchrift.text.copyWith(fontSize: breit ? 17.5 : 16, height: 1.28);
    return Semantics(
      checked: da,
      label: '${t.titel}. ${t.wie} ${l.stamm_dafuer(geheim ? l.stamm_versteckt : t.ding)}',
      excludeSemantics: true,
      child: AlsBild(
        rand: 6,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: da ? const Color(0xFFFFF3CF) : const Color(0xFFEADFC6),
            borderRadius: BorderRadius.circular(3),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 2))],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(da ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 28, color: da ? const Color(0xFF2E7D46) : const Color(0xFF6B5A44)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.titel, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 20, height: 1.12)),
                    const SizedBox(height: 2),
                    Text(t.wie, style: text),
                    Text(geheim ? l.stamm_versteckt : l.stamm_dafuer(t.ding), style: text.copyWith(color: const Color(0xFF8A3A1E), fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der Pokal von Nahem: wer ihn hatte und was daran hängt. Umdrehen darf ihn nur, wer das Vorhaben geschafft hat.
class Pokalvitrine extends StatefulWidget {
  const Pokalvitrine({super.key, required this.stand, required this.vorrat});
  final Stammrundenstand stand;
  final Stammrundenvorrat vorrat;

  @override
  State<Pokalvitrine> createState() => _PokalvitrineState();
}

class _PokalvitrineState extends State<Pokalvitrine> {
  bool _unten = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), lauf = widget.stand.lauf, breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.32);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), halter = lauf.halter, wege = [for (final g in lauf.gaenge.reversed) if (!g.verteidigt) g].take(14), dinge = math.min(lauf.dinge, widget.vorrat.dinge.length);
    return LayoutBuilder(
      builder: (context, box) {
        final gross = math.min(box.maxWidth * 0.8, breit ? 330.0 : 250.0);
        final bild = Column(
          children: [
            AnimatedSwitcher(
              duration: MBewegung.normal(context),
              transitionBuilder: (kind, an) => ScaleTransition(scale: an, child: kind),
              child: _unten
                  ? Semantics(key: const ValueKey('boden'), label: widget.vorrat.boden, excludeSemantics: true, child: SizedBox(height: gross * Pokalbild.form, child: Center(child: Pokalboden(satz: widget.vorrat.boden, breite: gross))))
                  : Pokalbild(key: const ValueKey('pokal'), dinge: lauf.dinge, name: halter == null ? '' : widget.stand.nameVon(halter), breite: gross),
            ),
            if (lauf.geschafft.containsKey(Vorhaben.alle)) ...[
              const SizedBox(height: 12),
              MKnopf(key: const ValueKey('stamm-umdrehen'), text: _unten ? l.stamm_zurueckdrehen : l.stamm_umdrehen, art: MKnopfArt.zweit, icon: Icons.flip_rounded, onPressed: () => setState(() => _unten = !_unten)),
            ],
          ],
        );
        final liste = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wege.isNotEmpty) ...[
              Text(l.stamm_pokal_wege, style: ueber),
              const SizedBox(height: 6),
              for (final g in wege) Text('${widget.stand.nameVon(g.wer)} · ${MaterialLocalizations.of(context).formatShortDate(DateTime.parse(lauf.runden[g.runde].tag))}', style: text),
              const SizedBox(height: 18),
              Text(l.stamm_pokal_daran, style: ueber),
              const SizedBox(height: 6),
              for (final d in widget.vorrat.dinge.take(dinge)) Text(d.replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase()), style: text),
            ],
          ],
        );
        return box.maxWidth >= 680
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [bild, const SizedBox(width: 36), Expanded(child: liste)])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Center(child: bild), const SizedBox(height: 20), liste]);
      },
    );
  }
}
