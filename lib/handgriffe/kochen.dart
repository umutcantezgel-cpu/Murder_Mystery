import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kochstelle.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'kochen_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Kochen von Hand, nach einem Rezept, das jemand nur ungefähr verrät ([KochSpiel]).
class Kochen extends StatefulWidget {
  const Kochen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kochen> createState() => _KochenState();
}

/// Wo ein Ding gerade ist. Es will immer irgendwohin.
class _Ding {
  _Ding(this.schritt, this.ort);

  final Kochschritt schritt;
  Offset ort;
  double dreh = 0, gross = 0.92, wackelt = 0;

  /// Abgelehnt: Es geht zurück, bis es wieder losgelassen wird.
  bool gefragt = false, verbraucht = false;
}

/// Etwas, das fällt.
class _Korn {
  _Korn(this.ort, this.tempo, this.bis, this.gross, this.farbe);

  Offset ort, tempo;
  final double bis, gross;
  final Color farbe;
}

class _KochenState extends HandgriffZustand<Kochen> {
  late final _spiel = KochSpiel(widget.szene);

  /// Für Tests.
  KochSpiel get spiel => _spiel;
  Kochplan get plan => _plan;
  final _inhalt = Topfinhalt();
  late Kochplan _plan;
  late final _dinge = [for (final s in _spiel.dinge) _Ding(s, Offset.zero)];
  ui.Image? _tisch;
  final _blaetter = <String, ui.Image>{};
  Size? _groesse;
  double _dichte = 1, _um = 0, _naechster = 0;
  bool _begonnen = false, _ende = false, _ruehrt = false;
  Offset _maus = Offset.zero, _letzte = Offset.zero, _zug = Offset.zero;

  /// Was man hält, und was nach einem Antippen von allein geht.
  _Ding? _haelt, _auto;
  final _koerner = <_Korn>[];

  /// Das Brett kommt und geht. [_schnitt] ist, was darauf liegt.
  Kochschritt? _schnitt;
  double _brett = 0, _kippt = -1, _hoch = 0, _messerUm = -9;
  bool _geschnitten = false;

  /// Die Platte über dem Feuer, und wann welcher Fladen kam.
  double _platte = -1, _haufen = 0, _nass = 0;
  final _fladen = <({Offset von, int platz, double seit})>[];

  /// Wann der Deckel darauf kam, und die Reihe der Bemerkungen.
  double _zu = -1, _strahl = 0;
  final _reihe = <String, int>{};
  Offset _loeffel = const Offset(9, 2);
  String _klang = '';
  double _gepresst = -1;

  /// Wie glatt es im letzten Bild war, bevor etwas dazukam.
  double _vorher = 1;

