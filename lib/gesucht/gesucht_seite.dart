import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../geraet/schwerkraft.dart';
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import 'runde.dart';
import 'spiel.dart';
import 'stand.dart';
import 'steckbrief.dart';
import 'teile.dart';
import 'vorrat.dart';

/// „Gesucht!“ (Route `/gesucht`): Handy an die Stirn, die eigene Bande verrät, was darauf steht. Beliebig viele Leute an
/// einem Gerät, in einer bis vier Banden.
class GesuchtSeite extends StatefulWidget {
  const GesuchtSeite({super.key, required this.zurueck, this.heute, this.leute, this.vorrat, this.saat});
  final String zurueck;

  /// So viele sind es heute (`?leute=5`, von der Abendkasse).
  final int? heute;

  /// Nur für Tests und Bilder.
  final Alibivorrat? leute;
  final Gesuchtvorrat? vorrat;
  final int? saat;

  @override
  State<GesuchtSeite> createState() => GesuchtSeiteState();
}

enum _Wo { wand, bereit, runde, pruefen, ende }

class GesuchtSeiteState extends State<GesuchtSeite> with Inhaltholer<GesuchtSeite> {
  Alibivorrat? _leute;
  Gesuchtvorrat? _v;
  late final math.Random _z = math.Random(widget.saat);

  _Wo _wo = _Wo.wand;
  List<int> _banden = [0, 1];
  Set<String> _faecher = {};
  int _sekunden = 60, _durchgaenge = 2;
  bool _auftraege = true;

  /// Das laufende Spiel. Bleibt liegen, wenn jemand zwischendurch zur Startseite geht.
  Gesuchtspiel? spiel;
  Fach? _fach;

  /// Die Begriffe der laufenden Runde, einmal gemischt.
  List<int> _stapel = const [];
  bool _nimmtAn = false;
  List<Treffer> _treffer = [];
  Steckbriefangaben? _brief;

  Gesuchtstand get _stand => context.read<MetaStore>().gesucht;

  @override
  void initState() {
    super.initState();
    if ((widget.leute, widget.vorrat) case (final a?, final v?)) {
      _setzeAn(a, v);
    } else {
      hole(() async {
        final (a, v) = await (Alibivorrat.laden(sprache.value), Gesuchtvorrat.laden(sprache.value)).wait;
        if (mounted) setState(() => _setzeAn(a, v));
      });
    }
  }

  void _setzeAn(Alibivorrat a, Gesuchtvorrat v) {
    _leute = a;
    _v = v;
    final s = _stand, alle = {for (final f in v.faecher) f.id}, offen = s.faecher.intersection(alle);
    _sekunden = s.sekunden;
    _durchgaenge = s.durchgaenge;
    _auftraege = s.auftraege;
    _faecher = offen.isEmpty ? alle : offen;
    if (s.banden.isNotEmpty) _banden = [...s.banden.take(Gesuchtspiel.hoechstens)];
    if (widget.heute case final n?) _setzeBanden(n < 4 ? 1 : (n < 9 ? 2 : (n < 13 ? 3 : 4)));
  }

  void _setzeBanden(int n) {
    final frei = [for (var i = 0; i < Bande.alle; i++) i].where((i) => !_banden.contains(i)).iterator;
    while (_banden.length < n && frei.moveNext()) {
      _banden.add(frei.current);
    }
    if (_banden.length > n) _banden = _banden.sublist(0, n);
  }

  /// Der nächste Name, den noch keine Bande hat.
  void _taufe(int platz) {
    var nr = _banden[platz];
    do {
      nr = (nr + 1) % Bande.alle;
    } while (_banden.contains(nr));
    Klang.instanz.spiele('karte', laut: 0.6);
    setState(() => _banden[platz] = nr);
  }

  bool get _allein => _banden.length == 1;
  String _name(L l, int nr) => _allein ? l.gesucht_alle_wir : Bande.name(l, nr);

