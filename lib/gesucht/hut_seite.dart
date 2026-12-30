import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../geraet/schwerkraft.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'hut.dart';
import 'hut_bild.dart';
import 'runde.dart';
import 'spiel.dart';
import 'stand.dart';
import 'steckbrief.dart';
import 'teile.dart';
import 'vorrat.dart';

enum _Wo { schreiben, schublade, bereit, runde, pruefen, ende }

/// „Der Hut“, von den ersten Zetteln bis zum Steckbrief. Liegt auf der Seite von „Gesucht!“.
class Hutabend extends StatefulWidget {
  const Hutabend({super.key, required this.vorrat, required this.leute, required this.zufall, required this.onRaus});
  final Gesuchtvorrat vorrat;
  final Alibivorrat leute;
  final math.Random zufall;
  final VoidCallback onRaus;

  @override
  State<Hutabend> createState() => HutabendState();
}

class HutabendState extends State<Hutabend> {
  final _feld = TextEditingController(), _fokus = FocusNode();
  late final List<int> _anstoesse = [for (var i = 0; i < widget.vorrat.anstoesse.length; i++) i]..shuffle(widget.zufall);

  late _Wo _wo;
  late List<Zettel> _zettel;
  late List<int> _banden;
  late int _sekunden;
  late bool _zugabe;

  /// So viele hat die Person geschrieben, die das Handy gerade hat.
  int _vonMir = 0, _anstoss = 0;
  bool _uebergabe = false, _sicher = false;
  String? _meldung;

  Hutspiel? spiel;
  Hutbericht? _bericht;
  Map<int, bool> _ergebnis = {};
  Steckbriefangaben? _brief;

  Gesuchtstand get _stand => context.read<MetaStore>().gesucht;
  bool get _allein => _banden.length == 1;

  /// Nur für Tests und Bilder.
  List<Zettel> get zettel => _zettel;

  @override
  void initState() {
    super.initState();
    final s = _stand;
    _zettel = [...s.hut];
    _banden = s.banden.isEmpty ? [0, 1] : [...s.banden.take(Gesuchtspiel.hoechstens)];
    _sekunden = s.sekunden;
    _zugabe = s.zugabe;
    spiel = Hutspiel.aus(s.hutlauf, widget.zufall);
    _wo = spiel == null ? _Wo.schreiben : _Wo.bereit;
    if (spiel case final x?) _banden = [...x.banden];
  }

  @override
  void dispose() {
    _feld.dispose();
    _fokus.dispose();
    super.dispose();
  }

  // --- Zettel ---

  bool _kennt(String text) {
    final k = Hutspiel.schluessel(text);
    return _zettel.any((z) => Hutspiel.schluessel(z.text) == k);
  }

  void _merke() => _stand.merkeHut(_zettel);

  void _wirfRein() {
    final text = _feld.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return _fokus.requestFocus();
    final l = L.of(context);
    if (_zettel.length >= Hutspiel.hoechstens) return setState(() => _meldung = l.hut_voll);
    if (_kennt(text)) {
      Klang.instanz.spiele('gesucht_weiter', laut: 0.6);
      return setState(() => _meldung = l.hut_doppelt);
    }
    Klang.instanz.spiele('zettel', laut: 0.8);
    Haptics.light();
    _feld.clear();
    setState(() {
      _zettel.add((text: text, eigen: true));
      _meldung = null;
      _sicher = false;
      _anstoss++;
      _uebergabe = ++_vonMir >= Hutspiel.jeKopf && _vonMir % Hutspiel.jeKopf == 0;
    });
    if (_uebergabe) MFokus.loslassen();
    _merke();
  }

  void _naechstePerson() {
    setState(() {
      _vonMir = 0;
      _uebergabe = false;
      _meldung = null;
    });
  }

