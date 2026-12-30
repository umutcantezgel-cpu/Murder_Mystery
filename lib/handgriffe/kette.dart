import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kette.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'kette_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Leute in eine Reihe stellen: fragen, umstellen und dann gemeinsam anpacken ([KettenSpiel]).
class Menschenkette extends StatefulWidget {
  const Menschenkette({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Menschenkette> createState() => _MenschenketteState();
}

/// Wo jemand gerade ist, wie schnell und in welchem Schritt.
class _Gang {
  Offset ort = Offset.zero;
  double tempo = 0, schritt = 0, seite = 0, rede = 0, wackelt = 0, liegt = 0;
}

class _MenschenketteState extends HandgriffZustand<Menschenkette> {
  late final _spiel = KettenSpiel(widget.szene);
  late final _art = Kettenart.aus(widget.szene.text('bild'));
  late final _gang = [for (final _ in _spiel.glieder) _Gang()..liegt = _art == Kettenart.schacht ? 1 : 0];

  /// Für Tests.
  KettenSpiel get spiel => _spiel;
  Kettenplan get plan => _plan!;
  Kettenplan? _plan;
  ui.Image? _raum;
  final _schatten = <int, ui.Image>{};
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  int? _hand, _redet;
  double _seitRede = 9, _dunkel = 0;
  int _falsch = 0, _gepackt = 0;
  bool _begonnen = false, _ende = false;

  bool get _schacht => _art == Kettenart.schacht;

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
    for (final b in [?_raum, ..._schatten.values]) {
      b.dispose();
    }
    _schatten.clear();
  }

  @override
  Object? get getippt => _spiel.gezeigt;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  late final Map<String, FigureLook> _looks = {
    for (final g in _spiel.glieder)
      if (!g.gruppe) g.id: switch (widget.leute?.call(g.id)?.look) { final l? => FigureLook.fromLook(l), _ => FigureLook.detective(g.id.length, 'none', g.id) },
  };

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Kettenplan(frei, flaeche, _spiel.glieder.length, _art);
    _dichte = math.min(dichte, 2);
    _wegDamit();
    _raum = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Kettenbild.raum(c, p);
    });
    for (final (platz, i) in _spiel.folge.indexed) {
      _gang[i].ort = p.platz(platz);
    }
    _zeiger = p.platz(0) - Offset(0, 24 * p.mass);
  }

  /// So groß stehen die Schachfiguren im Stollen und die Schatten dahinter.
  double get _figurMass => _plan!.mass * 1.02;
  double get _schattenMass => math.min(_plan!.mass * 0.9, _plan!.weit / 27);

  ui.Image _schattenBild(int i) => _schatten[i] ??= () {
    final k = _schattenMass * einheit * _dichte;
    return rastere(const Size(80, 90) * k, (c) {
      c
        ..scale(k)
        ..translate(40, 80);
      Kettenbild.schatten(c, _spiel.glieder[i].figur, erste: i == 0);
    });
  }();

  int? _bei(Offset p) {
    final m = _plan!.mass, halb = math.min(_plan!.weit / 2, 14 * m);
    int? best;
    var weit = double.infinity;
    for (var i = 0; i < _gang.length; i++) {
      final d = p - _gang[i].ort;
      if (d.dx.abs() < halb && d.dy < Kettenplan.schild && d.dy > -70 * m && d.dx.abs() < weit) {
        best = i;
        weit = d.dx.abs();
      }
    }
    return best;
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    if (_spiel.geschafft || _spiel.hebt) return;
    if (_bei(p) case final i?) {
      _hand = i;
      _griff = _gang[i].ort - p;
      Haptics.selection();
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    final h = _hand;
    if (h == null || !gezogen || !_spiel.beweglich(h)) return;
    _gang[h].liegt = 0;
    if (_spiel.halte(h, _plan!.naechster(p + _griff - Offset(0, 28 * _plan!.mass)))) {
      Haptics.selection();
      Klang.instanz.spiele(_schacht ? 'figur' : 'schritt_holz', laut: 0.35, spuerbar: false);
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final h = _hand;
    _hand = null;
    if (h == null) return;
    if (kurz) {
      _spiel.lasse();
      return _frage(h);
    }
    if (_spiel.stelle()) {
      Haptics.medium();
      Klang.instanz.spiele(_schacht ? 'figur' : 'hand_tuch', laut: 0.6);
    }
    setState(() {});
    lebe();
  }

  @override
  void verwerfe() {
    _hand = null;
    _spiel.lasse();
  }

  void _frage(int i) {
    final g = _spiel.glieder[i], haelt = _spiel.folge.indexOf(i) < _spiel.fest;
    if (_schacht) {
      Klang.instanz.spiele('figur', laut: 0.5);
      _gang[i]
        ..liegt = 0
        ..wackelt = 1;
    }
    _redet = i;
    _seitRede = 0;
    _spiel.frage(i);
    melde(haelt && g.text.isNotEmpty ? g.text : g.wunsch);
    lebe();
  }

  void _packtAn() {
    melde(null);
    _redet = null;
    _gepackt = _spiel.fest;
    for (final g in _gang) {
      g.liegt = 0;
    }
    Klang.instanz.spiele(_schacht ? 'lampen_aus' : 'hand_riemen', laut: 0.6);
    _spiel.packtAn();
    setState(() {});
    lebe();
  }

  /// Jemand hat danebengegriffen.
  void _reisst() {
    final platz = _spiel.stolper!, i = _spiel.folge[platz], g = _spiel.glieder[i], f = widget.szene.worte('falsch');
    Haptics.medium();
    Klang.instanz.spiele(_schacht ? 'figur' : 'scheppern', laut: _schacht ? 0.9 : 0.4);
    _gang[i].wackelt = 1.6;
    if (_schacht) _gang[i].liegt = 1;
    _redet = i;
    _seitRede = 0;
    melde(g.falsch.isNotEmpty ? g.falsch : (_falsch < f.length ? f[_falsch] : L.of(context).handgriff_kette_falsch(platz + 1)));
    _falsch++;
  }

  @override
  bool schritt(double dt) {
    final p = _plan, hob = _spiel.hebt, vorher = _spiel.fertig;
    _spiel.schritt(dt);
    _seitRede += dt;
    if (hob) {
      final n = [for (var i = 0; i < _spiel.folge.length; i++) if (_spiel.griff(i) > 0.8) i].length;
      if (n > _gepackt) {
        _gepackt = n;
        Haptics.selection();
        Klang.instanz.spiele(_schacht ? 'schritt_stein' : 'hand_gurt', laut: 0.55);
      }
      if (!_spiel.hebt) {
        if (_spiel.geschafft) {
          ruheTasten();
          Haptics.heavy();
          Klang.instanz.spiele('glocke', laut: 0.4);
        } else {
          _reisst();
        }
        setState(() {});
      }
    }
    _dunkel += ((_schacht && (_spiel.hebt || _spiel.geschafft || _spiel.seitStolper < 1.2) ? 1 : 0) - _dunkel) * (1 - math.exp(-dt * 5));
    if (p != null) {
      for (final (platz, i) in _spiel.sicht.indexed) {
        final g = _gang[i], hand = _hand == i && gezogen && _spiel.beweglich(i), alt = g.ort, ziel = hand ? _zeiger + _griff : p.platz(platz);
        g.ort += (ziel - alt) * (1 - math.exp(-dt * (hand ? 16 : 7)));
        final d = g.ort - alt, v = dt <= 0 ? 0.0 : d.distance / dt;
        g
          ..tempo += ((v / 22).clamp(0.0, 1.0) - g.tempo) * (1 - math.exp(-dt * 14))
          ..schritt += d.distance / (p.mass * 7)
          ..seite += ((d.dx.abs() < 0.02 ? 0 : d.dx.sign) - g.seite) * (1 - math.exp(-dt * 12))
          ..wackelt = math.max(0, g.wackelt - dt * 1.6);
        final spricht = _redet == i && meldung != null && _seitRede < 6;
        g.rede += ((spricht ? 1 : 0) - g.rede) * (1 - math.exp(-dt * 9));
      }
    }
    if (_spiel.fertig && !vorher) setState(() {});
    // Leute stehen nie ganz still.
    return !MediaQuery.disableAnimationsOf(context) || _spiel.hebt || _hand != null || _spiel.geschafft && !_spiel.fertig || _gang.any((g) => g.tempo > 0.02 || g.wackelt > 0 || g.rede > 0.02);
  }

  void _tipp() {
    if (_spiel.hebt) return;
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context);
    if (_spiel.tipps == 0 && _spiel.gefragt.length < _spiel.glieder.length && _spiel.fehler == 0 && !_gemahnt) {
      _gemahnt = true;
      return melde(_schacht ? l.handgriff_kette_tipp_figur : l.handgriff_kette_tipp_frag);
    }
    final t = _spiel.tipp();
    melde(t == null ? l.handgriff_kette_tipp_fertig : l.handgriff_kette_tipp(t + 1, _spiel.glieder[t].name));
    lebe();
  }

  bool _gemahnt = false;

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_kette_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kette-fertig'))
          : _spiel.bewegt && !_spiel.geschafft && !_spiel.hebt
          ? HandgriffFertig(_schacht ? l.handgriff_kette_dunkel : l.handgriff_kette_anpacken, _packtAn, schluessel: const Key('kette-anpacken'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kette-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _MenschenketteState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..scale(z.einheit);
    // Wer weiter hinten steht, kommt zuerst, und der in der Hand zuletzt.
    final folge = [...spiel.sicht]..sort((a, b) => a == z._hand ? 1 : b == z._hand ? -1 : z._gang[a].ort.dy.compareTo(z._gang[b].ort.dy));
    z._schacht ? _grube(c, p, folge, t) : _foyer(c, p, folge, t);
    for (final (platz, i) in spiel.sicht.indexed) {
      _schild(c, p, platz, i, t);
    }
    for (final i in folge) {
      _blase(c, p, i, t);
    }
    if (spiel.gezeigt case final i?) {
      final o = p.platz(i) + const Offset(0, 2.2);
      c.drawCircle(o, 2.6 + (ruhig ? 0 : 0.3 * math.sin(t * 5)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0xFFFFD37A));
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _foyer(Canvas c, Kettenplan p, List<int> folge, double t) {
    final spiel = z._spiel, m = p.mass, sicht = spiel.sicht;
    double statur(Kettenglied g) => Kettenbild.handhoehe(z._looks[g.id]?.build ?? 'normal', gruppe: g.gruppe);
    final fest = [for (var i = 0; i < sicht.length; i++) spiel.griff(i)], hand = [for (final i in sicht) statur(spiel.glieder[i])];
    final straff = spiel.geschafft ? Curves.easeOut.transform((spiel.vorbei / 0.7).clamp(0.0, 1.0)) : 0.0;
    // Zum Schluss läuft ein Ruck durch das Kabel, von vorn bis hinten.
    final welle = spiel.geschafft && spiel.vorbei > 0.9 && spiel.vorbei < 2.3 ? (spiel.vorbei - 0.9) / 1.4 * (p.anzahl + 2) - 1 : -9.0;
    final kabel = Kettenbild.kabel(p, fest, hand, straff: straff, welle: welle);
    // Was am Boden liegt, liegt hinter den Füßen.
    if (!spiel.geschafft) Kettenbild.maleKabel(c, kabel, m);
    for (final i in folge) {
      final g = spiel.glieder[i], a = z._gang[i], platz = sicht.indexOf(i), griff = fest[platz], ruhe = ruhig ? 0.0 : t + i * 2.3, ort = a.ort - Offset(0, _buckel(platz, welle) * m);
      final wackelt = a.wackelt * 0.09 * math.sin(a.wackelt * 22), lehnt = straff * (p.rueck(platz) ? -0.05 : 0.05) + wackelt;
      if (g.gruppe) {
        Kettenbild.reihen(c, ort, m, ruhe: ruhe, rede: a.rede, griff: griff, lauf: a.tempo);
      } else {
        // Beim Gehen dreht er sich, wohin er geht.
        final dreh = math.pi / 4 - a.seite * a.tempo * math.pi / 2;
        Kettenbild.steht(c, ort, m, z._looks[g.id]!, facing: dreh, gang: a.schritt, lauf: a.tempo, ruhe: ruhe, rede: a.rede, griff: griff, lehnt: lehnt);
      }
    }
    if (fest.any((f) => f > 0)) {
      // In den Händen liegt es davor. Gemalt wird nur so weit, wie schon jemand zugepackt hat.
      final bis = fest.lastIndexWhere((f) => f > 0), r = p.reihe(bis);
      c.save();
      if (!spiel.geschafft) {
        final x = p.platz(bis).dx + (p.rueck(bis) ? -7 : 7) * m, zeile = p.boden[r] - 58 * m;
        final w = Path();
        for (var k = 0; k < r; k++) {
          w.addRect(Rect.fromLTRB(-9, p.boden[k] - 58 * m, p.g.width + 9, k + 1 < p.reihen ? p.boden[k + 1] - 40 * m : p.g.height));
        }
        w.addRect(p.rueck(bis) ? Rect.fromLTRB(x, zeile, p.g.width + 9, p.boden[r] - 4 * m) : Rect.fromLTRB(-9, zeile, x, p.boden[r] - 4 * m));
        c.clipPath(w);
      }
      Kettenbild.maleKabel(c, kabel, m);
      c.restore();
      for (final (platz, i) in sicht.indexed) {
        final g = spiel.glieder[i];
        if (g.gruppe) continue;
        Kettenbild.finger(c, p.platz(platz) - Offset(0, (hand[platz] + _buckel(platz, welle)) * m), m, z._looks[g.id]!.skin, ((fest[platz] - 0.7) / 0.3).clamp(0.0, 1.0));
      }
    }
  }

  /// Wie hoch der Ruck den an [platz] gerade hebt.
  static double _buckel(int platz, double welle) => welle < -1 ? 0 : 3.4 * math.exp(-math.pow((platz - welle) * 1.1, 2));

  void _grube(Canvas c, Kettenplan p, List<int> folge, double t) {
    final spiel = z._spiel, dunkel = z._dunkel, k = z._schattenMass, sicht = spiel.sicht;
    if (dunkel > 0.01) {
      c.drawRect(Offset.zero & z.flaeche, Paint()..color = Color.fromRGBO(10, 6, 4, 0.34 * dunkel));
      // Der Schein einer Kerze, die jemand unten hält.
      final flackert = ruhig ? 1.0 : 1 + 0.03 * math.sin(t * 11) + 0.02 * math.sin(t * 17.3);
      for (final b in p.boden) {
        final o = Offset(p.g.width / 2, b - 20 * p.mass), r = p.g.width * 0.62 * flackert;
        c.drawCircle(o, r, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(o, r, [Color.fromRGBO(255, 176, 84, 0.3 * dunkel), const Color(0x00FFB054)]));
      }
      for (final (platz, i) in sicht.indexed) {
        final a = spiel.griff(platz) * dunkel;
        if (a <= 0.01) continue;
        final o = p.platz(platz) + Offset(ruhig ? 0 : math.sin(t * 2.3 + platz) * 0.12, -4.4 * p.mass), b = z._schattenBild(i);
        c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(o.dx - 40 * k, o.dy - 80 * k, 80 * k, 90 * k), Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, 0.78 * a));
      }
      if (spiel.geschafft) {
        // Hier war noch eine Hand, eine kleine.
        final a = ((spiel.vorbei - 0.6) / 0.8).clamp(0.0, 1.0), o = p.platz(0) + Offset(-27 * k, -20 * k);
        c.drawCircle(o, 7 * k, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(o, 7 * k, [Color.fromRGBO(255, 214, 140, a * (ruhig ? 0.6 : 0.5 + 0.2 * math.sin(t * 3))), const Color(0x00FFD68C)]));
      }
    }
    for (final i in folge) {
      final g = spiel.glieder[i], a = z._gang[i], m = z._figurMass, h = Kettenbild.hoehe(g.figur), liegt = Curves.easeInOut.transform(a.liegt), in_ = z._hand == i && z.gezogen;
      c
        ..save()
        ..translate(a.ort.dx, a.ort.dy + 0.4 - (in_ ? 2.4 : 0))
        ..scale(m);
      if (!in_) {
        c.drawOval(Rect.fromCenter(center: Offset(liegt * h * 0.4, 0.6), width: 17 + liegt * h * 0.8, height: 4.6), Paint()
          ..color = const Color(0x80140A04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
      }
      if (liegt > 0.01) {
        c
          ..translate(-h * 0.4 * liegt, -6.4 * liegt)
          ..rotate(math.pi / 2 * 0.98 * liegt)
          ..scale(1 - 0.22 * liegt * (h > 40 ? 1 : 0));
      } else {
        c.rotate(a.wackelt * 0.14 * math.sin(a.wackelt * 19) + (in_ ? -a.seite * a.tempo * 0.2 : 0));
      }
      Kettenbild.figur(c, g.figur);
      c.restore();
    }
  }

  /// Wer noch nicht gefragt ist, hat drei Punkte über dem Kopf.
  void _blase(Canvas c, Kettenplan p, int i, double t) {
    final spiel = z._spiel, g = spiel.glieder[i], a = z._gang[i], m = p.mass;
    if (spiel.gefragt.contains(i) || spiel.geschafft || spiel.hebt || z._hand == i && z.gezogen) return;
    // Neben dem Kopf, damit sie nicht auf den Schildern der Reihe darüber liegt.
    final ecke = z._schacht ? Offset(7, -(a.liegt > 0.5 ? 12.0 : Kettenbild.hoehe(g.figur) - 2)) * z._figurMass : Offset(13, g.gruppe ? -50 : -56 * _hoch(g)) * m;
    final k = math.max(m, 0.4) * 0.92, frei = a.ort + ecke, o = Offset(math.min(frei.dx, p.g.width - 6 * k), frei.dy - (ruhig ? 0 : 0.35 * math.sin(t * 2.4 + i)));
    final w = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o - Offset(0, 3.4 * k), width: 11 * k, height: 6.4 * k), Radius.circular(3 * k)))
      ..addPolygon([o + Offset(-2.8 * k, -0.8 * k), o + Offset(0.4 * k, -0.6 * k), o + Offset(-3.6 * k, 1.8 * k)], true);
    c
      ..drawPath(w.shift(const Offset(0.15, 0.35)), Paint()..color = const Color(0x66000000))
      ..drawPath(w, Paint()..color = const Color(0xFFFDF8EA));
    for (var n = 0; n < 3; n++) {
      final auf = ruhig ? 0.0 : math.max(0.0, math.sin(t * 4 - n * 0.8 + i)) * 0.7 * k;
      c.drawCircle(o + Offset((n - 1) * 2.8 * k, -3.4 * k - auf), 0.82 * k, Paint()..color = const Color(0xFF3A2E26));
    }
  }

  double _hoch(Kettenglied g) => switch (z._looks[g.id]?.build) { 'tall' => 1.12, 'small' => 0.88, 'child' => 0.7, _ => 1.0 };

  void _schild(Canvas c, Kettenplan p, int platz, int i, double t) {
    final spiel = z._spiel, o = p.platz(platz), haelt = platz < spiel.fest, da = z._gang[i].ort;
    c
      ..drawCircle(o + const Offset(0.1, 2.5), 1.62, Paint()..color = const Color(0x88000000))
      ..drawCircle(o + const Offset(0, 2.2), 1.6, Paint()..color = haelt ? const Color(0xFFE9B94A) : const Color(0xFF3A2C22))
      ..drawCircle(
        o + const Offset(0, 2.2),
        1.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.26
          ..color = const Color(0xFFE9C77C),
      );
    Kettenbild.text(c, '${platz + 1}', o + const Offset(0, 2.25), 1.9, haelt ? const Color(0xFF2A1C10) : const Color(0xFFFBE8BE), breite: 2.4);
    // Der Name geht mit.
    final b = p.weit - 1, n = Offset(da.dx, da.dy + p.name), r = RRect.fromRectAndRadius(Rect.fromCenter(center: n, width: b, height: 2.9), const Radius.circular(0.7));
    c
      ..drawRRect(r, Paint()..color = spiel.gezeigt == i ? const Color(0xFFFFD37A) : const Color(0xE6F6EEDC))
      ..drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.16
          ..color = const Color(0x88402C1C),
      );
    Kettenbild.text(c, spiel.glieder[i].name, n, 2, const Color(0xFF2A1E16), breite: b - 0.8);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
