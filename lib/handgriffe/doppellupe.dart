import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/doppellupe.dart';
import 'bild/stift.dart' show rastere;
import 'doppellupe_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Zwei Schriften vergleichen, bis sich zwei halbe Buchstaben zu einem fügen ([DoppellupeSpiel]).
class Doppellupe extends StatefulWidget {
  const Doppellupe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Doppellupe> createState() => _DoppellupeState();
}

/// Woran gerade jemand anfasst.
enum _Griff { naht, glas, blatt }

class _DoppellupeState extends HandgriffZustand<Doppellupe> {
  late final _spiel = DoppellupeSpiel(widget.szene);
  late final _bilder = [for (final b in _spiel.blaetter) Blattbild(b)];

  /// Für Tests.
  DoppellupeSpiel get spiel => _spiel;
  Lupenplan get plan => _plan!;
  List<Offset> get sicht => _sicht;
  double get naht => _naht;

  /// Wo der Buchstabe [n] auf dem kleinen Blatt [seite] steht.
  Offset klein(int seite, int n) {
    final (m, o) = _bilder[seite].klein(_plan!.blatt[seite]);
    return o + (_bilder[seite].orte[_spiel.blaetter[seite].zeichen[n]]! + const Offset(0, -0.26)) * m;
  }

  Lupenplan? _plan;
  Size? _groesse;
  ui.Image? _tisch, _ring;
  Offset _zeiger = Offset.zero, _davor = Offset.zero;
  bool _begonnen = false, _ende = false;
  _Griff? _griff;
  int _seite = 0;

  /// Welche Stelle des Blatts gerade unter der Mitte liegt, in Geviert, und wohin es von selbst rutscht.
  late final _sicht = [
    for (final b in _bilder) Offset(b.groesse.width / 2 + 0.31, b.orte.values.first.dy),
  ];
  final _ziel = <int?>[null, null];