  /// [n] Begriffe aus dem Vorrat dazu, ohne dass jemand sie sieht.
  void _ziehe(int n) {
    final alle = [for (final f in widget.vorrat.faecher) if (f.art == Fachart.erklaeren) ...f.begriffe]..shuffle(widget.zufall);
    var dazu = 0;
    for (final t in alle) {
      if (dazu == n) break;
      if (_kennt(t)) continue;
      _zettel.add((text: t, eigen: false));
      dazu++;
    }
    _dazu(L.of(context).hut_gezogen(dazu));
  }

  void _ausSchublade(List<String> frei) {
    final n = math.min(frei.length, math.max(5, Hutspiel.genug - _zettel.length));
    _zettel.addAll([for (final t in ([...frei]..shuffle(widget.zufall)).take(n)) (text: t, eigen: true)]);
    _dazu(L.of(context).hut_alte_drin(n));
  }

  void _dazu(String meldung) {
    Klang.instanz.spiele('zettel', laut: 0.7);
    setState(() {
      _meldung = meldung;
      _sicher = false;
    });
    _merke();
  }

  void _leere() {
    if (!_sicher) return setState(() => _sicher = true);
    Klang.instanz.spiele('karte', laut: 0.6);
    setState(() {
      _zettel = [];
      _sicher = false;
      _meldung = null;
      _vonMir = 0;
      _uebergabe = false;
    });
    _merke();
  }

  void _setzeBanden(int n) {
    final frei = [for (var i = 0; i < Bande.alle; i++) i].where((i) => !_banden.contains(i)).iterator;
    while (_banden.length < n && frei.moveNext()) {
      _banden.add(frei.current);
    }
    if (_banden.length > n) _banden = _banden.sublist(0, n);
  }

  // --- Spiel ---

  void _los() {
    MFokus.loslassen();
    final s = Hutspiel(zettel: [..._zettel], banden: [..._banden], sekunden: _sekunden, zugabe: _zugabe, zufall: widget.zufall);
    _stand.merkeHutstart(s);
    Klang.instanz.spiele('wuerfel', varianten: 4, laut: 0.8);
    setState(() {
      spiel = s;
      _zettel = [];
      _vonMir = 0;
      _uebergabe = false;
      _meldung = null;
      _wo = _Wo.bereit;
    });
  }

  Future<void> _bereitDann() async {
    await Schwerkraft.erlauben();
    if (mounted) setState(() => _wo = _Wo.runde);
  }

  void _fertig(Hutbericht b) => setState(() {
    _bericht = b;
    _ergebnis = Hutspiel.einmal(b.treffer);
    _wo = _Wo.pruefen;
  });

  void _trageEin() {
    final s = spiel!..trageEin(_bericht!, _ergebnis);
    if (!s.vorbei) {
      _stand.merkeHutlauf(s);
      Klang.instanz.spiele('stempel', laut: 0.8);
      return setState(() => _wo = _Wo.bereit);
    }
    _stand.merkeHutende(Nachtkalender.schreibe(Nachtkalender.heute));
    if (_allein) meldeHeutige(context.read<MetaStore>(), spiel: 'gesucht', geschafft: true);
    Klang.instanz.spiele('bunt_tusch', laut: 0.8);
    setState(() {
      _brief = _schreibe(s);
      _wo = _Wo.ende;
    });
  }

  Steckbriefangaben _schreibe(Hutspiel s) {
    final l = L.of(context), v = widget.vorrat, sieger = s.sieger, namen = [for (final i in sieger) _allein ? l.gesucht_alle_wir : Bande.name(l, s.banden[i])];
    return Steckbriefangaben(
      gesichter: _allein ? [for (var i = 1; i < 4; i++) Bande.look(widget.leute, s.banden.first + i)] : [for (final i in sieger) Bande.look(widget.leute, s.banden[i])],
      name: namen.length == 1 ? namen.first : l.gesucht_und(namen.sublist(0, namen.length - 1).join(', '), namen.last),
      treffer: sieger.fold(0, (n, i) => n + s.summe(i)),
      spezialitaet: l.gesucht_spezialitaet(_rundenname(l, s.besteArt(sieger.first))),
      zuletzt: l.gesucht_zuletzt(v.zuletzt[widget.zufall.nextInt(v.zuletzt.length)]),
      belohnung: v.belohnung[widget.zufall.nextInt(v.belohnung.length)],
    );
  }