  void _los() {
    MFokus.loslassen();
    _stand.merkeWahl(banden: _banden, faecher: _faecher, sekunden: _sekunden, durchgaenge: _durchgaenge, auftraege: _auftraege);
    final v = _v!;
    Klang.instanz.spiele('zettel', laut: 0.7);
    setState(() {
      spiel = Gesuchtspiel(vorrat: v, banden: [..._banden], durchgaenge: _durchgaenge, faecher: [for (final f in v.faecher) if (_faecher.contains(f.id)) f], mitAuftraegen: _auftraege, kennt: (f) => _stand.gesehen(f), zufall: _z);
      _naechste();
    });
  }

  void _naechste() {
    _fach = spiel!.angebot.first;
    _nimmtAn = false;
    _wo = _Wo.bereit;
  }

  Future<void> _fertig() async {
    // Safari fragt nur, wenn jemand gerade getippt hat; darum hier und nicht erst in der Runde.
    await Schwerkraft.erlauben();
    if (!mounted) return;
    setState(() {
      _stapel = spiel!.stapel(_fach!);
      _wo = _Wo.runde;
    });
  }

  int? get _auftrag => _nimmtAn && spiel!.geht(_fach!) ? spiel!.auftrag : null;
  Beute get _beute => Beute(bande: spiel!.amZug, fach: _fach!, treffer: _treffer, auftrag: _auftrag);

  void _trageEin() {
    final s = spiel!, b = _beute;
    _stand.merkeRunde(b, _sekunden);
    s.trageEin(b);
    if (!s.vorbei) {
      Klang.instanz.spiele('stempel', laut: 0.8);
      return setState(_naechste);
    }
    _stand.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
    if (_allein) meldeHeutige(context.read<MetaStore>(), spiel: 'gesucht', geschafft: s.richtige(s.sieger.first) > 0);
    Klang.instanz.spiele('bunt_tusch', laut: 0.8);
    setState(() {
      _brief = _schreibe(s);
      _wo = _Wo.ende;
    });
  }

  Steckbriefangaben _schreibe(Gesuchtspiel s) {
    final l = L.of(context), v = _v!, sieger = s.sieger, beste = s.besteVon(sieger.first), namen = [for (final i in sieger) _name(l, s.banden[i])];
    return Steckbriefangaben(
      gesichter: _allein ? [for (var i = 1; i < 4; i++) Bande.look(_leute!, s.banden.first + i)] : [for (final i in sieger) Bande.look(_leute!, s.banden[i])],
      name: namen.length == 1 ? namen.first : l.gesucht_und(namen.sublist(0, namen.length - 1).join(', '), namen.last),
      treffer: sieger.fold(0, (n, i) => n + s.richtige(i)),
      spezialitaet: l.gesucht_spezialitaet(beste.fach.name),
      zuletzt: l.gesucht_zuletzt(v.zuletzt[_z.nextInt(v.zuletzt.length)]),
      belohnung: v.belohnung[_z.nextInt(v.belohnung.length)],
    );
  }

