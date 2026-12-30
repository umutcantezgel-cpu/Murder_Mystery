import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/fragestreifen.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'fragestreifen_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Die richtige Frage zusammenziehen und stellen ([FragestreifenSpiel]).
class Fragestreifen extends StatefulWidget {
  const Fragestreifen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Fragestreifen> createState() => _FragestreifenState();
}

class _FragestreifenState extends HandgriffZustand<Fragestreifen> {
  late final _spiel = FragestreifenSpiel(widget.szene);

  /// Für Tests.
  FragestreifenSpiel get spiel => _spiel;
  Frageplan get plan => _plan!;

  Frageplan? _plan;
  Size? _groesse;
  ui.Image? _raum;
  Mime? _wer;
  Color _kleid = const Color(0xFF9BB0C4);
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _amKnopf = false;

  late final _worte = [for (final s in _spiel.streifen) [for (final w in s.worte) w.text]];

  /// Wohin jeder Streifen will und wo er gerade ist, in ganzen Wörtern.
  late final _ziel = [..._spiel.steht], _lage = [for (final n in _spiel.steht) n.toDouble()];
  List<double> _grade = const [];
  int? _zieht;

  /// Welche Zeile die Pfeiltasten gerade ziehen, sonst null.
  int? _reihe;
  double _griff = 0, _anfang = 0, _tempo = 0, _rast = 0;

  double _nah = 0, _klirrt = 0, _sagt = 0, _gestellt = 0, _wach = 0, _ueber = 1;
  String _zuletzt = '';
  Haltung? _von, _letzte;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wer?.dispose();
    _raum?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  /// In der Bibliothek sitzt man auf der Bücherleiter, und statt der Katze hört eine Kerze zu.
  late final bool _leiter = widget.szene.text('ort') == 'leiter';

