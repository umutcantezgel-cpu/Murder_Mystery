import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/hochzeitsbild.dart';
import 'bild/stift.dart';
import 'blicke_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Den Blicken in einem Bild folgen ([BlickeSpiel]). Die Lupe zeigt ein Auge aus
/// der Nähe, ein roter Faden läuft von dort durchs Bild. Geht er durch die
/// Pupille, bleibt er. Mit `rand` liegt der fehlende Streifen aufgerollt davor.
class Blicke extends StatefulWidget {
  const Blicke({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Blicke> createState() => _BlickeState();
}

class _BlickeState extends AufgabeZustand<Blicke> {
  late final BlickeSpiel _spiel = BlickeSpiel(widget.szene)..uebernimm(widget.vorher);
  late int _wer = _spiel.naechster() ?? 0;

  /// Wand und Bild, einmal gerastert, dazu der Streifen für sich.
  ui.Image? _grund, _streifen;
  Size _grundMass = Size.zero;

  /// Eine Einheit des Bilds in Bildpunkten, und wo seine linke obere Ecke hängt.
  double _s = 1;
  Offset _o = Offset.zero;
  Rect _lupe = Rect.zero;

  /// Der Streifen liegt nah vor einem und wird so klein wie das Bild, wenn man ihn hinhält.
  double _nahmass = 1;
  double get _mass => _spiel.angelegt ? 1 : 1 + (_nahmass - 1) * ((_spiel.streifen.dy - 12) / 100).clamp(0, 1);

  double _zeit = 0, _wechsel = 1, _tippZeit = 0;

  /// Seit wann jeder Faden festsitzt, für das Aufleuchten.
  final Map<int, double> _neu = {};
  bool _dreht = false, _zieht = false, _nah = false, _sucht = false;

  /// Wohin man beim Suchen nach der Stelle gerade zeigt. Die Lupe zeigt es groß.
  Offset? _marke, _ziel;
  VoidCallback? _danach;
  double _schluss = 0;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get beschaeftigt => _dreht || _zieht || _sucht;
  @override
  bool get richtig => _spiel.fertig;
  @override
  String anleitung(L l) => l.handgriff_blicke_hilfe;
  @override
  void uebernimm() {
    _spiel.uebernimm(widget.vorher);
    _wer = _spiel.naechster(_wer) ?? _wer;
  }

  @override
  void dispose() {
    _grund?.dispose();
    _streifen?.dispose();
    super.dispose();
  }

  Offset _bild(Offset p) => _o + p * _s;
  Offset _ort(Offset o) => (o - _o) / _s;

  @override
  bool takt(double dt) {
    _zeit += dt;
    if (_wechsel < 1) _wechsel = math.min(1, _wechsel + dt * (ruhig ? 99 : 3.6));
    if (_tippZeit > 0) _tippZeit -= dt;
    for (final k in _neu.keys) {
      _neu[k] = _neu[k]! + dt;
    }
    if (_danach case final d?) {
      _schluss += dt;
      if (_schluss > (ruhig ? 0.3 : (_spiel.rand ? 2.7 : 1.2))) {
        _danach = null;
        d();
      }
    }
    return _wechsel < 1 || _tippZeit > 0 || _danach != null || _neu.values.any((t) => t < 0.8);
  }

  @override
  void feiere(VoidCallback danach) {
    _schluss = 0;
    _danach = danach;
    if (_spiel.rand) Klang.instanz.spiele('stich_enthuellung', laut: 0.5);
  }

  // --- Fäden --------------------------------------------------------------------------

  void _waehle(int i) {
    if (i == _wer) return;
    setState(() {
      _wer = i;
      _wechsel = 0;
      _nah = false;
    });
    Klang.instanz.spiele('blatt', laut: 0.25);
    lebe();
  }

  void _drehe(double w) {
    _spiel.faeden[_wer] = w;
    final nah = _spiel.passt(_wer);
    if (nah && !_nah) {
      Haptics.selection();
      Klang.instanz.spiele('rasten', laut: 0.35, tonhoehe: 1.3);
    }
    _nah = nah;
    lebe();
  }

  void _lasseLos() {
    if (_spiel.halte(_wer)) return _sitzt(_wer);
    if (!_spiel.fest.contains(_wer)) melde(L.of(context).handgriff_blicke_vorbei);
  }

  /// Der Faden bleibt: Gedanke dazu, dann kommt der nächste Mensch an die Reihe.
  void _sitzt(int i) {
    _neu[i] = 0;
    _nah = false;
    Haptics.medium();
    Klang.instanz.spiele('nadelstich', laut: 0.6);
    merke();
    final t = _spiel.leute[i].text;
    if (t.isNotEmpty) melde(t, sekunden: 10);
    final n = _spiel.naechster(i + 1);
    n == null ? lebe() : _waehle(n);
  }

  void _triff(Offset ort) {
    if (_spiel.tippe(ort)) {
      Haptics.medium();
      merke();
      return pruefe();
    }
    fehler++;
    Haptics.heavy();
    Klang.instanz.spiele('stiftfall', laut: 0.5);
    melde(L.of(context).handgriff_blicke_daneben);
  }

  /// Wer am nächsten bei [o] sitzt, wenn es nah genug ist.
  int? _kopf(Offset o) {
    int? w;
    var d = 26.0;
    for (final (i, b) in _spiel.leute.indexed) {
      final a = (_ort(o) - b.augen).distance;
      if (a < d) (w, d) = (i, a);
    }
    return w;
  }

  // --- Finger und Tasten --------------------------------------------------------------

  void _runter(Offset o) {
    if (ende) return;
    if (_spiel.rand) {
      _zieht = true;
      if (!_spiel.ausgerollt) Klang.instanz.spiele('zettel', laut: 0.4);
      return;
    }
    if (_spiel.alleFest) {
      _sucht = true;
      return _zeige(o);
    }
    if ((o - _lupe.center).distance < _lupe.width * 0.74) {
      _dreht = true;
      if (_spiel.fest.contains(_wer)) return;
      return _drehe((o - _lupe.center).direction);
    }
    final w = _kopf(o);
    if (w != null) _waehle(w);
  }

  void _bewege(Offset o, Offset d) {
    if (ende) return;
    if (_zieht) {
      if (!_spiel.ausgerollt) {
        _rolle(d.dy / (_s * _mass * Hochzeitsbild.hoehe));
      } else {
        _schiebe(d / _s);
      }
    } else if (_sucht) {
      _zeige(o);
    } else if (_dreht && !_spiel.fest.contains(_wer)) {
      _drehe((o - _lupe.center).direction);
    }
  }

  /// Die Lupe rückt über das Bild, oder man zeigt in der Lupe selbst.
  void _zeige(Offset o) {
    final v = o - _lupe.center, drin = v.distance < _lupe.width / 2;
    final p = drin ? _lupenort + v / (_s * _nahe) : _ort(o);
    _ziel = Offset(p.dx.clamp(-6, 330), p.dy.clamp(-6, 106));
    if (!drin) _marke = _ziel;
    lebe();
  }

  /// Mitte dessen, was die Lupe beim Suchen zeigt, und wie viel größer.
  Offset get _lupenort => _marke ?? const Offset(236, 62);
  double get _nahe => math.max(2.2, 5.2 / _s);

  void _hoch() {
    final drehte = _dreht;
    _dreht = false;
    if (_sucht) {
      _sucht = false;
      if (_ziel case final p? when !ende) _triff(p);
      return;
    }
    if (_zieht) {
      _zieht = false;
      if (!ende && _spiel.ausgerollt) _legeAn();
    } else if (drehte && !ende && !_spiel.fest.contains(_wer)) {
      _lasseLos();
    }
  }

  void _rolle(double um) {
    final vorher = _spiel.auf;
    _spiel.rolle(um);
    if ((vorher * 9).floor() != (_spiel.auf * 9).floor()) {
      Haptics.selection();
      Klang.instanz.spiele('folie', laut: 0.3);
    }
    if (_spiel.ausgerollt && vorher < 1) {
      _zieht = false;
      Haptics.medium();
      merke();
      final t = szene.text('ausgerollt');
      if (t.isNotEmpty) melde(t, sekunden: 12);
    }
    lebe();
  }

  void _schiebe(Offset um) {
    final p = _spiel.streifen + um;
    _spiel.streifen = Offset(p.dx.clamp(-20, 296), p.dy.clamp(-12, 130));
    final nah = _spiel.liegtAn;
    if (nah && !_nah) Haptics.selection();
    _nah = nah;
    lebe();
  }

  void _legeAn() {
    if (!_spiel.lasseLos()) return;
    Klang.instanz.spiele('stiftsitz', laut: 0.7);
    merke();
    pruefe();
  }

  bool _taste(KeyEvent e) {
    if (ende || e is KeyUpEvent) return false;
    final k = e.logicalKey, druck = handgriffDruck.contains(k);
    if (!druck && !handgriffPfeile.contains(k)) return false;
    final v = Offset(k == LogicalKeyboardKey.arrowRight ? 1 : (k == LogicalKeyboardKey.arrowLeft ? -1 : 0), k == LogicalKeyboardKey.arrowDown ? 1 : (k == LogicalKeyboardKey.arrowUp ? -1 : 0));
    if (_spiel.rand) {
      if (!_spiel.ausgerollt) {
        _rolle(druck ? 0.1 : v.dy * 0.07);
      } else if (druck) {
        _legeAn();
      } else {
        _schiebe(v * 4);
      }
    } else if (_spiel.alleFest) {
      final m = _marke ?? const Offset(200, 50);
      if (druck) {
        if (e is KeyDownEvent) _triff(m);
      } else {
        _marke = _ziel = Offset((m.dx + v.dx * 6).clamp(4, 324), (m.dy + v.dy * 6).clamp(4, 98));
        lebe();
      }
    } else if (druck) {
      if (e is KeyDownEvent) _lasseLos();
    } else if (v.dx != 0) {
      if (!_spiel.fest.contains(_wer)) _drehe(_spiel.faeden[_wer] + v.dx * 4 * math.pi / 180);
    } else {
      _waehle((_wer + v.dy.toInt()) % _spiel.leute.length);
    }
    return true;
  }

  @override
  String? hilf(L l) {
    if (_spiel.rand) {
      if (!_spiel.ausgerollt) {
        _rolle(1);
        return szene.text('ausgerollt', l.handgriff_blicke_hilfe_anlegen);
      }
      _spiel.streifen = BlickeSpiel.platz;
      _legeAn();
      return l.handgriff_blicke_hilfe_anlegen;
    }
    if (_spiel.alleFest) {
      if (_tippZeit <= 0) {
        _tippZeit = 12;
        return l.handgriff_blicke_tipp_treffen;
      }
      _triff(Hochzeitsbild.hund);
      return l.handgriff_blicke_tipp_treffen;
    }
    final i = _spiel.fest.contains(_wer) ? _spiel.naechster()! : _wer, b = _spiel.leute[i];
    _spiel.lege(i);
    _sitzt(i);
    return b.text.isEmpty ? l.handgriff_blicke_tipp_faden(b.name) : b.text;
  }

  // --- Aufbau -------------------------------------------------------------------------

  void _teile(Size g, EdgeInsets polster) {
    final oben = polster.top + HandgriffRahmen.oben, frei = Rect.fromLTRB(10, oben, g.width - 10, math.max(oben + 260, g.height - polster.bottom - HandgriffRahmen.unten - 44));
    const rahmen = 9.0;
    if (_spiel.rand) {
      _s = math.min(frei.width / 340, frei.height / 224);
      _nahmass = ((frei.height / _s - 122) / 104).clamp(1, 2.4);
      _o = Offset(frei.center.dx - 160 * _s, frei.top + (frei.height - (119 + 104 * _nahmass) * _s) / 2);
      final y = _o.dy + 118 * _s, r = math.min((frei.bottom - y) / 2.1, frei.width * 0.36);
      _lupe = Rect.fromCircle(center: Offset(frei.center.dx, y + r * 1.04), radius: r);
      return;
    }
    if (frei.width > frei.height * 1.25) {
      final r = math.min(frei.height * 0.4, frei.width * 0.16);
      _lupe = Rect.fromCircle(center: Offset(frei.left + r * 1.3, frei.center.dy), radius: r);
      final links = _lupe.right + r * 0.42;
      _s = math.min((frei.right - links) / (328 + 2 * rahmen), frei.height / 124);
      _o = Offset(links + ((frei.right - links) - (328 + 2 * rahmen) * _s) / 2 + rahmen * _s, frei.center.dy - 54 * _s);
    } else {
      _s = math.min(frei.width / (328 + 2 * rahmen), frei.height * 0.42 / 116);
      final r = math.min(frei.width * 0.36, (frei.height - 132 * _s) / 2 / 1.24), h = 118 * _s + 2.5 * r, y = frei.top + math.max(0.0, (frei.height - h) / 2);
      _o = Offset(frei.left + rahmen * _s + (frei.width - (328 + 2 * rahmen) * _s) / 2, y + 8 * _s);
      _lupe = Rect.fromCircle(center: Offset(frei.center.dx, y + 118 * _s + r * 1.26), radius: r);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), sp = _spiel;
    final wer = sp.leute.isEmpty ? null : sp.leute[_wer];
    final hinweis = sp.rand
        ? (sp.ausgerollt ? l.handgriff_blicke_hilfe_anlegen : l.handgriff_blicke_hilfe_rolle)
        : (sp.alleFest ? l.handgriff_blicke_hilfe_treffen : l.handgriff_blicke_hilfe_faden(wer?.name ?? ''));
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: sp.rand ? null : l.handgriff_blicke_stand(sp.fest.length, sp.leute.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      meldung: meldung ?? (ende ? null : hinweis),
      szene: LayoutBuilder(
        builder: (context, box) {
          final g = box.biggest;
          _teile(g, MediaQuery.paddingOf(context));
          if (_grund == null || _grundMass != g) {
            _grund?.dispose();
            _streifen?.dispose();
            _grundMass = g;
            final dichte = math.min(2.0, MediaQuery.devicePixelRatioOf(context));
            _grund = _maleWand(g, dichte);
            _streifen = sp.rand ? _maleStreifen(dichte) : null;
          }
          return Semantics(
            container: true,
            label: sp.rand ? hinweis : (sp.alleFest ? l.handgriff_blicke_hilfe_treffen : l.handgriff_blicke_ansage(wer?.name ?? '', (sp.faeden[_wer] * 180 / math.pi).round())),
            child: GestureDetector(
              key: const Key('hochzeitsbild'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onPanDown: (d) => _runter(d.localPosition),
              onPanUpdate: (d) => _bewege(d.localPosition, d.delta),
              onPanEnd: (_) => _hoch(),
              onPanCancel: _hoch,
              child: CustomPaint(size: g, painter: _BildMaler(this, l)),
            ),
          );
        },
      ),
    );
  }

  // --- Was stillhält ------------------------------------------------------------------

  static const _wand = Color(0xFF35524C);

  ui.Image _maleWand(Size g, double k) => rastere(g * k, (c) {
    c.scale(k);
    final z = Stift(c, 88).z, m = _bild(const Offset(150, 30));
    c.drawRect(Offset.zero & g, Paint()..color = _wand);
    // Stofftapete: schmale Streifen, kaum zu sehen.
    for (var x = 0.0; x < g.width; x += 22) {
      c.drawRect(Rect.fromLTWH(x, 0, 11, g.height), Paint()..color = const Color(0x0AFFFFFF));
    }
    for (var i = 0; i < 900; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
      c.drawLine(o, o.translate(0, z.zwischen(4, 16)), Paint()..color = const Color(0x08000000)..strokeWidth = 1);
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(m, math.max(g.width, 330 * _s) * 0.72, const [Color(0x66FFE7B0), Color(0x14FFE7B0), Color(0x8C06110F)], const [0, 0.45, 1]));
    c
      ..save()
      ..translate(_o.dx, _o.dy)
      ..scale(_s);
    const b = Hochzeitsbild.schnitt, h = Hochzeitsbild.hoehe;
    final s = Stift(c, 12);
    if (_spiel.rand) {
      // Ohne Rahmen, mit einer Schnittkante aus hellen Fäden.
      s.schatten(Path()..addRect(const Rect.fromLTWH(0, 0, b, h)), h: 2.4, staerke: 0.6);
    } else {
      final aussen = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-8, -8, b + 8, h + 8), const Radius.circular(1.4)));
      s
        ..schatten(aussen, h: 4, staerke: 0.6)
        ..metall(aussen, const Color(0xFFB98B3C), h: 0)
        ..linie(Path()..addRect(const Rect.fromLTRB(-5.6, -5.6, b + 5.6, h + 5.6)), const Color(0x88FFE6A6), 0.7)
        ..linie(Path()..addRect(const Rect.fromLTRB(-3.6, -3.6, b + 3.6, h + 3.6)), const Color(0x885A3A10), 1);
      for (final e in const [Offset(-4.8, -4.8), Offset(b + 4.8, -4.8), Offset(-4.8, h + 4.8), Offset(b + 4.8, h + 4.8)]) {
        s.metall(kreisPfad(e, 3), const Color(0xFFD0A34E), h: 0.3);
      }
      c.drawRect(const Rect.fromLTRB(-1.4, -1.4, b + 1.4, h + 1.4), Paint()..color = const Color(0xFF2A1C0E));
    }
    c
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, b, h));
    Hochzeitsbild.male(c);
    c.restore();
    if (_spiel.rand) _fransen(s, b, 1);
    _tafel(c, s, szene.text('tafel'), _spiel.rand ? const Rect.fromLTRB(226, 103, b, 113) : const Rect.fromLTRB(224, h + 1.2, b, h + 11.2), rechtsAuf: false);
    if (!_spiel.rand) {
      // Licht der Bilderlampe auf dem Rahmen.
      c.drawRect(const Rect.fromLTRB(-8, -8, b + 8, 40), Paint()..shader = ui.Gradient.linear(const Offset(0, -8), const Offset(0, 40), const [Color(0x33FFF2CC), Color(0x00FFF2CC)]));
    }
    c.restore();
  });

  /// Platte mit dem Titel. Sie ist an einer Seite abgesägt.
  static void _tafel(Canvas c, Stift s, String text, Rect r, {required bool rechtsAuf}) {
    if (text.isEmpty) return;
    s.metall(Path()..addRect(r), const Color(0xFFD9B25F), h: 0.6);
    s.kreis(Offset(rechtsAuf ? r.right - 2.4 : r.left + 2.4, r.center.dy), 0.7, const Color(0xFF6A4A18));
    final p = TextPainter(text: TextSpan(text: text, style: const TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: 40, fontWeight: FontWeight.w600, color: Color(0xFF3A2608))), textDirection: TextDirection.ltr)..layout();
    final k = math.min(0.145, (r.width - 7) / p.width);
    c
      ..save()
      ..translate(rechtsAuf ? r.left + 1.6 : r.right - 1.6 - p.width * k, r.center.dy - p.height * k / 2)
      ..scale(k);
    p.paint(c, Offset.zero);
    c.restore();
    p.dispose();
  }

  static void _fransen(Stift s, double x, double seite) {
    for (var y = 0.4; y < Hochzeitsbild.hoehe; y += 0.7) {
      s.c.drawLine(Offset(x, y), Offset(x + seite * s.z.zwischen(0.5, 2.2), y + s.z.zwischen(-0.4, 0.4)), Paint()..strokeWidth = 0.22..color = const Color(0xFFE9DEC4));
    }
  }

  /// Der Streifen lag im Dunkeln, seine Farben sind frischer. Links und unten ist Platz für Fransen und Platte.
  static const _luft = 3.0, _streifenHoch = 116.0;
  ui.Image _maleStreifen(double k) => rastere(Size((Hochzeitsbild.breite - Hochzeitsbild.schnitt + _luft + 1) * _s * _nahmass * k, _streifenHoch * _s * _nahmass * k), (c) {
    c
      ..scale(_s * _nahmass * k)
      ..translate(_luft, 0);
    const b = Hochzeitsbild.breite - Hochzeitsbild.schnitt;
    c
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, b, Hochzeitsbild.hoehe))
      ..translate(-Hochzeitsbild.schnitt, 0);
    Hochzeitsbild.male(c);
    c.drawRect(const Rect.fromLTRB(278, 0, 322, 100), Paint()..blendMode = BlendMode.softLight..color = const Color(0x38FFFFFF));
    c.restore();
    final s = Stift(c, 13);
    _fransen(s, 0, -1);
    _tafel(c, s, szene.text('tafel_rest'), const Rect.fromLTRB(0, 103, b + 0.6, 113), rechtsAuf: true);
  });
}