  void _zurWand() => setState(() => _wo = _Wo.wand);

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'gesucht', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    if (_v == null) return wartebild(() => context.go(widget.zurueck));
    if (_wo == _Wo.runde) {
      return Stirnrunde(
        key: ValueKey('runde-${spiel!.zug}'),
        fach: _fach!,
        stapel: _stapel,
        sekunden: _sekunden,
        auftrag: _auftrag == null ? null : _v!.auftraege[_auftrag!],
        onFertig: (t) => setState(() {
          _treffer = t;
          _wo = _Wo.pruefen;
        }),
      );
    }
    void zurueck() => _wo == _Wo.wand ? context.go(widget.zurueck) : _zurWand();
    return MZurueck(
      onZurueck: zurueck,
      child: switch (_wo) {
        _Wo.bereit => _bereit(context, zurueck),
        _Wo.pruefen => _pruefen(context, zurueck),
        _Wo.ende => _ende(context, zurueck),
        _ => _wand(context, zurueck),
      },
    );
  }

  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);

  String _bestes(BuildContext context, Fach f) {
    final l = L.of(context), n = context.watch<MetaStore>().gesucht.bestes(f.id, _sekunden);
    return n == null ? l.gesucht_neu : l.gesucht_best(n);
  }

  Widget _wand(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), v = _v!, ueber = _ueber(context), text = _text(context), alle = _faecher.length == v.faecher.length, offen = spiel != null && !spiel!.vorbei;
    return Tischseite(
      key: const ValueKey('gesucht-wand'),
      titel: l.gesucht_titel,
      text: l.gesucht_unter,
      onZu: zurueck,
      knoepfe: [
        if (offen) MKnopf(key: const ValueKey('gesucht-fortsetzen'), text: l.reihum_weiter, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: () => setState(() => _wo = _Wo.bereit)),
        MKnopf(key: const ValueKey('gesucht-los'), text: l.gesucht_los, icon: Icons.push_pin_rounded, gross: true, onPressed: _faecher.isEmpty ? null : _los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fahndungswand(leute: _leute!),
          const SizedBox(height: MMass.s20),
          Schritte([anDieStirn ? l.gesucht_1 : l.gesucht_1_pc, l.gesucht_2, anDieStirn ? l.gesucht_3 : l.gesucht_3_pc]),
          const SizedBox(height: MMass.s12),
          Reglerreihe(titel: l.gesucht_banden, kennung: 'banden', werte: const [1, 2, 3, 4], jetzt: _banden.length, wort: (n) => n == 1 ? l.gesucht_banden_eine : l.gesucht_banden_n(n), onWahl: (n) => setState(() => _setzeBanden(n))),
          const SizedBox(height: MMass.s8),
          Text(_allein ? l.gesucht_banden_text_eine : l.gesucht_banden_text, style: text),
          if (!_allein) ...[
            const SizedBox(height: MMass.s12),
            _Bandenreihe(
              kinder: [
                for (final (i, nr) in _banden.indexed)
                  (breite) => Semantics(
                    button: true,
                    child: MTipp(
                      key: ValueKey('gesucht-taufe-$i'),
                      onTap: () => _taufe(i),
                      child: Fahndungsfoto(look: Bande.look(_leute!, nr), name: Bande.name(l, nr), farbe: Bande.farbe(i), breite: breite, dreh: i.isEven ? -0.02 : 0.02),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: MMass.s24),
          Row(
            children: [
              Expanded(child: Text(l.gesucht_faecher, style: ueber)),
              MKnopf(key: const ValueKey('gesucht-alle'), text: l.gesucht_alle, art: MKnopfArt.zweit, onPressed: alle ? null : () => setState(() => _faecher = {for (final f in v.faecher) f.id})),
            ],
          ),
          if (_faecher.isEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.gesucht_keine, style: text.copyWith(color: MFarben.von(context).akzentHell))),
          Schubladenreihe(
            kinder: [
              for (final f in v.faecher)
                Schublade(
                  f,
                  key: ValueKey('gesucht-fach-${f.id}'),
                  offen: _faecher.contains(f.id),
                  stand: _bestes(context, f),
                  onTap: () => setState(() => _faecher = _faecher.contains(f.id) ? ({..._faecher}..remove(f.id)) : {..._faecher, f.id}),
                ),
            ],
          ),
          const SizedBox(height: MMass.s16),
          Reglerreihe(titel: l.gesucht_zeit, kennung: 'zeit', werte: Gesuchtspiel.zeiten, jetzt: _sekunden, wort: l.geruecht_sekunden, onWahl: (n) => setState(() => _sekunden = n)),
          const SizedBox(height: MMass.s16),
          Reglerreihe(titel: l.gesucht_runden, kennung: 'runden', werte: Gesuchtspiel.runden, jetzt: _durchgaenge, wort: (n) => '$n', onWahl: (n) => setState(() => _durchgaenge = n)),
          const SizedBox(height: MMass.s16),
          Zusatzzettel(key: const ValueKey('gesucht-auftraege'), titel: l.gesucht_auftraege, text: l.gesucht_auftraege_text, an: _auftraege, onTap: () => setState(() => _auftraege = !_auftraege)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _bereit(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), s = spiel!, nr = s.banden[s.amZug], breit = MRahmen.doppelseite(context), auftrag = s.auftrag;
    return Tischseite(
      key: const ValueKey('gesucht-bereit'),
      marke: l.gesucht_runde(s.durchgang + 1, s.durchgaenge),
      titel: _allein ? l.gesucht_dran_alle : l.gesucht_dran(Bande.name(l, nr)),
      text: l.gesucht_dran_text,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('gesucht-bereit-los'), text: l.gesucht_start, icon: Icons.front_hand_rounded, gross: true, onPressed: () => unawaited(_fertig()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Tafel(spiel: s, leute: _leute!, amZug: s.amZug, allein: _allein, breite: breit ? 130 : 96),
          const SizedBox(height: MMass.s20),
          Text(l.gesucht_schublade, style: _ueber(context)),
          Schubladenreihe(
            breiteJe: 230,
            mindestens: 1,
            kinder: [
              for (final f in s.angebot)
                Schublade(f, key: ValueKey('gesucht-wahl-${f.id}'), gross: true, offen: f == _fach, stand: _bestes(context, f), onTap: () => setState(() => _fach = f)),
            ],
          ),
          if (auftrag != null) ...[
            const SizedBox(height: MMass.s12),
            if (s.geht(_fach!))
              Durchsage(
                zeilen: [('fahndung', _v!.auftraege[auftrag])],
                child: Zusatzzettel(
                  key: const ValueKey('gesucht-auftrag'),
                  marke: l.gesucht_auftrag,
                  titel: _v!.auftraege[auftrag],
                  text: _nimmtAn ? l.gesucht_auftrag_an : l.gesucht_auftrag_aus,
                  an: _nimmtAn,
                  onTap: () => setState(() => _nimmtAn = !_nimmtAn),
                ),
              )
            else
              Zusatzzettel(marke: l.gesucht_auftrag, titel: l.gesucht_auftrag_stumm, an: false),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _pruefen(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), f = MFarben.von(context), b = _beute, n = b.richtige, note = n == 0 ? l.gesucht_note_0 : (n < 4 ? l.gesucht_note_1 : (n < 8 ? l.gesucht_note_2 : (n < 12 ? l.gesucht_note_3 : l.gesucht_note_4)));
    final neu = n > 0 && n > (_stand.bestes(b.fach.id, _sekunden) ?? 0), text = _text(context);
    return Tischseite(
      key: const ValueKey('gesucht-pruefen'),
      marke: b.fach.name,
      titel: l.gesucht_treffer(n),
      text: note,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('gesucht-eintragen'), text: l.gesucht_eintragen, icon: Icons.edit_note_rounded, gross: true, onPressed: _trageEin)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MChip(l.gesucht_punkte(b.punkte), icon: Icons.star_rounded, gefuellt: true),
              if (b.auftrag != null) MChip(l.gesucht_auftrag, icon: Icons.exposure_plus_2_rounded),
              if (neu) MChip(l.gesucht_neubest, icon: Icons.emoji_events_rounded),
            ],
          ),
          const SizedBox(height: MMass.s16),
          Text(_treffer.isEmpty ? l.gesucht_nichts : l.gesucht_pruefen, style: text),
          const SizedBox(height: MMass.s12),
          for (final (i, t) in _treffer.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                checked: t.richtig,
                child: MTipp(
                  key: ValueKey('gesucht-treffer-$i'),
                  onTap: () {
                    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.5);
                    setState(() => _treffer[i] = (nr: t.nr, richtig: !t.richtig));
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 9, 14, 10),
                    decoration: BoxDecoration(color: t.richtig ? const Color(0xFF2E7D3C) : const Color(0x33000000), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: t.richtig ? const Color(0xFF9FE08A) : f.linieStark, width: 1.5)),
                    child: Row(
                      children: [
                        Icon(t.richtig ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 26, color: t.richtig ? const Color(0xFFCFF5B8) : f.papier),
                        const SizedBox(width: 12),
                        Expanded(child: Text(b.fach.begriffe[t.nr], style: text.copyWith(height: 1.2, fontWeight: t.richtig ? FontWeight.w700 : FontWeight.w400, color: f.papier))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), s = spiel!;
    return Tischseite(
      key: const ValueKey('gesucht-ende'),
      titel: l.gesucht_ende,
      text: l.gesucht_ende_text,
      onZu: zurueck,
      knoepfe: [
        MKnopf(key: const ValueKey('gesucht-zur-wand'), text: l.gesucht_umstellen, art: MKnopfArt.zweit, icon: Icons.tune_rounded, onPressed: zurueck),
        MKnopf(key: const ValueKey('gesucht-nochmal'), text: l.gesucht_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: _los),
      ],
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            const SizedBox(height: MMass.s8),
            Durchsage(
              zeilen: [('fahndung', '${_brief!.zuletzt}.'), ('fahndung', '${l.gesucht_belohnung}: ${_brief!.belohnung}.')],
              child: Steckbriefbild(_brief!, breite: math.min(box.maxWidth - 16, 400)),
            ),
            const SizedBox(height: MMass.s24),
            if (!_allein) _Tafel(spiel: s, leute: _leute!, allein: false, breite: 110),
            _allein ? const Pokalzeile(spiel: 'gesucht') : const Siegerfrage('gesucht'),
            const SizedBox(height: MMass.s24),
          ],
        ),
      ),
    );
  }
}

/// Die Banden nebeneinander, so groß wie Platz ist.
class _Bandenreihe extends StatelessWidget {
  const _Bandenreihe({required this.kinder});
  final List<Widget Function(double breite)> kinder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = math.min((box.maxWidth - 12 * (kinder.length - 1)) / kinder.length, 150.0);
      return Wrap(spacing: 12, runSpacing: 12, children: [for (final k in kinder) k(b)]);
    },
  );
}

/// Der Zwischenstand: jede Bande mit ihren Punkten, die nächste im Rampenlicht.
class _Tafel extends StatelessWidget {
  const _Tafel({required this.spiel, required this.leute, required this.allein, required this.breite, this.amZug});
  final Gesuchtspiel spiel;
  final Alibivorrat leute;
  final bool allein;
  final double breite;
  final int? amZug;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), reihe = amZug == null ? spiel.rang : [for (var i = 0; i < spiel.banden.length; i++) i];
    if (allein) return MChip(l.gesucht_punkte(spiel.punkte(0)), icon: Icons.star_rounded, gefuellt: true);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min((box.maxWidth - 10 * (reihe.length - 1)) / reihe.length, breite);
        return Row(
          mainAxisAlignment: amZug == null ? MainAxisAlignment.center : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (p, i) in reihe.indexed) ...[
              if (p > 0) const SizedBox(width: 10),
              Opacity(
                opacity: amZug == null || i == amZug ? 1 : 0.6,
                child: Fahndungsfoto(look: Bande.look(leute, spiel.banden[i]), name: Bande.name(l, spiel.banden[i]), dazu: l.gesucht_punkte(spiel.punkte(i)), farbe: Bande.farbe(i), breite: b, dreh: p.isEven ? -0.015 : 0.02),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Ein angehefteter Zettel, den man annehmen kann.
class Zusatzzettel extends StatelessWidget {
  const Zusatzzettel({super.key, this.marke, required this.titel, this.text, required this.an, this.onTap});
  final String? marke, text;
  final String titel;
  final bool an;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final zettel = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      decoration: BoxDecoration(
        color: an ? const Color(0xFFFFF0C2) : const Color(0xFFE7DAC0),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: an ? const Color(0xFF1C7A68) : Colors.transparent, width: 3),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onTap != null) Padding(padding: const EdgeInsets.only(right: 12), child: Icon(an ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 30, color: an ? const Color(0xFF1C7A68) : MDruck.tinte)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (marke case final m?) Text(m.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 1.4, color: const Color(0xFFB3261E))),
                Text(titel, style: MDruckSchrift.titel.copyWith(fontSize: 21, height: 1.15)),
                if (text case final t?) Padding(padding: const EdgeInsets.only(top: 3), child: Text(t, style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.25))),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return zettel;
    void tipp() {
      Klang.instanz.spiele('zettel', laut: 0.6);
      onTap!();
    }

    return Semantics(checked: an, child: MTipp(onTap: tipp, child: zettel));
  }
}
