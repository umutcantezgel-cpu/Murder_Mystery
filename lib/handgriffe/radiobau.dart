import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/radiobau.dart';
import 'handgriff.dart';
import 'radiobau_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Aus vier Sachen, die kein Radio sind, eines bauen: hinlegen, verdrahten, die Stelle auf dem Kristall suchen ([RadiobauSpiel]).
class Radiobau extends StatefulWidget {
  const Radiobau({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Radiobau> createState() => _RadiobauState();
}

class _RadiobauState extends HandgriffZustand<Radiobau> {
  late final _spiel = RadiobauSpiel(widget.szene);

  /// Für Tests.
  RadiobauSpiel get spiel => _spiel;
  Radioplan get plan => _plan!;

  Radioplan? _plan;
  Radiomaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _nadelt = false, _gesucht = false, _leise = false;

  /// Welches Teil man trägt, welches man nur angetippt hat, und bei welcher Klemme man angefangen hat.
  Radioteil? _traegt, _gewaehlt;
  Klemme? _an, _klemme;
  final _lagen = <Teillage>[], _hebt = <double>[], _dreh = <double>[];
  final _fuehlt = <Radioplatz, double>{for (final p in Radioplatz.values) p: 0};
  double _blatt = 0, _stein = 0, _seitZupf = 99;
  Radioteil? _gezupft;
  String _laut = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    if (_leise) Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final l = L.of(context), p = _plan = Radioplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Radiomaler(p, _spiel, {
      Radioplatz.antenne: (name: l.handgriff_radiobau_antenne, tut: l.handgriff_radiobau_antenne_tut),
      Radioplatz.detektor: (name: l.handgriff_radiobau_detektor, tut: l.handgriff_radiobau_detektor_tut),
      Radioplatz.lautsprecher: (name: l.handgriff_radiobau_lautsprecher, tut: l.handgriff_radiobau_lautsprecher_tut),
      Radioplatz.strom: (name: l.handgriff_radiobau_strom, tut: l.handgriff_radiobau_strom_tut),
    }, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _lagen
      ..clear()
      ..addAll([for (final t in _spiel.teile) p.platz(t)]);
    if (_hebt.isEmpty) {
      _hebt.addAll([for (final _ in _spiel.teile) 0]);
      _dreh.addAll([for (final t in _spiel.teile) 0.12 * math.sin(t.nr * 2.7 + 1)]);
    }
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => switch (_spiel.phase) {
    Radiophase.teile => _plan!.daheim[_spiel.teile.firstWhere((t) => !t.sitzt).nr].mitte,
    Radiophase.draehte => _spiel.brett.orte.first,
    _ => _plan!.glas.center,
  };

  // ------------------------------------------------------------------- Finger

  Radioteil? _teilBei(Offset p) {
    for (final t in _spiel.teile) {
      if (!t.sitzt && _plan!.zellen[t.nr].contains(p)) return t;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _zieht = _nadelt = false;
    _traegt = null;
    _an = null;
    switch (_spiel.phase) {
      case Radiophase.teile:
        _traegt = _teilBei(p);
      case Radiophase.draehte:
        _an = _spiel.brett.klemmeBei(p, 3.2);
      case Radiophase.kristall:
        _nadelt = _plan!.feld.inflate(1).contains(p);
      case Radiophase.fertig:
    }
  }

  @override
  void bewege(Offset p) {
    final alt = _zeiger, s = _spiel;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    final weit = (p - _von).distance;
    if (_traegt != null) {
      if (!_zieht && weit > 1.3) {
        _zieht = true;
        _gewaehlt = null;
        Haptics.selection();
        _klinge('stift', 0.3, 1.2);
      }
    } else if (_an case final k?) {
      if (!_zieht) {
        if (weit < 1.3) return;
        _zieht = true;
        _klemme = null;
        if (s.fasse(k) case final was?) {
          _an = null;
          return _hoere(was);
        }
        _klinge('faden_ab', 0.3, 1.3);
      }
      if (s.ziehe(p) case final was?) {
        _an = null;
        _hoere(was);
      }
    } else if (_nadelt && s.phase == Radiophase.kristall) {
      // Wie auf einem Brett zum Schieben: Der Finger muss nicht auf der Nadel liegen und verdeckt sie nicht.
      if (!_zieht && weit < 0.8) return;
      _zieht = _gesucht = true;
      s.setze(s.nadel + (p - alt) / _plan!.lupe);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final t = _traegt, k = _an, zog = _zieht, nadelt = _nadelt, s = _spiel;
    _traegt = null;
    _an = null;
    _zieht = _nadelt = false;
    switch (s.phase) {
      case Radiophase.teile:
        final hier = s.brett.platzBei(p) ?? (zog && finger ? s.brett.platzBei(p - const Offset(0, 3)) : null);
        if (t != null && zog) {
          if (hier != null) _lege(t, hier);
        } else if (t != null) {
          Haptics.selection();
          _klinge('stift', 0.3, 1.2);
          setState(() => _gewaehlt = _gewaehlt == t ? null : t);
        } else if (hier != null && !zog) {
          final g = _gewaehlt;
          g != null && s.auf(hier) == null ? _lege(g, hier) : _zupfe(s.auf(hier));
        }
      case Radiophase.draehte:
        if (zog) {
          if (k != null) _hoere(s.lasse(p));
        } else if (k != null) {
          final a = _klemme;
          if (s.drahtAn(k) != null) {
            _klemme = null;
            _hoere(Radioding.belegt);
          } else if (a == null || a.platz == k.platz) {
            Haptics.selection();
            _klinge('stiftsitz', 0.35, 1.2);
            setState(() => _klemme = a == k ? null : k);
          } else {
            _klemme = null;
            _hoere(s.spanne(a, k));
          }
        } else if (s.trenne(p, 1.8) case final was?) {
          _hoere(was);
        } else {
          _zupfe(s.brett.platzBei(p, 0) == null ? null : s.auf(s.brett.platzBei(p, 0)!));
        }
      case Radiophase.kristall:
        if (!nadelt || zog) return _zupfe(nadelt || s.brett.platzBei(p, 0) == null ? null : s.auf(s.brett.platzBei(p, 0)!));
        // Angetippt: Die Nadel hüpft dorthin.
        if (!_plan!.glas.contains(p)) return;
        _gesucht = true;
        _klinge('stiftsitz', 0.3, 1.5);
        s.setze(_plan!.zumKristall(p));
      case Radiophase.fertig:
    }
  }

  void _lege(Radioteil t, Radioplatz p) {
    setState(() => _gewaehlt = null);
    _hoere(_spiel.lege(t, p), teil: t);
  }

  @override
  void verwerfe() {
    _spiel.zug = null;
    _traegt = null;
    _an = null;
    _zieht = _nadelt = false;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  /// Jedes Teil klingt, wenn man daran tippt. Der Eierschneider hält sich für eine Harfe.
  void _zupfe(Radioteil? t) {
    if (t == null) return;
    _gezupft = t;
    _seitZupf = 0;
    switch (t.platz) {
      case Radioplatz.antenne:
        for (final (i, n) in const [60, 64, 67, 71, 74, 79].indexed) {
          Klang.instanz.taste(n, art: 'spieluhr', laut: 0.3, nach: Duration(milliseconds: i * 55));
        }
      case Radioplatz.lautsprecher:
        _klinge('boden_blech', 0.5, 1.4);
      case Radioplatz.strom:
        _klinge('regung_taste', 0.5, 1.6);
      case Radioplatz.detektor || null:
        _klinge('regung_glas', 0.4, 1.3);
    }
    lebe();
  }

  void _hoere(Radioding? was, {Radioteil? teil, Kristallfleck? fleck}) {
    final l = L.of(context), s = _spiel;
    void sage(String t, String w) => t.isEmpty ? null : melde(t, wer: w.isEmpty ? null : w);
    switch (was) {
      case null:
        return;
      case Radioding.sitzt || Radioding.alle:
        Haptics.medium();
        _klinge('stiftsitz', 0.6, 0.9);
        zeigeEffekt(_plan!.auf[teil!.platz!]!, funkeln: true);
        _zupfe(teil);
        sage(teil.text, teil.wer);
        if (was == Radioding.alle) {
          _gewaehlt = null;
          _klinge('zettel', 0.6, 1, 600);
        }
      case Radioding.woanders || Radioding.unnuetz:
        Haptics.light();
        _klinge('stiftfall', 0.5, 0.9);
        teil!.falsch.isEmpty ? melde(was == Radioding.unnuetz ? l.handgriff_radiobau_unnuetz : l.handgriff_radiobau_woanders) : sage(teil.falsch, teil.wer);
      case Radioding.draht || Radioding.strom:
        Haptics.medium();
        _klinge('hand_schraube', 0.5, 1.2);
        Klang.instanz.taste(const [60, 64, 67, 72][math.min(s.draehte.length - 1, 3)], art: 'spieluhr', laut: 0.34, nach: const Duration(milliseconds: 160));
        for (final k in [s.draehte.last.a, s.draehte.last.b]) {
          zeigeEffekt(s.brett.ort(k), funkeln: true);
        }
        if (was == Radioding.strom) {
          _leise = true;
          Klang.instanz.musikWeichen(0.08, const Duration(milliseconds: 900));
          _klinge('regung_taste', 0.6, 0.8, 300);
          sage(widget.szene.text('strom', l.handgriff_radiobau_rauscht), widget.szene.text('stromwer'));
        } else if (meldung != null) {
          melde(null);
        }
      case Radioding.ab:
        Haptics.selection();
        _klinge('faden_reisst', 0.4, 1.2);
      case Radioding.los:
        _klinge('stiftfall', 0.25, 1.5);
      case Radioding.kurz:
        Haptics.heavy();
        _klinge('hand_zisch', 0.6, 1.5);
        melde(l.handgriff_radiobau_kurz);
      case Radioding.quer || Radioding.verpolt:
        Haptics.light();
        _klinge('hand_zisch', 0.45, 1.8);
        melde(was == Radioding.quer ? l.handgriff_radiobau_quer : l.handgriff_radiobau_verpolt);
      case Radioding.belegt:
        melde(l.handgriff_radiobau_belegt);
      case Radioding.schon:
        melde(l.handgriff_radiobau_schon);
      case Radioding.zu:
        melde(l.handgriff_radiobau_zu);
      case Radioding.fleck:
        sage(fleck!.text, fleck.wer);
      case Radioding.da:
        Haptics.light();
        if (meldung == null) melde(l.handgriff_radiobau_halt);
      case Radioding.rutscht:
        Haptics.medium();
        _klinge('hand_kratzen', 0.45, 1.3);
        final w = widget.szene.liste('wackelt');
        if (w.isEmpty) {
          melde(l.handgriff_radiobau_rutscht);
        } else {
          final z = w[(s.gerutscht - 1) % w.length];
          sage(z.text('text'), z.text('wer'));
        }
      case Radioding.geschafft:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.45, 1, 700);
        zeigeEffekt(_plan!.auf[Radioplatz.lautsprecher]!, funkeln: true);
        sage(fleck!.text, fleck.wer);
    }
    setState(() {});
    lebe();
  }

  /// Rauschen, bis man etwas findet, und von jeder Stelle so viel, wie die Nadel ihr nahe ist.
  void _toene() {
    final s = _spiel, an = <String, ({double laut, double tonhoehe})>{};
    if (s.phase == Radiophase.kristall || s.geschafft && !_ende) {
      final alle = s.flecken.map(s.staerke).fold(0.0, math.max);
      an['quelle_rauschen'] = (laut: s.geschafft ? 0.05 : 0.5 - 0.44 * alle, tonhoehe: 1);
      for (final f in s.flecken) {
        final v = s.staerke(f);
        if (v < 0.04 || s.geschafft && !f.richtig) continue;
        final laut = 0.75 * v * v + 0.1 * v, da = an[f.klang];
        if (da == null || da.laut < laut) an[f.klang] = (laut: f.klang == 'quelle_pfeifton' ? laut * 0.4 : laut, tonhoehe: f.klang == 'quelle_pfeifton' ? f.hoehe * (1 + 0.6 * (1 - v)) : f.hoehe);
      }
    }
    final n = [for (final MapEntry(:key, value: w) in an.entries) '$key${(w.laut * 30).round()} ${(w.tonhoehe * 30).round()}'].join(' ');
    if (n == _laut) return;
    _laut = n;
    Klang.instanz.dauertoene(an);
  }

  void _tipp() {
    _begonnen = true;
    _gewaehlt = null;
    _klemme = null;
    verwerfe();
    if (_spiel.phase == Radiophase.kristall) _gesucht = true;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig;
    s.schritt(dt, _hoere);
    _toene();
    _seitZupf += dt;
    double nah(double v) => 1 - math.exp(-dt * v);
    for (final t in s.teile) {
      final i = t.nr, traegt = _traegt == t && _zieht, ruht = p.platz(t);
      final Teillage ort = traegt ? (mitte: _zeiger - Offset(0, finger ? 3.6 : 0), gross: math.max(ruht.gross, 0.85)) : ruht;
      _lagen[i] = mischeTeil(_lagen[i], ort, nah(traegt ? 26 : 11));
      _hebt[i] += ((traegt || _gewaehlt == t ? 1 : 0) - _hebt[i]) * nah(12);
      _dreh[i] += ((t.sitzt || traegt ? 0 : 0.12 * math.sin(i * 2.7 + 1)) - _dreh[i]) * nah(9);
    }
    for (final x in Radioplatz.values) {
      _fuehlt[x] = _fuehlt[x]! + ((s.auf(x) == null ? 0 : 1) - _fuehlt[x]!) * nah(9);
    }
    _blatt += ((s.phase == Radiophase.draehte ? 1 : 0) - _blatt) * nah(5);
    _stein += ((s.phase.index >= Radiophase.kristall.index ? 1 : 0) - _stein) * nah(s.phase == Radiophase.kristall ? 4 : 8);
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  String _zeile(L l) => switch (_spiel.phase) {
    Radiophase.teile when !_begonnen => widget.szene.text('anfang', l.handgriff_radiobau_hilfe),
    Radiophase.draehte when _spiel.draehte.isEmpty => l.handgriff_radiobau_draehte,
    Radiophase.kristall when !_gesucht => l.handgriff_radiobau_nadel,
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_radiobau_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.sitzen + s.draehte.length + (s.geschafft ? 1 : 0)}/${s.noetig + 5}',
      meldungUnten: g.height > g.width * 0.9 ? null : Radioplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('radiobau-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('radiobau-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _RadiobauState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, b = s.brett, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    final double stark = s.phase.index >= 2 ? s.flecken.map(s.staerke).fold(0.0, math.max) : 0;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Radiomaler.bild(c, m.grund, Offset.zero & p.g);
    for (final x in Radioplatz.values) {
      m.belegt(c, x, z._fuehlt[x]!);
    }
    // Wohin mit dem, was man in der Hand hat?
    final hat = z._zieht ? z._traegt : z._gewaehlt;
    if (hat != null) {
      final hier = z._zieht ? b.platzBei(z._zeiger - Offset(0, z.finger ? 3 : 0)) : null;
      for (final x in Radioplatz.values) {
        if (s.auf(x) == null) _rahmen(c, b.kasten[x]!, hier == x ? 0.5 : 0.28, hier == x ? 0.95 : 0.3 + 0.3 * puls);
      }
    }
    m
      ..plan(c, z._blatt)
      ..kristall(c, z._stein, t, gefasst: z._nadelt)
      ..ton_(c, z._stein, t);
    // Drähte, und die Klemmen, an denen noch keiner ist.
    for (final d in s.draehte) {
      m.draht(c, d.weg);
      if (s.phase.index >= 2) m.strom(c, d.weg, t, (0.35 + 0.65 * stark) * z._stein, vorwaerts: (d.b.platz.index - d.a.platz.index) % 4 == 1);
      m
        ..ende(c, b.ort(d.a), d.a.nr)
        ..ende(c, b.ort(d.b), d.b.nr);
    }
    if (s.phase == Radiophase.draehte) {
      final von = s.zug?.von ?? z._klemme;
      for (final k in klemmen) {
        if (s.drahtAn(k) != null) continue;
        final o = b.ort(k), an = k == von, nah = s.zug != null && k != von && (z._zeiger - o).distance < 3.4, hell = an || nah;
        c.drawCircle(
          o,
          hell ? 1.9 : 1.6 + 0.2 * puls,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = hell ? 0.45 : 0.24
            ..color = Color.fromRGBO(255, 214, 130, hell ? 1 : 0.3 + 0.35 * puls),
        );
      }
      if (s.zug case final zug?) {
        m
          ..draht(c, zug.weg, neu: true)
          ..ende(c, b.ort(zug.von), zug.von.nr);
        c.drawCircle(zug.weg.last, 0.6, Paint()..color = const Color(0xFFFFE0B0));
      }
    }
    final frei = 1.0 - math.max(z._blatt, z._stein);
    for (final x in s.teile) {
      if (x == z._traegt || x == z._gewaehlt) continue;
      _teil(c, x, frei, t, stark);
    }
    for (final x in [z._gewaehlt, z._traegt]) {
      if (x != null) _teil(c, x, frei, t, stark);
    }
    m
      ..laut(c, t, s.geschafft ? 1 : stark, s.geschafft ? math.min(1, s.vorbei) : 0)
      ..funke(c, s.funke, s.seitFunke);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  void _teil(Canvas c, Radioteil x, double frei, double t, double stark) {
    final m = z._maler!, n = x.seitNein, zupf = z._gezupft == x && z._seitZupf < 0.6 ? 1 - z._seitZupf / 0.6 : 0.0;
    var l = z._lagen[x.nr];
    if (!x.sitzt) {
      if (frei < 0.02) return;
      m.name(c, x, x == z._traegt && z._zieht ? 0 : frei);
      if (frei < 0.98) l = (mitte: l.mitte + Offset(0, (1 - frei) * 14), gross: l.gross * (0.4 + 0.6 * frei));
    }
    final summt = x.platz == Radioplatz.lautsprecher ? stark : 0.0;
    m.teil(
      c,
      x,
      (mitte: l.mitte + Offset((n < 0.7 ? 1.1 * math.sin(n * 34) * (1 - n / 0.7) : 0) + 0.3 * zupf * math.sin(t * 90) + 0.16 * summt * math.sin(t * 70), 0), gross: l.gross),
      hebt: z._hebt[x.nr],
      dreh: z._dreh[x.nr],
      glueht: math.max(x.seitFest < 1 ? 1 - x.seitFest : 0, z._gewaehlt == x ? 0.8 : 0),
    );
  }

  void _rahmen(Canvas c, Rect r, double b, double a) => c.drawRRect(
    RRect.fromRectAndRadius(r.inflate(0.4), const Radius.circular(1.2)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..color = Color.fromRGBO(255, 214, 130, a),
  );

  @override
  bool shouldRepaint(_Maler alt) => true;
}
