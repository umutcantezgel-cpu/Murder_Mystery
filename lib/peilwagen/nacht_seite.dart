import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'buehne.dart';
import 'fahrt.dart';
import 'funk.dart';
import 'geraet.dart';
import 'karte.dart';
import 'leute.dart';
import 'nacht.dart';
import 'szene.dart';

enum _Teil { szene, fahrt, urteil, chor, ende }

/// Eine Nacht im Wagen: einsteigen, peilen, läuten, entscheiden, heimfahren.
class NachtSeite extends StatefulWidget {
  const NachtSeite({super.key, required this.buch, required this.nacht, required this.stimme, this.kennung, this.onFertig, this.onWeiter, this.weiter, this.titel, this.onSchicken, required this.onZu});
  final Peilbuch buch;
  final Nacht nacht;
  final Kapitelstimme stimme;

  /// Unter diesem Namen kommt das Ergebnis ins Profil; ohne ihn zählt nur [onFertig].
  final String? kennung;
  final VoidCallback? onFertig, onWeiter;
  final VoidCallback onZu;

  /// Was auf dem Knopf zur nächsten Nacht steht, und wie eine lose Nacht heißt.
  final String? weiter, titel;

  /// Lose Nächte kann man weiterschicken: mit den Minuten und Sternen, die man selbst gebraucht hat.
  final void Function(BuildContext knopf, int minuten, int sterne)? onSchicken;

  @override
  State<NachtSeite> createState() => _NachtSeiteState();
}

class _NachtSeiteState extends State<NachtSeite> {
  late Fahrt _f = _neu();
  late Funk _funk = Funk(widget.nacht);
  _Teil _teil = _Teil.szene;

  /// Die laufende Szene und was danach kommt.
  List<Rede> _reden = const [];
  Schauplatz _ort = Schauplatz.wagen;
  String? _heim;
  VoidCallback _danach = () {};

  Ziel? _ziel;
  Offset? _kreis;

  /// Wer im Wagen gerade dazwischenredet.
  Rede? _ruf;
  Timer? _rufEnde, _erstWarten;
  final Set<String> _gesagt = {};
  Urteil? _urteil;
  final Set<String> _lichter = {};
  Rede? _chorRede;
  final FocusNode _karte = FocusNode(debugLabel: 'karte'), _rad = FocusNode(debugLabel: 'rad'), _haupt = FocusNode(debugLabel: 'haupt');

  Nacht get _n => widget.nacht;

  Fahrt _neu() => Fahrt(widget.buch.stadt, widget.nacht)..addListener(_hoere);

