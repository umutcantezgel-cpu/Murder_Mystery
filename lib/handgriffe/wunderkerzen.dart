import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../app/theme.dart' show hexColor;
import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/stift.dart';
import 'bild/terrasse.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'wunderkerzen_spiel.dart';
import 'zustand.dart';

/// Auf einer verschneiten Terrasse stehen Paare im Dunkeln, jedes mit einer Wunderkerze ([WunderkerzenSpiel]).
/// Man reißt das letzte Streichholz an, und dann geht das Licht von Hand zu Hand.
class Wunderkerzen extends StatefulWidget {
  const Wunderkerzen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Wunderkerzen> createState() => _WunderkerzenState();
}

class _WunderkerzenState extends HandgriffZustand<Wunderkerzen> {
  late final _spiel = WunderkerzenSpiel(widget.szene);
  ui.Image? _nacht;
  Size? _groesse;
  double _dichte = 2;

  /// Je Paar vier Bilder: links und rechts, im Dunkeln und mit Licht im Gesicht.
  final _koepfe = <(int, bool, bool), ui.Image>{};
  double _kopfMass = 0;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _geweht = false;
  double _knistern = 0;

  /// So groß ist ein Brustbild in den Maßen eines Paares.
  static const _kopf = 15.5, _lang = 1.55;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _nacht?.dispose();
    _leere();
    _spiel.dispose();
    super.dispose();
  }

  void _leere() {
    for (final b in _koepfe.values) {
      b.dispose();
    }
    _koepfe.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => _spiel.haelt != null || _spiel.holzInHand ? 34 : 46;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _spiel.stelleAuf(frei, unten: 36 / einheit);
    if (_zeiger == Offset.zero) _zeiger = _spiel.holzRuhe + const Offset(3, 4);
    final d = _dichte = math.min(dichte, 2.0);
    _nacht?.dispose();
    _nacht = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Terrasse.nacht(c, flaeche, _spiel.orte.first.dy - 1.5 * _spiel.mass);
    });
    if (_kopfMass != _spiel.mass * einheit) {
      _kopfMass = _spiel.mass * einheit;
      _leere();
    }
  }

  LookDef _look(String id) => widget.leute?.call(id)?.look ?? const LookDef();

  /// Vorher sehen alle sehr aufmerksam in den Himmel, danach auf das Licht zwischen sich.
  ui.Image _bild(int i, bool links, bool licht) => _koepfe[(i, links, licht)] ??= () {
    final p = _spiel.paare[i], px = _kopf * _kopfMass * _dichte;
    final m = licht
        ? Miene(hoch: 0.6, aussen: 0.3, weite: 0.98, unterlid: 0.4, winkel: links == i.isEven ? 1 : 0.7, breite: 1.08, offen: links == i.isOdd ? 0.12 : 0, roete: 0.6, blick: const Offset(-1.1, 0.25))
        : Miene(hoch: 0.3, weite: 1.05, winkel: 0.05, blick: Offset(i.isEven ? 0.5 : -0.4, -1.4));
    final brust = rastere(Size.square(px), (c) => PortraitPainter(look: _look(links ? p.a : p.b), background: false, fein: true, miene: m).paint(c, Size.square(px)));
    // Unter dem Brustbild geht der Mantel einfach weiter, bis er im Dunkeln verschwindet.
    final ganz = Offset.zero & Size(px, px * _lang), w = brust.width.toDouble(), glatt = Paint()..filterQuality = FilterQuality.medium;
    final bild = rastere(ganz.size, (c) {
      c
        ..drawImageRect(brust, Rect.fromLTWH(0, w * 0.96, w, w * 0.035), Rect.fromLTRB(0, px * 0.99, px, px * _lang), glatt)
        ..drawImageRect(brust, Rect.fromLTWH(0, 0, w, w * 0.995), Rect.fromLTWH(0, 0, px, px), glatt)
        ..drawRect(ganz, Paint()..blendMode = BlendMode.dstIn..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], stops: [0, 0.66, 1]).createShader(ganz));
    });
    brust.dispose();
    return bild;
  }();

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    switch (_spiel.greife(p, luft: rand)) {
      case Kerzengriff.brennt || Kerzengriff.holz:
        Haptics.selection();
      case Kerzengriff.dunkel || Kerzengriff.nichts:
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    gedrueckt ? _spiel.ziehe(p) : _spiel.beruehre();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final l = L.of(context), wer = _spiel.paarBei(p);
    _spiel.lasse();
    if (!kurz || _spiel.alle || _spiel.vonAllein) return;
    // Wer nur antippt, muss nicht ziehen: Steht jemand mit Licht daneben, reicht er es weiter.
    if (wer != null && !_spiel.paare[wer].an) {
      if (!_spiel.reicheAn(wer)) melde(_spiel.lichter == 0 ? l.handgriff_kerze_hilfe : l.handgriff_kerze_weit);
    } else if (_spiel.lichter == 0) {
      melde(l.handgriff_kerze_hilfe);
    } else {
      melde(l.handgriff_kerze_weiter);
    }
  }

  @override
  void verwerfe() => _spiel.lasse();

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    for (final (was, i) in _spiel.schritt(dt)) {
      switch (was) {
        case Kerzenereignis.streichholz:
          Haptics.medium();
          Klang.instanz.spiele('streichholz', laut: 0.8);
          melde(L.of(context).handgriff_kerze_holz);
        case Kerzenereignis.angesteckt:
          final p = _spiel.paare[i!];
          Haptics.medium();
          zeigeEffekt(_spiel.spitze(i), funkeln: true);
          Klang.instanz.spiele('streichholz', laut: 0.34, tonhoehe: 1.5 + 0.04 * i, streuung: 0.05, spuerbar: false);
          melde(p.text.isEmpty ? null : p.text);
          if (_spiel.alle) {
            ruheTasten();
            Klang.instanz.einmal('szene_wunderkerze', laut: 0.7);
          }
          setState(() {});
        case Kerzenereignis.boe:
          Klang.instanz.einmal('szene_wind', laut: 0.4);
          if (!_geweht && _spiel.nah != null) {
            _geweht = true;
            melde(L.of(context).handgriff_kerze_wind);
          }
      }
    }
    // Während eine Fremde heiß wird, spürt man es in der Hand.
    if (_spiel.nah != null && (_knistern += dt) > 0.12) {
      _knistern = 0;
      Haptics.selection();
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: _spiel.lichter == 0 ? null : l.handgriff_kerze_stand(_spiel.lichter, _spiel.paare.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.alle ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_kerze_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('wunderkerzen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(
        flaechenKey: const Key('wunderkerzen-flaeche'),
        cursor: gedrueckt ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        maler: () => _Maler(this, tasten: zeigerSichtbar, ruhig: MediaQuery.disableAnimationsOf(context)),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.tasten, required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _WunderkerzenState z;
  final bool tasten, ruhig;

  static const _dunkel = Color(0xFF3B4870), _warm = Color(0xFFFFEFD6);

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, m = spiel.mass, t = ruhig ? 0.0 : z.zeit.value, wind = spiel.boe;
    c
      ..drawImageRect(z._nacht!, Rect.fromLTWH(0, 0, z._nacht!.width.toDouble(), z._nacht!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    // Das Licht liegt auch auf dem Schnee.
    final jubel = Curves.easeInOut.transform((spiel.fest / 1.2).clamp(0, 1));
    for (var i = 0; i < spiel.paare.length; i++) {
      final p = spiel.paare[i];
      if (!p.an) continue;
      final auf = math.min(1.0, p.seit * 2.2);
      c
        ..save()
        ..translate(spiel.orte[i].dx, spiel.orte[i].dy + 8 * m)
        ..scale(1, 0.42);
      Terrasse.schein(c, Offset.zero, (19 + 6 * jubel) * m, 0.62 * auf);
      c.restore();
    }
    for (var i = 0; i < spiel.paare.length; i++) {
      _paar(c, i, m, t, wind);
    }
    if (wind > 0) _boe(c, wind);
    if (spiel.schachtelWeg < 1) {
      // Merle steckt sie wieder ein.
      c
        ..save()
        ..translate(0, z.flaeche.height * 0.4 * Curves.easeIn.transform(spiel.schachtelWeg));
      Terrasse.schachtel(c, spiel.schachtel);
      c.restore();
    }
    if (!spiel.holzWeg) Terrasse.streichholz(c, spiel.holz, spiel.schachtel.width / 17, z.zeit.value, brennt: spiel.brennt, brand: spiel.holzZeit, wind: wind);
    // Die geführte Kerze liegt über allen anderen.
    for (var i = 0; i < spiel.paare.length; i++) {
      final p = spiel.paare[i];
      if (!p.an) continue;
      final o = spiel.spitze(i), auf = math.min(1.0, p.seit * 2.2);
      Terrasse.schein(c, o, (11 + 3 * jubel) * m, 0.75 * auf);
      Terrasse.funken(c, o, m * (1 + 0.18 * jubel), t + i * 3.7, kraft: auf, wind: wind, saat: i * 13);
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    if (spiel.lichter > 0 && !spiel.alle && spiel.haelt == null) _winke(c, m);
    if (tasten && !spiel.alle) maleZeiger(c, z._zeiger);
    c.restore();
  }

  /// Wo es weitergehen könnte: Um eine Kerze, neben der es noch dunkel ist, liegt ein leiser Ring.
  void _winke(Canvas c, double m) {
    final spiel = z._spiel, k = (z.zeit.value * 0.7) % 1;
    for (var i = 0; i < spiel.paare.length; i++) {
      final j = spiel.paare[i].an ? null : spiel.nachbar(i);
      if (j == null) continue;
      c.drawCircle(spiel.spitze(j), (3 + 5 * k) * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22 * m..color = Color.fromRGBO(255, 226, 170, 0.5 * (1 - k)));
    }
  }

  void _paar(Canvas c, int i, double m, double t, double wind) {
    final spiel = z._spiel, p = spiel.paare[i], ort = spiel.orte[i], hell = p.hell;
    // Wer reicht, beugt sich ein Stück mit.
    final mit = p.zug * 0.42, atem = math.sin(t * 1.5 + i * 1.7) * 0.12 * m;
    final spitze = spiel.spitze(i), hand = ort + p.zug * 0.8 + Offset(0, 5.6 * m);
    final s = Stift(c, 60 + i);
    for (final links in const [true, false]) {
      final mitte = ort + mit + Offset((links ? -6.1 : 6.1) * m, 1.4 * m + (links ? atem : -atem));
      final r = Rect.fromCenter(center: mitte, width: _WunderkerzenState._kopf * m, height: _WunderkerzenState._kopf * m);
      c.save();
      // Der linke schaut nach rechts, der rechte nach links: Beide sehen auf das, was zwischen ihnen ist.
      if (links) {
        c
          ..translate(mitte.dx * 2, 0)
          ..scale(-1, 1);
      }
      _mensch(c, i, links, r, hell);
      c.restore();
    }
    // Die Ärmel und die beiden Handschuhe am Draht.
    for (final links in const [true, false]) {
      final von = ort + mit + Offset((links ? -6.6 : 6.6) * m, 9.6 * m), an = hand + Offset((links ? -0.55 : 0.55) * m, links ? 0.2 * m : 1.7 * m);
      final licht = Color.lerp(_dunkel, _warm, hell)!, tuch = ton(hexColor(z._look(links ? p.a : p.b).coat), -0.22);
      final f = Color.from(alpha: 1, red: tuch.r * licht.r, green: tuch.g * licht.g, blue: tuch.b * licht.b);
      final arm = Path()..moveTo(von.dx, von.dy)..quadraticBezierTo((von.dx + an.dx) / 2, math.max(von.dy, an.dy) + 1.4 * m, an.dx, an.dy);
      s
        ..linie(arm, ton(f, -0.4), 3.1 * m)
        ..linie(arm.shift(Offset(-0.2, -0.3) * m), f, 2.3 * m);
      if (links) Terrasse.draht(c, hand + Offset(0, 1.2 * m), spitze, m, glut: p.an ? 0 : p.glut);
      s.koerper(Path()..addOval(Rect.fromCenter(center: an, width: 2.9 * m, height: 2.5 * m)), Color.lerp(const Color(0xFF39456B), const Color(0xFFB06A48), hell)!, h: 0, kante: 0.08);
    }
  }

  void _mensch(Canvas c, int i, bool links, Rect r, double hell) {
    void bild(bool licht, double deckung) {
      final b = z._bild(i, links, licht);
      c.drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        Rect.fromLTWH(r.left, r.top, r.width, r.height * _WunderkerzenState._lang),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(Color.lerp(_dunkel, _warm, hell)!.withValues(alpha: deckung), BlendMode.modulate),
      );
    }

    if (hell < 0.98) bild(false, 1);
    if (hell > 0.02) bild(true, Curves.easeIn.transform(hell));
  }

  /// Schnee, der waagerecht von den Mützen des Geländers weht.
  void _boe(Canvas c, double kraft) {
    final t = z.zeit.value, g = z.flaeche;
    final l = <Offset>[];
    for (var i = 0; i < 70; i++) {
      final h = math.sin(i * 91.7) * 9341.3, k = h - h.floorToDouble(), x = ((t * (0.9 + 0.8 * k) + i * 0.137) % 1.2 - 0.1) * g.width, y = (i * 0.618 % 1) * g.height + math.sin(t * 5 + i) * 1.2;
      l
        ..add(Offset(x, y))
        ..add(Offset(x + 2.4 + 3 * k, y - 0.4));
    }
    c.drawPoints(ui.PointMode.lines, l, Paint()..strokeWidth = 0.2..strokeCap = StrokeCap.round..color = Color.fromRGBO(226, 235, 255, 0.55 * kraft));
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