  /// Wo die Naht steht, und wie lange sie noch von selbst hin und her fährt.
  double _naht = 0, _schau = 0, _wackel = 0;
  int? _taste;
  final _kringel = <Lupenpaar, double>{};
  final _nochmal = <String, int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    for (final b in _bilder) {
      b.dispose();
    }
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _tisch?.dispose();
    _ring?.dispose();
  }

  @override
  bool get springt => false;

  @override
  Object? dingBei(Offset p) => _tasteBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Lupenplan(frei, flaeche), m = einheit * math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.mitte + Offset(-p.radius / 2, 0);
    _wegDamit();
    _tisch = rastere(flaeche * m, (c) {
      c.scale(m);
      Lupenmaler.tisch(c, p, _bilder, widget.szene.text('holz', '5A3D28'));
    });
    final r = p.radius + 4;
    _ring = rastere(Size.square(r * 2) * m, (c) {
      c
        ..scale(m)
        ..translate(r, r);
      Lupenmaler.ring(c, p.radius);
    });
  }

  // ------------------------------------------------------------------- Finger

  int? _tasteBei(Offset p) {
    final n = _plan!.tasten.indexWhere((r) => r.inflate(0.9).contains(p));
    return n < 0 || _spiel.phase != Lupenphase.fragt ? null : n;
  }

  /// Auf welchem kleinen Blatt [p] liegt und wo dort.
  (int, Offset)? _aufBlatt(Offset p) {
    for (final (i, b) in _bilder.indexed) {
      final (m, o) = b.klein(_plan!.blatt[i]);
      if ((o & (b.groesse * m)).inflate(1.2).contains(p)) return (i, (p - o) / m);
    }
    return null;
  }

  void _setze(int seite, Offset p) {
    final g = _bilder[seite].groesse;
    _sicht[seite] = Offset(p.dx.clamp(0.4, g.width - 0.4), p.dy.clamp(0.9, g.height - 0.4));
  }

  /// Das Blatt [seite] ist losgelassen: Es rutscht auf den nächsten Buchstaben.
  void _raste(int seite, double weit) {
    _ziel[seite] = _bilder[seite].bei(_sicht[seite] - const Offset(0, 0.26) + const Offset(0, 0.52), weit) ?? _bilder[seite].bei(_sicht[seite], weit);
    lebe();
  }

  @override
  void druecke(Offset p) {
    _zeiger = _davor = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final l = _plan!;
    _taste = _tasteBei(p);
    if (_taste != null || _spiel.geschafft) return;
    final k = l.knopf(_naht), schiene = l.knopf(0);
    if ((p - k).distance < 4 || (p.dy - schiene.dy).abs() < 2.6 && (p.dx - schiene.dx).abs() < l.weit + 3) {
      _griff = _Griff.naht;
      _schau = 0;
      _schiebe(p);
    } else if ((p - l.mitte).distance < l.radius + 1) {
      if (_spiel.phase == Lupenphase.liest) return;
      _griff = _Griff.glas;
      _seite = p.dx < l.mitte.dx + _naht ? 0 : 1;
    } else if (_aufBlatt(p) case (final i, final o)?) {
      _griff = _Griff.blatt;
      _seite = i;
      if (_spiel.phase == Lupenphase.liest) return;
      _spiel.lege(i, null);
      _ziel[i] = null;
      // Angetippt liegt die Stelle gleich unter dem Glas.
      _setze(i, o + const Offset(0, 0.26));
    }
  }

  void _schiebe(Offset p) => _naht = (p.dx - _plan!.mitte.dx).clamp(-_plan!.weit, _plan!.weit);

  @override
  void bewege(Offset p) {
    final d = p - _davor;
    _zeiger = _davor = p;
    lebe();
    if (!gedrueckt) return;
    switch (_griff) {
      case _Griff.naht:
        _schiebe(p);
      case _Griff.glas:
        if (!gezogen) return;
        streicht();
        if (_spiel.hier[_seite] != null) _spiel.lege(_seite, null);
        _ziel[_seite] = null;
        _setze(_seite, _sicht[_seite] - d / _plan!.zoom);
      case _Griff.blatt:
        if (_spiel.phase == Lupenphase.liest || !gezogen) return;
        final (m, o) = _bilder[_seite].klein(_plan!.blatt[_seite]);
        _setze(_seite, (p - o) / m + const Offset(0, 0.26));
      case null:
        break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    final g = _griff, t = _taste;
    _griff = null;
    _taste = null;
    lebe();
    if (t != null) {
      if (_tasteBei(p) == t) _hoere(_spiel.antworte(t == 0));
      return;
    }
    switch (g) {
      case _Griff.glas:
        if (kurz) {
          // Ein Buchstabe im Glas, angetippt: Er rutscht in die Mitte.
          final o = _sicht[_seite] + (p - Offset(_plan!.mitte.dx, _plan!.zeile)) / _plan!.zoom;
          _spiel.lege(_seite, null);
          _ziel[_seite] = _bilder[_seite].bei(o + const Offset(0, 0.26), 0.7);
        } else {
          _raste(_seite, 0.62);
        }
      case _Griff.blatt:
        if (_spiel.phase == Lupenphase.liest) {
          final (m, o) = _bilder[_seite].klein(_plan!.blatt[_seite]);
          _hoere(_spiel.lies(_seite, _bilder[_seite].zeileBei((p.dy - o.dy) / m)));
          return;
        }
        // Liegt ein Buchstabe schon links, sucht der Finger rechts zuerst denselben.
        final sicht = _sicht[_seite], gleiche = _spiel.gleiche(_seite).toList(), orte = _bilder[_seite].orte, z = _spiel.blaetter[_seite].zeichen;
        double weit(int n) => (orte[z[n]]! - sicht).distance;
        gleiche.sort((a, b) => weit(a).compareTo(weit(b)));
        gleiche.isNotEmpty && weit(gleiche.first) < 1.5 ? _ziel[_seite] = gleiche.first : _raste(_seite, 2.4);
      case _:
        break;
    }
  }

  @override
  void verwerfe() {
    _griff = null;
    _taste = null;
  }

  /// Von mehreren Sätzen kommt jedes Mal der nächste.
  String _satz(String feld, String sonst) {
    final s = widget.szene.worte(feld), n = _nochmal[feld] = (_nochmal[feld] ?? -1) + 1;
    return s.isEmpty ? sonst : s[n % s.length];
  }

  void _hoere(Lupending? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene, wer = w.text('wer').isEmpty ? null : w.text('wer');
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void neu() {
      final p = s.gefunden.keys.last;
      _kringel[p] = 0;
      klinge('stempel', 0.6);
      zeigeEffekt(_plan!.mitte, funkeln: true);
      _schau = 0;
      if (p.gut.isNotEmpty) melde(p.gut, wer: wer);
    }

    switch (was) {
      case Lupending.liegt:
        Haptics.selection();
        klinge('rasten', 0.4);
      case Lupending.fragt:
        Haptics.light();
        klinge('rasten', 0.7, 1.2);
        // Die Naht fährt einmal von selbst hin und her, dann sieht man beide Buchstaben ganz.
        _schau = 1;
        melde(null);
      case Lupending.gefunden:
        Haptics.medium();
        neu();
      case Lupending.gewoehnlich:
        Haptics.light();
        klinge('stift', 0.5);
        melde(_satz('gewoehnlich', l.handgriff_doppellupe_gewoehnlich), wer: wer);
      case Lupending.falsch:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        _wackel = 0.5;
        _schau = 1;
        melde(_satz('falsch', l.handgriff_doppellupe_falsch), wer: wer);
      case Lupending.daneben:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        melde(l.handgriff_doppellupe_daneben);
      case Lupending.gelesen:
        Haptics.heavy();
        klinge('stempel', 0.6);
        ruheTasten();
        melde((w['stelle']! as Map)['gut'] as String?, wer: wer);
      case Lupending.fertig:
        Haptics.heavy();
        neu();
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final (hin, was) = _spiel.tipp();
    if (hin case (final seite, final n)?) _ziel[seite] = n;
    _hoere(was);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final phase = _spiel.phase, zu = _spiel.fertig;
    _spiel.schritt(dt);
    _wackel = math.max(0, _wackel - dt);
    for (var i = 0; i < 2; i++) {
      final n = _ziel[i];
      if (n == null) continue;
      final o = _bilder[i].orte[_spiel.blaetter[i].zeichen[n]]!, d = o - _sicht[i];
      if (d.distance < 0.012) {
        _sicht[i] = o;
        _ziel[i] = null;
        _hoere(_spiel.lege(i, n));
      } else {
        _sicht[i] += d * (1 - math.exp(-dt * 11));
      }
    }
    if (_schau > 0 && _griff != _Griff.naht) {
      _schau = math.max(0, _schau - dt / 2.4);
      _naht = _plan!.weit * 0.75 * math.sin((1 - _schau) * math.pi * 2);
    }
    for (final p in [..._kringel.keys]) {
      _kringel[p] = math.min(1, _kringel[p]! + dt / 0.5);
    }
    if (phase != _spiel.phase || zu != _spiel.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: switch (s.phase) {
        Lupenphase.fertig => '',
        Lupenphase.sucht => widget.szene.text('auftrag', l.handgriff_doppellupe_auftrag),
        Lupenphase.fragt => l.handgriff_doppellupe_frage,
        Lupenphase.liest => ((widget.szene['stelle']! as Map)['frage'] as String?) ?? l.handgriff_doppellupe_lies,
      },
      stand: '${s.gefunden.length} / ${s.paare.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Lupenplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_doppellupe_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('doppellupe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('doppellupe-flaeche'), maler: () => _Maler(this, l.handgriff_doppellupe_gleich, l.handgriff_doppellupe_anders)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.gleich, this.anders) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DoppellupeState z;
  final String gleich, anders;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._tisch!, voll(z._tisch!), Offset.zero & (size / z.einheit), fein);

    for (var i = 0; i < 2; i++) {
      final (m, o) = z._bilder[i].klein(p.blatt[i]);
      final r = o & (z._bilder[i].groesse * m), orte = z._bilder[i].orte, zeichen = s.blaetter[i].zeichen;
      // Dieselben Buchstaben schimmern, sobald drüben einer liegt.
      for (final n in s.gleiche(i)) {
        final q = o + orte[zeichen[n]]! * m;
        c.drawLine(q + Offset(-m * 0.26, m * 0.22), q + Offset(m * 0.26, m * 0.22), Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.34
          ..color = Color.fromRGBO(214, 138, 30, 0.6 + 0.3 * math.sin(t * 4)));
      }
      // Dieser Ausschnitt liegt unter dem Glas.
      if (s.phase == Lupenphase.sucht || s.phase == Lupenphase.fragt) {
        final a = p.radius / p.zoom * m, q = o + (z._sicht[i] - const Offset(0, 0.26)) * m;
        c
          ..save()
          ..clipRect(r)
          ..drawCircle(q, a, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5
            ..color = const Color(0xFFB07A2C))
          ..restore();
      }
      for (final MapEntry(key: paar, value: (a, b)) in s.gefunden.entries) {
        Lupenmaler.kringel(c, o + (orte[zeichen[i == 0 ? a : b]]! + const Offset(0, -0.22)) * m, m * 0.5, z._kringel[paar] ?? 1);
      }
      if (s.phase == Lupenphase.liest) {
        c.drawRect(r.inflate(0.4), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(255, 214, 120, 0.45 + 0.3 * math.sin(t * 4)));
      }
      if (s.geschafft && s.stelle?.$1 == i) {
        final y = o.dy + (orte[zeichen.firstWhere((x) => x.zeile == s.stelle!.$2)]!.dy + 0.2) * m;
        c.drawLine(Offset(r.left + m, y), Offset(r.left + m + (r.width - 2 * m) * math.min(1, s.seit / 0.5), y), Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.4
          ..color = const Color(0xFF2B5FA8));
      }
    }

    final w = z._wackel > 0 ? math.sin(z._wackel * 44) * z._wackel : 0.0;
    c
      ..save()
      ..translate(w, 0);
    Lupenmaler.glas(c, p, z._bilder, z._sicht, z._naht);
    c
      ..drawImageRect(z._ring!, voll(z._ring!), Rect.fromCircle(center: p.mitte, radius: p.radius + 4), fein)
      ..restore();
    Lupenmaler.knopf(c, p.knopf(z._naht), z._griff == _Griff.naht);
    if (s.phase != Lupenphase.liest && !s.geschafft) {
      final an = s.phase == Lupenphase.fragt ? (s.seit / 0.25).clamp(0.0, 1.0) : 0.0;
      Lupenmaler.taste(c, p.tasten[0], gleich, true, an, z._taste == 0);
      Lupenmaler.taste(c, p.tasten[1], anders, false, an, z._taste == 1);
    }

    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