class _BildMaler extends CustomPainter {
  _BildMaler(this.z, this.l);

  final _BlickeState z;
  final L l;

  static const _faden = Color(0xFFC8332E), _gold = Color(0xFFFFD58A);

  @override
  void paint(Canvas c, Size g) {
    final sp = z._spiel;
    if (z._grund case final b?) c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    if (sp.rand) return _rand(c, g);
    _faeden(c, 1);
    if (!sp.alleFest) _kopfring(c, z._bild(sp.leute[z._wer].augen));
    if (sp.alleFest) _treffen(c);
    sp.alleFest ? _suchlupe(c, g) : _lupe(c);
  }

  void _faeden(Canvas c, double fein) {
    final sp = z._spiel;
    for (final (i, b) in sp.leute.indexed) {
      final an = i == z._wer && !sp.alleFest;
      if (!sp.fest.contains(i) && !an) continue;
      final a = z._bild(b.augen), fest = sp.fest.contains(i);
      final e = fest && !b.hinaus ? z._bild(Hochzeitsbild.ziel(b.id)) : z._bild(_ende(b.augen, sp.faeden[i], fest && b.hinaus));
      final neu = z._neu[i] ?? 9;
      _strang(c, a, e, dick: (an ? 2.4 : 1.7) * fein, blass: fest ? 1 : 0.8, glanz: (1 - neu / 0.8).clamp(0, 1));
      c
        ..drawCircle(a, 3.4, Paint()..color = const Color(0xFF3A2608))
        ..drawCircle(a, 2.5, Paint()..color = _gold);
    }
  }

