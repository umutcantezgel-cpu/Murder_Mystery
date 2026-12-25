import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/blitz.dart';
import 'bild/kette.dart' show Kettenbild;
import 'bild/stift.dart' show rastere;
import 'blitz_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Im Dunkeln mit einem Blitz festhalten, wer durch die Tür geht ([BlitzSpiel]).
class Blitzkamera extends StatefulWidget {
  const Blitzkamera({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Blitzkamera> createState() => _BlitzkameraState();
}

/// Ein Abzug, der gerade aus der Kamera kommt. Ein gutes Bild fliegt an seinen Haken, die anderen fallen herunter.
class _Abzug {
  _Abzug(this.bild, this.von, this.haken);
  final ui.Image bild;
  final Offset von;
  final int? haken;
  double alter = 0;

  static const zeigt = 1.0, fliegt = 0.5;
  bool get da => alter >= zeigt + fliegt;
}

class _BlitzkameraState extends HandgriffZustand<Blitzkamera> {
  late final _spiel = BlitzSpiel(widget.szene);

  /// Für Tests.
  BlitzSpiel get spiel => _spiel;
  Blitzplan get plan => _plan!;
  Blitzplan? _plan;
  ui.Image? _tag, _nacht;
  final _bilder = <int, ui.Image>{};
  _Abzug? _neu;
  ui.Image? _gruppe;
  Size? _groesse;
  double _dichte = 2, _licht = 1, _uhr = 0;
  Offset _zeiger = Offset.zero, _blitzOrt = Offset.zero;
  ({int gang, double zeit})? _blitzStand;
  int _schritte = 0, _daneben = 0;
  int? _gerufen;
  double _tuer = 0;
  bool _begonnen = false, _ende = false, _geklemmt = false;

  late final _wer = [for (final id in {for (final g in _spiel.gaenge) g.wer}) id];
  late final Map<String, FigureLook> _looks = {
    for (final id in _wer) id: switch (widget.leute?.call(id)?.look) { final l? => FigureLook.fromLook(l), _ => FigureLook.detective(id.length, 'none', id) },
  };

  /// Die Haken an der Leine, in der Reihenfolge des Abends.
  late final _haken = {for (final (k, i) in [for (var i = 0; i < _spiel.gaenge.length; i++) if (_spiel.gaenge[i].zaehlt) i].indexed) i: k};

  @override
  void initState() {
    super.initState();
    _uhr = _minuten(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_tag, ?_nacht, ?_gruppe, ?_neu?.bild, ..._bilder.values]) {
      b.dispose();
    }
    _bilder.clear();
    _neu = null;
    _gruppe = null;
  }

  double _minuten(int gang) => switch (_spiel.gaenge[gang].uhr) { [final h, final m, ...] => (h % 12) * 60.0 + m, _ => 0 };

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 34;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Blitzplan(frei, flaeche, _spiel.gesucht);
    _dichte = math.min(dichte, 2);
    _wegDamit();
    final tag = _tag = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Blitzmaler.raum(c, p);
    });
    _nacht = rastere(pixel * _dichte, (c) => c.drawImage(tag, Offset.zero, Paint()..colorFilter = Blitzmaler.nacht));
    _zeiger = p.tuer.center;
    for (final f in _spiel.fotos.values) {
      _bilder[f.gang] = _abzug(f.ort, (c) => _szene(c, f.gang, f.zeit));
    }
  }

  void maleTag(Canvas c) => c.drawImageRect(_tag!, Offset.zero & Size(_tag!.width.toDouble(), _tag!.height.toDouble()), Offset.zero & flaeche, Paint()..filterQuality = FilterQuality.medium);

  /// Das Gewölbe im Licht des Blitzes, mit dem, der gerade da ist.
  void _szene(Canvas c, int? gang, double t) {
    final p = _plan!, g = gang == null ? null : _spiel.gaenge[gang], s = gang == null ? null : _spiel.stand(gang, t);
    maleTag(c);
    Blitzmaler.uhr(c, p, gang == null ? _uhr : _minuten(gang));
    final auf = s?.tuer ?? 0;
    if (auf > 0) Blitzmaler.treppe(c, p);
    final hinten = s != null && s.durch > 0.25;
    if (hinten) Blitzmaler.figur(c, p, _looks[g!.wer]!, g, s, t);
    Blitzmaler.blatt(c, p, auf);
    if (s != null && !hinten) Blitzmaler.figur(c, p, _looks[g!.wer]!, g, s, t);
  }

  /// Ein quadratischer Ausschnitt um [ort], mit dem Lichtkreis des Blitzes.
  ui.Image _abzug(Offset ort, void Function(Canvas c) male, {double? weit}) {
    final p = _plan!, b = weit ?? p.kreis * 1.75, n = (p.fotoBreit * einheit * _dichte * 1.8).clamp(90.0, 420.0);
    // Was über den Rand hinausgeht, gibt es nicht.
    final o = Offset(ort.dx.clamp(b / 2, math.max(b / 2, flaeche.width - b / 2)), ort.dy.clamp(b / 2, math.max(b / 2, flaeche.height - b / 2)));
    return rastere(Size.square(n), (c) {
      c
        ..scale(n / b)
        ..translate(b / 2 - o.dx, b / 2 - o.dy);
      male(c);
      c.drawRect(Rect.fromCenter(center: o, width: b + 2, height: b + 2), Paint()..shader = ui.Gradient.radial(o, b * 0.74, const [Color(0x22FFF8E8), Color(0x00000000), Color(0xAA0A0604)], const [0, 0.45, 1]));
    });
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    if (_spiel.dunkel && !_spiel.geschafft) _blitze(p);
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {}

  void _blitze(Offset p) {
    final i = _spiel.jetzt, t = _spiel.zeit, s = i == null ? null : _spiel.stand(i, t), l = L.of(context);
    final bild = _spiel.loeseAus(ort: p, trifft: s != null && _plan!.trifft(p, s), suppe: _plan!.trifftSuppe(p));
    if (bild == Blitzbild.laedt) {
      Klang.instanz.spiele('knopf', laut: 0.3);
      return melde(l.handgriff_blitz_laedt);
    }
    Haptics.medium();
    Klang.instanz.spiele('foto', laut: 0.9);
    _blitzOrt = p;
    _blitzStand = i == null ? null : (gang: i, zeit: t);
    final gut = bild == Blitzbild.gut;
    _ablegen();
    _neu = _Abzug(_abzug(p, (c) => _szene(c, i, t)), p, gut ? _haken[i] : null);
    final falsch = widget.szene.worte('falsch');
    melde(switch (bild) {
      Blitzbild.gut || Blitzbild.stoerer => _spiel.gaenge[i!].text,
      Blitzbild.frueh => l.handgriff_blitz_frueh(_spiel.gaenge[i!].name),
      Blitzbild.suppe when widget.szene.text('suppe').isNotEmpty => widget.szene.text('suppe'),
      _ => falsch.isEmpty ? l.handgriff_blitz_leer : falsch[_daneben++ % falsch.length],
    });
    if (gut) setState(() {});
  }

  /// Der Abzug von eben ist angekommen oder heruntergefallen.
  void _ablegen() {
    final n = _neu;
    if (n == null) return;
    if (n.haken case final k?) {
      _bilder[_haken.entries.firstWhere((e) => e.value == k).key] = n.bild;
    } else {
      n.bild.dispose();
    }
    _neu = null;
  }

  void _los() {
    Haptics.medium();
    Klang.instanz.spiele('lampen_aus', laut: 0.7);
    melde(null);
    _spiel.los();
    setState(() => _begonnen = true);
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context);
    melde(!_spiel.dunkel ? l.handgriff_blitz_tipp_los : _spiel.tipp() ? l.handgriff_blitz_tipp_selbst : l.handgriff_blitz_tipp);
    lebe();
  }

  @override
  bool schritt(double dt) {
    final vorher = _spiel.jetzt, hatte = _spiel.zwischen, fertig = _spiel.geschafft, zu = _spiel.fertig, alt = _spiel.vorbei;
    _spiel.schritt(dt);
    _licht += ((!_spiel.dunkel || _spiel.geschafft && _spiel.vorbei > 0.5 ? 1 : 0) - _licht) * (1 - math.exp(-dt * 5));
    final i = _spiel.jetzt;
    if (i != null) {
      _uhr += (_minuten(i) - _uhr) * (1 - math.exp(-dt * 4));
      final g = _spiel.gaenge[i], s = _spiel.stand(i, _spiel.zeit);
      if (i != vorher || _gerufen == null) {
        _schritte = 0;
        _tuer = s.tuer;
        _geklemmt = false;
      }
      if (_gerufen != i && _spiel.zeit > 0.25) {
        _gerufen = i;
        if (g.ruf.isNotEmpty) melde(g.ruf);
      }
      // Was man nicht sieht, hört man: Schritte, das Eisen und die Schnalle der Tasche.
      final n = (_spiel.zeit * (g.art == Gangart.schleicht ? 6 : 8.5) / math.pi).floor(), lage = (s.weg * 1.5 - 1).clamp(-1.0, 1.0);
      if (n != _schritte && s.tempo > 0.2 && s.da) Klang.instanz.spiele('gang_${g.schuhe}', laut: (0.25 + 0.4 * s.weg) * (g.art == Gangart.schleicht ? 0.45 : 1), lage: lage, spuerbar: false);
      _schritte = n;
      if (_tuer < 0.04 && s.tuer >= 0.04) Klang.instanz.spiele(g.art == Gangart.schleicht ? 'tuer_quietsch' : 'tuer_eisen', laut: g.art == Gangart.schleicht ? 0.35 : 0.55, lage: 0.4);
      _tuer = s.tuer;
      if (g.art == Gangart.klemmt && s.durch > 0.39 && !_geklemmt) {
        _geklemmt = true;
        Klang.instanz.spiele('hand_schnalle', laut: 0.7, lage: 0.4);
      }
      if (_spiel.jetztSelbst) _blitze(_plan!.brust(s));
    } else if (_spiel.zwischen && !hatte) {
      _gerufen = null;
      _tuer = 0;
      melde(widget.szene.text('nochmal', L.of(context).handgriff_blitz_nochmal(_spiel.reihe.length)));
    }
    if (_neu case final n?) {
      n.alter += dt;
      if (n.da) {
        if (n.haken != null) {
          Haptics.selection();
          Klang.instanz.spiele('zettel', laut: 0.4);
        }
        _ablegen();
      }
    }
    if (_spiel.geschafft && !fertig) {
      ruheTasten();
      setState(() {});
    }
    if (_spiel.geschafft && alt < 0.5 && _spiel.vorbei >= 0.5) Klang.instanz.spiele('lampen_an', laut: 0.6);
    if (_spiel.geschafft && alt < BlitzSpiel.gruppenblitz && _spiel.vorbei >= BlitzSpiel.gruppenblitz) {
      Haptics.heavy();
      Klang.instanz.spiele('foto', laut: 0.9);
      final p = _plan!, t = zeit.value;
      _gruppe = _abzug(Offset(p.hoch ? flaeche.width / 2 : p.tuerX - 6 * p.mass, p.boden - 32 * p.mass), (c) {
        _szene(c, null, 0);
        Blitzmaler.gruppe(c, p, _looks.values.toList(), t, zu: true);
      }, weit: math.min(74 * p.mass, flaeche.width));
    }
    if (_spiel.fertig && !zu) setState(() {});
    return !_spiel.fertig && (_spiel.dunkel || !MediaQuery.disableAnimationsOf(context) || _licht < 0.99) || _neu != null;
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
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_blitz_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('blitz-fertig'))
          : !_spiel.dunkel
          ? HandgriffFertig(l.handgriff_blitz_los, _los, schluessel: const Key('blitz-los'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('blitz-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _BlitzkameraState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, alles = Offset.zero & p.g;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    if (z._licht < 0.995) _dunkel(c, p, t);
    if (z._licht > 0.005) {
      if (z._licht < 0.995) c.saveLayer(alles, Paint()..color = Color.fromRGBO(0, 0, 0, z._licht));
      z._szene(c, null, 0);
      final v = spiel.vorbei - BlitzSpiel.gruppenblitz;
      Blitzmaler.gruppe(c, p, z._looks.values.toList(), ruhig ? 0 : t, zu: spiel.geschafft && v > -0.05 && v < 0.7);
      if (z._licht < 0.995) c.restore();
      if (spiel.geschafft && v > 0 && v < 0.5) c.drawRect(alles, Paint()..color = Color.fromRGBO(255, 252, 240, (ruhig ? 0.35 : 0.95) * (1 - v / 0.5)));
    }
    if (spiel.dunkel && !spiel.geschafft) {
      _nachbild(c, p, alles);
      if (spiel.naht case final n?) {
        c.drawCircle(p.tuer.center, (8 + 20 * n) * p.mass, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(255, 226, 122, 0.9 - 0.5 * n));
      }
      Blitzmaler.sucher(c, z._zeiger, p.kreis * 0.62, bereit: spiel.lade >= 1);
      Blitzmaler.ladung(c, p, spiel.lade, t);
    }
    if (spiel.dunkel) _leine(c, p, t);
    if (z._gruppe case final b?) {
      final a = Curves.easeOutBack.transform(((spiel.vorbei - BlitzSpiel.gruppenblitz - 0.5) / 0.6).clamp(0.0, 1.0));
      if (a > 0) {
        final breit = math.min(p.g.width * 0.62, p.g.height * 0.52);
        c.drawRect(alles, Paint()..color = Color.fromRGBO(6, 4, 3, 0.45 * a.clamp(0.0, 1.0)));
        Blitzmaler.abzug(c, Offset(p.g.width / 2, p.g.height * 0.46 - breit * 0.62 * a), breit * a, b, dreht: -0.05, klammer: false, auf: ((spiel.vorbei - BlitzSpiel.gruppenblitz - 0.7) / 1.0).clamp(0.0, 1.0));
      }
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _dunkel(Canvas c, Blitzplan p, double t) {
    final spiel = z._spiel, i = spiel.jetzt, n = z._nacht!;
    c.drawImageRect(n, Rect.fromLTWH(0, 0, n.width.toDouble(), n.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    Blitzmaler.uhr(c, p, z._uhr, glimmt: 1);
    if (i == null || spiel.zwischen) return _blattDunkel(c, p, 0);
    final g = spiel.gaenge[i], s = spiel.stand(i, spiel.zeit), look = z._looks[g.wer]!, hinten = s.durch > 0.25;
    void schatten() {
      if (!s.da) return;
      final f = p.fuss(s);
      c.saveLayer(Rect.fromLTRB(f.dx - 30 * p.mass, f.dy - 74 * p.mass, f.dx + 30 * p.mass, f.dy + 8 * p.mass), Paint()..colorFilter = Blitzmaler.nacht);
      Blitzmaler.figur(c, p, look, g, s, spiel.zeit, geblendet: spiel.geblendet);
      c.restore();
    }

    if (s.tuer > 0) Blitzmaler.treppe(c, p);
    if (hinten) schatten();
    _blattDunkel(c, p, s.tuer);
    Blitzmaler.schein(c, p, s.tuer);
    if (!hinten) schatten();
    Blitzmaler.leuchtet(c, p, g, s, spiel.zeit);
  }

  void _blattDunkel(Canvas c, Blitzplan p, double auf) {
    c.saveLayer(p.tuer.inflate(1), Paint()..colorFilter = Blitzmaler.nacht);
    Blitzmaler.blatt(c, p, auf);
    c.restore();
  }

  /// Was der Blitz gezeigt hat, bleibt einen Augenblick im Auge stehen.
  void _nachbild(Canvas c, Blitzplan p, Rect alles) {
    final seit = z._spiel.seitBlitz;
    if (seit > 1.1) return;
    final a = seit < 0.35 ? 1.0 : 1 - (seit - 0.35) / 0.75, o = z._blitzOrt, st = z._blitzStand;
    c.saveLayer(alles, Paint()..color = Color.fromRGBO(0, 0, 0, a));
    z._szene(c, st?.gang, st?.zeit ?? 0);
    c
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(o, p.kreis * 1.7, const [Color(0x33FFF9EA), Color(0x00000000), Color(0xF2060810)], const [0, 0.4, 1]))
      ..restore();
    if (seit < 0.22) c.drawRect(alles, Paint()..color = Color.fromRGBO(255, 253, 245, (ruhig ? 0.25 : 0.85) * (1 - seit / 0.22)));
  }

  void _leine(Canvas c, Blitzplan p, double t) {
    final n = z._neu, w = p.fotoBreit;
    if (p.hoch) {
      final a = p.haken(0), b = p.haken(p.bilder - 1);
      c.drawPath(
        Path()
          ..moveTo(-1, a.dy - 0.3)
          ..quadraticBezierTo(p.g.width / 2, math.max(a.dy, b.dy) + 1, p.g.width + 1, b.dy - 0.3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.24
          ..color = const Color(0xFFCDBB95),
      );
    }
    for (final MapEntry(key: i, value: k) in z._haken.entries) {
      final o = p.haken(k), schwingt = ruhig ? 0.0 : math.sin(t * 1.3 + k * 1.7) * 0.02;
      Blitzmaler.abzug(c, o, w, z._bilder[i], dreht: schwingt + (k.isEven ? 0.025 : -0.03));
      if (z._bilder[i] != null) _zeit(c, i, o + Offset(0, w * 1.12), w);
    }
    if (n == null) return;
    // Der neue Abzug: erst groß, dann an seinen Haken oder zu Boden.
    final gross = p.hoch ? w * 2.5 : w * 1.9, kommt = Curves.easeOutBack.transform((n.alter / 0.3).clamp(0.0, 1.0)), geht = Curves.easeInOut.transform(((n.alter - _Abzug.zeigt) / _Abzug.fliegt).clamp(0.0, 1.0));
    // Er schiebt sich auf der freien Seite ins Bild, damit man sieht, was der Blitz zeigt.
    final frei = p.hoch ? p.g.width * (n.von.dx > p.g.width / 2 ? 0.27 : 0.73) : n.von.dx > p.tuerX - 26 * p.mass ? p.tuerX - 52 * p.mass : p.tuerX;
    final oben = Offset(frei.clamp(gross * 0.56, p.g.width - gross * 0.56), p.boden - 38 * p.mass - gross * 0.62);
    final ziel = n.haken == null ? Offset(oben.dx + 6, p.g.height + 4) : p.haken(n.haken!), b = gross * kommt + ((n.haken == null ? gross : w) - gross) * geht;
    Blitzmaler.abzug(c, Offset.lerp(oben, ziel, geht)!, b, n.bild, auf: ((n.alter - 0.15) / 0.5).clamp(0.0, 1.0), dreht: 0.06 - (n.haken == null ? 0.9 : 0.03) * geht, klammer: false);
  }

  void _zeit(Canvas c, int gang, Offset o, double w) {
    if (z._spiel.gaenge[gang].uhr case [final h, final m, ...]) {
      Kettenbild.text(c, '$h:${'$m'.padLeft(2, '0')}', o, w * 0.15, const Color(0xFF4A3A2A), breite: w * 0.8);
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