  String get _ort => widget.szene.text('ort', 'kueche');
  /// Unter dem Topf brennt Gas, Glut oder ein Petroleumkocher.
  bool get _glut => _ort == 'zelt' || _ort == 'grabung';
  bool get _teig => widget.szene.text('gefaess') == 'schuessel';
  bool get _aufBrett => _schnitt != null && _kippt < 0;
  Kochschritt? get _former => _spiel.schritte.where((s) => s.tat == Kochtat.formen).firstOrNull;
  Kochschritt? get _deckel => _spiel.schritte.where((s) => s.tat == Kochtat.deckel).firstOrNull;
  bool get _tuch => _deckel?.id == 'tuch';

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _raeumeAuf();
    _spiel.dispose();
    super.dispose();
  }

  void _raeumeAuf() {
    _tisch?.dispose();
    for (final b in _blaetter.values) {
      b.dispose();
    }
    _blaetter.clear();
  }

  @override
  bool get springt => false;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Kochplan(frei, flaeche, _dinge.length);
    _maus = _plan.topf;
    _dichte = math.min(dichte, 2);
    for (final (i, d) in _dinge.indexed) {
      d.ort = _plan.platz(i);
    }
    _raeumeAuf();
    _tisch = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Kochbild.tisch(c, flaeche, _plan, _ort, _spiel.dinge);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  ui.Image _blatt(String name, Rect r, void Function(Canvas c) male) => _blaetter[name] ??= () {
    final s = _plan.m * einheit * _dichte * 1.05;
    return rastere(r.size * s, (c) {
      c
        ..scale(s)
        ..translate(-r.left, -r.top);
      male(c);
    });
  }();

  // ------------------------------------------------------------------ Hände

  void _beginne() {
    if (_begonnen) return;
    setState(() => _begonnen = true);
    final t = widget.szene.text('anfang');
    if (t.isNotEmpty) melde(t);
  }

  void _sage(String was, String sonst) {
    final l = [for (final r in widget.szene.liste('rufe')) if (r.text('id') == was) r.text('text')];
    if (l.isEmpty) return sonst.isEmpty ? null : melde(sonst);
    final n = _reihe[was] ?? 0;
    _reihe[was] = n + 1;
    melde(l[n % l.length]);
  }

  bool _ueberTopf(Offset p) => _plan.imTopf(p).distance < 1.45;

  _Ding? _bei(Offset p) {
    final luft = math.max(8.2 * _plan.m, rand);
    _Ding? nah;
    for (final d in _dinge) {
      if (d.verbraucht || d.schritt.erledigt || d.schritt.menge >= 1) continue;
      final w = (d.ort - p).distance;
      if (w < luft && (nah == null || w < (nah.ort - p).distance)) nah = d;
    }
    return nah;
  }

  @override
  void druecke(Offset p) {
    _maus = _letzte = p;
    _zug = Offset.zero;
    _ruehrt = false;
    lebe();
    if (_spiel.geschafft || _auto != null) return;
    if (_aufBrett) return;
    if (_spiel.wartet != null) {
      if (_ueberTopf(p)) _melde(_spiel.schaue(), _spiel.wartet);
      return;
    }
    if (_ueberTopf(p) && (_spiel.offen > 0 || _platte >= 0)) {
      _beginne();
      _ruehrt = _spiel.offen > 0;
      return;
    }
    final d = _bei(p);
    if (d == null) return;
    _beginne();
    d.gefragt = false;
    _haelt = d;
    Haptics.light();
    Klang.instanz.spiele('regung_geschirr', laut: 0.25);
  }

  @override
  void bewege(Offset p) {
    final d = p - _letzte, dt = math.max(zeit.value - _um, 1 / 60);
    _maus = p;
    if (!gedrueckt) return;
    _letzte = p;
    _um = zeit.value;
    if (_aufBrett) {
      // Jeder Zug nach unten ist ein Schnitt.
      _zug = d.dy > 0 ? _zug + d : Offset.zero;
      if (_zug.dy > 7 * _plan.m) {
        _zug = Offset(0, -math.max(9.0, 0) * _plan.m);
        _schneide();
      }
      return;
    }
    if (_ruehrt) {
      if (_spiel.knetet) {
        _zug += d;
        if (_zug.distance > 11 * _plan.m) {
          _knete(_zug.direction, 1, dt);
          _zug = Offset.zero;
        }
        return;
      }
      final a = _plan.imTopf(p - d), b = _plan.imTopf(p);
      if (b.distance < 0.12 || a.distance < 0.12) return;
      var w = b.direction - a.direction;
      if (w > math.pi) w -= 2 * math.pi;
      if (w < -math.pi) w += 2 * math.pi;
      _ruehre(w, dt);
      return;
    }
    if (_haelt case final h? when h.schritt.tat == Kochtat.streuen && _darf(h)) {
      // Schütteln hilft.
      if (_ueberTopf(p + Offset(0, 8 * _plan.m))) _schuette(h, d.distance / (70 * _plan.m));
    }
  }

  void _ruehre(double w, double dt) {
    _inhalt.schwung += (w / dt - _inhalt.schwung) * 0.3;
    final vorher = (_spiel.offen * 2).floor(), wer = _spiel.ruehrt, neu = _spiel.glatt == 0;
    final e = _spiel.ruehre(w / (2 * math.pi), dt);
    if (neu && wer != null && !wer.liegt && wer.text.isNotEmpty) melde(wer.text);
    if ((_spiel.offen * 2).floor() != vorher) Klang.instanz.spiele('regung_geschirr', laut: 0.16, tonhoehe: 0.8);
    _melde(e, wer);
  }

  void _knete(double winkel, double wieviel, double dt) {
    _inhalt.stosse(winkel);
    Haptics.light();
    Klang.instanz.spiele('hand_teig', laut: 0.6, streuung: 0.05);
    final wer = _spiel.ruehrt, neu = _spiel.glatt == 0;
    final e = _spiel.ruehre(wieviel, 1);
    if (neu && wer != null && !wer.liegt && wer.text.isNotEmpty) melde(wer.text);
    _melde(e, wer);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final h = _haelt;
    _haelt = null;
    lebe();
    if (_spiel.geschafft) return;
    if (_aufBrett) {
      if (kurz) _schneide();
      return;
    }
    if (h != null) {
      if (kurz) {
        _auto = h;
      } else if (!_giesst(h.schritt) && _ueberTopf(p) && _darf(h)) {
        _gib(h);
      }
      return;
    }
    if (_platte >= 0 && _ueberTopf(p) && _former?.erledigt == false) {
      _forme(p);
      return;
    }
    if (kurz && _ruehrt) _spiel.knetet ? _knete((p - _plan.topf).direction, 1, 1) : _ruehre(math.pi, 0.4);
    _ruehrt = false;
  }

  @override
  void verwerfe() {
    _haelt = null;
    _ruehrt = false;
  }

  bool _giesst(Kochschritt s) => s.tat == Kochtat.streuen || s.tat == Kochtat.giessen || s.tat == Kochtat.pressen;

  /// Fragt einmal, ob [d] an der Reihe ist. Wenn nicht, geht es zurück.
  bool _darf(_Ding d) {
    if (d.gefragt) return d.schritt.stufe == _spiel.stufe;
    d.gefragt = true;
    final e = _spiel.nimm(d.schritt);
    if (e == Kochereignis.nichts) return true;
    d.wackelt = 1;
    if (_haelt == d) _haelt = null;
    if (_auto == d) _auto = null;
    _melde(e, d.schritt);
    return false;
  }

  void _gib(_Ding d) {
    final s = d.schritt;
    _auto = null;
    d.verbraucht = true;
    switch (s.tat) {
      case Kochtat.schneiden:
        _schnitt = s;
        _brett = 0;
        _kippt = -1;
        _hoch = 0;
        _geschnitten = false;
        melde(L.of(context).handgriff_kochen_schneiden);
        Klang.instanz.spiele('stock', laut: 0.4);
      case Kochtat.formen:
        _platte = 0;
        melde(L.of(context).handgriff_kochen_formen);
        Klang.instanz.spiele('hand_topfdeckel', laut: 0.7, tonhoehe: 0.7);
      case Kochtat.deckel:
        _zu = zeit.value;
        Klang.instanz.spiele(_tuch ? 'hand_tuch' : 'hand_topfdeckel', laut: 0.8);
        _melde(_spiel.schuette(s, 1), s);
        if (_spiel.wartet == s && s.text.isNotEmpty) melde(s.text);
      default:
        _platsch(d.ort);
        _melde(_spiel.schuette(s, 1), s);
    }
  }

  void _platsch(Offset von) {
    Klang.instanz.spiele('hand_platsch', laut: 0.6, streuung: 0.06);
    _inhalt.schwung += 1.2;
    for (var i = 0; i < 14; i++) {
      final w = i / 14 * 2 * math.pi;
      _koerner.add(_Korn(_plan.ausTopf(Offset(math.cos(w), math.sin(w)) * 0.3), Offset(math.cos(w) * 12, -16 - 6 * (i % 3)) * _plan.m, _plan.topf.dy + 5 * _plan.m, 0.5, _inhalt.farbe(_spiel.glatt)));
    }
  }

  void _schuette(_Ding d, double wieviel) {
    final s = d.schritt, wort = Kochbild.muendung[s.id] ?? Offset.zero, c = math.cos(d.dreh), k = math.sin(d.dreh);
    final o = d.ort + Offset(wort.dx * c - wort.dy * k, wort.dx * k + wort.dy * c) * _plan.m;
    final p = _plan.imTopf(o), ziel = _plan.ausTopf(Offset(p.dx.clamp(-0.6, 0.6), 0.1));
    if (s.tat == Kochtat.streuen) {
      for (var i = 0; i < 3; i++) {
        final x = math.sin(zeit.value * 91 + i * 2.1 + _koerner.length) * 2.2 * _plan.m;
        _koerner.add(_Korn(o + Offset(x * 0.5, 0), Offset((ziel.dx - o.dx) * 0.8 + x * 2, 14 * _plan.m), ziel.dy + x * 0.6, s.id == 'linsen' ? 0.55 : s.id == 'koriander' ? 0.7 : 0.34, Kochbild.faellt[s.id] ?? const Color(0xFFFFFFFF)));
      }
      if (_koerner.length % 9 < 3) Klang.instanz.spiele(const {'linsen', 'koriander'}.contains(s.id) ? 'hand_koerner' : 'hand_pinsel', laut: 0.55, streuung: 0.06);
    } else {
      _strahl = 1;
      if (s.tat == Kochtat.pressen && zeit.value - _gepresst > 0.45) {
        _gepresst = zeit.value;
        Klang.instanz.spiele('hand_zitrone', laut: 0.7, streuung: 0.06);
      }
    }
    _melde(_spiel.schuette(s, wieviel), s);
  }

  void _schneide() {
    final s = _schnitt;
    if (s == null || _brett < 0.9 || _hoch > 0) return;
    final e = _spiel.schneide(s);
    if (e == Kochereignis.nichts) {
      if (_spiel.blind) _sage('weint', L.of(context).handgriff_kochen_weint);
      return;
    }
    _messerUm = zeit.value;
    Haptics.light();
    Klang.instanz.spiele('hand_messer', laut: 0.7, streuung: 0.04);
    if (e == Kochereignis.klein) _hoch = 0.001;
    if (e == Kochereignis.weint || _spiel.traenen >= 1) _sage('weint', L.of(context).handgriff_kochen_weint);
    lebe();
  }

  void _forme(Offset p) {
    final s = _former!;
    if (_platte < 1 || s.erledigt) return;
    final frei = [for (var i = 0; i < s.anzahl; i++) if (!_fladen.any((f) => f.platz == i)) i];
    if (frei.isEmpty) return;
    frei.sort((a, b) => (_plan.fladen(a) - p).distance.compareTo((_plan.fladen(b) - p).distance));
    final i = _dinge.indexWhere((d) => d.schritt == s);
    _fladen.add((von: _plan.platz(math.max(0, i)), platz: frei.first, seit: zeit.value));
    Haptics.light();
    Klang.instanz.spiele('hand_zisch', laut: 0.6, streuung: 0.05);
    _melde(_spiel.forme(s), s);
  }

  void _melde(Kochereignis e, Kochschritt? s) {
    final l = L.of(context);
    switch (e) {
      case Kochereignis.nichts || Kochereignis.schnitt || Kochereignis.klein || Kochereignis.fladen || Kochereignis.weint:
        break;
      case Kochereignis.zufrueh:
        Haptics.medium();
        s == null || s.frueh.isEmpty ? _sage('spaeter', l.handgriff_kochen_spaeter) : melde(s.frueh);
      case Kochereignis.erst:
        Haptics.medium();
        _sage('erst', _teig ? l.handgriff_kochen_erst_kneten : l.handgriff_kochen_erst);
      case Kochereignis.drin || Kochereignis.geschafft when s != null && !(s == _deckel && _spiel.wartet == s):
        Haptics.medium();
        if (s.liegt && s.tat != Kochtat.formen && s.tat != Kochtat.deckel) {
          _inhalt.gib(s.id, _vorher, boden: _teig && s.id == 'zwiebeln' ? const Color(0xFF9A6543) : null);
          if (s.id == 'mehl') _haufen = 0.001;
          if (s.id == 'wasser' && _teig) _nass = 0.001;
        }
        if (e == Kochereignis.geschafft) {
          ruheTasten();
          Klang.instanz.dauertoene();
          _klang = '';
        }
        // Der Satz gehört zur ganzen Zeile des Rezepts, auch wenn zwei Dinge hineinmussten.
        final offen = _spiel.schritte.any((x) => x.stufe == s.stufe && !x.erledigt);
        final t = s.runden <= 0 && s.gut.isNotEmpty ? s.gut : s.text;
        if (!offen && t.isNotEmpty) melde(t);
        if (s.runden <= 0) zeigeEffekt(_plan.topf, funkeln: true);
        setState(() {});
      case Kochereignis.drin || Kochereignis.geschafft:
        setState(() {});
      case Kochereignis.glatt:
        Haptics.medium();
        Klang.instanz.spiele('stufe', laut: 0.4);
        zeigeEffekt(_plan.topf, funkeln: true);
        // Fehlt zu dieser Zeile des Rezepts noch etwas, ist es für ein Lob zu früh.
        if (s != null && s.gut.isNotEmpty && s.stufe < _spiel.stufe) melde(s.gut);
        setState(() {});
      case Kochereignis.spritzt:
        Haptics.heavy();
        _platsch(_plan.topf);
        _platsch(_plan.topf);
        _sage('eile', l.handgriff_kochen_eile);
      case Kochereignis.brennt:
        Haptics.heavy();
        _sage('brennt', l.handgriff_kochen_brennt);
      case Kochereignis.nachgesehen:
        Haptics.medium();
        Klang.instanz.spiele('hand_topfdeckel', laut: 0.6, tonhoehe: 1.05);
        _sage('nachsehen', l.handgriff_kochen_nachsehen);
    }
  }

  // ------------------------------------------------------------------ Zeit

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, m = _plan.m, wer = _spiel.wartet;
    _melde(_spiel.schritt(dt), wer ?? _spiel.ruehrt);
    _inhalt.schritt(dt);
    _strahl = math.max(0, _strahl - dt * 5);
    if (_haufen > 0) _haufen = math.min(1, _haufen + dt * 2.4);
    if (_nass > 0) _nass = math.min(1, _nass + dt * 1.6);
    if (_platte >= 0) _platte = math.min(1, _platte + dt * 1.7);
    _schrittDinge(dt);
    _schrittBrett(dt);
    for (final k in _koerner) {
      k
        ..ort += k.tempo * dt
        ..tempo += Offset(0, 90 * m) * dt;
    }
    _koerner.removeWhere((k) => k.ort.dy > k.bis && k.tempo.dy > 0);
    // Der Löffel folgt der Hand und lehnt sonst am Rand.
    final v = _plan.imTopf(_maus), r = math.min(v.distance, 0.8), ziel = _ruehrt && !_spiel.knetet && v.distance > 0.05 ? Offset(v.dx / v.distance * r * 16, v.dy / v.distance * r * 10.6 + 3) : Offset(9 + 2 * math.sin(_inhalt.gedreht) * _inhalt.schwung.clamp(-1, 1), 2);
    _loeffel += (ziel - _loeffel) * math.min(1, dt * (_ruehrt ? 18 : 5));
    if (!_spiel.geschafft && _begonnen) _klinge();
    _vorher = _spiel.glatt;
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _klinge() {
    final k = _strahl > 0.3 && zeit.value - _gepresst > 0.6
        ? 'quelle_brunnen'
        : _spiel.feuer && _spiel.drin.isNotEmpty && _spiel.wartet == null
        ? (_inhalt.stand < 0.3 || _platte >= 0 ? 'quelle_bratpfanne' : 'quelle_gulasch')
        : _platte >= 0
        ? 'quelle_bratpfanne'
        : '';
    if (k == _klang) return;
    _klang = k;
    Klang.instanz.dauertoene({if (k.isNotEmpty) k: (laut: 0.35, tonhoehe: 1.0)});
  }

  void _schrittDinge(double dt) {
    final m = _plan.m;
    for (final (i, d) in _dinge.indexed) {
      if (d.verbraucht) continue;
      final s = d.schritt, dabei = d == _haelt || d == _auto, giesst = _giesst(s), breit = s.tat == Kochtat.formen || s.tat == Kochtat.deckel && !_tuch;
      final ziel = d == _haelt
          ? _maus - Offset(0, finger ? 5 * m : 0)
          : d == _auto
          ? (giesst ? _plan.ueber : _plan.topf)
          : _plan.platz(i);
      d.ort += (ziel - d.ort) * math.min(1, dt * (d == _haelt ? 26 : 9));
      final nah = dabei && _ueberTopf(d.ort + Offset(0, giesst ? 8 * m : 0));
      var dreh = 0.0;
      if (nah && giesst && s.menge < 1 && _darf(d)) {
        dreh = Kochbild.kippt[s.id] ?? 0;
        if (s.tat == Kochtat.streuen && d == _auto) dreh += 0.25 * math.sin(zeit.value * 26);
        if ((d.dreh - (Kochbild.kippt[s.id] ?? 0)).abs() < 0.4) {
          if (s.tat != Kochtat.streuen) {
            _schuette(d, dt / 1.5);
          } else if (d == _auto) {
            _schuette(d, dt / 1.3);
          }
        }
      }
      if (s.menge >= 1 && dabei) {
        if (_haelt == d) _haelt = null;
        if (_auto == d) _auto = null;
        if (s.tat == Kochtat.pressen || s.id == 'koriander') d.verbraucht = true;
      }
      if (d == _auto && !giesst && (d.ort - ziel).distance < 2 * m && _darf(d)) _gib(d);
      d
        ..dreh += (dreh - d.dreh) * math.min(1, dt * 12)
        ..gross += ((dabei ? (breit ? 0.95 : 1.12) : (breit ? 0.34 : 0.92)) - d.gross) * math.min(1, dt * 9)
        ..wackelt = math.max(0, d.wackelt - dt * 1.8);
    }
  }

  void _schrittBrett(double dt) {
    final s = _schnitt;
    if (s == null) return;
    if (_kippt < 0) {
      _brett = math.min(1, _brett + dt * 2.6);
      if (_hoch > 0) {
        // Eine Zwiebel ist klein, die nächste rollt heran.
        _hoch += dt * 2.2;
        if (_hoch >= 1) {
          _hoch = 0;
          if (s.schnitte >= s.alleSchnitte) {
            _geschnitten = true;
            _kippt = 0;
            _naechster = 0;
          }
        }
      }
      return;
    }
    _kippt += dt * 1.1;
    _naechster -= dt;
    if (_kippt > 0.3 && _kippt < 0.9 && _naechster <= 0) {
      _naechster = 0.03;
      final x = math.sin(_kippt * 131) * 7 * _plan.m;
      _koerner.add(_Korn(_plan.topf + Offset(x, -15 * _plan.m), Offset(-x * 0.4, 8 * _plan.m), _plan.topf.dy + 3 * _plan.m + x * 0.3, 0.7, const Color(0xFFF7F1DD)));
    }
    if (_kippt >= 1 && !s.erledigt) {
      _platsch(_plan.topf);
      _melde(_spiel.schuette(s, 1), s);
    }
    if (_kippt > 1.5) _schnitt = null;
  }

  void _tipp() {
    _beginne();
    _spiel.tipp();
    final g = _spiel.gezeigt, l = L.of(context);
    if (_schnitt != null) {
      melde(l.handgriff_kochen_schneiden);
    } else if (_spiel.wartet != null) {
      _sage('nachsehen', l.handgriff_kochen_nachsehen);
    } else if (_spiel.offen > 0) {
      melde(_spiel.knetet ? l.handgriff_kochen_kneten : l.handgriff_kochen_ruehren);
    } else if (g != null) {
      final i = _reihe['tipp'] ?? 0, h = widget.szene.liste('tipps');
      _reihe['tipp'] = i + 1;
      melde(i < h.length ? h[i].text('text') : _platte >= 0 && g.tat == Kochtat.formen ? l.handgriff_kochen_formen : l.handgriff_kochen_naechstes(g.name));
    }
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      stand: '${_spiel.drin.length}/${_spiel.schritte.length}',
      meldung: meldung ?? (_begonnen ? null : l.handgriff_kochen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kochen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kochen-flaeche'), cursor: _haelt == null ? SystemMouseCursors.grab : SystemMouseCursors.grabbing, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KochenState z;
  final bool ruhig;

  static void _lege(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, m = p.m, t = z.zeit.value, tr = ruhig ? 0.0 : t;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _lege(c, z._tisch!, Offset.zero & z.flaeche);
    void bei(Offset o, double gross, void Function() male, [double dreh = 0]) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(gross)
        ..rotate(dreh);
      male();
      c.restore();
    }

    // Erst liegt der Teig in der Schüssel, dann weicht sie der Platte.
    final platte = z._platte < 0 ? 0.0 : Curves.easeInOutCubic.transform(z._platte), glatt = spiel.glatt;
    if (platte < 1) {
      bei(p.topf + Offset(0, 62 * m * platte), m, () => _topf(c, spiel, glatt, tr));
    }
    if (platte > 0) {
      bei(Offset.lerp(p.platz(math.max(0, z._dinge.indexWhere((d) => d.schritt == z._former))), p.topf, platte)!, m * (0.34 + 0.66 * platte), () {
        _lege(c, z._blatt('platte', Kochbild.gross, Kochbild.platte), Kochbild.gross);
        if (z._glut) Kochbild.feuer(c, z._ort, tr);
      });
      _fladen(c, spiel, p, t, bei);
    }
    _deckel(c, spiel, p, t, bei);
    if (!spiel.geschafft && z._begonnen || spiel.drin.isNotEmpty) {
      final zu = z._zu >= 0;
      bei(p.topf, m, () => Kochbild.dampf(c, zu ? 0.5 + spiel.spalt : (spiel.feuer || platte > 0 ? 0.35 + 0.65 * z._inhalt.stand : 0.25 * z._inhalt.stand), tr, oben: zu ? -14 : 0));
    }
    // Was fällt.
    for (final k in z._koerner) {
      c.drawCircle(k.ort, k.gross * m, Paint()..color = k.farbe);
    }
    for (final d in z._dinge) {
      if (d == z._haelt || d == z._auto || d.verbraucht) continue;
      _ding(c, spiel, d, m, t, bei);
    }
    for (final d in [z._auto, z._haelt]) {
      if (d == null || d.verbraucht) continue;
      _strahl(c, spiel, d, p, t);
      _ding(c, spiel, d, m, t, bei);
    }
    if (z._schnitt != null) _brett(c, spiel, p, t, bei);
    final g = spiel.gezeigt;
    if (g != null && z._schnitt == null) {
      final d = z._dinge.where((d) => d.schritt == g && !d.verbraucht).firstOrNull;
      d == null || spiel.offen > 0 ? maleTippRing(c, p.topf, t, r: 16 * m) : maleTippRing(c, d.ort, t, r: 10 * m);
    }
    if (z.zeigerSichtbar && !spiel.geschafft && z._haelt == null) maleZeiger(c, z._maus, an: z.dingBei(z._maus) != null);
    Kochbild.traenen(c, z.flaeche, spiel.traenen * (z._schnitt == null ? 0.7 : 1), tr);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _topf(Canvas c, KochSpiel spiel, double glatt, double t) {
    final teig = z._teig && z._haufen > 0 && spiel.stufe > 0, knetet = z._teig && spiel.schritte.any((s) => s.tat == Kochtat.kneten && (s.erledigt || spiel.ruehrt == s));
    if (z._glut) Kochbild.feuer(c, z._ort, t);
    _lege(c, z._blatt('gefaess', Kochbild.gross, (c) => Kochbild.gefaess(c, z.widget.szene.text('gefaess'))), Kochbild.gross);
    if (!z._glut) Kochbild.feuer(c, z._ort, t);
    if (knetet) {
      Kochbild.teig(c, z._inhalt, glatt);
      return;
    }
    if (teig || z._nass > 0) {
      if (!teig) Kochbild.inhalt(c, z._inhalt, 1, t, heiss: false);
      Kochbild.haufen(c, z._haufen, z._nass);
      return;
    }
    Kochbild.inhalt(c, z._inhalt, glatt, t, heiss: spiel.feuer);
    if (z._teig || z._zu >= 0) return;
    Kochbild.loeffel(c, z._loeffel + Offset(0, 4 - 4 * z._inhalt.stand), nass: z._inhalt.stand < 0.02 ? null : z._inhalt.farbe(glatt));
  }

  void _fladen(Canvas c, KochSpiel spiel, Kochplan p, double t, void Function(Offset, double, void Function(), [double]) bei) {
    final s = z._former!, i = z._dinge.indexWhere((d) => d.schritt == s), rest = 1 - spiel.fladen / s.anzahl;
    if (rest > 0) bei(p.platz(i), p.m * 0.55 * (0.4 + 0.6 * math.sqrt(rest)) * z._platte, () => Kochbild.teig(c, z._inhalt, 1, ort: Offset.zero));
    // Wer schon lange liegt, wird braun. Unter dem Deckel erst recht.
    for (final f in [...z._fladen]..sort((a, b) => p.fladen(a.platz).dy.compareTo(p.fladen(b.platz).dy))) {
      final k = ((t - f.seit) / 0.45).clamp(0.0, 1.0), braun = spiel.geschafft ? 1.0 : ((t - f.seit) / 40).clamp(0.0, 0.3);
      final o = Offset.lerp(f.von, p.fladen(f.platz), Curves.easeOut.transform(k))! - Offset(0, 12 * p.m * math.sin(k * math.pi));
      bei(o, p.m, () => Kochbild.fladen(c, Offset.zero, ((t - f.seit - 0.35) / 0.4).clamp(0.0, 1.0), braun, f.platz));
    }
  }

  void _deckel(Canvas c, KochSpiel spiel, Kochplan p, double t, void Function(Offset, double, void Function(), [double]) bei) {
    if (z._zu < 0) return;
    final k = ((t - z._zu) / 0.3).clamp(0.0, 1.0);
    if (z._tuch) {
      bei(p.topf - Offset(0, 7 * p.m * (1 - k)), p.m * (0.86 + 0.14 * k), () => _lege(c, z._blatt('bedeckt', Kochbild.gross, Kochbild.bedeckt), Kochbild.gross));
      return;
    }
    // Am Ende geht er von allein hoch, und alle sehen hin.
    final auf = spiel.geschafft ? Curves.easeInOutCubic.transform((spiel.vorbei / 0.9).clamp(0.0, 1.0)) : 0.0, spalt = math.sin(spiel.spalt * math.pi) * 0.5 + 0.02 * math.sin(t * 31) * (spiel.bedeckt > 0 && !ruhig ? 1 : 0);
    if (auf >= 1) return;
    c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - auf * auf));
    bei(p.topf - Offset(-14 * auf, 5 * (1 - k) + 8 * spalt + 34 * auf) * p.m, p.m, () => _lege(c, z._blatt('deckel', Kochbild.gross, Kochbild.deckel), Kochbild.gross), 0.16 * spalt + 0.4 * auf);
    c.restore();
  }

  void _ding(Canvas c, KochSpiel spiel, _Ding d, double m, double t, void Function(Offset, double, void Function(), [double]) bei) {
    final s = d.schritt, wackel = d.wackelt > 0 ? math.sin(d.wackelt * 30) * 0.16 * d.wackelt : 0.0;
    final breit = s.tat == Kochtat.formen || s.tat == Kochtat.deckel && !z._tuch;
    bei(d.ort, m * d.gross, () {
      if (s.tat == Kochtat.pressen && (d == z._haelt || d == z._auto)) {
        // Zum Pressen zeigt die Schnittfläche nach unten.
        Kochbild.zitronenhaelfte(c, Offset.zero, druck: s.menge);
      } else if (breit) {
        s.tat == Kochtat.formen ? _lege(c, z._blatt('platte', Kochbild.gross, Kochbild.platte), Kochbild.gross) : _lege(c, z._blatt('deckel', Kochbild.gross, Kochbild.deckel), Kochbild.gross);
      } else {
        final leer = s.id == 'linsen' && s.menge > 0.9;
        _lege(c, z._blatt('ding_${s.id}$leer', Kochbild.klein, (c) => Kochbild.ding(c, s.id, leer: leer)), Kochbild.klein);
      }
    }, d.dreh + wackel);
  }

  /// Was aus Krug, Flasche oder Zitrone läuft.
  void _strahl(Canvas c, KochSpiel spiel, _Ding d, Kochplan p, double t) {
    final s = d.schritt;
    if (z._strahl <= 0 || s.tat == Kochtat.streuen) return;
    final w = Kochbild.muendung[s.id] ?? Offset.zero, a = math.cos(d.dreh), b = math.sin(d.dreh), o = d.ort + Offset(w.dx * a - w.dy * b, w.dx * b + w.dy * a) * p.m;
    final v = p.imTopf(o), u = p.ausTopf(Offset(v.dx.clamp(-0.6, 0.6), 0.1)), f = Kochbild.faellt[s.id] ?? const Color(0x99FFFFFF), breit = (s.id == 'wasser' ? 1.7 : 0.7) * p.m * z._strahl;
    if (s.tat == Kochtat.pressen) {
      for (var i = 0; i < 5; i++) {
        final k = (t * 2.2 + i / 5) % 1;
        c.drawOval(Rect.fromCenter(center: Offset(o.dx + math.sin(i * 2.3) * 2.4 * p.m, o.dy + (u.dy - o.dy) * k * k), width: 0.8 * p.m, height: 1.3 * p.m), Paint()..color = f);
      }
      return;
    }
    final weg = Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx - 2.4 * p.m, o.dy + 1 * p.m, u.dx - 2.6 * p.m, u.dy);
    c
      ..drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = breit..strokeCap = StrokeCap.round..color = f)
      ..drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = breit * 0.3..color = const Color(0x99FFFFFF));
    for (var i = 0; i < 3; i++) {
      final k = (t * 1.8 + i / 3) % 1;
      c.drawOval(Rect.fromCenter(center: Offset(u.dx - 2.6 * p.m, u.dy), width: 9 * k * p.m, height: 5.6 * k * p.m), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4 * p.m..color = Color.fromRGBO(255, 255, 255, 0.5 * (1 - k)));
    }
  }

  void _brett(Canvas c, KochSpiel spiel, Kochplan p, double t, void Function(Offset, double, void Function(), [double]) bei) {
    final s = z._schnitt!, m = p.m, da = Curves.easeOutCubic.transform(z._brett), k = z._kippt < 0 ? 0.0 : z._kippt;
    final kipp = Curves.easeInOut.transform((k / 0.45).clamp(0.0, 1.0)), weg = Curves.easeIn.transform(((k - 1) / 0.5).clamp(0.0, 1.0));
    final o = p.topf + Offset(0, 60 * m * (1 - da) + 1 * m - 13 * m * kipp - 90 * m * weg);
    bei(o, m, () {
      _lege(c, z._blatt('brett', Kochbild.brettblatt, Kochbild.brett), Kochbild.brettblatt);
      final n = s.schnitte ~/ KochSpiel.schnitteJe, hier = z._hoch > 0 ? n - 1 : n, voll = z._hoch > 0 ? z._hoch : 0.0;
      // Was schon klein ist, liegt links auf einem Haufen und fällt beim Kippen hinunter.
      if (k < 0.9) Kochbild.wuerfel(c, (hier + voll) / s.anzahl * (1 - ((k - 0.3) / 0.6).clamp(0.0, 1.0)), Offset(-15, 1 + 12 * kipp));
      if (!z._geschnitten && hier < s.anzahl) {
        final geschnitten = z._hoch > 0 ? KochSpiel.schnitteJe : s.schnitte % KochSpiel.schnitteJe;
        c
          ..save()
          ..translate(3.5 - 17 * voll, 0)
          ..scale(1 - 0.6 * voll);
        _scheiben(c, geschnitten);
        c.restore();
      }
      // Die übrigen warten rechts am Rand.
      for (var i = hier + 1; i < s.anzahl; i++) {
        bei(Offset(18.4, -7.6 + 9.4 * (i - hier - 1)), 0.62, () => _lege(c, z._blatt('zwiebel', Kochbild.zwiebelblatt, Kochbild.zwiebel), Kochbild.zwiebelblatt), 1.2);
      }
      if (z._kippt < 0) {
        final hieb = (t - z._messerUm) / 0.22, x = 3.5 + 5.2 - 3.4 * math.min(s.schnitte % KochSpiel.schnitteJe, 3), frei = z.gedrueckt && z._brett >= 1;
        final y = hieb < 1 ? 3 * math.sin(hieb * math.pi) : (frei ? ((z._maus.dy - p.topf.dy) / m).clamp(-7.0, 4.0) - 2 : -4.0);
        Kochbild.messer(c, Offset(x, y));
      }
    }, -0.22 * kipp);
  }

  /// Die Zwiebel zerfällt von rechts nach links in Scheiben.
  void _scheiben(Canvas c, int schnitte) {
    final b = z._blatt('zwiebel', Kochbild.zwiebelblatt, Kochbild.zwiebel), n = KochSpiel.schnitteJe, r = Kochbild.zwiebelblatt;
    final grenzen = [r.left, for (var i = 0; i < n; i++) 5.2 - 3.4 * (n - 1 - i), r.right];
    for (var i = 0; i <= n; i++) {
      final ab = math.max(0, i - (n - schnitte)), q = Rect.fromLTRB(grenzen[i], r.top, grenzen[i + 1], r.bottom), k = b.width / r.width;
      final von = Rect.fromLTRB((q.left - r.left) * k, 0, (q.right - r.left) * k, b.height.toDouble());
      c
        ..save()
        ..translate(ab * 0.85, 0)
        ..drawImageRect(b, von, q, Paint()..filterQuality = FilterQuality.medium);
      if (ab > 0) {
        // Innen sieht man die Ringe.
        final h = 5.2 * math.sqrt(math.max(0, 1 - math.pow(grenzen[i] / 6.8, 2)));
        c
          ..drawOval(Rect.fromCenter(center: Offset(q.left + 0.1, 0), width: 1.3, height: 2 * h), Paint()..color = const Color(0xFFFBF7E8))
          ..drawOval(Rect.fromCenter(center: Offset(q.left + 0.1, 0), width: 0.8, height: 1.3 * h), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = const Color(0xAA9FB07A))
          ..drawOval(Rect.fromCenter(center: Offset(q.left + 0.1, 0), width: 0.4, height: 0.6 * h), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = const Color(0xAA9FB07A));
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