  static String _rundenname(L l, Fachart a) => switch (a) {
    Fachart.einwort => l.hut_r_einwort,
    Fachart.vormachen => l.hut_r_vormachen,
    Fachart.geraeusche => l.hut_r_geraeusche,
    _ => l.hut_r_erklaeren,
  };
  static String _rundentext(L l, Fachart a) => switch (a) {
    Fachart.einwort => l.hut_t_einwort,
    Fachart.vormachen => l.hut_t_vormachen,
    Fachart.geraeusche => l.hut_t_geraeusche,
    _ => l.hut_t_erklaeren,
  };
  static IconData _rundenbild(Fachart a) => switch (a) {
    Fachart.einwort => Icons.looks_one_rounded,
    Fachart.vormachen => Icons.sign_language_rounded,
    Fachart.geraeusche => Icons.graphic_eq_rounded,
    _ => Icons.record_voice_over_rounded,
  };

  // --- Seiten ---

  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);

  @override
  Widget build(BuildContext context) {
    if (_wo == _Wo.runde) {
      final s = spiel!, l = L.of(context);
      return Stirnrunde.hut(
        key: ValueKey('hut-${s.zuege}'),
        fach: Fach(id: 'hut', art: s.art, name: _rundenname(l, s.art), text: '', begriffe: [for (final z in s.zettel) z.text]),
        stapel: s.drin,
        sekunden: s.zeit,
        onHut: _fertig,
      );
    }
    void zurueck() => switch (_wo) {
      _Wo.schublade => setState(() => _wo = _Wo.schreiben),
      _Wo.pruefen => setState(() => _wo = _Wo.bereit),
      _ => widget.onRaus(),
    };
    return MZurueck(
      onZurueck: zurueck,
      child: switch (_wo) {
        _Wo.schublade => _schublade(context, zurueck),
        _Wo.bereit => _bereit(context, zurueck),
        _Wo.pruefen => _pruefen(context, zurueck),
        _Wo.ende => _ende(context, zurueck),
        _ => _schreiben(context, zurueck),
      },
    );
  }

  Widget _schreiben(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), text = _text(context), breit = MRahmen.doppelseite(context), n = _zettel.length, fehlen = Hutspiel.mindestens - n, frei = [for (final t in _stand.eigene) if (!_kennt(t)) t];
    // Auf kleinen Handys und bei offener Tastatur macht der Hut Platz für den Zettel.
    final tippt = View.of(context).viewInsets.bottom > 0, eng = tippt || MediaQuery.sizeOf(context).height < 700;
    return Tischseite(
      key: const ValueKey('hut-schreiben'),
      marke: l.gesucht_titel,
      titel: l.hut_titel,
      text: !breit && (tippt || n > 0) ? null : l.hut_unter,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hut-los'), text: l.hut_los, icon: Icons.casino_rounded, gross: true, onPressed: fehlen > 0 ? null : _los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hutbild(zettel: n, hoehe: breit ? 250 : (eng ? 124 : 178)),
          const SizedBox(height: MMass.s12),
          _uebergabe ? _weitergeben(context) : _blatt(context),
          if (_meldung case final m?)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Semantics(liveRegion: true, child: Text(m, key: const ValueKey('hut-meldung'), style: text.copyWith(color: MFarben.von(context).akzentHell, fontWeight: FontWeight.w700))),
            ),
          const SizedBox(height: MMass.s12),
          Text(fehlen > 0 ? l.hut_fehlen(fehlen) : l.hut_genug, style: text),
          const SizedBox(height: MMass.s12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (n < Hutspiel.hoechstens) MKnopf(key: const ValueKey('hut-ziehen'), text: l.hut_ziehen, art: MKnopfArt.zweit, icon: Icons.auto_awesome_rounded, onPressed: () => _ziehe(1)),
              if (n < Hutspiel.genug) MKnopf(key: const ValueKey('hut-auffuellen'), text: l.hut_auffuellen(Hutspiel.genug), art: MKnopfArt.zweit, icon: Icons.playlist_add_rounded, onPressed: () => _ziehe(Hutspiel.genug - n)),
              if (frei.isNotEmpty && n + frei.length <= Hutspiel.hoechstens + Gesuchtstand.schublade && n < Hutspiel.hoechstens - 5) MKnopf(key: const ValueKey('hut-alte'), text: l.hut_aus_schublade, art: MKnopfArt.zweit, icon: Icons.inventory_2_rounded, onPressed: () => _ausSchublade(frei)),
              if (_stand.eigene.isNotEmpty) MKnopf(key: const ValueKey('hut-schublade'), text: l.hut_schublade_zeig, art: MKnopfArt.leise, onPressed: () => setState(() => _wo = _Wo.schublade)),
              if (n > 0) MKnopf(key: const ValueKey('hut-leeren'), text: _sicher ? l.hut_leeren_ja : l.hut_leeren, art: MKnopfArt.leise, onPressed: _leere),
            ],
          ),
          const SizedBox(height: MMass.s24),
          Reglerreihe(titel: l.gesucht_banden, kennung: 'banden', werte: const [1, 2, 3, 4], jetzt: _banden.length, wort: (n) => n == 1 ? l.gesucht_banden_eine : l.gesucht_banden_n(n), onWahl: (n) => setState(() => _setzeBanden(n))),
          const SizedBox(height: MMass.s16),
          Reglerreihe(titel: l.gesucht_zeit, kennung: 'zeit', werte: Gesuchtspiel.zeiten, jetzt: _sekunden, wort: l.geruecht_sekunden, onWahl: (n) => setState(() => _sekunden = n)),
          const SizedBox(height: MMass.s16),
          Zusatzzettel(key: const ValueKey('hut-zugabe'), titel: l.hut_zugabe, text: l.hut_zugabe_text, an: _zugabe, onTap: () => setState(() => _zugabe = !_zugabe)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  static const _papier = BoxDecoration(
    color: Color(0xFFFFF6DC),
    borderRadius: BorderRadius.all(Radius.circular(3)),
    boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5))],
  );

  /// Der leere Zettel, über dem ein Anstoß steht.
  Widget _blatt(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, breit = MRahmen.doppelseite(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: _papier,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.hut_von_dir(_vonMir % Hutspiel.jeKopf + 1, Hutspiel.jeKopf).toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 1.4, color: const Color(0xFF8C2F2B))),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(child: Text(v.anstoesse[_anstoesse[_anstoss % _anstoesse.length]], key: const ValueKey('hut-anstoss'), style: MDruckSchrift.text.copyWith(fontSize: breit ? 21 : 18, height: 1.25))),
              IconButton(
                key: const ValueKey('hut-anstoss-neu'),
                tooltip: l.hut_anstoss_neu,
                onPressed: () {
                  Klang.instanz.spiele('karte', laut: 0.5);
                  setState(() => _anstoss++);
                },
                icon: const Icon(Icons.refresh_rounded, size: 28, color: Color(0xFF5A3473)),
              ),
            ],
          ),
          TextField(
            key: const ValueKey('hut-feld'),
            controller: _feld,
            focusNode: _fokus,
            maxLength: Hutspiel.laenge,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onEditingComplete: _wirfRein,
            scrollPadding: const EdgeInsets.fromLTRB(20, 60, 20, 90),
            style: MDruckSchrift.hand.copyWith(fontSize: breit ? 34 : 30, height: 1.2),
            cursorColor: MDruck.tinteBlau,
            decoration: InputDecoration(
              counterText: '',
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              hintText: l.hut_feld,
              hintStyle: MDruckSchrift.hand.copyWith(fontSize: breit ? 34 : 30, height: 1.2, color: const Color(0x661E2A52)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0x883A5A9A), width: 1.5)),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: MDruck.tinteBlau, width: 2.5)),
            ),
          ),
          const SizedBox(height: 12),
          MKnopf(key: const ValueKey('hut-rein'), text: l.hut_rein, icon: Icons.south_rounded, onPressed: _wirfRein),
        ],
      ),
    );
  }

  Widget _weitergeben(BuildContext context) {
    final l = L.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: _papier,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.hut_weitergeben, style: MDruckSchrift.titel.copyWith(fontSize: 26, height: 1.15)),
          const SizedBox(height: 4),
          Text(l.hut_weitergeben_text, style: MDruckSchrift.text.copyWith(fontSize: 17, height: 1.3)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MKnopf(key: const ValueKey('hut-naechste'), text: l.hut_naechste, icon: Icons.front_hand_rounded, onPressed: _naechstePerson),
              MKnopf(key: const ValueKey('hut-noch-einer'), text: l.hut_noch_einer, art: MKnopfArt.zweit, onPressed: () => setState(() => _uebergabe = false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _schublade(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), eigene = context.watch<MetaStore>().gesucht.eigene.reversed.toList();
    return Tischseite(
      key: const ValueKey('hut-schubladenseite'),
      marke: l.hut_titel,
      titel: l.hut_schublade,
      text: eigene.isEmpty ? l.hut_schublade_leer : l.hut_schublade_text,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hut-schublade-zu'), text: l.moment_zurueck, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: zurueck)],
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, t) in eigene.indexed)
            Container(
              decoration: _papier,
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(t, style: MDruckSchrift.hand.copyWith(fontSize: 24, height: 1.15))),
                  IconButton(
                    key: ValueKey('hut-weg-$i'),
                    tooltip: l.hut_weg,
                    onPressed: () {
                      Klang.instanz.spiele('zettel', laut: 0.5);
                      _stand.wirfZettelWeg(t);
                    },
                    icon: const Icon(Icons.close_rounded, size: 22, color: MDruck.tinte),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _bereit(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), s = spiel!, breit = MRahmen.doppelseite(context), neu = s.frisch && s.runde > 0;
    return Tischseite(
      key: const ValueKey('hut-bereit'),
      marke: l.hut_runde(s.runde + 1, s.arten.length),
      titel: _allein ? l.gesucht_dran_alle : l.gesucht_dran(Bande.name(l, s.banden[s.amZug])),
      text: neu ? (s.rest == null ? l.hut_neu : '${l.hut_neu} ${l.hut_rest(s.zeit)}') : null,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hut-bereit-los'), text: l.gesucht_start, icon: Icons.front_hand_rounded, gross: true, onPressed: () => unawaited(_bereitDann()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Regel(bild: _rundenbild(s.art), titel: _rundenname(l, s.art), text: _rundentext(l, s.art), stufe: s.runde, von: s.arten.length),
          const SizedBox(height: MMass.s16),
          Hutbild(zettel: s.drin.length, hoehe: breit ? 230 : 160),
          const SizedBox(height: MMass.s8),
          Text(l.hut_drin(s.drin.length), style: _text(context)),
          const SizedBox(height: MMass.s16),
          Bandentafel(banden: s.banden, punkte: s.summen, leute: widget.leute, amZug: s.amZug, breite: breit ? 130 : 96),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _pruefen(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), s = spiel!, nummern = [..._ergebnis.keys], n = _ergebnis.values.where((x) => x).length;
    final note = n == 0 ? l.gesucht_note_0 : (n < 4 ? l.gesucht_note_1 : (n < 8 ? l.gesucht_note_2 : (n < 12 ? l.gesucht_note_3 : l.gesucht_note_4)));
    return Tischseite(
      key: const ValueKey('hut-pruefen'),
      marke: _rundenname(l, s.art),
      titel: l.gesucht_treffer(n),
      text: note,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hut-eintragen'), text: l.gesucht_eintragen, icon: Icons.edit_note_rounded, gross: true, onPressed: _trageEin)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nummern.isEmpty ? l.gesucht_nichts : l.gesucht_pruefen, style: _text(context)),
          const SizedBox(height: MMass.s12),
          Trefferliste(
            zeilen: [for (final i in nummern) (text: s.zettel[i].text, richtig: _ergebnis[i]!)],
            onTipp: (i) => setState(() => _ergebnis[nummern[i]] = !_ergebnis[nummern[i]]!),
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context, VoidCallback zurueck) {
    final l = L.of(context), s = spiel!, zaeh = s.hartnaeckig, wander = s.wanderer, flink = s.flink;
    void neu() => setState(() {
      spiel = null;
      _wo = _Wo.schreiben;
    });
    return Tischseite(
      key: const ValueKey('hut-ende'),
      titel: l.hut_ende,
      text: _allein ? l.hut_ende_allein(s.zuege) : l.hut_ende_text,
      onZu: zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hut-nochmal'), text: l.hut_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: neu)],
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            const SizedBox(height: MMass.s8),
            Steckbriefbild(_brief!, breite: math.min(box.maxWidth - 16, 400)),
            const SizedBox(height: MMass.s24),
            Text(l.hut_abend, style: _ueber(context)),
            const SizedBox(height: MMass.s12),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                if (flink != null) _Andenken(titel: l.hut_flink, zettel: s.zettel[flink.nr].text, text: l.hut_flink_text(math.max(1, flink.sekunden.round())), dreh: -0.025),
                if (zaeh != null && zaeh != flink?.nr) _Andenken(titel: l.hut_zaeh, zettel: s.zettel[zaeh].text, text: l.hut_zaeh_text(s.dauer[zaeh]!.round()), dreh: 0.02),
                if (wander != null && wander != zaeh) _Andenken(titel: l.hut_wander, zettel: s.zettel[wander].text, text: l.hut_wander_text(s.zurueck[wander]!), dreh: -0.015),
              ],
            ),
            const SizedBox(height: MMass.s24),
            if (!_allein) Bandentafel(banden: s.banden, punkte: s.summen, leute: widget.leute, breite: 110),
            _allein ? const Pokalzeile(spiel: 'gesucht') : const Siegerfrage('gesucht'),
            const SizedBox(height: MMass.s24),
          ],
        ),
      ),
    );
  }
}