  /// Wenn alle Fäden hängen, vergrößert die Lupe das Bild an der Stelle, auf die man zeigt.
  void _suchlupe(Canvas c, Size g) {
    final r = z._lupe.width / 2, m = z._lupe.center, k = z._nahe;
    _glasUnten(c, m, r);
    c
      ..save()
      ..clipPath(kreisPfad(m, r))
      ..translate(m.dx, m.dy)
      ..scale(k)
      ..translate(-z._bild(z._lupenort).dx, -z._bild(z._lupenort).dy);
    if (z._grund case final b?) c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    _faeden(c, 0.6);
    c.restore();
    _glasOben(c, m, r);
  }

  /// Bis zum Rand der Wand, die man sieht, oder ein Stück über das Treffen hinaus.
  Offset _ende(Offset von, double w, bool treffen) {
    final d = Offset(math.cos(w), math.sin(w));
    if (treffen) return von + d * ((Hochzeitsbild.hund - von).distance + 9);
    var weit = 400.0;
    if (d.dx > 0.001) weit = math.min(weit, (330 - von.dx) / d.dx);
    if (d.dx < -0.001) weit = math.min(weit, (-6 - von.dx) / d.dx);
    if (d.dy > 0.001) weit = math.min(weit, (106 - von.dy) / d.dy);
    if (d.dy < -0.001) weit = math.min(weit, (-6 - von.dy) / d.dy);
    return von + d * weit;
  }

