import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/diktat.dart';
import 'bild/mime.dart';
import 'bild/souffleur.dart' show Souffleurmaler;
import 'bild/stift.dart' show rastere;
import 'diktat_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Jemandem etwas diktieren, der langsam schreibt und schlecht hört ([DiktatSpiel]).
class Diktat extends StatefulWidget {
  const Diktat({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Diktat> createState() => _DiktatState();
}

class _Flug {
  _Flug(this.text, this.von, this.nach, this.bogen, this.warte);
  final String text;
  final Offset von, nach;
  final double bogen;
  double warte, t = 0;
}

class _DiktatState extends HandgriffZustand<Diktat> {
  late final _spiel = DiktatSpiel(widget.szene);

  /// Für Tests.
  DiktatSpiel get spiel => _spiel;
  Diktatplan get plan => _plan!;
  Diktatschrift get schrift => _schrift!;

  Diktatplan? _plan;
  Diktatschrift? _schrift;
  Size? _groesse;
  double _dichte = 2;
  Mime? _mime;
  ui.Image? _raum, _tisch, _unten;
  final _zettel = <int, ui.Image>{};
  Offset _zeiger = Offset.zero, _stift = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Wie lange er schon vorliest, wie lange der letzte Punkt her ist, wie hoch der Stift schwebt, und was wackelt.
  double _liest = 0, _punkt = 9, _hoch = 1, _wackel = 0, _ueber = 1, _kratzt = 0;
  int? _wackelt, _gedrueckt;
  int _falsch = 0;
  Haltung? _von, _letzte;
  String _zuletzt = '';
  final _worte = <_Flug>[];
  late final _haut = _farbe(_look.skin, const Color(0xFFE0B89A)), _aermel = _farbe(_look.coat, const Color(0xFF3D5245));

  /// Die Mütze liegt auf dem Tisch.
  late final LookDef _look = () {
    final l = widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef();
    return LookDef(coat: l.coat, skin: l.skin, hair: l.hair, hat: l.hat == 'cap' ? 'none' : l.hat, build: l.build, outfit: l.outfit, headColor: l.headColor, gender: l.gender, clothing: l.clothing, feature: l.feature);
  }();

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
    _mime?.dispose();
    _schrift?.weg();
    for (final b in [?_raum, ?_tisch, ?_unten, ..._zettel.values]) {
      b.dispose();
    }
    _zettel.clear();
  }

  @override
  Object? dingBei(Offset p) => _spiel.laeuft ? null : _zettelBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Diktatplan(frei, flaeche, _spiel.saetze.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.platz(0);
    _wegDamit();
    _schrift = Diktatschrift(_spiel.saetze, p);
    _mime = Mime(_look, p.breite, einheit * d, haut: _haut);
    ui.Image bild(void Function(Canvas c) male) => rastere(pixel * d, (c) {
      c.scale(einheit * d);
      male(c);
    });
    _raum = bild((c) => Diktatmaler.raum(c, p, widget.szene.text('kopf'), ort: widget.szene.text('ort')));
    _tisch = bild((c) => Diktatmaler.tisch(c, p));
    _unten = bild((c) => Diktatmaler.unten(c, p));
    _stift = _ruheplatz;
  }

  ui.Image _karte(int i) => _zettel[i] ??= () {
    final g = _plan!.karte, m = einheit * _dichte * 1.1;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Diktatmaler.zettel(c, g, _spiel.saetze[i].kurz, i);
    });
  }();

  // ------------------------------------------------------------------ Figur

  (String, Haltung) get _ziel {
    final m = _mime!, s = _spiel, t = zeit.value;
    if (s.geschafft) return ('zufrieden', zufrieden(m, t));
    if (s.laeuft && s.winkt > 0) return ('winkt', winktAb(m, t));
    if (s.laeuft && s.schreibt) return ('schreibt', schreibt(m, t));
    if (s.laeuft && s.halb) return ('fragt', fragtSich(m, t));
    if (s.laeuft && !s.ausgeredet) return ('hoert', diktatHoert(m, 1));
    if (_liest > 0) return ('liest', liest(m, t));
    return ('wartet', ruhe(m, t)..miene = 'hoch');
  }

  Haltung get _haltung {
    final (_, h) = _ziel;
    return _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  Offset get _ohr {
    final m = _mime!.masse;
    return _mime!.imBild(Offset(50 + (m.dreh > 0 ? -1 : 1) * m.kopf, m.auge + 7), _plan!.ecke, _plan!.breite);
  }

  /// Da liegt die Hand, wenn es nichts zu schreiben gibt.
  Offset get _ruheplatz {
    final s = _spiel, x = _schrift!;
    return s.alleDa ? Offset(_plan!.blatt.right + 1, _plan!.blatt.bottom + 1) : x.orte[s.nummer] + Offset(_plan!.blatt.width * 0.55, x.grad * 1.6);
  }

  // ------------------------------------------------------------------- Finger

  int? _zettelBei(Offset p) {
    final g = _plan!.feld;
    for (final (platz, i) in _spiel.stapel.indexed) {
      final d = p - _plan!.platz(platz);
      if (i >= _spiel.nummer && d.dx.abs() < g.width / 2 && d.dy.abs() < g.height / 2) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (!_spiel.laeuft) _gedrueckt = _zettelBei(p);
    // Beim Diktieren zählt jeder Druck sofort, sonst kommt man aus dem Takt.
    if (_spiel.laeuft && !_aufFalsches(p)) _hoere(_spiel.sag());
  }

  bool _aufFalsches(Offset p) => switch (_schrift!.bei(p, _spiel.nummer + 1)) {
    (final s, final w) => _spiel.saetze[s].falsch == w && !_spiel.berichtigt.contains(s),
    null => false,
  };

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final g = _gedrueckt;
    _gedrueckt = null;
    lebe();
    if (g != null) {
      if (_zettelBei(p) == g) _nimm(g);
      return;
    }
    if (!kurz || _spiel.laeuft && !_aufFalsches(p)) return;
    if (_schrift!.bei(p, _spiel.nummer + (_spiel.laeuft ? 1 : 0)) case (final s, final w)?) _hoere(_spiel.zeige(s, w), satz: s);
  }

  @override
  void verwerfe() => _gedrueckt = null;

  void _nimm(int i) {
    final was = _spiel.nimm(i);
    if (was == Diktatding.frueh) {
      _wackelt = i;
      _wackel = 1;
      Haptics.medium();
      Klang.instanz.spiele('regung_stoff', laut: 0.5);
      final t = _spiel.saetze[i].frueh;
      return _sagt(t.isEmpty ? L.of(context).handgriff_diktat_frueh : t);
    }
    _hoere(was);
  }

  /// Das sagt, wer schreibt.
  void _sagt(String t) => melde(t, wer: widget.szene.text('wer'));

  void _fliege(String text) {
    final p = _plan!, von = Offset(p.unten.center.dx, p.unten.top);
    for (final (i, w) in text.split(' ').indexed) {
      _worte.add(_Flug(w, von + Offset((i % 3 - 1) * 5.0, 0), _ohr, i.isEven ? 6 : -6, i * 0.12));
    }
  }

  void _hoere(Diktatding? was, {int? satz}) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, letzter = s.saetze[math.max(0, s.nummer - 1)];
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    String gut(Diktatsatz x) => x.gut;
    switch (was) {
      case Diktatding.frueh:
        break;
      case Diktatding.beginnt || Diktatding.sagt:
        Haptics.selection();
        klinge('regung_seide', 0.25, 1.2 + s.gesagt * 0.05);
        if (was == Diktatding.beginnt) {
          _liest = 0;
          klinge('zettel', 0.5);
        }
        melde(null);
        _fliege(s.satz.stueck(s.gesagt - 1));
      case Diktatding.schnell:
        Haptics.medium();
        klinge('tisch_knoechel', 0.5);
        _sagt(widget.szene.text('schnell', l.handgriff_diktat_schnell));
      case Diktatding.halb:
        Haptics.medium();
        klinge('stiftfall', 0.6);
        _sagt(widget.szene.text('halb', l.handgriff_diktat_halb));
      case Diktatding.punkt:
        Haptics.medium();
        klinge('stiftfall', 0.7);
        _punkt = 0;
        _liest = 3;
        // Er liest vor, was er verstanden hat, es steht ja groß genug auf dem Blatt. Stimmt es, sagt er etwas dazu.
        final hakt = letzter.falsch != null && !s.berichtigt.contains(s.nummer - 1);
        hakt || gut(letzter).isEmpty ? melde(null) : _sagt(gut(letzter));
        if (hakt) Vorleser.lies(context, letzter.gehoert, wer: widget.szene.text('wer'));
        if (zeigerSichtbar && !s.alleDa) _zeiger = _plan!.platz(s.stapel.indexWhere((i) => i >= s.nummer));
      case Diktatding.berichtigt:
        Haptics.light();
        klinge('hand_kratzen', 0.45);
        zeigeEffekt(_schrift!.worte[satz!][s.saetze[satz].falsch!].center, funkeln: true);
        _liest = 0;
        final t = gut(s.saetze[satz]);
        t.isEmpty ? melde(null) : _sagt(t);
      case Diktatding.stimmt:
        Haptics.light();
        klinge('tisch_knoechel', 0.35);
        final f = widget.szene.worte('falsch');
        _sagt(f.isEmpty ? l.handgriff_diktat_stimmt : f[_falsch++ % f.length]);
      case Diktatding.offen:
        klinge('stiftfall', 0.7);
        _punkt = 0;
        _liest = 5;
        _sagt(widget.szene.text('offen', l.handgriff_diktat_offen));
      case Diktatding.fertig:
        // Diesen Punkt hört man bis zum Kamin.
        Haptics.medium();
        klinge('stempel', 1);
        klinge('scheppern', 0.25);
        _punkt = 0;
        if (satz == null) {
          gut(letzter).isEmpty ? melde(null) : _sagt(gut(letzter));
        } else {
          zeigeEffekt(_schrift!.worte[satz][s.saetze[satz].falsch!].center, funkeln: true);
          gut(s.saetze[satz]).isEmpty ? melde(null) : _sagt(gut(s.saetze[satz]));
        }
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), offen = _spiel.offene.isNotEmpty, da = _spiel.glimmtSatz != null || _spiel.glimmtFalsch != null, laeuft = _spiel.laeuft;
    final i = _spiel.offene.firstOrNull, was = _spiel.tipp();
    melde(laeuft ? l.handgriff_diktat_tipp_selbst : (offen ? l.handgriff_diktat_tipp_wort : (da ? l.handgriff_diktat_tipp_selbst : l.handgriff_diktat_tipp_satz)));
    _hoere(was, satz: offen && !laeuft ? i : null);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final laeuft = _spiel.laeuft, zu = _spiel.fertig, schrieb = _spiel.geschrieben.floor();
    _punkt += dt;
    _liest = math.max(0, _liest - dt);
    _wackel = math.max(0, _wackel - dt * 2.2);
    _hoere(_spiel.schritt(dt));
    if (_spiel.schreibt && _spiel.geschrieben.floor() > schrieb) {
      _kratzt -= dt;
      if (_kratzt <= 0) {
        _kratzt = 0.16;
        Klang.instanz.spiele('stift', laut: 0.14, tonhoehe: 1.2 + (schrieb % 5) * 0.06, spuerbar: false);
      }
    }
    if (laeuft != _spiel.laeuft || zu != _spiel.fertig) setState(() {});
    final (name, _) = _ziel;
    if (name != _zuletzt) {
      _von = _zuletzt.isEmpty ? null : _letzte;
      _ueber = 0;
      _zuletzt = name;
    }
    _ueber = math.min(1, _ueber + dt / 0.26);
    _letzte = _haltung;
    for (final w in _worte) {
      w.warte > 0 ? w.warte -= dt : w.t += dt / 0.6;
    }
    _worte.removeWhere((w) => w.t >= 1);
    final s = _spiel, soll = s.laeuft ? _schrift!.spitze(s.nummer, s.geschrieben) + (s.winkt > 0 ? const Offset(7, -2) : Offset.zero) : (_punkt < 0.5 && s.nummer > 0 ? _schrift!.spitze(s.nummer - 1, 999) : _ruheplatz);
    _stift += (soll - _stift) * (1 - math.exp(-dt * (s.schreibt ? 30 : 9)));
    _hoch += ((s.schreibt || _punkt < 0.35 ? 0 : 1) - _hoch) * (1 - math.exp(-dt * 12));
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), n = _spiel.saetze.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: _spiel.laeuft ? l.handgriff_diktat_sag : (_spiel.offene.isNotEmpty ? l.handgriff_diktat_pruefe : widget.szene.text('auftrag', l.handgriff_diktat_auftrag)),
      stand: '${_spiel.nummer} / $n',
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft || _spiel.selbst ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Diktatplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_diktat_hilfe)),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('diktat-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('diktat-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DiktatState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, x = z._schrift!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit), m = z._mime!, h = z._haltung;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein)
      ..save()
      ..clipRect(p.buehne);
    m.male(c, p.ecke, p.breite, h, davor: () {
      final k = p.breite / 100 * m.masse.mass;
      c
        ..save()
        ..translate(-h.weg.dx, -h.weg.dy)
        ..translate(50, 50)
        ..scale(1 / k)
        ..translate(-p.ecke.dx - p.breite / 2, -p.ecke.dy - m.masse.hoch * p.breite / 100)
        ..drawImageRect(z._tisch!, voll(z._tisch!), ganz, fein)
        ..restore();
    });
    c.restore();

    // Was dasteht.
    final glimmt = 0.6 + 0.4 * math.sin(t * 5);
    for (var i = 0; i < s.nummer; i++) {
      x.male(c, i, 999, verbessert: s.berichtigt.contains(i), glimmt: s.glimmtFalsch == i ? glimmt : 0);
    }
    if (s.laeuft) {
      x.male(c, s.nummer, s.geschrieben, verbessert: s.berichtigt.contains(s.nummer));
      // Je länger niemand etwas sagt, desto dicker wird der Punkt, der hier nicht hingehört.
      if (!s.schreibt && !s.ausgeredet && s.wartet > 0.5) Diktatmaler.punkt(c, x.spitze(s.nummer, s.geschrieben) + const Offset(0.5, 0), 0.62 * ((s.wartet - 0.5) / (DiktatSpiel.geduld - 0.5)).clamp(0.0, 1.0));
    }
    if (s.alleDa) Diktatmaler.punkt(c, x.spitze(s.nummer - 1, 999), 0.62, ring: s.geschafft ? math.min(1, s.seit / 0.9) : 0);
    c
      ..save()
      ..clipRect(p.hoch ? Rect.fromLTRB(0, p.buehne.bottom - 3, p.g.width, p.g.height) : Rect.fromLTRB(p.buehne.right, 0, p.g.width, p.g.height));
    Diktatmaler.hand(c, p, z._stift + Offset(0, s.schreibt ? 0.25 * math.sin(t * 31) : 0.3 * math.sin(t * 1.9)), z._haut, z._aermel, hoch: z._hoch);
    c
      ..restore()
      ..drawImageRect(z._unten!, voll(z._unten!), ganz, fein);

    if (s.laeuft) {
      Diktatmaler.blase(c, p, s.ausgeredet ? '' : s.satz.stueck(s.gesagt), s.gesagt, s.satz.stuecke.length, !s.schreibt && s.winkt <= 0, t);
    } else {
      for (final (platz, i) in s.stapel.indexed) {
        if (i >= s.nummer) _zettel(c, p, platz, i, t);
      }
    }
    for (final w in z._worte) {
      if (w.warte > 0) continue;
      final u = Curves.easeOut.transform(w.t.clamp(0.0, 1.0)), quer = w.nach - w.von, n = Offset(-quer.dy, quer.dx) / math.max(quer.distance, 1), o = Offset.lerp(w.von, w.nach, u)! + n * w.bogen * math.sin(u * math.pi);
      Souffleurmaler.wort(c, w.text, o, 2.6 + 0.6 * math.sin(u * math.pi), 1.3 - w.t * 0.9, 0.06 * w.bogen.sign * math.sin(u * math.pi));
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _zettel(Canvas c, Diktatplan p, int platz, int i, double t) {
    final b = z._karte(i), g = Size(p.karte.width + 2, p.karte.height + 2), an = z._gedrueckt == i || z.zeigerSichtbar && z._zettelBei(z._zeiger) == i, s = z._spiel;
    c
      ..save()
      ..translate(p.platz(platz).dx + (z._wackelt == i ? math.sin(t * 40) * z._wackel * 0.9 : 0), p.platz(platz).dy - (an ? 0.5 : 0))
      ..rotate(((platz * 37) % 11 - 5) * 0.005);
    if (s.glimmtSatz == i) maleTippRing(c, Offset.zero, t, r: 7);
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()..filterQuality = FilterQuality.medium);
    if (an) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.karte.width + 0.4, height: p.karte.height + 0.4), const Radius.circular(0.6)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = const Color(0xCC8CF09B));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