/// Was in dieser Runde erlaubt ist, dazu, wie weit der Abend ist.
class _Regel extends StatelessWidget {
  const _Regel({required this.bild, required this.titel, required this.text, required this.stufe, required this.von});
  final IconData bild;
  final String titel, text;
  final int stufe, von;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6E4290), Color(0xFF432459)]), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: const Color(0xFFFFD978), width: 2)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Color(0xFFFFD978), shape: BoxShape.circle),
          child: Icon(bild, size: 36, color: const Color(0xFF2A1638)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titel, style: MRohSchrift.titel.copyWith(fontSize: 30, height: 1.05)),
              const SizedBox(height: 4),
              Text(text, style: MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.25, color: const Color(0xFFFFF1D2))),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < von; i++)
                      Container(width: 26, height: 6, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: i <= stufe ? const Color(0xFFFFD978) : const Color(0x44FFFFFF), borderRadius: BorderRadius.circular(3))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Ein Zettel, der den Abend geprägt hat.
class _Andenken extends StatelessWidget {
  const _Andenken({required this.titel, required this.zettel, required this.text, required this.dreh});
  final String titel, zettel, text;
  final double dreh;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: dreh,
    child: Container(
      width: 250,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: HutabendState._papier,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titel.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 1.4, color: const Color(0xFF8C2F2B))),
          Text(zettel, style: MDruckSchrift.hand.copyWith(fontSize: 28, height: 1.15)),
          const SizedBox(height: 2),
          Text(text, style: MDruckSchrift.text.copyWith(fontSize: 15.5, height: 1.25)),
        ],
      ),
    ),
  );
}
