import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart';
import 'bild/souffleur.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'souffleur_spiel.dart';
import 'zustand.dart';

/// Ein Wort auf dem Weg vom Kasten zum Ohr.
class _Wort {
  _Wort(this.text, this.von, this.nach, this.bogen, this.trifft);

  final String text;
  final Offset von, nach;
  final double bogen;
  final bool trifft;
  double t = 0;
}

/// Im Souffleurkasten: sehen, was gespielt wird, und den Satz dazu flüstern ([SouffleurSpiel]).
class Souffleur extends StatefulWidget {
  const Souffleur({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Souffleur> createState() => _SouffleurState();
}

class _SouffleurState extends HandgriffZustand<Souffleur> {
  late final _spiel = SouffleurSpiel(widget.szene);

  /// Für Tests.
  SouffleurSpiel get spiel => _spiel;
  Buehnenplan get plan => _plan!;
  Offset get ohr => _ohr;

  Buehnenplan? _plan;
  Mime? _mime;
  ui.Image? _raum, _zinnen;
  final _karten = <int, ui.Image>{};
  late final _hoehe = {for (var i = 0; i < _spiel.karten.length; i++) i: 0.0};
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero, _ohr = Offset.zero;
  bool _begonnen = false, _ende = false, _nah = false;

  /// Wie lange die Geste schon läuft, wie weit die Figur gegangen ist und der Übergang zwischen zwei Haltungen.
  double _geste = 0, _gang = 0, _ueber = 1, _psst = 9, _naechstes = 0;
  Haltung? _von;
  String _zuletzt = '';
  int _falsch = 0;
  final _woerter = <_Wort>[];

  static const _luft = 1.4, _gestockt = 2.2;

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
    _mime?.dispose();
    for (final b in [?_raum, ?_zinnen, ..._karten.values]) {
      b.dispose();
    }
    _karten.clear();
  }

  bool get _ruhig => MediaQuery.disableAnimationsOf(context);
  double get _reichweite => _plan!.hoch ? 8.5 : 8;

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _karteBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Buehnenplan(frei, flaeche, _spiel.karten.length), d = _dichte = math.min(dichte, 2.0);
    _zeiger = p.platz(0);
    _wegDamit();
    _mime = Mime(widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef(), p.breite, einheit * d);
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Souffleurmaler.raum(c, p);
    });
    _zinnen = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Souffleurmaler.zinnen(c, p);
    });
    _ohr = _ohrBei(_haltung);
  }

  ui.Image _karte(int i) => _karten[i] ??= () {
    final g = _plan!.karte, m = einheit * _dichte * 1.1;
    return rastere(Size(g.width + 2 * _luft, g.height + 2 * _luft) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + _luft, g.height / 2 + _luft);
      Souffleurmaler.karte(c, g, _spiel.karten[i].text, i);
    });
  }();

  // ------------------------------------------------------------------- Bühne

  /// Kommt nach dieser Karte die Krone vom Kopf, bleibt sie danach unten.
  bool get _ohneKrone => _spiel.karten.take(_spiel.nummer).any((k) => k.geste == Buehnengeste.krone) || _spiel.karte.geste == Buehnengeste.krone && _spiel.lage == Souffleurlage.spricht || _spiel.geschafft;

  bool get _stockt => _spiel.lage == Souffleurlage.wartet && _geste > buehnendauer;

  (String, Haltung) get _ziel {
    final m = _mime!, k = _spiel.karte;
    return switch (_spiel.lage) {
      Souffleurlage.wartet when _spiel.kommtAn => ('lauscht', lauscht(m, _geste)),
      Souffleurlage.wartet when _stockt => ('stockt', stockt(m, _geste - buehnendauer)),
      Souffleurlage.wartet => ('geste', buehnengeste(k.geste, _geste, m)),
      Souffleurlage.verneint => ('nein', nein(m, _spiel.seit)),
      Souffleurlage.spricht => ('spricht', spricht(m, _spiel.seit, switch (k.geste) { Buehnengeste.drohen => 'boese', Buehnengeste.werben || Buehnengeste.ablegen => 'traurig', Buehnengeste.platz => 'froh', _ => 'hoch' })),
      Souffleurlage.pause when _psst < 1.4 => ('psst', psst(m, _psst)),
      Souffleurlage.pause => ('schweigt', schweigt(m, _spiel.seit)),
      Souffleurlage.aus => ('aus', verbeugt(m, _spiel.seit)),
    };
  }

  Haltung get _haltung {
    final (_, h) = _ziel;
    return _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  Offset get _ecke => _plan!.ecke + Offset(_ruhig ? 0 : _plan!.weite * math.sin(_gang * 0.55), 0);

  Offset _ohrBei(Haltung h) {
    final m = _mime!.masse;
    return _mime!.imBild(Offset(50 + (m.dreh > 0 ? -1 : 1) * m.kopf, m.auge + 7) + h.weg + h.kopfweg, _ecke, _plan!.breite);
  }

  // ------------------------------------------------------------------- Finger

  int? _karteBei(Offset p) {
    final g = _plan!.feld;
    for (final (platz, i) in _spiel.stapel.indexed) {
      final d = p - _plan!.platz(platz);
      if (_spiel.liegt(i) && d.dx.abs() < g.width / 2 && d.dy.abs() < g.height / 2) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) _beginne();
    lebe();
    if (_karteBei(p) case final i? when _spiel.offen) {
      if (_spiel.hand != i) Klang.instanz.spiele('zettel', laut: 0.5);
      Haptics.selection();
      _spiel.nimm(i);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) => lebe();

  void _beginne() {
    setState(() => _begonnen = true);
    _geste = 0;
    melde(_spiel.karte.tut.isEmpty ? null : _spiel.karte.tut);
  }

  bool get _fluestert => gedrueckt && _begonnen && _spiel.hand != null && _plan!.buehne.contains(_zeiger);

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return true;
    _gang += dt * (_spiel.kommtAn ? 0.7 : 1);
    _psst += dt;
    if (_begonnen) {
      _geste += dt;
      if (_geste > buehnendauer + _gestockt && !_spiel.kommtAn) _geste = 0;
    }
    _nah = _fluestert && (_zeiger - _ohr).distance < _reichweite;
    final lage = _spiel.lage;
    if (_begonnen) {
      final was = _spiel.schritt(dt, an: _nah || _spiel.lage == Souffleurlage.pause && _fluestert);
      if (was != null) _hoere(was);
    }
    final (name, _) = _ziel;
    if (name != _zuletzt) {
      _von = _zuletzt.isEmpty ? null : _letzte;
      _ueber = 0;
      _zuletzt = name;
    }
    _ueber = math.min(1, _ueber + dt / 0.26);
    final h = _letzte = _haltung;
    _ohr = _ohrBei(h);
    _fluestere(dt);
    for (final i in _hoehe.keys) {
      _hoehe[i] = _hoehe[i]! + ((_spiel.hand == i ? 1 : 0) - _hoehe[i]!) * (1 - math.exp(-dt * 14));
    }
    if (lage != _spiel.lage) setState(() {});
    return true;
  }

  Haltung? _letzte;

  void _fluestere(double dt) {
    for (final w in _woerter) {
      w.t += dt / (w.trifft ? 0.7 : 1);
    }
    _woerter.removeWhere((w) => w.t >= 1);
    final h = _spiel.hand, an = _spiel.kommtAn || _fluestert;
    if (h == null || !an) return;
    _naechstes -= dt;
    if (_naechstes > 0) return;
    final k = _spiel.karten[h], teile = k.text.split(' ');
    _naechstes = k.dauer / teile.length;
    final i = math.min((_spiel.t * teile.length).floor(), teile.length - 1);
    _woerter.add(_Wort(teile[i], _plan!.mund, _spiel.kommtAn ? _ohr : _zeiger, i.isEven ? 7 : -7, _spiel.kommtAn));
    Klang.instanz.spiele('regung_seide', laut: 0.16, tonhoehe: 1.3 + (i % 3) * 0.12, spuerbar: false);
  }

  void _hoere(Souffleurding was) {
    final l = L.of(context);
    void klinge(String n, double laut, {double hoehe = 1}) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe);
    switch (was) {
      case Souffleurding.falsch:
        Haptics.light();
        klinge('regung_stoff', 0.5);
        final f = widget.szene.worte('falsch'), k = _spiel.zuletzt?.falsch ?? '';
        melde(k.isNotEmpty ? k : f.isEmpty ? l.handgriff_souffleur_falsch : f[_falsch++ % f.length]);
      case Souffleurding.sitzt:
        Haptics.medium();
        klinge('glocke', 0.22, hoehe: 1.5);
        zeigeEffekt(_ohr, funkeln: true);
        melde(_spiel.karte.text);
      case Souffleurding.weiter:
        _geste = 0;
        final t = _spiel.karte.tut;
        melde(t.isEmpty ? null : t);
      case Souffleurding.pause:
        melde(null);
      case Souffleurding.psst:
        Haptics.light();
        _psst = 0;
        klinge('hand_zisch', 0.25, hoehe: 1.3);
        melde(widget.szene.text('psst', l.handgriff_souffleur_psst));
      case Souffleurding.ende:
        klinge('vorhang', 0.6);
        melde(null);
        ruheTasten();
      case Souffleurding.spricht:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) _beginne();
    final l = L.of(context);
    if (_spiel.lage == Souffleurlage.pause) return melde(l.handgriff_souffleur_tipp_pause);
    if (_spiel.lage != Souffleurlage.wartet) return;
    melde(_spiel.glimmt == null ? l.handgriff_souffleur_tipp_karte : l.handgriff_souffleur_tipp_selbst);
    _spiel.tipp();
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = _spiel.karten.length, g = MediaQuery.sizeOf(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_souffleur_auftrag),
      stand: '${_spiel.geschafft ? n : _spiel.nummer} / $n',
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Buehnenplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_souffleur_hilfe)),
      fertig: _spiel.geschafft ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('souffleur-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('souffleur-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SouffleurState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit), h = z._haltung, m = z._mime!, ecke = z._ecke;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein)
      ..save()
      ..clipRect(p.buehne);
    if (!z._ruhig) _schnee(c, p, t);
    m.male(c, ecke, p.breite, h, davor: () {
      _krone(c, m, h);
      // Die Zinnen stehen zwischen Leib und Händen.
      final k = p.breite / 100 * m.masse.mass;
      c
        ..save()
        ..translate(-h.weg.dx, -h.weg.dy)
        ..translate(50, 50)
        ..scale(1 / k)
        ..translate(-ecke.dx - p.breite / 2, -ecke.dy - m.masse.hoch * p.breite / 100)
        ..drawImageRect(z._zinnen!, voll(z._zinnen!), ganz, fein);
      if (z._ohneKrone) Souffleurmaler.krone(c, Offset(p.buehne.right - (p.hoch ? 8 : 13), p.zinnen.top + 0.2), p.breite * 0.26, 0.06);
      c.restore();
    });
    if (z._stockt && !s.kommtAn && s.lage == Souffleurlage.wartet) Souffleurmaler.punkte(c, z._ohr + Offset(m.masse.dreh > 0 ? -p.breite * 0.14 : p.breite * 0.14, -p.breite * 0.2), t);
    if (s.hand != null && s.lage == Souffleurlage.wartet) Souffleurmaler.ohr(c, z._ohr, z._reichweite * 0.82, s.t, s.kommtAn, t);
    c.restore();
    for (final (platz, i) in s.stapel.indexed) {
      if (i != s.hand) _karte(c, p, platz, i, t);
    }
    if (s.hand case final i?) _karte(c, p, s.stapel.indexOf(i), i, t);
    for (final w in z._woerter) {
      final u = Curves.easeOut.transform(w.t.clamp(0.0, 1.0)), quer = (w.nach - w.von), n = Offset(-quer.dy, quer.dx) / math.max(quer.distance, 1), o = Offset.lerp(w.von, w.nach, u)! + n * w.bogen * math.sin(u * math.pi);
      // Was nicht ankommt, fällt auf die Bretter.
      final fall = w.trifft ? Offset.zero : Offset(0, 14 * w.t * w.t);
      Souffleurmaler.wort(c, w.text, o + fall, 2.8 + 0.6 * math.sin(u * math.pi), w.trifft ? 1.3 - w.t * 0.9 : 1 - w.t, 0.06 * w.bogen.sign * math.sin(u * math.pi));
    }
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _karte(Canvas c, Buehnenplan p, int platz, int i, double t) {
    final s = z._spiel;
    if (!s.liegt(i)) return;
    final b = z._karte(i), u = z._hoehe[i]!, g = Size(p.karte.width + 2 * _SouffleurState._luft, p.karte.height + 2 * _SouffleurState._luft), blass = !s.offen;
    c
      ..save()
      ..translate(p.platz(platz).dx, p.platz(platz).dy - 1.1 * u)
      ..rotate(((platz * 37) % 11 - 5) * 0.004 * (1 - u))
      ..scale(1 + 0.05 * u);
    if (s.glimmt == i && s.hand != i) maleTippRing(c, Offset.zero, t, r: 8);
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, blass ? 0.62 : 1));
    final an = u > 0.02 ? u : (z.zeigerSichtbar && s.offen && z._karteBei(z._zeiger) == i ? 0.7 : 0.0);
    if (an > 0) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.karte.width + 0.5, height: p.karte.height + 0.5), const Radius.circular(0.8)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Color.fromRGBO(140, 240, 155, an),
      );
    }
    c.restore();
  }

  /// Sitzt auf dem Kopf und macht jede Bewegung mit, bis die Hand sie herunternimmt.
  void _krone(Canvas c, Mime m, Haltung h) {
    if (z._ohneKrone) return;
    final k = m.masse, b = k.kopf * 1.5, s = z._spiel, nimmt = s.karte.geste == Buehnengeste.krone && s.lage == Souffleurlage.wartet && !s.kommtAn && !z._stockt && z._geste > 0.75;
    if (nimmt) {
      // An der Hand, die sie hält.
      final links = k.dreh > 0, hand = links ? h.a : h.b;
      return Souffleurmaler.krone(c, hand + Offset(links ? b * 0.42 : -b * 0.42, 1.4), b, links ? -0.1 : 0.1);
    }
    c
      ..save()
      ..translate(h.kopfweg.dx, h.kopfweg.dy + h.nick * 2.4)
      ..translate(50, k.kinn + 4)
      ..rotate(h.kopf)
      ..translate(-50, -k.kinn - 4);
    Souffleurmaler.krone(c, Offset(50 + k.dreh * 0.3, k.oben + 4.5), b, 0.04);
    c.restore();
  }

  /// Papierflocken, die sich noch immer vom Schnürboden lösen.
  void _schnee(Canvas c, Buehnenplan p, double t) {
    for (var i = 0; i < 16; i++) {
      final u = (t * (0.05 + (i % 5) * 0.012) + i * 0.137) % 1, x = p.buehne.left + p.buehne.width * ((i * 0.381) % 1) + 2.4 * math.sin(t * 0.7 + i);
      c.drawCircle(Offset(x, p.buehne.bottom * u), 0.26 + (i % 3) * 0.1, Paint()..color = Color.fromRGBO(255, 255, 255, 0.75 * math.min(1, (1 - u) * 5)));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
