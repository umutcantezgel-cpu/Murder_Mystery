import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/scherenschnitt.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'scherenschnitt_spiel.dart';
import 'zustand.dart';

/// Abzählen, wer auf einem alten Foto fehlt, und dann den Umriss selbst ausschneiden, in einem Zug ([ScherenSpiel]).
class Scherenschnitt extends StatefulWidget {
  const Scherenschnitt({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Scherenschnitt> createState() => _ScherenschnittState();
}

class _ScherenschnittState extends HandgriffZustand<Scherenschnitt> {
  late final _spiel = ScherenSpiel(widget.szene);

  /// Für Tests.
  ScherenSpiel get spiel => _spiel;
  Scherenplan get plan => _plan!;

  Scherenplan? _plan;
  Size? _groesse;
  ui.Image? _tisch, _foto, _bogen, _wand;
  Path? _stueck;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was gesagt wird, sobald die letzte Meldung verschwunden ist.
  String? _danach;

  // Sanfte Übergänge.
  late final _zettel = List.filled(_spiel.namen.length, 0.0);
  double _blatt = 0, _klinge = 0, _winkel = 0, _sprung = 0;

  /// So hieß Anmut im Jahr neunzehnhundertsechzig: hochgesteckt, onduliert oder ordentlich zur Seite.
  static const _frisuren = [
    LookDef(coat: '#d8d2c8', skin: '#e8c4a4', hair: '#4a3426', hat: 'bun', outfit: 'dress', gender: 'female'),
    LookDef(coat: '#6a7a8a', skin: '#e0b494', hair: '#c9a25a', outfit: 'dress', gender: 'female', feature: 'Locken'),
    LookDef(coat: '#8a5a5e', skin: '#ecc8aa', hair: '#2b1d14', outfit: 'dress', gender: 'female', feature: 'Zopf'),
    LookDef(coat: '#c8c0a8', skin: '#e4bc9c', hair: '#8a6a45', hat: 'bun', outfit: 'dress', gender: 'female', feature: 'Brille'),
    LookDef(coat: '#4a5a50', skin: '#e8c4a4', hair: '#6b3f2a', outfit: 'dress', gender: 'female', feature: 'Locken'),
    LookDef(coat: '#b8a8b8', skin: '#dcae8c', hair: '#1f1814', outfit: 'dress', gender: 'female', feature: 'Seitenscheitel'),
    LookDef(coat: '#7a6a8a', skin: '#ecc8aa', hair: '#d9b36c', hat: 'bun', outfit: 'dress', gender: 'female'),
  ];

  @override
  void initState() {
    super.initState();
    _blatt = _spiel.phase == Scherenphase.reihe ? 0 : 1;
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    for (final b in [_tisch, _foto, _bogen, _wand]) {
      b?.dispose();
    }
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final s = _spiel, p = _plan = Scherenplan(frei, flaeche, s.namen.length, loch: s.loch), k = einheit * math.min(dichte, 2.0);
    ui.Image bild(Size g, void Function(Canvas) male) => rastere(g * k, (c) {
      c.scale(k);
      male(c);
    });
    _tisch = bild(flaeche, (c) => Scherenmaler.tisch(c, p));
    _bogen = bild(flaeche, (c) => Scherenmaler.bogen(c, p, s));
    _wand = bild(flaeche, (c) => Scherenmaler.wand(c, p));
    _foto = null;
    if (s.namen.isNotEmpty) {
      final px = Size.square(p.breit * 1.5 * k);
      final leute = [
        for (final i in Iterable<int>.generate(s.namen.length))
          i == s.loch ? null : rastere(px, (c) => PortraitPainter(look: _frisuren[i % _frisuren.length], background: false).paint(c, px)),
      ];
      _foto = rastere((p.foto.size + Offset(6 * p.k, 6 * p.k)) * k, (c) {
        c
          ..scale(k)
          ..translate(2 * p.k, 2 * p.k);
        Scherenmaler.foto(c, p, leute, s.motiv, s.loch);
      });
      for (final b in leute) {
        b?.dispose();
      }
    }
    if (!_begonnen) _zeiger = s.phase == Scherenphase.reihe ? p.sitz.first : p.zu(s.schere);
  }

  int? _platz(Offset p) {
    final f = _plan!.foto;
    if (_spiel.phase != Scherenphase.reihe || !f.inflate(rand * 0.4).contains(p)) return null;
    final i = ((p.dx - _plan!.sitz.first.dx) / _plan!.breit + 0.5).floor();
    return i < 0 || i >= _spiel.namen.length ? null : i;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.phase == Scherenphase.schnitt && _blatt > 0.9) {
      final neu = _spiel.weg == 0;
      if (_spiel.setzeAn(_plan!.von(p), nah: math.max(16, rand * 1.2 / _plan!.m))) {
        Haptics.selection();
        if (neu) _hoere(Scherending.los);
      } else {
        melde(L.of(context).handgriff_scherenschnitt_ansetzen);
      }
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    _spiel.fuehre(_plan!.von(p));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (_platz(p) case final i? when kurz) _hoere(_spiel.zaehle(i), i);
    _hoere(_spiel.hebe());
  }

  @override
  void verwerfe() => _hoere(_spiel.hebe());

  void _hoere(Scherending? was, [int? i]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Scherending.schild:
      case Scherending.loch:
      case Scherending.gezaehlt:
        Haptics.selection();
        klinge('stift', 0.5, 0.95 + 0.04 * (i ?? 0));
        klinge('hand_blatt', 0.3, 1.2);
        if (was == Scherending.loch) {
          zeigeEffekt(_plan!.sitz[i!], funkeln: true);
          melde(szene.text('loch'));
        } else {
          melde(null);
        }
        if (was == Scherending.gezaehlt) {
          klinge('erfolg', 0.25);
          _danach = szene.text('schere', l.handgriff_scherenschnitt_los);
        }
      case Scherending.falschherum:
        klinge('stufe', 0.4, 0.7);
        melde(l.handgriff_scherenschnitt_links);
      case Scherending.los:
        klinge('regung_schere', 0.5);
        melde(null);
      case Scherending.schnipp:
        klinge('regung_schere', 0.32, 0.9 + 0.2 * _sprung);
        _sprung = (_sprung + 0.37) % 1;
      case Scherending.abgesetzt:
        Haptics.selection();
        klinge('hand_eisen', 0.25, 1.4);
        melde(s.absaetze.length == 1 ? szene.text('abgesetzt', l.handgriff_scherenschnitt_abgesetzt) : l.handgriff_scherenschnitt_weiter);
      case Scherending.heraus:
        Haptics.medium();
        klinge('faden_ab', 0.5);
        klinge('hand_blatt', 0.6, 0.8);
        k.spiele('streichholz', laut: 0.35, nach: const Duration(milliseconds: 500), spuerbar: false);
        k.spiele('erfolg', laut: 0.35, nach: const Duration(milliseconds: 1300), spuerbar: false);
        _stueck = Scherenmaler.stueck(s);
        _danach = null;
        melde(s.absaetze.isEmpty ? szene.text('glatt', l.handgriff_scherenschnitt_glatt) : szene.text('kerben', l.handgriff_scherenschnitt_kerben));
        ruheTasten();
      case Scherending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), i = _spiel.gezaehlt, neu = _spiel.weg == 0, war = _spiel.glimmt, reihe = _spiel.phase == Scherenphase.reihe, was = _spiel.tipp();
    if (!war) melde(reihe ? l.handgriff_scherenschnitt_links : l.handgriff_scherenschnitt_tipp);
    if (war && !reihe && neu) _hoere(Scherending.los);
    _hoere(was, i);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig, vorher = s.weg;
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    // Erst wenn man gelesen hat, was zu tun ist, kommt der Bogen.
    if (s.phase != Scherenphase.reihe && meldung == null && _danach == null || s.namen.isEmpty) _blatt = math.min(1, _blatt + dt / 0.9);
    s.schritt(dt, _hoere);
    for (var i = 0; i < _zettel.length; i++) {
      _zettel[i] = hin(_zettel[i], i < s.gezaehlt ? 1 : 0, 9);
    }
    _klinge = hin(_klinge, s.weg > vorher ? 0.5 + 0.5 * math.sin(s.weg * 0.48) : (s.schneidet ? 0.7 : 0.35), 16);
    final soll = s.richtung.direction, d = (soll - _winkel + math.pi) % (2 * math.pi) - math.pi;
    _winkel += d * (1 - math.exp(-dt * 12));
    if (meldung == null && _danach != null) {
      final t = _danach!;
      _danach = null;
      if (t.isNotEmpty) melde(t);
    }
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) => switch (_spiel.phase) {
    _ when !_begonnen => widget.szene.text('anfang', _spiel.namen.isEmpty ? l.handgriff_scherenschnitt_los : l.handgriff_scherenschnitt_links),
    Scherenphase.reihe => l.handgriff_scherenschnitt_links,
    Scherenphase.schnitt => _spiel.schneidet ? '' : (_spiel.weg == 0 ? l.handgriff_scherenschnitt_ansetzen : l.handgriff_scherenschnitt_weiter),
    Scherenphase.schatten => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_scherenschnitt_auftrag),
      stand: s.phase == Scherenphase.reihe ? '${s.gezaehlt} / ${s.namen.length}' : null,
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Scherenplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('scherenschnitt-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('scherenschnitt-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ScherenschnittState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, k = p.k, voll = Offset.zero & p.g, glatt = Paint()..filterQuality = FilterQuality.medium;
    void lege(ui.Image b, Rect wo, [double deckt = 1]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), wo, deckt >= 1 ? glatt : (Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, deckt)));
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    final licht = s.geschafft ? ((s.seit - 0.9) / 0.7).clamp(0.0, 1.0) : 0.0;
    if (licht < 1) {
      lege(z._tisch!, voll);
      final auf = Curves.easeInOutCubic.transform(z._blatt);
      if (z._foto case final f? when auf < 1) {
        // Das Foto rutscht zur Seite, wenn der schwarze Bogen kommt.
        c
          ..save()
          ..translate(-p.g.width * 1.1 * auf, 0);
        lege(f, (p.foto.topLeft - Offset(2 * k, 2 * k)) & (p.foto.size + Offset(6 * k, 6 * k)));
        for (var i = 0; i < p.leute; i++) {
          final b = p.sitz[i], y = p.foto.bottom - (i.isEven ? 7.6 : 4.4) * k;
          Scherenmaler.namenszettel(c, Offset(b.dx, y), s.namen[i], z._zettel[i], k, p.breit * 1.25, i);
          if (s.phase == Scherenphase.reihe && i == s.gezaehlt && (s.glimmt || !z._begonnen)) maleTippRing(c, b - Offset(0, 2 * k), t, r: p.breit * 0.7);
        }
        Scherenmaler.rueckseite(c, p, s.namen, s.gezaehlt, s.motiv);
        c.restore();
      }
      if (auf > 0) {
        c
          ..save()
          ..translate(p.g.width * 1.1 * (1 - auf), 0);
        lege(z._bogen!, voll);
        if (!s.geschafft) {
          Scherenmaler.spalt(c, p, s);
          final o = p.zu(s.schere);
          if (s.weg == 0 && !s.schneidet || s.glimmt) maleTippRing(c, o, t, r: 6 * k);
          Scherenmaler.schere(c, o, z._winkel, z._klinge, k);
        } else {
          // Das Stück fällt heraus.
          final a = (s.seit / 0.9).clamp(0.0, 1.0), w = z._stueck!;
          void motiv(Path w, Paint farbe) {
            c
              ..save()
              ..translate(p.ecke.dx, p.ecke.dy)
              ..scale(p.m);
            c
              ..drawPath(w, farbe)
              ..restore();
          }

          motiv(w, Paint()..color = const Color(0xFFA9A69E));
          c
            ..save()
            ..translate(0, 26 * k * a * a)
            ..translate(p.bogen.center.dx, p.bogen.center.dy)
            ..rotate(0.12 * a)
            ..scale(1 + 0.06 * a)
            ..translate(-p.bogen.center.dx, -p.bogen.center.dy);
          motiv(w.shift(Offset(3 * a, 4 * a)), Paint()
            ..color = Color.fromRGBO(0, 0, 0, 0.5 * a)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.2 + 2 * a));
          motiv(w, Paint()..color = const Color(0xFF26232D));
          motiv(w, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7
            ..color = Color.fromRGBO(233, 228, 218, 0.7 * a));
          c.restore();
        }
        c.restore();
      }
    }
    if (licht > 0) {
      lege(z._wand!, voll, licht);
      if (licht >= 1) Scherenmaler.schatten(c, p, z._stueck!, s, s.seit - 1.6, t);
    }
    if (z.zeigerSichtbar && !s.geschafft && !s.schneidet) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
