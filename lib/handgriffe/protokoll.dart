import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/protokoll.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'protokoll_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein Protokoll auf der Schreibmaschine tippen ([ProtokollSpiel]).
class Protokolltippen extends StatefulWidget {
  const Protokolltippen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Protokolltippen> createState() => _ProtokollState();
}

class _Schlag {
  _Schlag(this.taste);
  final int taste;
  double t = 0;
}

class _ProtokollState extends HandgriffZustand<Protokolltippen> {
  late final _spiel = ProtokollSpiel(widget.szene);

  /// Für Tests.
  ProtokollSpiel get spiel => _spiel;
  Protokollplan get plan => _plan!;

  late final List<String> _kopf = Protokollsatz.umbruch(widget.szene.text('kopf'), ProtokollSpiel.spalten);

  /// Wie weit jede Zeile unter der ersten steht, in Zeilen: erst die des Kopfes, dann je Satz.
  late final List<List<double>> _hoehe = () {
    var y = _kopf.length + 0.7;
    return [
      for (final s in _spiel.saetze)
        () {
          final l = [for (var i = 0; i < s.zeilen.length; i++) y + i];
          y += s.zeilen.length + 0.35;
          return l;
        }(),
    ];
  }();

  Protokollplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum, _maschine, _wagen, _blatt;
  final _zettel = <int, ui.Image>{};
  final _papier = <int, ui.Image>{};

  /// Was von einem Satz schon fertig dasteht, einmal gezeichnet.
  final _steht = <int, ui.Picture>{};
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Wo das Blatt gerade hängt: so viele Zeichen neben der Mitte, so viele Zeilen hoch.
  double _seitlich = 0, _hoch = 0;
  double _karten = 1, _halter = 0, _wackel = 0, _stoss = 0, _anRand = 0, _gezogen = 0;
  int? _wackelt, _gedrueckt, _dran;
  final _schlaege = <_Schlag>[];
  final _tasten = <int, double>{};
  int _gesehen = 0, _satzGesehen = -1, _zeileGesehen = -1;
  (int, int) _klemmen = (13, 17);

  /// Wo die Zeigefinger sind und wie hoch, links und rechts.
  final _finger = [Offset.zero, Offset.zero], _hebt = [1.0, 1.0];
  final _griff = [13, 17];
  Offset? _vorher;

  /// Was zu tun war, als der Finger kam. Der Anschlag, der etwas verhakt, löst es beim Loslassen nicht gleich wieder.
  int _beimDruck = 0;
  double _ratsch = 0;

  late final LookDef _look = widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef();
  late final _haut = _farbe(_look.skin, const Color(0xFFE6BFA6)), _aermel = _farbe(_look.coat, const Color(0xFF3F6FB0));

