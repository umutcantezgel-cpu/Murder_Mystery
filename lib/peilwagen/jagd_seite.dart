import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../l10n/lookup.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'funk.dart';
import 'geraet.dart';
import 'jagd.dart';
import 'jagd_bild.dart';
import 'jagd_leitung.dart';
import 'karte.dart';
import 'nacht.dart';
import 'stadt.dart';
import 'zuruf.dart';

/// Eine laufende Fuchsjagd, von der ersten Sendung bis zum Film danach. Wer in den Wagen sitzt, peilt und fährt;
/// wer der Fuchs ist, sucht sich die nächste Ecke. Davor und danach kümmert sich, wer sie aufmacht.
class JagdSeite extends StatefulWidget {
  const JagdSeite({super.key, required this.buch, required this.tisch, required this.sender, required this.nachricht, required this.stimme, required this.titel, this.rufe = const [], this.lernen = false, required this.onEnde, required this.onZu});
  final Peilbuch buch;
  final Jagdtisch tisch;

  /// Was im Kopfhörer zu hören ist.
  final Sender sender;
  final List<Satz> nachricht;
  final Kapitelstimme stimme;
  final String titel;

  /// Was der Fuchs über Funk hereinruft, eines nach jeder Runde.
  final List<Rede> rufe;

  /// Beim ersten Mal steht oben, was als Nächstes kommt.
  final bool lernen;
  final VoidCallback onEnde, onZu;

  @override
  State<JagdSeite> createState() => JagdSeiteState();
}

