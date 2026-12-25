import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/dunkelgang.dart';
import 'dunkelgang_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Einen Weg im Dunkeln noch einmal gehen, aus den Augen von jemand anderem ([DunkelgangSpiel]).
class Dunkelgang extends StatefulWidget {
  const Dunkelgang({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Dunkelgang> createState() => _DunkelgangState();
}

class _DunkelgangState extends HandgriffZustand<Dunkelgang> {
  late final _spiel = DunkelgangSpiel(widget.szene);
  late final _leute = Gangleute(
    ich: _look('wer', const FigureLook(coat: Color(0xFF8E3B5C), skin: Color(0xFFD9A884), hair: Color(0xFF2A1C18), hatColor: Color(0xFF2A1C18), hat: 'none', build: 'small')),
    packt: _look('packt', const FigureLook(coat: Color(0xFF3E5A46), skin: Color(0xFFE2BC9C), hair: Color(0xFFB9B4AC), hatColor: Color(0xFF2A1C18), hat: 'none', build: 'broad')),
    haelt: _look('haelt', const FigureLook(coat: Color(0xFFC98A3A), skin: Color(0xFFCF9A74), hair: Color(0xFF2A1C18), hatColor: Color(0xFF2A1C18), hat: 'none', build: 'small')),
    gaeste: [
      for (final g in widget.szene['gaeste'] as List? ?? const [])
        if (widget.leute?.call('$g')?.look case final l?) FigureLook.fromLook(l),
    ],
  );
  late final _texte = {for (final s in widget.szene.liste('stationen')) s.text('id'): s.text('text')};

  /// Für Tests.
  DunkelgangSpiel get spiel => _spiel;
  Gangblick get blick => _blick;

  Offset _zeiger = Offset.zero;
  Size? _groesse;
  double _hell = 1, _schein = 1, _blitz = 0, _zuckt = 0, _fuss = 1, _kipp = 0, _satz = 0, _ruhe = 0, _laeuft = 0, _schwarz = 0;

  /// Was zu sehen ist: der Raum, der Gürtel oder der Tisch.
  int _bild = 0;
  Offset _versatz = Offset.zero;
  bool _begonnen = false, _ende = false;

  FigureLook _look(String feld, FigureLook sonst) => switch (widget.leute?.call(widget.szene.text(feld))?.look) {
    final l? => FigureLook.fromLook(l),
    _ => sonst,
  };

  @override
  void dispose() {
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 34;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _zeigerHin();
  }

  /// Wer mit Tasten lenkt, fängt jeden Handgriff dort an, wo zum Ziehen genug Platz ist.
  void _zeigerHin() {
    final (x, y) = switch (_spiel.stueck) {
      Gangstueck.klappe => (0.5, 0.94),
      Gangstueck.licht when _spiel.teil == 0 => (_spiel.dreh > 0 ? 0.95 : 0.05, 0.5),
      Gangstueck.gurt => (0.8, 0.55),
      Gangstueck.schluessel when _spiel.teil == 0 => (0.5, 0.3),
      _ => (0.5, 0.62),
    };
    _zeiger = Offset(flaeche.width * x, flaeche.height * y);
  }

  bool get _zieht => switch (_spiel.stueck) {
    Gangstueck.klappe || Gangstueck.gurt => true,
    Gangstueck.licht || Gangstueck.schluessel => _spiel.teil == 0,
    _ => false,
  };

  Gangstand get _stand => Gangstand(spiel: _spiel, zeit: zeit.value, hell: _hell, schein: _schein, blitz: _blitz, zuckt: _zuckt, fuss: _fuss < 1 ? _fuss : 0, ruhig: MediaQuery.disableAnimationsOf(context));
  Gangblick get _blick => Gangmaler.blick(flaeche, _stand);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (zeigerSichtbar && _zieht) _zeigerHin();
    _ruhe = 0;
    if (!_begonnen) {
      _begonnen = true;
      _sage('aufbruch');
    }
    lebe();
    if (_spiel.geht || _spiel.kipp > 0.05) {
      _hoere(_spiel.tritt(zeigerSichtbar ? null : p.dx < flaeche.width / 2));
      return;
    }
    _spiel.druecke(_zeiger / flaeche.shortestSide);
    _versatz = switch (_spiel.stueck) {
      Gangstueck.greifen => _blick.ort(_spiel.hand.dx, _spiel.hand.dy, Gangmaler.anrichte + 0.1) - p,
      Gangstueck.brot => Gangmaler.brotOrt(_blick) + _spiel.hand * flaeche.shortestSide - p,
      _ => Offset.zero,
    };
  }

  @override
  void bewege(Offset p) {
    final a = _zeiger, k = flaeche.shortestSide;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    final was = switch (_spiel.stueck) {
      Gangstueck.greifen => _spiel.fuehre(_blick.zurueck(p + _versatz, Gangmaler.anrichte + 0.1)),
      Gangstueck.brot => _spiel.fuehre((p + _versatz - Gangmaler.brotOrt(_blick)) / k),
      _ => _spiel.ziehe(a / k, p / k),
    };
    if (was != Gangding.haelt) _hoere(was);
    _ruhe = 0;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _spiel.lasse();
    lebe();
  }

  @override
  void verwerfe() => _spiel.lasse();

  void _sage(String id) {
    final t = _texte[id] ?? '';
    melde(t.isEmpty ? null : t);
  }

  void _hoere(Gangding? was) {
    if (was == null) return;
    void klinge(String n, double laut, {double hoehe = 1, double lage = 0}) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, lage: lage, spuerbar: false);
    // [links] ist schon der nächste Fuß.
    final seite = _spiel.links ? 0.35 : -0.35;
    switch (was) {
      case Gangding.schritt || Gangding.acht:
        _fuss = 0;
        Haptics.selection();
        klinge('gang_gummi', _spiel.dunkel ? 0.42 : 0.6, hoehe: 0.96 + (_spiel.getan % 3) * 0.04, lage: seite);
        if (was == Gangding.acht) {
          final t = widget.szene.text('acht');
          if (t.isNotEmpty) melde(t);
        }
      case Gangding.lauf:
        _fuss = 0;
        Haptics.selection();
        klinge('gang_gummi', 0.7, hoehe: 1.1, lage: seite);
        klinge('eigen_schluessel', 0.25);
      case Gangding.stolpert:
        Haptics.light();
        klinge('regung_fuss', 0.3);
      case Gangding.knall:
        Haptics.heavy();
        klinge('knall', 0.7);
        klinge('lampen_aus', 0.6);
        _sage('klappe');
      case Gangding.kommt:
        _laeuft = 0;
      case Gangding.stoss:
        Haptics.heavy();
        klinge('regung_stoff', 0.9, hoehe: 0.8);
        _sage('stoss');
      case Gangding.gefangen:
        _fuss = 0;
        Haptics.medium();
        klinge('gang_gummi', 0.8, hoehe: 0.9, lage: 0.4);
      case Gangding.gefunden:
        Haptics.light();
        _sage('licht');
      case Gangding.ruf:
        Haptics.heavy();
        klinge('hand_gurt', 0.8);
        _zuckt = 1;
        _sage('gurt');
      case Gangding.riss:
        Haptics.medium();
        klinge('faden_reisst', 0.7, hoehe: 0.95 + 0.08 * _spiel.risse);
        _zuckt = 1;
        if (_spiel.risse == 1) melde(null);
      case Gangding.fort:
        Haptics.light();
        klinge('regung_geschirr', 0.25);
        if (_spiel.fort.length == 1) {
          final t = widget.szene.text('fort');
          if (t.isNotEmpty) melde(t);
        }
      case Gangding.schlag:
        Haptics.heavy();
        klinge('scheppern', 0.8);
        _blitz = 1;
        _sage('greifen');
      case Gangding.reisst:
        Haptics.medium();
        klinge('hand_schnalle', 0.6);
        klinge('eigen_schluessel', 0.7);
        _sage('schluessel');
      case Gangding.brot:
        Haptics.light();
        klinge('hand_tuch', 0.5);
        klinge('eigen_schluessel', 0.2, hoehe: 0.8);
        _sage('brot');
      case Gangding.haelt:
        Haptics.light();
        klinge('regung_stoff', 0.3);
      case Gangding.ende:
        klinge('lampen_an', 0.5);
        melde(null);
    }
    if (zeigerSichtbar) _zeigerHin();
    if (was == Gangding.ende || was == Gangding.schlag || was == Gangding.riss) ruheTasten();
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) {
      _begonnen = true;
      _sage('aufbruch');
    } else {
      melde(L.of(context).handgriff_dunkelgang_tipp);
    }
    _spiel.tipp();
    setState(() {});
    lebe();
  }

  String _hinweis(L l) => switch (_spiel.stueck) {
    _ when _spiel.geschafft => widget.szene.text('auftrag'),
    Gangstueck.aufbruch => _spiel.getan < 2 ? l.handgriff_dunkelgang_gehen : widget.szene.text('auftrag'),
    Gangstueck.klappe => l.handgriff_dunkelgang_klappe,
    Gangstueck.stoss => _spiel.kipp > 0.05 ? l.handgriff_dunkelgang_fangen : l.handgriff_dunkelgang_still,
    Gangstueck.licht => _spiel.teil == 0 ? l.handgriff_dunkelgang_drehen : l.handgriff_dunkelgang_weiter,
    Gangstueck.gurt => l.handgriff_dunkelgang_los,
    Gangstueck.greifen => l.handgriff_dunkelgang_greifen,
    Gangstueck.schluessel => _spiel.teil == 0 ? l.handgriff_dunkelgang_bund : l.handgriff_dunkelgang_lauf,
    Gangstueck.brot => _spiel.teil == 0 ? l.handgriff_dunkelgang_brot : l.handgriff_dunkelgang_hand,
  };

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final ruhig = MediaQuery.disableAnimationsOf(context), stueck = _spiel.stueck, teil = _spiel.teil, zu = _spiel.fertig, ging = _spiel.geht, wartet = _spiel.wartet;
    if (!_begonnen) return !ruhig;
    double hin(double a, double b, double k) => (a - b).abs() < 0.003 ? b : a + (b - a) * (1 - math.exp(-dt * k));
    if (_spiel.schritt(dt) case final was? when was != Gangding.haelt || _spiel.stueck == Gangstueck.brot) _hoere(was);
    if (stueck == Gangstueck.stoss && _spiel.t < 1 && _spiel.t > 0.05) {
      _laeuft += dt;
      if (_laeuft > 0.15) {
        _laeuft = 0;
        Klang.instanz.spiele('gang_leder', laut: 0.15 + 0.6 * _spiel.t, tonhoehe: 1.1, lage: 0.8 * (1 - _spiel.t), spuerbar: false);
      }
    }
    final licht = _spiel.geschafft ? 1.0 : (!_spiel.dunkel ? 1.0 : (_spiel.stueck == Gangstueck.brot && _spiel.teil == 1 ? math.max(0.0, _spiel.t * 1.6 - 0.6) : 0.0));
    _hell = hin(_hell, licht, licht > _hell ? 5 : 22);
    _schein = hin(_schein, !_spiel.dunkel || _spiel.stueck.index >= Gangstueck.licht.index && !_spiel.kerzenAus ? 1 : 0, 6);
    _blitz = math.max(0, _blitz - dt * 1.4);
    _zuckt = hin(_zuckt, 0, 7);
    _kipp = hin(_kipp, _spiel.kipp, _spiel.kipp > _kipp ? 26 : 8);
    _satz = hin(_satz, _spiel.stueck == Gangstueck.gurt && _spiel.risse > 0 || _spiel.stueck == Gangstueck.greifen ? 1 : 0, 5);
    if (_fuss < 1) _fuss = math.min(1, _fuss + dt * (_spiel.stueck == Gangstueck.schluessel ? 5 : 2.6));
    final bild = switch (_spiel.stueck) {
      Gangstueck.schluessel => _spiel.teil == 1 ? 0 : (_spiel.wartet ? _bild : 1),
      Gangstueck.brot => _spiel.wartet && _spiel.teil == 0 ? _bild : 2,
      _ => 0,
    };
    _schwarz = hin(_schwarz, bild != _bild ? 1 : 0, bild != _bild ? 16 : 5);
    if (bild != _bild && _schwarz > 0.96) _bild = bild;
    if (_spiel.stueck != stueck || _spiel.teil != teil || _spiel.fertig != zu || _spiel.geht != ging || _spiel.wartet != wartet) setState(() {});
    _ruhe += dt;
    return !_spiel.fertig || _hell < 1;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: _begonnen ? _hinweis(l) : widget.szene.text('auftrag'),
      stand: '${_spiel.getan} / ${DunkelgangSpiel.schritte}',
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft || _spiel.selbst ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_dunkelgang_gehen)),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('dunkelgang-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('dunkelgang-flaeche'), maler: () => _Maler(this, context)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.context) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DunkelgangState z;
  final BuildContext context;

  @override
  void paint(Canvas c, Size size) {
    final p = z._spiel, s = z._stand, b = z._blick, g = z.flaeche, l = z._leute, m = g.center(Offset.zero), t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    switch (z._bild) {
      case 1:
        c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF07070E));
        Gangmaler.guertel(c, b, s, l);
      case 2:
        Gangmaler.tisch(c, b, s, l);
      case _:
        c.save();
        if (z._kipp > 0.002) {
          c
            ..translate(m.dx, m.dy)
            ..rotate(-0.16 * z._kipp + (s.ruhig ? 0 : 0.02 * math.sin(t * 9) * z._kipp))
            ..scale(1 + 0.1 * z._kipp)
            ..translate(-m.dx, -m.dy);
        }
        Gangmaler.raum(c, b, s, l);
        Gangmaler.nacht(c, b, s);
        if (p.stueck == Gangstueck.licht && p.teil == 0) _schimmer(c, g, p.dreh);
        if (p.stueck == Gangstueck.stoss) Gangmaler.maske(c, b, p.t);
        if (p.stueck.index < Gangstueck.gurt.index || Gangmaler.zurueck(p)) {
          Gangmaler.fuesse(c, b, s, l.ich);
          if (p.geht && !p.selbst && z._ruhe > (p.getan == 0 ? 0 : 0.9) || p.kipp > 0.05) Gangmaler.fussring(c, b, p.kipp <= 0.05 && p.links, s.ruhig ? 0.4 : t);
        }
        if (p.stueck == Gangstueck.gurt || p.stueck == Gangstueck.greifen) Gangmaler.gurt(c, b, s, l);
        Gangmaler.satz(c, b, z.widget.szene.text('satz'), z._satz * (p.stueck == Gangstueck.greifen ? 0.55 : 1), 0.86 + 0.09 * p.risse);
        if (p.stueck == Gangstueck.greifen) Gangmaler.eigeneHand(c, b.ort(p.hand.dx, p.hand.dy, Gangmaler.anrichte + 0.1), b.hoch ? 1 : 0.86, l.ich, 0.62, zu: 0.1, w: 0.12);
        c.restore();
        Gangmaler.schlag(c, g, z._blitz);
    }
    if (z._schwarz > 0.003) c.drawRect(Offset.zero & g, Paint()..color = Color.fromRGBO(7, 7, 14, z._schwarz));
    _wink(c, b, p, t);
    if (z.zeigerSichtbar && !p.geschafft && !p.geht) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Am Rand sieht man, in welcher Richtung etwas brennt.
  void _schimmer(Canvas c, Size g, double dreh) {
    final a = (0.55 - (dreh.abs() - 0.5).clamp(0.0, 1.0) * 0.4) * (dreh.abs() * 3).clamp(0.0, 1.0), x = dreh > 0 ? g.width : 0.0, r = g.shortestSide * 0.7;
    c.drawCircle(Offset(x, g.height * 0.36), r, Paint()
      ..blendMode = BlendMode.plus
      ..shader = RadialGradient(colors: [Color.fromRGBO(255, 150, 60, a), const Color(0x00FF963C)]).createShader(Rect.fromCircle(center: Offset(x, g.height * 0.36), radius: r)));
  }

  /// Wer eine Weile nichts tut, sieht, wohin die Hand soll.
  void _wink(Canvas c, Gangblick b, DunkelgangSpiel p, double t) {
    if (p.wartet || p.geschafft || p.selbst || z.gedrueckt || z._ruhe < 1.4 || z._schwarz > 0.1) return;
    final g = z.flaeche;
    final (Offset, Offset)? weg = switch (p.stueck) {
      Gangstueck.klappe => (b.ort(0.3, 1, Gangmaler.theke), b.ort(0.1, 1.7, Gangmaler.theke)),
      Gangstueck.licht when p.teil == 0 => (Offset(g.width * (p.dreh > 0 ? 0.68 : 0.32), g.height * 0.5), Offset(g.width * (p.dreh > 0 ? 0.32 : 0.68), g.height * 0.5)),
      Gangstueck.gurt => (Offset(g.width * 0.6, g.height * 0.6), Offset(g.width * 0.25, g.height * 0.7)),
      Gangstueck.schluessel when p.teil == 0 => (Offset(g.width / 2, g.height * 0.5), Offset(g.width / 2, g.height * 0.72)),
      Gangstueck.brot when p.teil == 0 => (Gangmaler.brotOrt(b) + p.hand * g.shortestSide, Gangmaler.brotOrt(b)),
      Gangstueck.brot => (Gangmaler.haltOrt(b), Gangmaler.haltOrt(b)),
      _ => null,
    };
    if (weg == null) return;
    final u = (z._ruhe - 1.4) % 2 / 2, a = math.sin(u * math.pi), ruhig = MediaQuery.disableAnimationsOf(context), o = ruhig ? weg.$1 : Offset.lerp(weg.$1, weg.$2, Curves.easeInOut.transform(u))!;
    c
      ..drawCircle(o, 1.7, Paint()..color = Color.fromRGBO(255, 226, 150, 0.75 * (ruhig ? 1 : a)))
      ..drawCircle(
        o,
        2.8 + (weg.$1 == weg.$2 ? 3 * u : 0),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Color.fromRGBO(255, 226, 150, 0.6 * (ruhig ? 1 : a)),
      );
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