  static Color _farbe(String t, Color sonst) => t.length == 7 ? Color(0xFF000000 | (int.tryParse(t.substring(1), radix: 16) ?? 0)) : sonst;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_raum, ?_maschine, ?_wagen, ?_blatt, ..._zettel.values, ..._papier.values]) {
      b.dispose();
    }
    for (final b in _steht.values) {
      b.dispose();
    }
    _raum = _maschine = _wagen = _blatt = null;
    _zettel.clear();
    _papier.clear();
    _steht.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  /// So viel Rand bleibt auf dem Blatt über dem Kopf, in Zeilen, und so hoch ist es.
  static const _oben = 1.9;
  double get _blatthoehe => (_hoehe.last.last + _oben + 1.4) * _plan!.zeile;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Protokollplan(frei, flaeche, _spiel.saetze.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.ort(0);
    _wegDamit();
    ui.Image bild(void Function(Canvas c, Protokollplan p) male) => rastere(pixel * d, (c) {
      c.scale(einheit * d);
      male(c, p);
    });
    _raum = bild(Protokollmaler.raum);
    _maschine = bild(Protokollmaler.maschine);
    final m = einheit * d;
    _wagen = rastere(_wagenmass * m, (c) {
      c
        ..scale(m)
        ..translate(_wagenmass.width / 2, 8 * p.k);
      Protokollmaler.wagen(c, p);
    });
    final b = Size(p.blattbreite + 3, _blatthoehe + 2);
    _blatt = rastere(b * m, (c) {
      c
        ..scale(m)
        ..translate(b.width / 2, 1);
      Protokollmaler.blatt(c, p, _blatthoehe);
    });
    _seitlich = _sollSeitlich;
    _hoch = _sollHoch;
    for (final i in const [0, 1]) {
      _finger[i] = p.taste(_griff[i]);
    }
  }

  Size get _wagenmass => Size(_plan!.blattbreite + 20 * _plan!.k, 16 * _plan!.k);

  ui.Image _karte(int i) => _zettel[i] ??= () {
    final g = _plan!.karte, m = einheit * _dichte * 1.05;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Protokollmaler.zettel(c, g, i);
      Protokollmaler.satz(c, g, _spiel.saetze[i].text);
    });
  }();

  /// Derselbe Zettel, groß und noch ohne Schrift, wie er am Halter steckt.
  ui.Image _halterbild(int i) => _papier[i] ??= () {
    final g = _plan!.halter.size, m = einheit * _dichte;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Protokollmaler.zettel(c, g, i);
    });
  }();

  double get _sollSeitlich => _spiel.laeuft ? ProtokollSpiel.spalten / 2 - _spiel.wagen : 0;
  double get _sollHoch {
    final s = _spiel;
    if (s.laeuft) {
      final y = _hoehe[s.nummer][s.zeile];
      // Beim Zurückschieben dreht sich die Walze eine Zeile weiter.
      return s.amRand ? y + 1 - (s.wagen / math.max(1, s.text.length)).clamp(0.0, 1.0) : y;
    }
    return s.nummer == 0 ? _kopf.length - 0.4 : _hoehe[s.nummer - 1].last + 0.3;
  }

  // ------------------------------------------------------------------- Finger

  int? _zettelBei(Offset p) {
    final g = _plan!.feld;
    for (final (platz, i) in _spiel.stapel.indexed) {
      final d = p - _plan!.ort(platz);
      if (i >= _spiel.nummer && d.dx.abs() < g.width / 2 && d.dy.abs() < g.height / 2) return i;
    }
    return null;
  }

  /// Mehrere Finger zugleich: Beim Tippen zählt jeder sofort, auch wenn der andere noch liegt.
  void _aufTaste(PointerDownEvent e) {
    if (!_spiel.tippt) return;
    final p = e.localPosition / einheit;
    if (p.dx < _plan!.platz.left) return;
    _schlage(p.dx < _plan!.x ? -1 : 1);
  }

  void _schlage(int hand, {int? taste}) {
    lebe();
    final h = hand == 0 ? _spiel.naechste : hand, war = _spiel.zeichen;
    if (taste != null && taste < 32) _griff[h < 0 ? 0 : 1] = taste;
    final was = _spiel.schlag(hand, echt: taste != null);
    if (was == Tippding.klemmt) {
      // Der eine Hebel kommt von links, der andere von rechts, sonst sähe man nur einen.
      final z = _spiel.text, a = Protokollplan.nummer(z[math.max(0, war - 1)]) % 32, b = Protokollplan.nummer(z[math.min(war, z.length - 1)]) % 32;
      _klemmen = (Protokollplan.hand(a) < 0 ? a : (Protokollplan.hand(b) < 0 ? b : 12), Protokollplan.hand(b) > 0 ? b : (Protokollplan.hand(a) > 0 ? a : 19));
      _gezogen = 0;
    }
    _hoere(was);
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _vorher = p;
    _gezogen = 0;
    _beimDruck = _auftragsart;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (!_spiel.laeuft) {
      _gedrueckt = _karten > 0.7 ? _zettelBei(p) : null;
    } else if (_spiel.wartetPunkt) {
      _spiel.holAus();
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (!gedrueckt || _vorher == null) return;
    final d = p - _vorher!, s = _spiel;
    _vorher = p;
    if (s.amRand && d.dx > 0) {
      _hoere(s.schiebe(d.dx / _plan!.cw * 1.6));
    } else if (s.klemmt > 0) {
      _gezogen += math.max(0, d.dy);
      if (_gezogen > 5) _hoere(s.loese(2));
    } else if (s.trocken) {
      final o = _plan!.spule, a = p - d - o, b = p - o;
      if (a.distance < 1 || b.distance < 1) return;
      var w = b.direction - a.direction;
      if (w > math.pi) w -= math.pi * 2;
      if (w < -math.pi) w += math.pi * 2;
      _hoere(s.drehe(w));
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final g = _gedrueckt, s = _spiel;
    _gedrueckt = null;
    _vorher = null;
    lebe();
    if (s.haelt) return _hoere(s.schlagZu());
    if (g != null) {
      if (_zettelBei(p) == g) _nimm(g);
      return;
    }
    if (!kurz || !s.laeuft || p.dx < _plan!.platz.left || _beimDruck != _auftragsart) return;
    if (s.klemmt > 0) return _hoere(s.loese());
    if (s.trocken) return _hoere(s.drehe(1.2));
    if (s.amRand) {
      // Auf die Tasten gedrückt, obwohl die Zeile voll ist: Das schlägt nur auf den Rand. Oben geht der Wagen zurück.
      if (p.dy > _plan!.walze + 21 * _plan!.k) {
        if (_anRand > 0.4) _hoere(s.schlag(p.dx < _plan!.x ? -1 : 1));
      } else {
        s.hebel();
      }
    }
  }

  @override
  void verwerfe() {
    _gedrueckt = null;
    _vorher = null;
    if (_spiel.haelt) _hoere(_spiel.schlagZu());
  }

  /// Auf einer richtigen Tastatur darf man wirklich tippen. Mit Pfeilen und einer einzigen Taste geht es auch.
  bool _taste(KeyEvent e) {
    final s = _spiel, k = e.logicalKey, druck = handgriffDruck.contains(k);
    if (!s.laeuft || k == LogicalKeyboardKey.escape) return verarbeiteTaste(e);
    final links = k == LogicalKeyboardKey.arrowLeft, rechts = k == LogicalKeyboardKey.arrowRight, runter = k == LogicalKeyboardKey.arrowDown, pfeil = links || rechts || runter || k == LogicalKeyboardKey.arrowUp;
    final z = e.character ?? '', buchstabe = !druck && !pfeil && z.length == 1 && z.trim().isNotEmpty;
    if (!druck && !pfeil && !buchstabe) return e is KeyUpEvent && s.haelt ? _los() : verarbeiteTaste(e);
    if (e is KeyUpEvent) return s.haelt ? _los() : true;
    if (e is! KeyDownEvent) return true;
    lebe();
    if (s.klemmt > 0) {
      _hoere(s.loese(runter ? 2 : 1));
    } else if (s.trocken) {
      _hoere(s.drehe(1.2));
    } else if (s.amRand) {
      buchstabe ? _hoere(s.schlag(0)) : s.hebel();
    } else if (s.wartetPunkt) {
      s.holAus();
    } else {
      final t = buchstabe ? Protokollplan.nummer(z) : null;
      _schlage(links ? -1 : (rechts ? 1 : (t == null ? 0 : Protokollplan.hand(t))), taste: t);
    }
    return true;
  }

  bool _los() {
    _hoere(_spiel.schlagZu());
    return true;
  }

  void _nimm(int i) {
    final was = _spiel.nimm(i);
    if (was == Tippding.frueh) {
      _wackelt = i;
      _wackel = 1;
      Haptics.medium();
      Klang.instanz.spiele('regung_stoff', laut: 0.5);
      final t = _spiel.saetze[i].frueh;
      return _sagt(t.isEmpty ? L.of(context).handgriff_protokoll_frueh : t);
    }
    _hoere(was);
  }

  /// Das sagt, wem die Maschine gehört.
  void _sagt(String t) => melde(t, wer: widget.szene.text('wer'));

  void _hoere(Tippding? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Tippding.frueh:
        break;
      case Tippding.beginnt:
        Haptics.selection();
        _begonnen = true;
        _dran = s.nummer;
        _halter = 0;
        klinge('zettel', 0.6);
        if (s.nummer > 0) klinge('rasten', 0.5);
        melde(null);
      case Tippding.tippt:
        Haptics.selection();
        klinge('tippen', 0.6);
        return;
      case Tippding.klingelt:
        klinge('tisch_glocke', 0.7);
        return;
      case Tippding.rand:
        Haptics.medium();
        klinge('regung_taste', 0.7, 0.8);
        _stoss = 0.25;
        if (s.ueber % 3 == 1) _sagt(w.text('rand', l.handgriff_protokoll_wagen));
      case Tippding.schiebt:
        if (_ratsch > 0) return;
        _ratsch = 0.07;
        klinge('rasten', 0.45, 0.9 + 0.3 * (1 - s.wagen / ProtokollSpiel.spalten));
        return;
      case Tippding.zurueck:
        Haptics.light();
        klinge('riegel', 0.55);
      case Tippding.klemmt:
        Haptics.medium();
        klinge('scheppern', 0.3, 1.3);
        if (s.verhakt % 3 == 1) _sagt(w.text('klemmt', l.handgriff_protokoll_klemmt));
      case Tippding.haengt:
        klinge('regung_taste', 0.4, 0.7);
        return;
      case Tippding.loest:
        Haptics.selection();
        klinge('feder', 0.4, 1.2);
      case Tippding.frei:
        Haptics.light();
        klinge('feder', 0.6);
      case Tippding.trocken:
        klinge('regung_taste', 0.4, 0.7);
        _sagt(w.text('trocken', l.handgriff_protokoll_band));
      case Tippding.dreht:
        if (_ratsch > 0) return;
        _ratsch = 0.12;
        klinge('spule', 0.4);
        return;
      case Tippding.voll:
        Haptics.light();
        klinge('riegel', 0.5, 1.2);
        zeigeEffekt(_plan!.spule, funkeln: true);
        melde(null);
      case Tippding.satz:
        Haptics.light();
        klinge('tisch_glocke', 0.35, 1.3);
        final t = s.saetze[s.nummer - 1].gut;
        t.isEmpty ? melde(null) : _sagt(t);
        if (zeigerSichtbar && !s.alleDa) _zeiger = _plan!.ort(s.stapel.indexWhere((i) => i >= s.nummer));
      case Tippding.punkt:
        klinge('ticken', 0.6);
      case Tippding.zart:
        klinge('regung_taste', 0.35, 1.2);
        _sagt(w.text('zart', l.handgriff_protokoll_zart));
      case Tippding.fertig:
        // Diesen Punkt hört man bis zum Komposthaufen.
        Haptics.heavy();
        klinge('stempel', 1);
        klinge('scheppern', 0.35);
        k.spiele('tisch_glocke', laut: 0.5, nach: const Duration(milliseconds: 500), spuerbar: false);
        _stoss = 1;
        _tasten[30] = 0.4;
        final t = s.saetze.last.gut;
        t.isEmpty ? melde(null) : _sagt(t);
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), da = _spiel.glimmtSatz != null || _spiel.laeuft, was = _spiel.tipp();
    melde(da ? l.handgriff_protokoll_tipp_selbst : l.handgriff_protokoll_tipp_satz);
    _hoere(was);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final vorher = _auftragsart;
    double zu(double ist, double soll, double wie) => ist + (soll - ist) * (1 - math.exp(-dt * wie));
    _hoere(s.schritt(dt));
    _ratsch = math.max(0, _ratsch - dt);
    _wackel = math.max(0, _wackel - dt * 2.2);
    _stoss = math.max(0, _stoss - dt * 2);
    _anRand = s.amRand ? _anRand + dt : 0;
    _karten = zu(_karten, s.laeuft || s.alleDa ? 0 : 1, 9);
    _halter = s.laeuft ? math.min(1, _halter + dt / 0.3) : math.max(0, _halter - dt / 0.25);
    if (!s.laeuft && _halter == 0) _dran = null;

    // Neue Buchstaben: Jeder kommt mit seinem Hebel.
    if (s.laeuft && (s.nummer != _satzGesehen || s.zeile != _zeileGesehen)) {
      _satzGesehen = s.nummer;
      _zeileGesehen = s.zeile;
      _gesehen = 0;
    }
    if (s.laeuft) {
      for (final n = s.da.floor(); _gesehen < n; _gesehen++) {
        final t = Protokollplan.nummer(s.text[_gesehen]), h = Protokollplan.hand(t);
        if (t < 32) _schlaege.add(_Schlag(t));
        _tasten[t] = 0.11;
        if (h == s.seite && t < 32) _griff[h < 0 ? 0 : 1] = t;
      }
    }
    for (final x in _schlaege) {
      x.t += dt / 0.11;
    }
    _schlaege.removeWhere((x) => x.t >= 1);
    _tasten.updateAll((_, r) => r - dt);
    _tasten.removeWhere((_, r) => r <= 0);

    _seitlich = zu(_seitlich, _sollSeitlich, s.laeuft ? (_halter < 1 ? 14 : 60) : 7);
    _hoch = zu(_hoch, _sollHoch, 14);

    var unruhig = false;
    for (final i in const [0, 1]) {
      final h = i == 0 ? -1 : 1, schlaegt = s.laeuft && s.da < s.zeichen && s.seite == h;
      var soll = p.taste(schlaegt || s.laeuft ? _griff[i] : const [13, 17][i]), hoch = schlaegt ? 0.0 : 1.0;
      if (i == 0 && s.amRand) {
        soll = _hebelspitze;
        hoch = 0;
      } else if (i == 0 && s.trocken) {
        soll = p.spule + Offset(math.cos(s.spule), math.sin(s.spule)) * 2.6 * p.k;
        hoch = 0;
      } else if (i == 1 && (s.wartetPunkt || s.geschafft)) {
        soll = p.taste(30);
        hoch = s.geschafft ? 0 : 1 + 4.5 * Curves.easeOut.transform(s.kraft);
      }
      final weg = (soll - _finger[i]).distance;
      _finger[i] = Offset(zu(_finger[i].dx, soll.dx, schlaegt ? 55 : 16), zu(_finger[i].dy, soll.dy, schlaegt ? 55 : 16));
      _hebt[i] = zu(_hebt[i], hoch, schlaegt || s.geschafft ? 60 : 18);
      unruhig = unruhig || weg > 0.05 || (hoch - _hebt[i]).abs() > 0.02;
    }
    if (vorher != _auftragsart) setState(() {});
    return unruhig ||
        s.laeuft ||
        s.geschafft && s.seit < ProtokollSpiel.schluss + 1 ||
        s.glimmtSatz != null ||
        _wackel > 0 ||
        _stoss > 0 ||
        _schlaege.isNotEmpty ||
        _tasten.isNotEmpty ||
        _halter > 0 ||
        (_karten - (s.alleDa ? 0 : 1)).abs() > 0.004 ||
        (_seitlich - _sollSeitlich).abs() > 0.02 ||
        (_hoch - _sollHoch).abs() > 0.01;
  }

  /// Wo der letzte Punkt sitzt.
  Offset get _loch {
    final p = _plan!, z = _spiel.saetze.last.zeilen.last;
    return Offset(p.x + (_seitlich + z.length - 0.5 - ProtokollSpiel.spalten / 2) * p.cw, p.punkt.dy + (_hoehe.last.last + 0.22 - _hoch) * p.zeile);
  }

  /// Wo die linke Hand den Wagen anfasst.
  Offset get _hebelspitze {
    final p = _plan!, x = p.x + _seitlich * p.cw - p.blattbreite / 2 - 1;
    return Offset(math.max(x, p.platz.left + 5 * p.k), p.walze - 4.6 * p.k);
  }

  /// Was gerade zu tun ist.
  int get _auftragsart {
    final s = _spiel;
    if (!s.laeuft) return s.fertig ? 7 : (s.geschafft ? 6 : 0);
    return s.klemmt > 0 ? 1 : (s.trocken ? 2 : (s.amRand ? 3 : (s.wartetPunkt ? 4 : 5)));
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: switch (_auftragsart) {
        1 => l.handgriff_protokoll_klemmt,
        2 => l.handgriff_protokoll_band,
        3 => l.handgriff_protokoll_wagen,
        4 => l.handgriff_protokoll_punkt,
        5 => l.handgriff_protokoll_tippe,
        6 || 7 => '',
        _ => widget.szene.text('auftrag', l.handgriff_protokoll_auftrag),
      },
      stand: '${s.nummer} / ${s.saetze.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft || s.selbst ? null : _tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_tippen, taste: 'A–Z', pad: 'A')],
      meldungUnten: g.height > g.width * 0.9 ? null : Protokollplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_protokoll_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('protokoll-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: Listener(onPointerDown: _aufTaste, child: spielflaeche(flaechenKey: const Key('protokoll-flaeche'), maler: () => _Maler(this))),
    );
  }

  /// Zeichnet [zeile] eines Satzes, so weit sie dasteht. Null ist die Mitte des Blatts in der ersten Zeile.
  void _maleZeile(Canvas c, int satz, int zeile, int bis) {
    final p = _plan!, t = _spiel.saetze[satz].zeilen[zeile], ink = _spiel.tinte[satz][zeile], y = _hoehe[satz][zeile] * p.zeile;
    for (var i = 0; i < math.min(bis, t.length); i++) {
      if (t[i] != ' ' && ink[i] > 0) Protokollmaler.buchstabe(c, t[i], Offset((i + 0.5 - ProtokollSpiel.spalten / 2) * p.cw, y), p.cw, ink[i], satz * 97 + zeile * 41 + i);
    }
  }

  ui.Picture _satzbild(int i) => _steht[i] ??= () {
    final r = ui.PictureRecorder(), c = Canvas(r);
    if (i < 0) {
      for (final (y, t) in _kopf.indexed) {
        for (var k = 0; k < t.length; k++) {
          Protokollmaler.buchstabe(c, t[k], Offset((k + 0.5 - ProtokollSpiel.spalten / 2) * _plan!.cw, y * _plan!.zeile), _plan!.cw, 0.8, y * 31 + k);
        }
        c.drawLine(Offset(-ProtokollSpiel.spalten / 2 * _plan!.cw, (y + 0.42) * _plan!.zeile), Offset((t.length - ProtokollSpiel.spalten / 2) * _plan!.cw, (y + 0.42) * _plan!.zeile), Paint()..strokeWidth = 0.16..color = const Color(0xAA222028));
      }
    } else {
      for (var z = 0; z < _spiel.saetze[i].zeilen.length; z++) {
        _maleZeile(c, i, z, 999);
      }
    }
    return r.endRecording();
  }();
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ProtokollState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, k = p.k, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    void bild(ui.Image b, Rect r) => c.drawImageRect(b, voll(b), r, fein);
    final puls = 0.75 + 0.25 * math.sin(t * 6);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    if (s.geschafft) {
      // Einmal ganz nah an den letzten Punkt heran.
      final u = Curves.easeInOut.transform(((s.seit - 0.25) / 0.7).clamp(0.0, 1.0)) * (1 - Curves.easeInOut.transform(((s.seit - 2.3) / 0.7).clamp(0.0, 1.0))), m = 1 + 2.6 * u, o = z._loch, ziel = Offset.lerp(o, Offset(p.platz.center.dx, p.walze * 0.82), u)!;
      bild(z._raum!, ganz);
      c
        ..clipRect(p.hoch ? ganz : p.platz.inflate(4).intersect(Rect.fromLTRB(p.platz.left, 0, p.g.width, p.g.height)))
        ..translate(ziel.dx, ziel.dy)
        ..scale(m)
        ..translate(-o.dx, -o.dy);
    }
    bild(z._raum!, ganz);
    if (z._stoss > 0) c.translate(math.sin(t * 90) * z._stoss * z._stoss * 1.1 * k, math.cos(t * 77) * z._stoss * z._stoss * 1.4 * k);

    // Das Blatt mit allem, was dasteht. Es hängt an der Walze und wandert mit dem Wagen.
    final mx = p.x + z._seitlich * p.cw, oben = p.punkt.dy - (z._hoch + _ProtokollState._oben) * p.zeile;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(p.platz.left, p.kante, p.g.width + 2, p.walze + 1.2 * k));
    bild(z._blatt!, Rect.fromLTWH(mx - p.blattbreite / 2 - 1.5, oben - 1, p.blattbreite + 3, z._blatthoehe + 2));
    c
      ..save()
      ..translate(mx, p.punkt.dy - z._hoch * p.zeile)
      ..drawPicture(z._satzbild(-1));
    for (var i = 0; i < s.nummer; i++) {
      c.drawPicture(z._satzbild(i));
    }
    if (s.laeuft) {
      for (var i = 0; i <= s.zeile; i++) {
        z._maleZeile(c, s.nummer, i, i < s.zeile || s.amRand ? 999 : s.da.floor());
      }
    }
    if (s.geschafft) {
      Protokollmaler.loch(c, z._loch - Offset(mx, p.punkt.dy - z._hoch * p.zeile), p.cw, s.seit);
    }
    c.restore();
    if (oben < p.kante) Protokollmaler.biegung(c, Rect.fromLTWH(mx - p.blattbreite / 2, p.kante, p.blattbreite, 4.5 * k));
    c
      ..restore()
      ..save()
      ..clipRect(Rect.fromLTRB(p.platz.left, -2, p.g.width + 2, p.g.height));
    bild(z._wagen!, Rect.fromLTWH(mx - z._wagenmass.width / 2, p.punkt.dy - 8 * k, z._wagenmass.width, z._wagenmass.height));
    c.restore();

    bild(z._maschine!, ganz);
    Protokollmaler.spule(c, p.spule, k, s.spule, s.band, glimmt: s.trocken ? puls : 0);
    Protokollmaler.spule(c, Offset(2 * p.x - p.spule.dx, p.spule.dy), k, s.spule * 0.7 - 0.4, 1 - s.band * 0.6);
    for (final x in z._tasten.keys) {
      Protokollmaler.taste(c, p, x, true);
    }
    if (s.wartetPunkt) Protokollmaler.taste(c, p, 30, false, glimmt: puls);
    for (final x in z._schlaege) {
      Protokollmaler.hebel(c, p, x.taste, math.sin(x.t * math.pi));
    }
    if (s.klemmt > 0) {
      final w = math.sin(t * 34) * 0.18;
      if (s.klemmt > 1) Protokollmaler.hebel(c, p, z._klemmen.$2, 1, fest: 1, zittert: w);
      Protokollmaler.hebel(c, p, z._klemmen.$1, 1, fest: -1, zittert: -w);
      _pfeil(c, Offset(p.x + 8 * k, p.walze + 3 * k + 2 * k * ((t * 1.4) % 1)), Offset(0, 9 * k), k, puls);
    }

    // Swantjes Hände, die linke und die rechte.
    if (z._karten < 0.98) {
      final weg = Offset(0, 40 * k * z._karten);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(p.platz.left, -2, p.g.width + 2, p.g.height));
      for (final (i, d) in const [(0, -1), (1, 1)]) {
        Protokollmaler.hand(c, p, d, z._finger[i] + weg, z._haut, z._aermel, hoch: z._hebt[i], gross: i == 1 && s.haelt ? 1 + 0.12 * s.kraft : 1);
      }
      c.restore();
    }
    if (s.amRand && z._anRand > 0.25) _pfeil(c, Offset(p.x - 9 * k + 5 * k * ((t * 1.1) % 1), p.walze - 9 * k), Offset(15 * k, 0), k * 1.3, puls);
    if (s.haelt || s.wartetPunkt) {
      final o = p.taste(30) + Offset(0, -1 * k);
      c.drawArc(Rect.fromCircle(center: o, radius: 5.4 * k), -math.pi / 2, math.pi * 2 * s.kraft, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.1 * k
        ..color = s.kraft >= ProtokollSpiel.fest ? const Color(0xFFFFD682) : const Color(0xCCFFFFFF));
    }

    // Die Zettel. Der, der dran ist, steckt am Halter.
    if (z._karten > 0.004) {
      final weg = (1 - z._karten) * (p.zettel.height + 14);
      c
        ..save()
        ..clipRect(p.hoch ? Rect.fromLTRB(-2, p.zettel.top - 2, p.g.width + 2, p.g.height + 2) : Rect.fromLTRB(-2, -2, p.platz.left, p.g.height + 2));
      if (p.hoch) c.drawRect(Rect.fromLTRB(-2, p.zettel.top - 2, p.g.width + 2, p.g.height + 2), Paint()..color = Color.fromRGBO(12, 8, 6, 0.5 * z._karten));
      for (final (platz, i) in s.stapel.indexed) {
        if (i >= s.nummer && i != z._dran) _zettel(c, p, platz, i, t, weg);
      }
      c.restore();
    }
    if (z._dran case final i? when z._halter > 0) {
      final u = Curves.easeOutCubic.transform(z._halter), h = p.halter, von = p.ort(s.stapel.indexOf(i)), o = Offset.lerp(von, h.center, u)!, m = ui.lerpDouble(p.karte.width / h.width, 1, u)!, b = z._halterbild(i);
      final x = s.laeuft && s.nummer == i, da = x ? s.geschrieben : s.saetze[i].text.length;
      c
        ..save()
        ..translate(o.dx, o.dy - (x ? 0 : (1 - z._halter) * (p.hoch ? 20 : 0)))
        ..scale(m)
        ..drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: h.width + 2, height: h.height + 2), fein);
      Protokollmaler.satz(c, h.size, s.saetze[i].text, gross: 3.2, bis: math.min(da, s.saetze[i].text.length), dran: ProtokollSpiel.happen + 1);
      c.restore();
    }
    if (z.zeigerSichtbar && !s.laeuft && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _pfeil(Canvas c, Offset von, Offset d, double k, double a) {
    final f = Color.fromRGBO(140, 240, 155, a), e = von + d;
    c.drawLine(von, e, Paint()
      ..strokeWidth = 1.1 * k
      ..strokeCap = StrokeCap.round
      ..color = f);
    Protokollmaler.pfeilspitze(c, e, d.direction, k * 1.3, f);
  }

  void _zettel(Canvas c, Protokollplan p, int platz, int i, double t, double weg) {
    final b = z._karte(i), g = Size(p.karte.width + 2, p.karte.height + 2), an = z._gedrueckt == i || z.zeigerSichtbar && z._zettelBei(z._zeiger) == i, o = p.ort(platz);
    c
      ..save()
      ..translate(o.dx + (z._wackelt == i ? math.sin(t * 40) * z._wackel * 0.9 : 0), o.dy + weg - (an ? 0.5 : 0))
      ..rotate(((platz * 37) % 11 - 5) * 0.004);
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()..filterQuality = FilterQuality.medium);
    if (an || z._spiel.glimmtSatz == i) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.karte.width + 0.4, height: p.karte.height + 0.4), const Radius.circular(0.6)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = Color.fromRGBO(140, 240, 155, an ? 0.8 : 0.55 + 0.45 * math.sin(t * 6)));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