class JagdSeiteState extends State<JagdSeite> with TickerProviderStateMixin {
  late final AnimationController _faehrt = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100), value: 1);
  late final AnimationController _film = AnimationController(vsync: this)..addStatusListener((s) => s == AnimationStatus.completed && mounted ? setState(() {}) : null);
  final FocusNode _karte = FocusNode(debugLabel: 'karte'), _rad = FocusNode(debugLabel: 'rad'), _haupt = FocusNode(debugLabel: 'haupt');

  Map<int, Jagdfahrt> _fahrten = {};
  Fuchsfahrt? _fuchs;
  Funk? _funk;
  int _dran = 0, _runde = 0;
  bool _unterwegs = false, _zeigtFilm = false;
  Ziel? _ziel;
  Kniff? _kniff;
  Rede? _ruf;
  Timer? _rufEnde;
  final Set<String> _gesagt = {};

  Jagdtisch get _t => widget.tisch;
  Jagd get _j => _t.jagd;
  Jagdfahrt? get _f => _fahrten[_dran];

  @override
  void initState() {
    super.initState();
    MFokus.beiZurueck(_karte, _hinueber);
    MFokus.beiZurueck(_rad, _hinueber);
    _t.addListener(_neues);
    Klang.instanz.musikWeichen(0, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => _musik());
    _neues();
  }

  @override
  void didUpdateWidget(JagdSeite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tisch == widget.tisch) return;
    oldWidget.tisch.removeListener(_neues);
    _t.addListener(_neues);
    _runde = 0;
    _zeigtFilm = false;
    _gesagt.clear();
    _film.value = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _neues() : null);
  }

  @override
  void dispose() {
    _t.removeListener(_neues);
    _rufEnde?.cancel();
    Klang.instanz.dauertoene();
    widget.stimme.stopp();
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1200));
    _faehrt.dispose();
    _film.dispose();
    for (final f in _fahrten.values) {
      f.dispose();
    }
    _fuchs?.dispose();
    for (final f in [_karte, _rad, _haupt]) {
      f.dispose();
    }
    super.dispose();
  }

  // --- Was am Tisch geschieht ----------------------------------------------------------------------

  void _neues() {
    if (!mounted) return;
    // Wer lenkt, kann sich ändern, wenn jemand geht.
    final meine = _t.meine;
    if (_fahrten.length != meine.length || !meine.every(_fahrten.containsKey)) {
      for (final f in _fahrten.values) {
        f.dispose();
      }
      _fahrten = {for (final i in meine) i: Jagdfahrt(_j.stadt, widget.sender, _j, i)..addListener(_hoere)};
      _dran = meine.isEmpty ? 0 : meine.first;
      _funk = null;
    }
    _fuchs ??= Fuchsfahrt(_j.stadt, widget.sender, _j);
    _fuchs!.gleiche(_j);
    for (final f in _fahrten.values) {
      f.gleiche(_j);
    }
    _funk ??= Funk((_fahrten.values.firstOrNull ?? _fuchs!).nacht)..beginne();
    if (_t.unterwegs && !_unterwegs) {
      _ziel = null;
      _kniff = null;
      if (_ruf != null) _rufWeg();
      Klang.instanz.einmal('szene_motor', laut: 0.5);
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? _faehrt.value = 1 : _faehrt.forward(from: 0);
    }
    final angekommen = _unterwegs && !_t.unterwegs;
    _unterwegs = _t.unterwegs;
    if (angekommen || _unterwegs) _musik();
    if (_j.vorbei && !_unterwegs && !_zeigtFilm) return _schluss();
    if (!_unterwegs && !_j.vorbei && _runde != _j.runde) {
      _runde = _j.runde;
      _dran = meine.where((i) => !_j.fertig[i]).firstOrNull ?? _dran;
      _ziel = null;
      if (angekommen) _kommentar();
      _waehle();
    }
    _hoere();
    setState(() {});
  }

  void _waehle() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) FokusRahmen.waehle(_t.binFuchs ? _karte : _rad);
  });

  /// Wer peilt, braucht Stille: Musik gibt es, während die Wagen rollen und im Film danach. Der
  /// Fuchs hört sie durchgehend. Ihm sagt sie, wie nah die Wagen sind; den Wagen nur, wie viel
  /// Zeit noch bleibt, denn wo er ist, sollen sie selbst herausfinden.
  void _musik() {
    if (!mounted) return;
    final j = _j, nah = [for (final w in j.wagen) j.schritte(w, j.fuchs)].reduce(math.min);
    Musikregie.instanz.spieldruck(j.vorbei ? 0.35 : _t.binFuchs ? (1.25 - 0.25 * nah).clamp(0.0, 1.0) : 0.25 + 0.75 * (j.gesendet / j.teile).clamp(0.0, 1.0));
    Klang.instanz.musikWeichen(_unterwegs || j.vorbei ? 1 : _t.binFuchs ? 0.45 : 0, Duration(milliseconds: _unterwegs ? 500 : 900));
  }

  /// Im Kopfhörer: im Wagen, was der Rahmen hergibt; beim Fuchs er selbst, leise.
  void _hoere() {
    final k = Klang.instanz;
    if (_unterwegs || _j.vorbei) return k.dauertoene();
    if (_f case final f?) {
      _funk!.stelleEin(f);
    } else if (_funk!.zeiten[widget.sender.id]!.hoerbar) {
      k.dauertoene({Funkzeiten.klang(widget.sender): (laut: 0.22, tonhoehe: 1)});
    }
    if (mounted) setState(() {});
  }

  // --- Wer dazwischenredet -------------------------------------------------------------------------

  void _kommentar() {
    final j = _j, nah = [for (var i = 0; i < j.wagen.length; i++) j.schritte(j.wagen[i], j.fuchs)].reduce(math.min) == 1;
    // Stehen sie eine Ecke auseinander, ist das gerade noch einmal gut gegangen.
    if (nah && _gesagt.add('nah ${j.runde ~/ 2}')) return _sage('nah');
    if (!_t.binFuchs && j.aufDach && _gesagt.add('dach ${j.runde ~/ 3}')) return _sage('dach');
    if (!_t.binFuchs && j.teile - j.gesendet <= 2 && _gesagt.add('fast')) return _sage('fast');
    if (!_t.binFuchs && widget.rufe.isNotEmpty) unawaited(_rede(widget.rufe[(j.runde - 2) % widget.rufe.length]));
  }

  void _sage(String name) {
    final alle = widget.buch.jagdrufe[name] ?? const <Rede>[];
    if (alle.isNotEmpty) unawaited(_rede(alle[(_j.runde + _j.spur.length * 3 + _gesagt.length) % alle.length]));
  }

  Future<void> _rede(Rede r) async {
    _rufEnde?.cancel();
    setState(() => _ruf = r);
    final ganz = await widget.stimme.sprich(r.wer, r.text.text);
    if (!mounted || _ruf != r) return;
    _rufEnde = Timer(ganz ? const Duration(milliseconds: 800) : Kapitelstimme.lesezeit(r.text.text), () => mounted && _ruf == r ? setState(() => _ruf = null) : null);
  }

  void _rufWeg() {
    widget.stimme.stopp();
    _rufEnde?.cancel();
    _ruf = null;
    if (mounted) setState(() {});
  }

  // --- Was man tut ---------------------------------------------------------------------------------

  bool get _frei => !_unterwegs && !_j.vorbei;

  void _strich() {
    final f = _f;
    if (f == null || !_frei || _j.fertig[_dran]) return;
    if (!_j.hoert(_dran)) return _sage('leer');
    Klang.instanz.spiele('stift');
    Haptics.light();
    _t.strich(_dran, f.winkel);
    if (_j.quellen(_dran).length > 1 && (_j.stille(_dran)?.$2 ?? 0) > 0.12 && _gesagt.add('doppel ${_j.runde}')) {
      _sage('doppel');
    } else if ([for (final s in _j.striche) ?s].length > 1 && _gesagt.add('kreuz')) {
      _sage('kreuz');
    }
    // Der Reihe nach: erst peilen alle eigenen Wagen, dann fahren sie.
    final naechster = _t.meine.where((i) => _j.striche[i] == null && _j.hoert(i) && !_j.fertig[i]).firstOrNull;
    if (naechster != null) {
      setState(() {
        _dran = naechster;
        _ziel = null;
      });
      _hoere();
      return FokusRahmen.waehle(_rad);
    }
    final erster = _t.meine.where((i) => !_j.fertig[i]).firstOrNull;
    if (erster != null && erster != _dran) setState(() => _dran = erster);
    FokusRahmen.waehle(_karte);
  }

  /// Dieser Wagen steht fest; ist er der letzte auf diesem Gerät, wird gewartet oder gefahren.
  void _fahre() {
    if (_f == null || !_frei || _j.fertig[_dran]) return;
    final nr = _dran, ziel = _ziel?.id ?? _j.wagen[nr];
    Haptics.selection();
    Klang.instanz.spiele('schalter');
    final naechster = _t.meine.where((i) => i != nr && !_j.fertig[i]).firstOrNull;
    setState(() {
      _ziel = null;
      if (naechster != null) _dran = naechster;
    });
    _t.ziel(nr, ziel, los: true);
    if (naechster != null) {
      _hoere();
      FokusRahmen.waehle(_j.striche[naechster] == null && _j.hoert(naechster) ? _rad : _karte);
    }
  }

  void _senden() {
    if (!_t.binFuchs || !_frei || _j.fuchsFertig) return;
    Klang.instanz.spiele('schalter');
    Haptics.light();
    _t.fuchsZug(_ziel?.id ?? _j.fuchs, _kniff);
  }

  void _tipp() {
    final alle = widget.buch.jagdrufe['tipp'] ?? const <Rede>[];
    if (alle.isEmpty) return;
    _gesagt.add('tipp ${_gesagt.length}');
    unawaited(_rede(alle[_gesagt.where((g) => g.startsWith('tipp')).length % alle.length]));
  }

  void _waehleZiel(Ziel z) {
    Haptics.selection();
    setState(() => _ziel = z);
    // Die anderen Wagen sehen, wohin man will, bevor es feststeht.
    if (!_t.binFuchs) _t.ziel(_dran, z.id);
  }

  void _tat() {
    if (_t.binFuchs) return _senden();
    if (_j.striche[_dran] == null && _ziel == null) return _strich();
    _fahre();
  }

  /// Von der Karte zum Peilrad oder zum Knopf und zurück: Karte und Rad brauchen alle Pfeile für sich.
  bool _hinueber() {
    _f == null && _karte.hasPrimaryFocus ? waehleKnopf(_haupt) : FokusRahmen.waehle(_karte.hasPrimaryFocus ? _rad : _karte);
    return true;
  }

  KeyEventResult _taste(FocusNode k, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    if (_zeigtFilm) return KeyEventResult.ignored;
    final f = _f;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.pageUp || LogicalKeyboardKey.keyA || LogicalKeyboardKey.keyQ when f != null:
        f.dreh(e is KeyRepeatEvent ? -2 : -1);
      case LogicalKeyboardKey.pageDown || LogicalKeyboardKey.keyD || LogicalKeyboardKey.keyE when f != null:
        f.dreh(e is KeyRepeatEvent ? 2 : 1);
      case LogicalKeyboardKey.keyL when e is KeyDownEvent:
        _hinueber();
      case LogicalKeyboardKey.keyN when e is KeyDownEvent && f != null:
        _tipp();
      case LogicalKeyboardKey.space when e is KeyDownEvent && _karte.hasPrimaryFocus && f != null:
        _strich();
      case _:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Ende ----------------------------------------------------------------------------------------

  /// Erst jetzt sehen alle, wo er wirklich war.
  void _schluss() {
    if (_zeigtFilm) return;
    _rufWeg();
    Klang.instanz.dauertoene();
    Klang.instanz.spiele(_j.ausgang == Ausgang.erwischt ? 'glocke' : 'stempel');
    Haptics.heavy();
    _musik();
    setState(() => _zeigtFilm = true);
    _film.duration = Duration(milliseconds: 1500 * math.max<int>(1, _j.spur.length - 1) + 600);
    MediaQuery.maybeDisableAnimationsOf(context) ?? false ? _film.value = 1 : _film.forward(from: 0);
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? waehleKnopf(_haupt) : null);
  }

  Widget _filmBild(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), hat = _j.ausgang == Ausgang.erwischt;
    final wer = hat ? l.jagd_erwischt_von(_j.spur.length - 1, _name(_j.werHats!)) : l.jagd_entwischt_text(_j.spur.length);
    final g = MediaQuery.sizeOf(context), hoch = g.height > g.width * 1.2;
    final plan = AnimatedBuilder(
      animation: _film,
      builder: (context, _) => AspectRatio(
        aspectRatio: Karte.verhaeltnis,
        child: Karte(fahrt: _fuchs!, wagen: false, vorschau: false, malt: (c) => maleFilm(c, _j, _film.value * (_j.spur.length - 1))),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(rand.left + 12, rand.top + 10, rand.right + 12, rand.bottom + 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Wrap(
                    spacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(hat ? l.jagd_erwischt : l.jagd_entwischt, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05, color: hat ? f.akzentHell : f.signal)),
                      Padding(padding: EdgeInsets.only(bottom: breit ? 8 : 2), child: Text(wer, style: s.text.copyWith(fontSize: breit ? 22 : 17, height: 1.25))),
                    ],
                  ),
                ),
              ),
              if (breit) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.jagd_film, style: s.marke.copyWith(fontSize: 19, color: f.akzentHell))),
            ],
          ),
          const SizedBox(height: 8),
          // Hochkant bleibt unter dem Plan Platz: Dann steht die Nachricht gleich darunter und größer.
          if (hoch) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: plan),
                  const SizedBox(height: 16),
                  Botschaft(stuecke: _stuecke, gesendet: math.min(_j.gesendet, widget.nachricht.length), titel: l.jagd_nachricht, gross: true, zeilen: 6, alles: _film.isCompleted),
                ],
              ),
            ),
          ] else ...[
            Expanded(child: Center(child: plan)),
            const SizedBox(height: 10),
            Botschaft(stuecke: _stuecke, gesendet: math.min(_j.gesendet, widget.nachricht.length), titel: l.jagd_nachricht, gross: breit, alles: _film.isCompleted),
          ],
          const SizedBox(height: 10),
          Center(child: Knopfplatz(_haupt, MKnopf(key: const ValueKey('jagd-ergebnis'), text: l.jagd_film_weiter, icon: Icons.chevron_right_rounded, art: _film.isCompleted ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: widget.onEnde))),
        ],
      ),
    );
  }

  // --- Bild ----------------------------------------------------------------------------------------

  String _name(int nr) {
    final f = _t.fahrer[nr], l = L.of(context);
    return f.name.isEmpty ? l.jagd_wagen(nr + 1) : f.name;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: MFarben.von(context).grund,
    body: Focus(skipTraversal: true, onKeyEvent: _taste, child: _zeigtFilm ? _filmBild(context) : _spiel(context)),
  );

  Set<String> get _erreichbar {
    if (!_frei) return const {};
    if (_t.binFuchs) return _j.fuchsFertig ? const {} : _j.fuerFuchs(vollgas: _kniff == Kniff.vollgas);
    return _f == null || _j.fertig[_dran] ? const {} : _j.fuer(_dran);
  }

  /// Sind die Striche gezogen, zeigt der kleine Plan beides: wohin der Wagen kann und wo sie sich kreuzen.
  Rect? _bereich(Set<String> hell) {
    final f = _f;
    if (f == null || hell.isEmpty || _t.meine.any((i) => _j.striche[i] == null && _j.hoert(i))) return null;
    var r = Rect.fromCircle(center: _j.ort(_j.wagen[_dran]), radius: 1);
    for (final e in hell) {
      r = r.expandToInclude(Rect.fromCircle(center: _j.ort(e), radius: 1));
    }
    final alle = [for (var i = 0; i < _j.wagen.length; i++) if (_j.striche[i] case final w?) (_j.ort(_j.wagen[i]), w)];
    for (var i = 0; i < alle.length; i++) {
      for (var k = 0; k < i; k++) {
        final o = kreuzung(alle[i].$1, alle[i].$2, alle[k].$1, alle[k].$2);
        if (o != null && const Rect.fromLTRB(0, 0, Stadt.breite, Stadt.hoehe).contains(o)) r = r.expandToInclude(Rect.fromCircle(center: o, radius: 1));
      }
    }
    return r;
  }

  Widget _spiel(BuildContext context) {
    final g = MediaQuery.sizeOf(context), rand = MediaQuery.paddingOf(context), quer = g.width > g.height * 1.15, fuchs = _t.binFuchs, hell = _erreichbar, gross = quer && g.height >= 560, was = _hinweis(context);
    final hinweis = was == null ? null : Positioned(left: 8, right: 8, top: gross ? 0 : 8, child: IgnorePointer(child: Center(child: Anleitung(was))));
    final karte = Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _faehrt,
            builder: (context, _) => Karte(
              fahrt: _f ?? _fuchs!,
              ziel: _ziel,
              nah: !quer || g.height < 560,
              fokus: _karte,
              ecken: hell,
              bereich: _bereich(hell),
              wagen: false,
              vorschau: _f != null && _frei && !_j.fertig[_dran] && _j.striche[_dran] == null,
              malt: (c) => maleJagd(c, _j, fahrt: _faehrt.value, alsFuchs: fuchs, hell: hell, dran: _f == null ? null : _dran, rahmen: [for (var i = 0; i < _j.wagen.length; i++) _fahrten[i]?.winkel ?? _j.striche[i] ?? 45]),
              onZiel: hell.isEmpty ? null : _waehleZiel,
              onTat: _tat,
            ),
          ),
        ),
        if (_ruf case final r?)
          Positioned(left: 8, right: 8, bottom: 8, child: Align(alignment: Alignment.bottomCenter, child: Zwischenruf(rede: r, name: widget.buch.stimmen[r.wer]?.name.text ?? '', onZu: _rufWeg)))
        else if (hinweis != null && !gross)
          hinweis,
      ],
    );
    if (quer) {
      final breite = (g.width - rand.horizontal - 44 - (g.height - rand.vertical - 26) * Karte.verhaeltnis).clamp(gross ? 340.0 : 300.0, gross ? 500.0 : 350.0);
      return Padding(
        padding: EdgeInsets.fromLTRB(rand.left + 14, rand.top + 12, rand.right + 14, rand.bottom + 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hier zählt jede Ecke: Der Plan ist ganz zu sehen.
            Expanded(
              child: gross
                  ? Stack(
                      children: [
                        // Der Plan liegt unten an, der freie Rand darüber gehört dem Hinweis: Dort verdeckt er keine Ecke.
                        Positioned.fill(child: Align(alignment: Alignment.bottomCenter, child: AspectRatio(aspectRatio: Karte.verhaeltnis, child: karte))),
                        if (hinweis != null && _ruf == null) hinweis,
                      ],
                    )
                  : karte,
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: breite,
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(constraints: BoxConstraints(minHeight: box.maxHeight), child: fuchs ? _bau(context, breite, box.maxHeight) : _pult(context, breite, box.maxHeight)),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(10, rand.top + 4, 10, rand.bottom + 10),
      child: Column(children: [Expanded(child: karte), const SizedBox(height: 8), fuchs ? _bau(context, g.width - 20, null) : _pult(context, g.width - 20, null)]),
    );
  }

  /// Oben auf dem Plan steht, was jetzt zu tun ist, solange man es lernt.
  String? _hinweis(BuildContext context) {
    final l = L.of(context);
    if (!widget.lernen || !_frei) return null;
    if (_t.binFuchs) return _j.runde <= 2 && !_j.fuchsFertig ? l.jagd_lern_fuchs : (_j.runde == 3 && !_j.fuchsFertig ? l.jagd_dach : null);
    if (_f == null || _j.fertig[_dran] || _j.runde > 2) return null;
    if (_j.striche[_dran] == null) return l.jagd_lern_drehen;
    return _j.runde == 1 && _dran == _t.meine.first ? l.jagd_lern_fahren : l.jagd_lern_kreuz;
  }

  Widget _kopf(BuildContext context, bool gross) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), meine = _t.meine;
    return Row(
      children: [
        Text(l.jagd_von_nr(_j.runde), style: s.titel.copyWith(fontSize: gross ? 36 : 24, height: 1)),
        const SizedBox(width: 10),
        Expanded(
          child: meine.length < 2
              ? Text(_t.binFuchs ? l.jagd_du_bist : (meine.isEmpty ? '' : l.jagd_dein_wagen(_dran + 1)), maxLines: 2, overflow: TextOverflow.ellipsis, style: s.marke.copyWith(fontSize: gross ? 18 : 14.5, height: 1.15, color: meine.isEmpty ? f.akzentHell : wagenfarben[_dran]))
              : Wrap(
                  spacing: 6,
                  children: [
                    for (final i in meine)
                      Semantics(
                        button: true,
                        selected: i == _dran,
                        label: l.jagd_wagen(i + 1),
                        excludeSemantics: true,
                        child: MTipp(
                          key: ValueKey('jagd-wagen-$i'),
                          onTap: () {
                            setState(() {
                              _dran = i;
                              _ziel = null;
                            });
                            _hoere();
                          },
                          child: Container(
                            constraints: const BoxConstraints(minWidth: MMass.tippflaeche + 8, minHeight: 40),
                            decoration: BoxDecoration(
                              color: i == _dran ? wagenfarben[i] : Colors.transparent,
                              borderRadius: BorderRadius.circular(MMass.r14),
                              border: Border.all(color: wagenfarben[i], width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('${i + 1}', style: s.marke.copyWith(fontSize: gross ? 20 : 17, height: 1, color: i == _dran ? const Color(0xFF14100A) : wagenfarben[i])),
                                if (_j.fertig[i]) Icon(Icons.check_rounded, size: 18, color: i == _dran ? const Color(0xFF14100A) : wagenfarben[i]),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        ZuKnopf(onZu: widget.onZu),
      ],
    );
  }

  List<String> get _stuecke => [for (final x in widget.nachricht) x.text];

  /// Wird noch auf jemanden gewartet, steht hier, auf wen.
  Widget _warten(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), wer = _t.fehlen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(_unterwegs || wer.isEmpty ? l.jagd_unterwegs : l.jagd_wartet(wer.join(', ')), textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 18, height: 1.3)),
        ),
        if (_t.leitet && !_unterwegs && wer.isNotEmpty) MKnopf(key: const ValueKey('jagd-ohne'), text: l.jagd_ohne, art: MKnopfArt.leise, onPressed: _t.nichtWarten),
      ],
    );
  }

  /// Im Wagen: Zeiger, Rad, Strich und Ziel.
  Widget _pult(BuildContext context, double breite, double? hoch) {
    final l = L.of(context), f = _f, gross = hoch != null && hoch > 560, eng = hoch != null && hoch < 460;
    if (f == null) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_kopf(context, gross), Botschaft(stuecke: _stuecke, gesendet: _j.gesendet, titel: l.jagd_nachricht, gross: gross), _warten(context)]);
    final fertig = _j.fertig[_dran] || _unterwegs, strich = _j.striche[_dran] != null, hoert = _j.hoert(_dran);
    final rad = eng ? 112.0 : (gross ? math.min(breite * 0.74, hoch * (hoch < 760 ? 0.285 : 0.33)) : math.min(140.0, breite * 0.37));
    final fahrwort = switch (_ziel) {
      null => l.jagd_bleiben,
      final z when z.id == _j.wagen[_dran] => l.jagd_bleiben,
      EckenZiel(:final ecke) => l.jagd_hin(ecke.name.text),
      HausZiel() => l.jagd_waehle,
    };
    final peilt = !strich && hoert;
    final knoepfe = [
      MKnopf(key: const ValueKey('jagd-strich'), text: strich ? l.jagd_strich_neu : l.jagd_strich, icon: hoch == null || eng ? null : Icons.edit_rounded, breit: true, art: peilt && _ziel == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: fertig ? null : _strich),
      Knopfplatz(_haupt, MKnopf(key: const ValueKey('jagd-fahren'), text: fahrwort, icon: hoch == null || eng ? null : Icons.directions_car_rounded, breit: true, art: peilt && _ziel == null ? MKnopfArt.leise : MKnopfArt.haupt, onPressed: fertig ? null : _fahre)),
    ];
    final zeiger = ListenableBuilder(listenable: f, builder: (context, _) => Zeiger(wert: fertig ? 0.04 : f.nadel, breite: gross ? math.min(breite * 0.56, hoch * (hoch < 760 ? 0.2 : 0.24)) : math.min(140, breite * 0.38)));
    final radBild = PeilRad(key: ValueKey('rad $_dran'), fahrt: f, groesse: rad, fokus: _rad, onStrich: _strich);
    final text = Mitschrift(key: ValueKey('schrift $_dran'), fahrt: f, funk: _funk!, stimmen: widget.buch.stimmen, zeilen: 2, groesse: gross ? 17 : 15.5);
    final tipp = MKnopf(key: const ValueKey('jagd-tipp'), text: l.jagd_vrba, icon: Icons.lightbulb_outline_rounded, art: MKnopfArt.leise, onPressed: _tipp);
    final unten = fertig && _t.meine.every((i) => _j.fertig[i]) || _unterwegs ? _warten(context) : null;
    if (hoch == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _kopf(context, false),
          const SizedBox(height: 4),
          Botschaft(stuecke: _stuecke, gesendet: _j.gesendet, titel: l.jagd_nachricht, gross: false),
          const SizedBox(height: 4),
          Row(
            children: [
              radBild,
              const SizedBox(width: 12),
              Expanded(child: Column(children: [zeiger, tipp])),
            ],
          ),
          const SizedBox(height: 8),
          unten ?? Row(children: [for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: k)]]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _kopf(context, gross),
        Padding(padding: EdgeInsets.symmetric(vertical: eng ? 4 : 10), child: Botschaft(stuecke: _stuecke, gesendet: _j.gesendet, titel: l.jagd_nachricht, gross: gross)),
        if (!eng) text,
        if (gross) ...[
          Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: zeiger)),
          Center(child: radBild),
        ] else
          Row(children: [radBild, const SizedBox(width: 12), Expanded(child: Center(child: zeiger))]),
        SizedBox(height: eng ? 6 : 12),
        unten ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eng) Row(children: [for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: k)]]) else for (final k in knoepfe) Padding(padding: const EdgeInsets.only(bottom: 8), child: k),
                if (!eng) Align(alignment: Alignment.centerLeft, child: tipp),
              ],
            ),
        if (gross && Eingabe.tastatur)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final (taste, pad, wort) in [('Q', 'LB', l.peil_t_links), ('E', 'RB', l.peil_t_rechts), ('L', 'X', l.jagd_wechsel), ('N', 'Y', l.jagd_vrba)])
                  Row(mainAxisSize: MainAxisSize.min, children: [MTaste(taste, pad: pad), const SizedBox(width: 6), Text(wort, style: MSchrift.von(context).leise.copyWith(fontSize: 15))]),
              ],
            ),
          ),
      ],
    );
  }

  /// Beim Fuchs: die drei Kniffe und die nächste Ecke.
  Widget _bau(BuildContext context, double breite, double? hoch) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), gross = hoch != null && hoch > 560, fertig = _j.fuchsFertig || _unterwegs;
    final naechster = [for (final w in _j.wagen) _j.schritte(w, _j.fuchs)].reduce(math.min);
    Widget kniff(Kniff k, IconData bild, String name, String text) {
      final n = _j.vorrat[k] ?? 0, an = _kniff == k, geht = n > 0 && !fertig;
      return Semantics(
        button: true,
        toggled: an,
        enabled: geht,
        label: '$name, ${l.jagd_mal(n)}. $text',
        excludeSemantics: true,
        child: Opacity(
          opacity: n > 0 ? 1 : 0.4,
          child: MTipp(
            key: ValueKey('kniff-${k.name}'),
            onTap: !geht
                ? null
                : () {
                    Haptics.selection();
                    setState(() {
                      _kniff = an ? null : k;
                      if (_ziel != null && !_j.fuerFuchs(vollgas: _kniff == Kniff.vollgas).contains(_ziel!.id)) _ziel = null;
                    });
                  },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: gross ? 11 : 7),
              decoration: BoxDecoration(
                color: an ? f.akzent.withValues(alpha: 0.24) : f.flaeche.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(MMass.r14),
                border: Border.all(color: an ? f.akzentHell : f.linie, width: an ? 2 : 1),
              ),
              child: hoch == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(bild, size: 24, color: an ? f.akzentHell : f.papier),
                        Text(name, maxLines: 1, style: s.text.copyWith(fontSize: 14.5, height: 1.2, fontWeight: FontWeight.w700)),
                        Text(l.jagd_mal(n), style: s.leise.copyWith(fontSize: 13.5, height: 1.1)),
                      ],
                    )
                  : Row(
                      children: [
                        Icon(bild, size: gross ? 32 : 24, color: an ? f.akzentHell : f.papier),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: s.text.copyWith(fontSize: gross ? 20 : 16.5, height: 1.2, fontWeight: FontWeight.w700)),
                              if (gross) Text(text, style: s.leise.copyWith(fontSize: 16, height: 1.22)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(l.jagd_mal(n), style: s.marke.copyWith(fontSize: gross ? 17 : 14.5)),
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    final kniffe = [
      kniff(Kniff.fluestern, Icons.hearing_disabled_rounded, l.jagd_fluestern, l.jagd_fluestern_text),
      kniff(Kniff.vollgas, Icons.speed_rounded, l.jagd_vollgas, l.jagd_vollgas_text),
      kniff(Kniff.doppel, Icons.voicemail_rounded, l.jagd_doppel, l.jagd_doppel_text),
    ];
    final los = fertig
        ? _warten(context)
        : Knopfplatz(_haupt, MKnopf(key: const ValueKey('jagd-senden'), text: _ziel == null || _ziel!.id == _j.fuchs ? l.jagd_senden_hier : l.jagd_senden, icon: Icons.cell_tower_rounded, breit: true, onPressed: _senden));
    final gefahr = Text(l.jagd_naechster(naechster), style: s.text.copyWith(fontSize: gross ? 18 : 15.5, height: 1.25, color: naechster <= 2 ? f.signal : f.papier));
    final botschaft = Botschaft(stuecke: _stuecke, gesendet: _j.gesendet, titel: l.jagd_nachricht_du, gross: gross, alles: gross);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: hoch == null ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
      children: [
        _kopf(context, gross),
        SizedBox(height: hoch == null ? 4 : 10),
        botschaft,
        SizedBox(height: hoch == null ? 6 : 12),
        gefahr,
        SizedBox(height: hoch == null ? 8 : 12),
        if (hoch == null)
          Row(children: [for (final (i, k) in kniffe.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: k)]])
        else
          for (final k in kniffe) Padding(padding: const EdgeInsets.only(bottom: 8), child: k),
        SizedBox(height: hoch == null ? 8 : 10),
        los,
      ],
    );
  }
}