  void _strang(Canvas c, Offset a, Offset b, {double dick = 2, double blass = 1, double glanz = 0}) {
    c
      ..drawLine(a.translate(1.2, 2), b.translate(1.6, 3), Paint()..color = const Color(0x55000000)..strokeWidth = dick * 1.1..strokeCap = StrokeCap.round)
      ..drawLine(a, b, Paint()..color = const Color(0xFF5E0F12).withValues(alpha: blass)..strokeWidth = dick + 0.8..strokeCap = StrokeCap.round)
      ..drawLine(a, b, Paint()..color = _faden.withValues(alpha: blass)..strokeWidth = dick * 0.72..strokeCap = StrokeCap.round);
    if (glanz > 0) c.drawLine(a, b, Paint()..color = _gold.withValues(alpha: 0.85 * glanz)..strokeWidth = dick * 2.4..strokeCap = StrokeCap.round..blendMode = BlendMode.plus);
  }

  void _kopfring(Canvas c, Offset m) {
    final r = Rect.fromCenter(center: m.translate(0, 1.5 * z._s), width: 25 * z._s, height: 31 * z._s);
    c
      ..drawOval(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0x55000000))
      ..drawOval(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = _gold);
  }

  void _treffen(Canvas c) {
    final m = z._bild(Hochzeitsbild.hund);
    if (z._spiel.getroffen) {
      final t = z.ruhig ? 1.0 : Curves.easeOut.transform((z._schluss / 0.9).clamp(0, 1)), r = (4 + 26 * t) * math.max(1, z._s * 0.7);
      c
        ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m, r, [_gold.withValues(alpha: 0.55), _gold.withValues(alpha: 0)]))
        ..drawCircle(m, 6, Paint()..color = const Color(0xFF3A2608))
        ..drawCircle(m, 4.6, Paint()..color = _gold);
      return;
    }
    if (z._tippZeit > 0) {
      final t = z.ruhig ? 0.5 : 0.5 + 0.5 * math.sin(z._zeit * 4);
      c.drawCircle(m, (15 + 4 * t) * math.max(1, z._s * 0.7), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _gold.withValues(alpha: 0.5 + 0.4 * t));
    }
    if (z._marke case final o?) {
      final p = z._bild(o), s = Paint()..color = _gold..strokeWidth = 2.2;
      c
        ..drawCircle(p, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = _gold)
        ..drawLine(p.translate(-19, 0), p.translate(-7, 0), s)
        ..drawLine(p.translate(7, 0), p.translate(19, 0), s)
        ..drawLine(p.translate(0, -19), p.translate(0, -7), s)
        ..drawLine(p.translate(0, 7), p.translate(0, 19), s);
    }
  }

  // --- Die Lupe -----------------------------------------------------------------------

  void _lupe(Canvas c) {
    final sp = z._spiel, r = z._lupe.width / 2, m = z._lupe.center, b = sp.leute[z._wer], w = sp.faeden[z._wer], fest = sp.fest.contains(z._wer), nah = fest || sp.passt(z._wer);
    _glasUnten(c, m, r);
    c
      ..save()
      ..clipPath(kreisPfad(m, r))
      ..translate(m.dx, m.dy)
      ..scale(r / 60);
    final t = Curves.easeOut.transform(z._wechsel);
    if (t < 1) c.translate(0, (1 - t) * 10);
    _auge(c, Hochzeitsbild.gaeste[b.id]!, b.winkel);
    if (t < 1) c.drawCircle(Offset.zero, 80, Paint()..color = const Color(0xFF1B2A27).withValues(alpha: 1 - t));
    c.restore();
    // Der Faden: vom Stift in der Mitte bis zur Wollkugel vor dem Rand.
    final d = Offset(math.cos(w), math.sin(w)), k = m + d * r * 1.2;
    _strang(c, m, k, dick: math.max(3, r * 0.028), glanz: nah && !fest ? 0.45 : 0);
    _glasOben(c, m, r);
    c
      ..drawCircle(m, r * 0.045, Paint()..color = const Color(0xFF3A2608))
      ..drawCircle(m, r * 0.034, Paint()..color = _gold);
    _knaeuel(c, k, math.max(13, r * 0.115), nah);
    _name(c, b.name, Offset(m.dx, m.dy + r * 0.8), r);
  }

  /// Griff und Schatten der Lupe.
  void _glasUnten(Canvas c, Offset m, double r) {
    const griff = 0.86;
    final a = m + Offset(math.cos(griff), math.sin(griff)) * r * 1.02, e = m + Offset(math.cos(griff), math.sin(griff)) * r * 1.5;
    c
      ..drawCircle(m.translate(4, 8), r * 1.04, Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10))
      ..drawLine(a, e, Paint()..strokeWidth = r * 0.17..strokeCap = StrokeCap.round..shader = ui.Gradient.linear(a, e, const [Color(0xFF7A4A28), Color(0xFF3A2114)]));
  }

  /// Rand aus Messing und ein Glanz auf dem Glas.
  void _glasOben(Canvas c, Offset m, double r) {
    c
      ..drawCircle(m, r, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.085..shader = ui.Gradient.sweep(m, const [Color(0xFFF3D88E), Color(0xFF9A6E2A), Color(0xFFE9C46E), Color(0xFF7A5420), Color(0xFFF3D88E)], const [0, 0.25, 0.5, 0.75, 1]))
      ..drawCircle(m, r * 0.957, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x99402A0C))
      ..drawCircle(m, r * 1.043, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x99402A0C));
    c.save();
    c.clipPath(kreisPfad(m, r * 0.95));
    c.drawOval(Rect.fromCenter(center: m.translate(-r * 0.34, -r * 0.72), width: r * 1.1, height: r * 0.42), Paint()..color = const Color(0x1FFFFFFF));
    c.restore();
  }

  void _knaeuel(Canvas c, Offset m, double r, bool nah) {
    if (nah) c.drawCircle(m, r * 2, Paint()..shader = ui.Gradient.radial(m, r * 2, [_gold.withValues(alpha: 0.75), _gold.withValues(alpha: 0)]));
    c
      ..drawCircle(m.translate(1.5, 3), r, Paint()..color = const Color(0x66000000))
      ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m.translate(-r * 0.4, -r * 0.4), r * 1.7, const [Color(0xFFE8605A), _faden, Color(0xFF6E1418)], const [0, 0.45, 1]));
    c.save();
    c.clipPath(kreisPfad(m, r));
    for (var i = -3; i <= 3; i++) {
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..color = const Color(0x665E0F12);
      c
        ..drawArc(Rect.fromCenter(center: m.translate(i * r * 0.34, 0), width: r * 1.5, height: r * 2.4), 1.2, 1.9, false, p)
        ..drawArc(Rect.fromCenter(center: m.translate(0, i * r * 0.34), width: r * 2.4, height: r * 1.4), -0.4, 1.9, false, p);
    }
    c.restore();
  }

  void _name(Canvas c, String t, Offset m, double r) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: (r * 0.12).clamp(12, 17), fontWeight: FontWeight.w800, color: const Color(0xFF3A2608))), textDirection: TextDirection.ltr, maxLines: 1, ellipsis: '…')..layout(maxWidth: r * 1.3);
    final k = Rect.fromCenter(center: m, width: p.width + 22, height: p.height + 9), s = Stift(c, 3);
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(5))), const Color(0xFFE3BE6C), h: 1.4, kante: 1);
    p.paint(c, k.center - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  /// Ein lachendes Auge, so nah, dass man jeden Pinselstrich sieht. Rand bei 60.
  void _auge(Canvas c, Hochzeitsgast g, double w) {
    final v = Offset(math.cos(w), math.sin(w)), seite = g.links ? -1.0 : 1.0;
    final haut = Color(0xFF000000 | int.parse(g.look.skin.substring(1), radix: 16)), haar = Color(0xFF000000 | int.parse(g.look.hair.substring(1), radix: 16));
    final frau = g.look.gender == 'w', kind = g.look.build == 'child', alt = haar.computeLuminance() > 0.33 && (haar.r - haar.b).abs() < 0.12;
    final s = Stift(c, g.x.round()), warm = misch(haut, const Color(0xFFB0563C), 0.55);
    c.drawRect(const Rect.fromLTRB(-62, -62, 62, 62), Paint()..shader = ui.Gradient.radial(Offset(-14 * seite, 26), 96, [ton(haut, 0.22), haut, ton(warm, -0.18)], const [0, 0.45, 1]));
    c.save();
    if (seite < 0) c.scale(-1, 1);
    // Ab hier schaut jedes Auge nach rechts, die Nase liegt rechts.
    final h = Offset(v.dx * seite, v.dy);
    void hauch(Offset o, double rx, double ry, Color f, double a) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1, ry / rx)
        ..drawCircle(Offset.zero, rx, Paint()..shader = ui.Gradient.radial(Offset.zero, rx, [f.withValues(alpha: a), f.withValues(alpha: 0)]))
        ..restore();
    }

    hauch(const Offset(52, -4), 26, 60, ton(warm, -0.35), 0.75);
    hauch(const Offset(4, -22), 50, 20, ton(warm, -0.3), 0.6);
    hauch(const Offset(-8, 40), 46, 20, const Color(0xFFFFFFFF), 0.28);
    hauch(const Offset(-16, 48), 40, 22, const Color(0xFFE0705E), kind ? 0.5 : 0.34);
    // Pinselzüge der Haut folgen der Wange.
    for (var i = 0; i < 230; i++) {
      final o = Offset(s.z.zwischen(-62, 62), s.z.zwischen(-62, 62)), a = math.atan2(o.dy - 6, o.dx) + math.pi / 2, l = s.z.zwischen(5, 15);
      c.drawLine(o, o + Offset(math.cos(a), math.sin(a) * 0.6) * l, Paint()..strokeWidth = s.z.zwischen(1.4, 4)..strokeCap = StrokeCap.round..color = (i % 3 == 0 ? ton(warm, -0.1) : ton(haut, i.isEven ? 0.3 : -0.12)).withValues(alpha: 0.16));
    }
    const oben = -25.0, unten = 22.0;
    final auge = Path()
      ..moveTo(-38, 5)
      ..cubicTo(-24, oben - 5, 14, oben - 7, 37, 7)
      ..cubicTo(20, unten + 5, -20, unten + 4, -38, 5)
      ..close();
    c
      ..drawPath(auge, Paint()..color = const Color(0xFFF1EADF))
      ..save()
      ..clipPath(auge);
    hauch(const Offset(-34, 8), 20, 20, const Color(0xFFB98A78), 0.55);
    hauch(const Offset(34, 8), 18, 18, const Color(0xFFC98A7A), 0.7);
    final iris = h * 16;
    c.drawCircle(iris, 15.5, Paint()..shader = ui.Gradient.radial(iris.translate(2, 4), 17, [ton(g.iris, 0.42), g.iris, ton(g.iris, -0.6)], const [0, 0.55, 1]));
    for (var i = 0; i < 34; i++) {
      final a = i / 34 * 2 * math.pi, d = Offset(math.cos(a), math.sin(a));
      c.drawLine(iris + d * 7, iris + d * s.z.zwischen(11, 15), Paint()..strokeWidth = 0.9..color = ton(g.iris, i.isEven ? 0.5 : -0.5).withValues(alpha: 0.5));
    }
    c
      ..drawCircle(iris, 15.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = ton(g.iris, -0.72))
      ..drawCircle(iris, 7.2, Paint()..color = const Color(0xFF0C090A))
      ..drawRect(const Rect.fromLTRB(-40, -32, 40, -2), Paint()..shader = ui.Gradient.linear(const Offset(0, -24), const Offset(0, -2), const [Color(0x993A2218), Color(0x003A2218)]))
      ..drawCircle(iris.translate(-5, -5.6), 3, Paint()..color = const Color(0xF2FFFFFF))
      ..drawCircle(iris.translate(5, 6), 1.5, Paint()..color = const Color(0x88FFFFFF))
      ..restore();
    s.kreis(const Offset(34, 7), 2.6, const Color(0xFFD98F80));
    // Lider: Das untere schiebt sich beim Lachen hoch.
    final wimper = misch(const Color(0xFF1C1210), ton(haar, -0.5), 0.4);
    s
      ..linie(Path()..moveTo(-39, 6)..cubicTo(-24, oben - 5, 14, oben - 7, 37, 7), wimper, frau ? 4.2 : 3)
      ..linie(Path()..moveTo(-36, 8)..cubicTo(-20, unten + 5, 20, unten + 6, 34, 9), warm.withValues(alpha: 0.85), 1.6)
      ..linie(Path()..moveTo(-36, -9)..cubicTo(-22, oben - 16, 16, oben - 17, 38, -6), ton(warm, -0.25).withValues(alpha: 0.8), 1.8)
      ..linie(Path()..moveTo(-30, 21)..quadraticBezierTo(0, 37, 30, 21), warm.withValues(alpha: 0.6), 1.8);
    if (frau) {
      for (var i = 0; i < 8; i++) {
        final t = i / 8, o = Offset(-38 + 46 * t, 5 - 25 * math.sin(math.min(1, t * 1.05) * 1.5));
        s.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx - 5 + 3 * t, o.dy - 3, o.dx - 9 + 8 * t, o.dy - 8 + t * 1.5), wimper, 1.5);
      }
    }
    // Lachfalten.
    for (var i = 0; i < (kind ? 2 : (alt ? 6 : 4)); i++) {
      final y = -6.0 + i * (alt ? 5 : 6);
      s.linie(Path()..moveTo(-42, y * 0.5 + 4)..quadraticBezierTo(-50, y * 0.8 + 3, -60, y * 1.7 + 1), ton(warm, -0.2).withValues(alpha: kind ? 0.35 : 0.65), alt ? 1.7 : 1.3);
    }
    if (alt) {
      s.linie(Path()..moveTo(-26, 30)..quadraticBezierTo(2, 45, 32, 28), ton(warm, -0.15).withValues(alpha: 0.5), 1.5);
    }
    // Braue aus einzelnen Strichen.
    final braue = alt ? ton(haar, -0.1) : ton(haar, -0.25);
    for (var i = 0; i < (frau ? 34 : 52); i++) {
      final t = i / (frau ? 34 : 52), o = Offset(-44 + 84 * t, -44 - 11 * math.sin(t * 2.7) + s.z.zwischen(-2.6, 2.6) * (frau ? 0.7 : 1.4));
      s.linie(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx - 7, o.dy - 3 + 5 * (1 - t)), braue.withValues(alpha: 0.8), frau ? 1.8 : 2.4);
    }
    if (kind) {
      // Sommersprossen, und Sahne von der Torte.
      for (var i = 0; i < 12; i++) {
        s.kreis(Offset(s.z.zwischen(-34, 26), s.z.zwischen(32, 52)), s.z.zwischen(0.8, 1.6), const Color(0x88A8643C));
      }
      s.koerper(s.klecks(const Offset(-30, 44), 7, 5), const Color(0xFFFFF8EA), h: 1);
    }
    if ((g.look.feature ?? '').contains('Brille') && !(g.look.feature ?? '').contains('ohne')) {
      c.drawCircle(const Offset(0, 2), 50, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0xFF2B2220));
      c.drawCircle(const Offset(0, 2), 50, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x88D8B070));
      c.drawArc(Rect.fromCircle(center: const Offset(0, 2), radius: 43), -2.7, 0.8, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = const Color(0x44FFFFFF));
    }
    c.restore();
    // Leinwand und feine Risse im alten Firnis.
    final faden = Paint()..strokeWidth = 0.5..color = const Color(0x14201408);
    for (var x = -60.0; x < 60; x += 2.4) {
      c
        ..drawLine(Offset(x, -60), Offset(x, 60), faden)
        ..drawLine(Offset(-60, x), Offset(60, x), faden);
    }
    for (var i = 0; i < 16; i++) {
      var o = Offset(s.z.zwischen(-60, 60), s.z.zwischen(-60, 60));
      final p = Path()..moveTo(o.dx, o.dy);
      for (var k = 0; k < 4; k++) {
        o += Offset(s.z.zwischen(-9, 9), s.z.zwischen(-9, 9));
        p.lineTo(o.dx, o.dy);
      }
      s.linie(p, const Color(0x33402818), 0.4);
    }
  }

  // --- Der Streifen -------------------------------------------------------------------

  void _rand(Canvas c, Size g) {
    final sp = z._spiel, s = z._s, b = z._streifen;
    if (b == null) return;
    const breit = Hochzeitsbild.breite - Hochzeitsbild.schnitt, hoch = Hochzeitsbild.hoehe;
    final weg = (sp.streifen - BlickeSpiel.platz).distance, dreh = sp.angelegt ? 0.0 : (weg / 90).clamp(0, 1) * -0.055;
    final o = z._bild(sp.streifen), auf = sp.auf;
    if (!sp.angelegt) {
      // Wohin er gehört.
      final p = Path()..addRect(z._bild(BlickeSpiel.platz) & const Size(breit, hoch) * s);
      c.drawPath(p, Paint()..color = const Color(0x22FFE9B8));
      _gestrichelt(c, Rect.fromLTWH(z._bild(BlickeSpiel.platz).dx, z._bild(BlickeSpiel.platz).dy, breit * s, hoch * s), sp.ausgerollt && z._nah ? _gold : const Color(0x99FFE9B8));
    }
    c
      ..save()
      ..translate(o.dx + breit * s / 2, o.dy)
      ..rotate(dreh)
      ..scale(z._mass)
      ..translate(-breit * s / 2, 0);
    final sicht = auf >= 1 ? _BlickeState._streifenHoch : auf * hoch;
    if (sicht > 0) {
      c.drawRect(Rect.fromLTWH(2, 4, breit * s, math.min(sicht, hoch) * s), Paint()..color = Color.fromRGBO(0, 0, 0, sp.angelegt ? 0 : 0.45)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      _streifen(c, b, sicht);
    }
    if (auf < 1) _rolle(c, Offset(breit * s / 2, auf * hoch * s), breit * s, (4.2 + 4.2 * (1 - auf)) * s);
    c.restore();
    if (!sp.angelegt) return;
    _alleFaeden(c);
    // Die Lupe zeigt, was da gelacht hat und worüber.
    final gross = z.ruhig ? 1.0 : Curves.easeOutBack.transform((_zeit / 0.5).clamp(0, 1)), r = z._lupe.width / 2 * gross, m = z._lupe.center;
    if (r < 2) return;
    _glasUnten(c, m, r);
    final mitte = z._bild(const Offset(287, 60)), k = r * 2 / (92 * s);
    c
      ..save()
      ..clipPath(kreisPfad(m, r))
      ..translate(m.dx, m.dy)
      ..scale(k)
      ..translate(-mitte.dx, -mitte.dy);
    if (z._grund case final w?) c.drawImageRect(w, Offset.zero & Size(w.width.toDouble(), w.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    c.translate(z._bild(BlickeSpiel.platz).dx, z._o.dy);
    _streifen(c, b, _BlickeState._streifenHoch);
    c.restore();
    _glasOben(c, m, r);
  }

  /// Sekunden seit dem Anlegen.
  double get _zeit => z.ruhig || z._danach == null && z._schluss == 0 ? 9.0 : z._schluss;

  void _streifen(Canvas c, ui.Image b, double sicht) => c.drawImageRect(
    b,
    Rect.fromLTWH(0, 0, b.width.toDouble(), b.height * sicht / _BlickeState._streifenHoch),
    Rect.fromLTWH(-_BlickeState._luft * z._s, 0, (Hochzeitsbild.breite - Hochzeitsbild.schnitt + _BlickeState._luft + 1) * z._s, sicht * z._s),
    Paint()..filterQuality = FilterQuality.medium,
  );

  void _gestrichelt(Canvas c, Rect r, Color f) {
    final p = Paint()..color = f..strokeWidth = 1.6;
    for (final (a, e) in [(r.topLeft, r.topRight), (r.topRight, r.bottomRight), (r.bottomLeft, r.bottomRight)]) {
      final n = ((e - a).distance / 9).floor();
      for (var i = 0; i < n; i++) {
        c.drawLine(Offset.lerp(a, e, i / n)!, Offset.lerp(a, e, (i + 0.55) / n)!, p);
      }
    }
  }

  /// Die Rolle, wie sie aus der Röhre kommt: außen die nackte Leinwand.
  void _rolle(Canvas c, Offset m, double breit, double r) {
    final k = Rect.fromCenter(center: m, width: breit + 2, height: r * 2);
    c
      ..drawRRect(RRect.fromRectAndRadius(k.shift(const Offset(3, 7)), Radius.circular(r * 0.4)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawRRect(RRect.fromRectAndRadius(k, Radius.circular(r * 0.25)), Paint()..shader = ui.Gradient.linear(k.topCenter, k.bottomCenter, const [Color(0xFF9C8864), Color(0xFFF0E3C2), Color(0xFFD3C09A), Color(0xFF7A6846)], const [0, 0.3, 0.62, 1]));
    for (var x = k.left + 3; x < k.right; x += 4) {
      c.drawLine(Offset(x, k.top + 1), Offset(x, k.bottom - 1), Paint()..color = const Color(0x145A4420)..strokeWidth = 1);
    }
    for (final x in [k.left + 1, k.right - 1]) {
      for (var i = 0; i < 3; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(x, m.dy), width: r * (0.5 - i * 0.14), height: r * (1.86 - i * 0.56)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xCC6B5836));
      }
    }
    if (!z._zieht && z._spiel.auf == 0) {
      final p = Paint()..color = _gold..strokeWidth = 3..strokeCap = StrokeCap.round, y = k.bottom + 10;
      c
        ..drawLine(Offset(m.dx, y), Offset(m.dx, y + 18), p)
        ..drawLine(Offset(m.dx - 7, y + 11), Offset(m.dx, y + 18), p)
        ..drawLine(Offset(m.dx + 7, y + 11), Offset(m.dx, y + 18), p);
    }
  }

  /// Zum Schluss laufen alle Blicke noch einmal los, und jetzt ist dort jemand.
  void _alleFaeden(Canvas c) {
    final zeit = _zeit;
    var i = 0;
    for (final e in Hochzeitsbild.gaeste.entries) {
      if (e.value.nach.isNotEmpty) continue;
      final t = Curves.easeInOut.transform(((zeit - 0.35 - 0.12 * i++) / 0.7).clamp(0, 1));
      if (t <= 0) continue;
      final a = z._bild(e.value.augen), b = z._bild(Hochzeitsbild.hund);
      _strang(c, a, Offset.lerp(a, b, t)!, dick: 1.6, blass: 0.85);
    }
    final t = ((zeit - 1.6) / 0.6).clamp(0.0, 1.0), m = z._bild(Hochzeitsbild.hund);
    if (t > 0) {
      final r = 16 * z._s * (0.7 + 0.3 * t);
      c.drawCircle(m, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _gold.withValues(alpha: t));
    }
  }

  @override
  bool shouldRepaint(_BildMaler alt) => true;
}