  @override
  void initState() {
    super.initState();
    if (_n.szene('vor').isEmpty) {
      _teil = _Teil.fahrt;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _losfahren() : null);
    } else {
      _szene('vor', _losfahren, neu: false);
    }
  }

  @override
  void dispose() {
    _rufEnde?.cancel();
    _erstWarten?.cancel();
    _funk.still();
    widget.stimme.stopp();
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1200));
    _f.dispose();
    _karte.dispose();
    _rad.dispose();
    _haupt.dispose();
    super.dispose();
  }

  // --- Ablauf --------------------------------------------------------------------------

  void _szene(String name, VoidCallback danach, {Schauplatz ort = Schauplatz.wagen, String? heim, bool neu = true}) {
    final r = _n.szene(name);
    if (r.isEmpty) return danach();
    _still();
    void tu() {
      _reden = r;
      _ort = ort;
      _heim = heim;
      _danach = danach;
      _teil = _Teil.szene;
    }

    neu ? setState(tu) : tu();
  }

  void _still() {
    _rufEnde?.cancel();
    _erstWarten?.cancel();
    _erstWarten = null;
    _ruf = null;
    _funk.still();
    widget.stimme.stopp();
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 900));
  }

  /// An die Karte: Der Funk läuft.
  void _losfahren() {
    setState(() {
      _teil = _Teil.fahrt;
      _ziel = null;
    });
    _funk.beginne();
    Klang.instanz.musikWeichen(0, const Duration(milliseconds: 700));
    _hoere();
    if (_n.abende > 1 && _f.abend < _n.abende) return _abendAnfang();
    if (_f.freund case final f?) _ansage(f);
    _waehle();
  }

  void _waehle() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) FokusRahmen.waehle(_n.freunde.isNotEmpty || _n.nr == 1 ? _rad : _karte);
  });

  /// In den drei Nächten reden die beiden, bis es drei schlägt.
  void _abendAnfang() {
    final name = 'abend ${_f.abend + 1}';
    if (_gesagt.add(name) && _n.szene(name).isNotEmpty) return _szene(name, _losfahren);
    _waehle();
  }

  void _hoere() {
    if (_teil != _Teil.fahrt) return;
    _funk.stelleEin(_f);
    // Wenn der Pokorny schweigt, ist darunter die Küche. Drei Sekunden lang muss sie zu hören sein.
    if (_f.hoertErst) {
      _erstWarten ??= Timer(const Duration(seconds: 3), () {
        if (!mounted || _teil != _Teil.fahrt || !_f.hoertErst) return;
        _f.erstGehoert = true;
        _szene('kueche', _losfahren);
      });
    } else {
      _erstWarten?.cancel();
      _erstWarten = null;
    }
    if (_f.verscheucht) {
      _zwischenruf('scheu');
    } else if (_f.zuNah) {
      _zwischenruf('nah');
    }
    if (mounted) setState(() {});
  }

  /// Ein Satz von vorn, während der Plan offen bleibt. Jeder nur einmal, bis er wieder passt.
  void _zwischenruf(String name, {bool immer = false, int? welcher}) {
    final alle = _n.szene(name).isNotEmpty ? _n.szene(name) : widget.buch.immer[name] ?? const <Rede>[];
    if (alle.isEmpty || (!immer && !_gesagt.add('$name ${_f.ecke.id}'))) return;
    unawaited(_rede(welcher == null ? alle : [alle[welcher % alle.length]]));
  }

  Future<void> _rede(List<Rede> alle) async {
    _rufEnde?.cancel();
    for (final r in alle) {
      if (!mounted || _teil != _Teil.fahrt) return;
      setState(() => _ruf = r);
      final ganz = await widget.stimme.sprich(r.wer, r.text.text);
      if (!mounted || _ruf != r) return;
      if (!ganz) await Future<void>.delayed(Kapitelstimme.lesezeit(r.text.text));
      if (!mounted || _ruf != r) return;
    }
    _rufEnde = Timer(const Duration(milliseconds: 900), () => mounted ? setState(() => _ruf = null) : null);
  }

  void _ansage(Freund f) {
    setState(() => _ruf = null);
    unawaited(widget.stimme.sprich(f.wer, f.text.text));
  }

  // --- Was man tut ---------------------------------------------------------------------

  void _strich() {
    if (_teil != _Teil.fahrt || _f.um) return;
    // Bis drei Uhr ist noch nichts zu hören: Erst wer auf Sendung wartet, kann peilen.
    if (_n.abende > 1 && !_f.aufSendung) return _warte();
    final vorher = _f.freund;
    if (!_f.ziehe()) return _zwischenruf('daneben', immer: true);
    Klang.instanz.spiele('stift');
    Haptics.light();
    if (vorher != null) {
      if (_f.freund case final f?) return _ansage(f);
      return _szene('alle', _losfahren);
    }
    if (_n.abende > 1) return _nachtUm();
    if (!_f.striche.last.sicher) {
      _zwischenruf(_f.gestoert ? 'unscharf' : 'nah');
    } else if (_f.kreuz != null && _gesagt.add('kreuz')) {
      _zwischenruf('kreuz', immer: true);
    }
    _uhr();
  }

  void _warte() {
    Klang.instanz.spiele('turmglocke', laut: 0.7);
    _funk.beginne();
    _f.warte();
    FokusRahmen.waehle(_rad);
  }

  /// Nach dem einen Strich dieser Nacht.
  void _nachtUm() {
    if (_f.abend < _n.abende) return _abendAnfang();
    if (_f.genug) {
      _merke();
      return _szene('nach', _ende);
    }
    _zwischenruf('sauber', immer: true);
  }

  void _tat() {
    if (_teil != _Teil.fahrt || _f.um) return;
    switch (_ziel) {
      case EckenZiel(:final id) when id != _f.ecke.id && _f.freund == null:
        if (_f.wegNach(id).isEmpty) return;
        Klang.instanz.einmal('szene_motor.ogg', laut: 0.5);
        _f.fahre(id);
        setState(() => _ziel = null);
        _uhr();
      case HausZiel(:final haus) when _n.tuer && _f.freund == null:
        _laeute(haus.id);
      case _:
        _strich();
    }
  }

  void _laeute(String haus) {
    final war = _f.minute, r = _f.laeute(haus);
    if (r != Klingel.erst) Klang.instanz.spiele('glocke');
    switch (r) {
      case Klingel.gefunden:
        _gefunden(_f.zuletzt!, haus);
      case Klingel.erst:
        _zwischenruf('erst', immer: true);
      case Klingel.steg:
        _daWarSie(haus, war) ? _zwischenruf('weg', immer: true) : _zwischenruf('steg', immer: true);
        _uhr();
      case Klingel.falsch:
        _daWarSie(haus, war) ? _zwischenruf('nurende', immer: true) : _zwischenruf('falsch', immer: true, welcher: _f.falsche + _n.nr * 3);
        _uhr();
    }
    setState(() => _ziel = null);
  }

  bool _daWarSie(String haus, int minute) => _n.gesucht.any((s) => s.wandert && s.spur.any((x) => x.haus == haus));

  void _gefunden(Sender s, String haus) {
    Haptics.heavy();
    final eigene = _n.szene('tuer ${s.id}').isNotEmpty;
    _szene(eigene ? 'tuer ${s.id}' : 'tuer', () {
      if (!_f.fertig) {
        _losfahren();
        return _zwischenruf('mehr', immer: true);
      }
      if (_n.szene('chor').isNotEmpty) return unawaited(_chor());
      if (_n.wahl) {
        setState(() => _teil = _Teil.urteil);
        return _wahlFokus();
      }
      _merke();
      _szene('nach', _ende);
    }, ort: Schauplatz.tuer, heim: eigene ? s.id : _n.id);
  }

  void _wahlFokus() => WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? FokusRahmen.waehle(_haupt) : null);

  /// Nach jedem Schritt: Ist seine Sendezeit um, geht es morgen weiter.
  void _uhr() {
    if (!_f.um || _f.fertig) return;
    _funk.still();
    _zwischenruf('sendeschluss', immer: true);
  }

  void _morgen() {
    _f.naechsterAbend();
    _gesagt.clear();
    _losfahren();
  }

  void _tipp() {
    _f.tipps++;
    // Wer zum zweiten Mal fragt, bekommt gezeigt, wo.
    if (_f.tipps > 1 && _n.freunde.isEmpty && _n.tuer) {
      final s = _n.gesucht.firstWhere((s) => !_f.gefunden.contains(s.id)), z = math.Random(_n.nr * 7 + _f.gefunden.length), w = z.nextDouble() * 2 * math.pi;
      setState(() => _kreis = _f.ortVon(s) + Offset(math.cos(w), math.sin(w)) * 5.5);
      return _zwischenruf('kreis', immer: true);
    }
    _zwischenruf('tipp', immer: true);
  }

  Future<void> _chor() async {
    _still();
    setState(() => _teil = _Teil.chor);
    for (final r in _n.szene('chor')) {
      if (!mounted) return;
      setState(() {
        _chorRede = r;
        if (r.haus case final h?) _lichter.add(h);
      });
      Klang.instanz.spiele('licht', laut: 0.6);
      final ganz = await widget.stimme.sprich(r.wer, r.text.text);
      if (!mounted || _teil != _Teil.chor) return;
      await Future<void>.delayed(ganz ? const Duration(milliseconds: 260) : Kapitelstimme.lesezeit(r.text.text));
      if (!mounted || _teil != _Teil.chor) return;
    }
    _chorZuEnde();
  }

  void _chorZuEnde() {
    if (_teil != _Teil.chor) return;
    _merke();
    _szene('danach', () => _szene('nach', () => _szene('anzeigen', _ende)), ort: Schauplatz.tuer, heim: 'poldi');
  }

  void _stempel(Urteil u) {
    Klang.instanz.spiele('stempel');
    Haptics.heavy();
    _urteil = u;
    _merke();
    _szene(u.name, () => _szene('nach', _ende), ort: Schauplatz.tuer, heim: _n.id);
  }

  bool _gemerkt = false;
  void _merke() {
    if (_gemerkt) return;
    _gemerkt = true;
    if (widget.kennung case final k?) context.read<MetaStore>().merkePeilung(k, _f.sterne, _urteil?.name);
    widget.onFertig?.call();
  }

  void _ende() {
    _still();
    setState(() => _teil = _Teil.ende);
  }

  void _nochmal() {
    _f.dispose();
    setState(() {
      _f = _neu();
      _funk = Funk(widget.nacht);
      _gesagt.clear();
      _kreis = _ziel = _ruf = _urteil = null;
      _lichter.clear();
      _gemerkt = false;
    });
    _losfahren();
  }

  // --- Tasten --------------------------------------------------------------------------

  KeyEventResult _taste(FocusNode k, KeyEvent e) {
    if (_teil != _Teil.fahrt || e is KeyUpEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.pageUp || LogicalKeyboardKey.keyA || LogicalKeyboardKey.keyQ:
        _f.dreh(e is KeyRepeatEvent ? -2 : -1);
      case LogicalKeyboardKey.pageDown || LogicalKeyboardKey.keyD || LogicalKeyboardKey.keyE:
        _f.dreh(e is KeyRepeatEvent ? 2 : 1);
      case LogicalKeyboardKey.keyL when e is KeyDownEvent:
        FokusRahmen.waehle(_rad.hasPrimaryFocus ? _karte : _rad);
      case LogicalKeyboardKey.keyN when e is KeyDownEvent:
        _tipp();
      case LogicalKeyboardKey.space when e is KeyDownEvent && _karte.hasPrimaryFocus:
        _strich();
      case _:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Bild ----------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context), rand = MediaQuery.paddingOf(context);
    final Widget inhalt = switch (_teil) {
      _Teil.szene => PeilSzene(
        key: ValueKey(_reden),
        reden: _reden,
        stimmen: widget.buch.stimmen,
        stimme: widget.stimme,
        ort: _ort,
        heim: _heim == null ? null : Heim.von(_heim!),
        schnee: _n.schnee,
        titel: identical(_reden, _n.szenen['vor']) ? _n.name.text : null,
        unter: _n.datum.text,
        weiter: identical(_reden, _n.szenen['vor']) ? l.peil_losfahren : null,
        onFertig: _danach,
      ),
      _Teil.fahrt => _wagen(context),
      _Teil.chor => _chorBild(context),
      _Teil.urteil => _urteilBild(context),
      _Teil.ende => _endeBild(context),
    };
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        skipTraversal: true,
        onKeyEvent: _taste,
        child: Stack(
          children: [
            Positioned.fill(child: inhalt),
            if (_teil == _Teil.szene || _teil == _Teil.chor) Positioned(top: rand.top + 8, right: 10, child: ZuKnopf(onZu: widget.onZu)),
          ],
        ),
      ),
    );
  }

  String get _titel => widget.titel ?? _n.name.text;
  String get _zeit => '${(_f.uhr ~/ 60).toString().padLeft(2, '0')}:${(_f.uhr % 60).toString().padLeft(2, '0')}';

  Widget _wagen(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), rand = MediaQuery.paddingOf(context), quer = g.width > g.height * 1.15;
    final karte = Stack(
      children: [
        Positioned.fill(
          child: Karte(
            fahrt: _f,
            ziel: _ziel,
            kreis: _kreis,
            nah: !quer || g.height < 560,
            fokus: _karte,
            onZiel: (z) {
              Haptics.selection();
              setState(() => _ziel = z);
            },
            onTat: _tat,
          ),
        ),
        if (_ruf case final r?) Positioned(left: 8, right: 8, bottom: 8, child: Align(alignment: Alignment.bottomCenter, child: _Zwischenruf(rede: r, name: widget.buch.stimmen[r.wer]?.name.text ?? '', onZu: _rufWeg))),
        if (_ruf == null)
          if (_anleitung(l) case final a?) Positioned(left: 8, right: 8, top: 8, child: IgnorePointer(child: Center(child: _Anleitung(a)))),
      ],
    );
    if (quer) {
      // Der Plan ist anderthalbmal so breit wie hoch; darunter läuft die Mitschrift.
      final gross = g.height >= 560, unten = gross ? (g.height * 0.13).clamp(80.0, 130.0) : 0.0;
      final breite = (g.width - rand.horizontal - 44 - (g.height - rand.vertical - 26 - unten) * Karte.verhaeltnis).clamp(gross ? 330.0 : 300.0, gross ? 480.0 : 340.0);
      return Padding(
        padding: EdgeInsets.fromLTRB(rand.left + 14, rand.top + 12, rand.right + 14, rand.bottom + 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                children: [
                  Expanded(child: karte),
                  if (gross)
                    SizedBox(
                      height: unten,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
                        child: Mitschrift(fahrt: _f, funk: _funk, stimmen: widget.buch.stimmen, zeilen: 2, groesse: ((unten - 24) / 3.2).clamp(17.0, 30.0)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: breite,
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(constraints: BoxConstraints(minHeight: box.maxHeight), child: _pult(context, breite, hoch: box.maxHeight)),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(10, rand.top + 4, 10, rand.bottom + 10),
      child: Column(children: [_kopf(context, false), const SizedBox(height: 6), Expanded(child: karte), const SizedBox(height: 8), _pult(context, g.width - 20)]),
    );
  }

  void _rufWeg() {
    widget.stimme.stopp();
    _rufEnde?.cancel();
    setState(() => _ruf = null);
  }

  /// In der ersten Nacht sagt eine Zeile, was als Nächstes kommt.
  String? _anleitung(L l) {
    if (_f.freund != null) return l.peil_freund(widget.buch.stadt.zeichen[_f.freund!.zeichen]!.name.text);
    if (_n.abende > 1) return _f.aufSendung ? null : l.peil_platz;
    if (_n.nr != 1) return null;
    final kreuzt = _f.kreuz != null;
    if (kreuzt) return l.peil_lern_haus;
    final hier = _f.striche.any((s) => s.von == _f.ecke.ort);
    if (_f.striche.isNotEmpty && hier) return l.peil_lern_fahren;
    return _f.nadel < 0.12 ? l.peil_lern_strich : l.peil_lern_drehen;
  }

  Widget _kopf(BuildContext context, bool gross) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), anteil = _n.freunde.isNotEmpty || _n.abende > 1 ? null : _f.rest / _n.minuten;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(_zeit, style: s.titel.copyWith(fontSize: gross ? 40 : 28, height: 1)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      anteil == null ? _titel : (_f.abend > 0 ? l.peil_abend(_f.abend + 1, _f.rest) : l.peil_rest(_f.rest)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s.marke.copyWith(fontSize: gross ? 18 : 15, color: anteil != null && anteil < 0.25 ? f.signal : f.akzentHell),
                    ),
                  ),
                ],
              ),
              if (anteil != null) ...[
                const SizedBox(height: 4),
                ClipRRect(borderRadius: BorderRadius.circular(3), child: SizedBox(height: 5, child: LinearProgressIndicator(value: anteil, backgroundColor: f.linie, color: anteil < 0.25 ? f.signal : f.akzent, semanticsLabel: l.peil_rest(_f.rest)))),
              ],
            ],
          ),
        ),
        const SizedBox(width: 6),
        ZuKnopf(onZu: widget.onZu),
      ],
    );
  }

  Widget _pult(BuildContext context, double breite, {double? hoch}) {
    final l = L.of(context), gross = hoch != null && hoch > 560, eng = hoch != null && hoch < 460;
    final um = _f.um, freund = _f.freund, warten = _n.abende > 1 && !_f.aufSendung;
    final minuten = switch (_ziel) {
      EckenZiel(:final id) => _f.minutenNach(id),
      HausZiel(:final haus) => _f.minutenNach(_f.stadt.eckeBei(haus.ort).id) + Fahrt.laeutDauer,
      null => 0,
    };
    final zaehlt = _n.freunde.isEmpty && _n.abende == 1;
    final ohneWeg = _ziel is EckenZiel && _ziel!.id != _f.ecke.id && minuten == 0;
    final (String wort, IconData zeichen, bool geht) = switch (_ziel) {
      EckenZiel(:final id) when id != _f.ecke.id && !ohneWeg && freund == null => (!zaehlt ? l.peil_hin_frei : (hoch == null || eng ? l.peil_hin_kurz(minuten) : l.peil_hin(minuten)), Icons.directions_car_rounded, true),
      HausZiel() when _n.tuer && freund == null => (zaehlt ? l.peil_laeuten(minuten) : l.peil_laeuten_frei, Icons.notifications_active_rounded, true),
      _ => (hoch == null || eng ? l.peil_ziel_kurz : (_n.tuer ? l.peil_ziel : l.peil_ziel_ecke), Icons.touch_app_rounded, false),
    };
    final rad = eng ? 112.0 : (gross ? math.min(breite * 0.82, hoch * 0.36) : math.min(148.0, breite * 0.38));
    final knoepfe = [
      if (um)
        MKnopf(key: const ValueKey('peil-morgen'), text: l.peil_morgen, icon: Icons.nights_stay_rounded, breit: true, onPressed: _morgen)
      else ...[
        MKnopf(
          key: const ValueKey('peil-strich'),
          text: warten ? l.peil_warten : (zaehlt && hoch != null && !eng ? l.peil_strich(Fahrt.strichDauer) : l.peil_strich_frei),
          icon: hoch == null || eng ? null : (warten ? Icons.schedule_rounded : Icons.edit_rounded),
          breit: true,
          art: geht && !warten ? MKnopfArt.zweit : MKnopfArt.haupt,
          onPressed: _strich,
        ),
        if (freund == null) MKnopf(key: const ValueKey('peil-tat'), text: wort, icon: hoch == null || eng ? null : zeichen, breit: true, art: geht ? MKnopfArt.haupt : MKnopfArt.leise, onPressed: geht ? _tat : null),
      ],
    ];
    final eigene = _f.striche.lastIndexWhere((s) => s.wer == null), schmal = hoch == null || eng;
    final neben = Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        MKnopf(key: const ValueKey('peil-tipp'), text: l.peil_tipp, icon: Icons.lightbulb_outline_rounded, art: MKnopfArt.leise, onPressed: _tipp),
        // Immer an seinem Platz, damit nichts springt.
        if (_f.freund == null) MKnopf(key: const ValueKey('peil-wischen'), text: l.peil_wischen, icon: Icons.backspace_outlined, art: MKnopfArt.leise, onPressed: eigene < 0 ? null : () => _f.wische(eigene)),
      ],
    );
    final text = Mitschrift(fahrt: _f, funk: _funk, stimmen: widget.buch.stimmen, zeilen: _n.freunde.isEmpty ? 2 : 3, groesse: 17);
    final zeiger = Zeiger(wert: _f.nadel, breite: gross ? math.min(breite * 0.6, hoch * 0.28) : math.min(150, breite * 0.4));
    if (hoch == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          text,
          if (_f.welle != null) Wellensucher(fahrt: _f),
          Row(
            children: [
              PeilRad(fahrt: _f, groesse: rad, fokus: _rad, onStrich: _strich),
              const SizedBox(width: 12),
              Expanded(child: Column(children: [zeiger, const SizedBox(height: 4), neben])),
            ],
          ),
          const SizedBox(height: 8),
          Row(children: [for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: k)]]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _kopf(context, gross),
        if (!gross) Padding(padding: EdgeInsets.symmetric(vertical: eng ? 4 : 10), child: text),
        if (_f.welle != null) Wellensucher(fahrt: _f),
        if (gross) ...[
          Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: zeiger)),
          Center(child: PeilRad(fahrt: _f, groesse: rad, fokus: _rad, onStrich: _strich)),
        ] else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PeilRad(fahrt: _f, groesse: rad, fokus: _rad, onStrich: _strich),
              const SizedBox(width: 12),
              Expanded(child: Center(child: zeiger)),
            ],
          ),
        SizedBox(height: eng ? 6 : 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (schmal)
              Row(children: [for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: k)]])
            else
              for (final k in knoepfe) Padding(padding: const EdgeInsets.only(bottom: 8), child: k),
            neben,
            if (gross && Eingabe.tastatur)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    for (final (taste, pad, wort) in [('Q', 'LB', l.peil_t_links), ('E', 'RB', l.peil_t_rechts), ('L', 'X', l.peil_t_wechsel), ('N', 'Y', l.peil_tipp)])
                      Row(mainAxisSize: MainAxisSize.min, children: [MTaste(taste, pad: pad), const SizedBox(width: 6), Text(wort, style: MSchrift.von(context).leise.copyWith(fontSize: 15))]),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _chorBild(BuildContext context) {
    final l = L.of(context), rand = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(child: Padding(padding: EdgeInsets.fromLTRB(10, rand.top + 10, 10, rand.bottom + 10), child: Karte(fahrt: _f, lichter: _lichter, vorschau: false))),
        if (_chorRede case final r?)
          Positioned(left: 20, right: 20, bottom: rand.bottom + 76, child: Center(child: _Zwischenruf(key: ValueKey(r), rede: r, name: widget.buch.stimmen[r.wer]?.name.text ?? '', onZu: null))),
        Positioned(right: 24, bottom: rand.bottom + 20, child: MKnopf(key: const ValueKey('peil-weiter'), text: l.peil_weiter, art: MKnopfArt.zweit, icon: Icons.chevron_right_rounded, onPressed: _chorZuEnde)),
      ],
    );
  }

  /// Ein Formular, drei Stempel.
  Widget _urteilBild(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    Widget stempel(Urteil u, String wort, String text, Color farbe, {FocusNode? fokus}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('urteil-${u.name}'),
          focusNode: fokus,
          borderRadius: BorderRadius.circular(MMass.r6),
          onTap: () => _stempel(u),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: farbe, width: 3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(wort.toUpperCase(), style: MDruckSchrift.titel.copyWith(color: farbe, fontSize: breit ? 34 : 25, height: 1.05, letterSpacing: 1.5)),
                const SizedBox(height: 2),
                Text(text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 16, height: 1.25)),
              ],
            ),
          ),
        ),
      ),
    );
    final wer = widget.buch.stimmen[_n.id];
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: BuehnenMaler(Schauplatz.tuer, heim: Heim.von(_n.id))),
        const ColoredBox(color: Color(0xB3070C0F)),
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, rand.top + 16, 16, rand.bottom + 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: MBlatt(
                echt: true,
                klammer: true,
                padding: EdgeInsets.all(breit ? 30 : 18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.peil_formular, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 18 : 14)),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(header: true, child: Text(wer?.name.text ?? _n.name.text, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 42 : 29, height: 1.05))),
                                Text(_n.name.text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 16.5)),
                              ],
                            ),
                          ),
                          if (hatGesicht(_n.id)) Container(color: const Color(0xFF8E9A92), child: Portrait(look: aussehen(_n.id), size: breit ? 130 : 92, background: false)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      stempel(Urteil.genehmigt, l.peil_genehmigt, l.peil_genehmigt_text, const Color(0xFF2F6A4C), fokus: _haupt),
                      stempel(Urteil.warnung, l.peil_warnung, l.peil_warnung_text, const Color(0xFF8A5A14)),
                      stempel(Urteil.anzeige, l.peil_anzeige, l.peil_anzeige_text, const Color(0xFFA62A1E)),
                    ],
                  ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _endeBild(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), s = _f.sterne;
    final wort = switch (_urteil) { Urteil.anzeige => (l.peil_anzeige, const Color(0xFFA62A1E)), Urteil.warnung => (l.peil_warnung, const Color(0xFF8A5A14)), Urteil.genehmigt => (l.peil_genehmigt, const Color(0xFF2F6A4C)), null => null };
    final zeilen = [
      if (_n.freunde.isEmpty && _n.abende == 1) (l.peil_e_zeit, _f.abend == 0 ? l.peil_minuten(_f.minute) : l.peil_e_abende(_f.abend + 1)),
      (l.peil_e_striche, '${_f.striche.length}'),
      if (_n.tuer) (l.peil_e_falsch, '${_f.falsche}'),
      if (_f.tipps > 0) (l.peil_e_tipps, '${_f.tipps}'),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: BuehnenMaler(Schauplatz.wagen, schnee: _n.schnee)),
        const ColoredBox(color: Color(0xB3070C0F)),
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, rand.top + 16, 16, rand.bottom + 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MBlatt(
                    echt: true,
                    klammer: true,
                    padding: EdgeInsets.all(breit ? 30 : 18),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_n.nr > 0 ? l.peil_akt(_n.nr) : _titel, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 18 : 14)),
                          Semantics(header: true, child: Text(_n.name.text, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 42 : 29, height: 1.05))),
                          const SizedBox(height: 8),
                          Semantics(label: l.peil_sterne(math.min(3, s)), child: Sterne(math.min(3, s), groesse: breit ? 46 : 38)),
                          if (s == 4) Text(l.peil_gold, style: MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 16)),
                          const SizedBox(height: 10),
                          for (final (a, b) in zeilen)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(children: [Expanded(child: Text(a, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17))), Text(b, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 18))]),
                            ),
                          if (wort case (final w, final farbe)?)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Transform.rotate(
                                angle: -0.07,
                                child: Container(
                                  margin: const EdgeInsets.only(top: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(border: Border.all(color: farbe, width: 3), borderRadius: BorderRadius.circular(5)),
                                  child: Text(w.toUpperCase(), style: MDruckSchrift.titel.copyWith(color: farbe, fontSize: breit ? 28 : 21, height: 1, letterSpacing: 1.5)),
                                ),
                              ),
                            ),
                        ],
                      ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (widget.onWeiter case final w?) MKnopf(key: const ValueKey('peil-naechste'), text: widget.weiter ?? l.peil_naechste, icon: Icons.nights_stay_rounded, onPressed: w),
                      if (widget.onSchicken case final s?)
                        Builder(builder: (knopf) => MKnopf(key: const ValueKey('peil-schicken'), text: l.ohr_schicken, icon: Icons.ios_share_rounded, art: MKnopfArt.zweit, onPressed: () => s(knopf, _f.minute + _f.abend * _n.minuten, _f.sterne))),
                      MKnopf(text: l.peil_nochmal, icon: Icons.replay_rounded, art: MKnopfArt.zweit, onPressed: _nochmal),
                      MKnopf(key: const ValueKey('peil-heim'), text: l.peil_heim, art: widget.onWeiter == null ? MKnopfArt.haupt : MKnopfArt.leise, onPressed: widget.onZu),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Jemand redet dazwischen: kleines Gesicht, ein Satz.
class _Zwischenruf extends StatelessWidget {
  const _Zwischenruf({super.key, required this.rede, required this.name, required this.onZu});
  final Rede rede;
  final String name;
  final VoidCallback? onZu;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return GestureDetector(
      onTap: onZu,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xF20E171C), borderRadius: BorderRadius.circular(MMass.r14), border: Border.all(color: f.akzent)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Portrait(look: aussehen(rede.wer), size: breit ? 84 : 58, circle: true),
                const SizedBox(width: 12),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(name, style: s.marke.copyWith(fontSize: breit ? 17 : 14, color: f.akzentHell)),
                        Text(rede.text.text, style: s.text.copyWith(fontSize: breit ? 21 : 16.5, height: 1.25, color: const Color(0xFFFFF3D6))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Anleitung extends StatelessWidget {
  const _Anleitung(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: const Color(0xF2FFE2A0), borderRadius: BorderRadius.circular(MMass.r14)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 16, height: 1.22, color: const Color(0xFF2B1D10))),
    ),
  );
}