  static Color _farbe(String t, Color sonst) => t.length == 7 ? Color(0xFF000000 | (int.tryParse(t.substring(1), radix: 16) ?? 0)) : sonst;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Frageplan(frei, flaeche, _spiel.streifen.length), d = math.min(dichte, 2.0), aussehen = widget.szene['aussehen'];
    if (!_begonnen) _zeiger = p.fenster(0).center;
    final look = widget.leute?.call(widget.szene.text('wer'))?.look ?? (aussehen is Map ? LookDef.fromJson(aussehen.cast<String, dynamic>()) : const LookDef());
    _kleid = _farbe(look.coat, const Color(0xFF9BB0C4));
    _wer?.dispose();
    _wer = Mime(look, p.sitz(p.zahl.toDouble()).$2, einheit * d, haut: _farbe(look.skin, const Color(0xFFE0B89A)));
    _raum?.dispose();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Fragemaler.raum(c, p, leiter: _leiter);
    });
    _grade = [for (final (i, w) in _worte.indexed) Fragemaler.grad(w, p.fenster(i).width - 8, p.fenster(i).height)];
  }

  // ------------------------------------------------------------------- Finger

  int? _streifen(Offset p) {
    for (var i = 0; i < _worte.length; i++) {
      final f = _plan!.fenster(i);
      if (p.dy > f.top - 0.6 && p.dy < f.bottom + 0.6 && p.dx > (_plan!.hoch ? 0 : _plan!.buehne.right) && p.dx < f.right + 5) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _reihe = null;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    _amKnopf = (p - _plan!.knopf).distance < Frageplan.gross + 1.4;
    if (_amKnopf) return;
    _zieht = _streifen(p);
    if (_zieht case final i?) {
      _griff = p.dx;
      _anfang = _rast = _lage[i];
      _tempo = 0;
    }
  }

  @override
  void bewege(Offset p) {
    final dx = p.dx - _zeiger.dx;
    _zeiger = p;
    lebe();
    if (_zieht case final i? when gedrueckt) {
      _tempo = _tempo * 0.6 + dx * 0.4;
      _lage[i] = _anfang - (p.dx - _griff) / _plan!.fenster(i).width * 1.25;
      // Bei jedem Wort, das vorbeikommt, raschelt es.
      if ((_lage[i] - _rast).abs() > 0.5) {
        _rast = _lage[i].roundToDouble();
        Haptics.selection();
        Klang.instanz.spiele('blatt', laut: 0.3, tonhoehe: 1.3 + 0.08 * i, spuerbar: false);
      }
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final i = _zieht;
    _zieht = null;
    if (_amKnopf) {
      _amKnopf = false;
      if ((p - _plan!.knopf).distance < Frageplan.gross + 3) _hoere(_spiel.stelle());
      return;
    }
    if (i == null) return;
    if (kurz) {
      // Antippen schiebt um eins: links zurück, sonst weiter.
      final f = _plan!.fenster(i);
      _schieb(i, p.dx < f.left + f.width * 0.35 ? _ziel[i] - 1 : _ziel[i] + 1);
    } else {
      final weit = _lage[i] - _anfang, stoss = weit.abs() > 0.12 && weit.abs() < 0.5 ? weit.sign * 0.5 : 0.0;
      _schieb(i, (_lage[i] + stoss - (_tempo * 0.03).clamp(-0.4, 0.4)).round());
    }
  }

  @override
  void verwerfe() {
    _zieht = null;
    _amKnopf = false;
  }

  /// Hinauf und hinunter wählt den Streifen, links und rechts zieht ihn, die Eingabe fragt.
  bool _taste(KeyEvent e) {
    final k = e.logicalKey, druck = handgriffDruck.contains(k);
    if (!druck && !handgriffPfeile.contains(k)) return taste(e);
    if (e is KeyUpEvent || _spiel.geschafft) return true;
    if (!_begonnen) setState(() => _begonnen = true);
    final war = _reihe, n = _worte.length;
    _reihe ??= 0;
    if (druck) {
      if (e is KeyDownEvent) _hoere(_spiel.stelle());
    } else if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowDown) {
      if (war != null) _reihe = (war + (k == LogicalKeyboardKey.arrowDown ? 1 : -1)) % n;
      Haptics.selection();
    } else {
      _schieb(_reihe!, _ziel[_reihe!] + (k == LogicalKeyboardKey.arrowRight ? 1 : -1));
    }
    lebe();
    return true;
  }

  void _schieb(int i, int ziel) {
    final um = ziel - _ziel[i];
    _ziel[i] = ziel;
    _hoere(_spiel.zieh(i, um));
  }

  void _hoere(Frageding? was) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene, s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void antworte() {
      _gestellt = 1;
      _sagt = 1.2 + s.antwort.length * 0.045;
      klinge('stift', 0.5);
      melde(s.antwort, wer: w.text('wer'));
    }

    switch (was) {
      case Frageding.gezogen:
        Haptics.selection();
        klinge('zettel', 0.35, 1.2);
      case Frageding.gefragt:
        Haptics.light();
        _klirrt = math.max(_klirrt, 0.5);
        antworte();
      case Frageding.naeher:
        Haptics.medium();
        _klirrt = 1;
        klinge('regung_stoff', 0.5);
        klinge('eigen_schluessel', 0.5);
        antworte();
      case Frageding.weiter:
        Haptics.light();
        _klirrt = 0.8;
        klinge('regung_stoff', 0.35, 0.9);
        antworte();
      case Frageding.richtig:
        Haptics.heavy();
        _gestellt = 1;
        _klirrt = 0;
        klinge('stift', 0.5);
        klinge('regung_stoff', 0.5);
        zeigeEffekt(_plan!.knopf, funkeln: true);
        final t = w.text('stimmt');
        melde(t.isEmpty ? null : t);
        ruheTasten();
      case Frageding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, was = s.tipp();
    for (var i = 0; i < _ziel.length; i++) {
      final n = _worte[i].length;
      var um = (s.steht[i] - _ziel[i]) % n;
      if (um > n / 2) um -= n;
      _ziel[i] += um;
    }
    if (was == null) melde(L.of(context).handgriff_fragestreifen_tipp);
    _hoere(was);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  Haltung get _haltung {
    final was = _spiel.geschafft ? 'still' : (_sagt > 0 ? 'sagt' : 'wartet');
    if (was != _zuletzt) {
      _von = _zuletzt.isEmpty ? null : _letzte;
      _ueber = 0;
      _zuletzt = was;
    }
    final h = gibtAntwort(_wer!, zeit.value, was: was, stimmt: _spiel.nah / _spiel.streifen.length);
    return _letzte = _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig;
    if (s.schritt(dt) case final was?) _hoere(was);
    for (var i = 0; i < _lage.length; i++) {
      if (_zieht == i) continue;
      _lage[i] += (_ziel[i] - _lage[i]) * (1 - math.exp(-dt * 13));
      if ((_ziel[i] - _lage[i]).abs() < 0.002) _lage[i] = _ziel[i].toDouble();
    }
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    _nah = hin(_nah, s.nah.toDouble(), 4.5);
    final katze = [for (var i = 0; i < s.streifen.length; i++) s.wort(i).id].contains(_leiter ? 'kerze' : 'katze');
    _wach = hin(_wach, katze ? 1 : 0, 6);
    _klirrt = math.max(0, _klirrt - dt / 1.8);
    _sagt = math.max(0, _sagt - dt);
    _gestellt = math.max(0, _gestellt - dt * 3);
    _ueber = math.min(1, _ueber + dt / 0.26);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: s.geschafft ? '' : widget.szene.text('auftrag', l.handgriff_fragestreifen_auftrag),
      stand: '${s.nah} / ${s.streifen.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_schieben), HandgriffTaste.druck(l.handgriff_tasten_fragen)],
      meldungUnten: g.height > g.width * 0.9 ? null : Frageplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_fragestreifen_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('fragestreifen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('fragestreifen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _FragestreifenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, r = z._raum!;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(r, Rect.fromLTWH(0, 0, r.width.toDouble(), r.height.toDouble()), Offset.zero & (size / z.einheit), Paint()..filterQuality = FilterQuality.medium);
    c
      ..save()
      ..clipRect(p.buehne);
    final m = z._wer!, h = z._haltung;
    final (o, b) = p.sitz(z._nah);
    // Beim Näherrücken wippt sie einmal.
    final wippt = -1.6 * math.sin((z._nah % 1) * math.pi), oben = b / 100 * (m.masse.hoch + (m.masse.schulterY + 24 - 50) * m.masse.mass) + b * 0.16;
    m.male(c, Offset(o.dx - b / 2, o.dy - oben + wippt), b, h, davor: () => (z._leiter ? Fragemaler.kniehose : Fragemaler.schoss)(c, m, z._kleid, t, s.geschafft ? 0 : math.max(z._klirrt, 0.12 * (1 - s.nah / s.streifen.length))));
    c
      ..save()
      ..translate(p.buehne.left + p.buehne.width * (p.hoch ? 0.2 : 0.17), p.hoch ? p.buehne.bottom - 1.6 : p.g.height * 0.77)
      ..scale(p.hoch ? 1.05 : 0.95);
    (z._leiter ? Fragemaler.buecherkerze : Fragemaler.katze)(c, t, z._wach);
    c
      ..restore()
      ..restore();
    Fragemaler.blatt(c, p, z._worte, z._lage, z._grade, glimmt: s.glimmt, gewaehlt: s.geschafft ? null : z._reihe, t: t, gestellt: z._gestellt);
    if (!z._begonnen) maleTippRing(c, p.fenster(0).centerRight - const Offset(5, 0), t, r: 4);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
