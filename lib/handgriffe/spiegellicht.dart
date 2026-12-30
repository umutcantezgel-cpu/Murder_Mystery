import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/spiegelsaal.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'spiegellicht_spiel.dart';
import 'zustand.dart';

/// Das Licht einer einzigen Kerze über drehbare Spiegel durch einen dunklen Saal lenken ([SpiegellichtSpiel]).
class Spiegellicht extends StatefulWidget {
  const Spiegellicht({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Spiegellicht> createState() => _SpiegellichtState();
}

class _SpiegellichtState extends HandgriffZustand<Spiegellicht> {
  late final spiel = SpiegellichtSpiel(widget.szene);
  late final String _wer = widget.szene.text('wer');
  ui.Image? _raum;
  Size? _groesse;
  double _dichte = 1;
  Offset _zeiger = Offset.zero;
  late Saalplan plan;
  Rect frei = Rect.zero;
  final _bilder = <String, ui.Image>{};
  final _schrift = <String, TextPainter>{};

  /// Die Winkel im Bild, hinter denen die Spiegel noch herdrehen, und wie hell jeder ist.
  late final winkel = [for (final _ in spiel.spiegel) 0.0], hell = [for (final _ in spiel.spiegel) 0.0], wand = [for (final _ in spiel.wand) 0.0];

  /// Dieser Wandspiegel kommt gerade groß nach vorn.
  int? gross;
  double _grossSeit = 0, vorn = 0;
  int? _hand;
  double seitEnde = 0;
  int _toene = 0;
  bool _ende = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final a = widget.szene.text('anfang');
      if (a.isNotEmpty) melde(a, wer: _wer.isEmpty ? null : _wer);
      lebe();
    });
  }

  @override
  void dispose() {
    _raum?.dispose();
    for (final b in _bilder.values) {
      b.dispose();
    }
    for (final t in _schrift.values) {
      t.dispose();
    }
    spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    this.frei = frei;
    _dichte = math.min(dichte, 2.0);
    final kipp = flaeche.height > flaeche.width * 0.9, b = kipp ? spiel.tief : spiel.breit, t = kipp ? spiel.breit : spiel.tief;
    // Die Rückwand ragt ein Stück über die oberste Reihe.
    const flach = 0.9;
    // Die Wand vorn (gekippt: rechts) ist leer, von ihr reicht ein Streifen.
    final spalten = kipp ? b - 0.6 : b.toDouble(), reihen = kipp ? t.toDouble() : t - 0.6;
    final breit = kipp ? flaeche.width : flaeche.width - 6, unten = kipp ? frei.bottom : flaeche.height;
    final w = math.min(breit / spalten, (unten - frei.top) / (reihen * flach + 0.7)), h = w * flach;
    plan = Saalplan(kipp: kipp, b: b, t: t, w: w, h: h, o: Offset((flaeche.width - spalten * w) / 2 + w / 2, frei.top + (unten - frei.top - reihen * h + 0.65 * w) / 2 + h / 2));
    for (final (i, s) in spiel.spiegel.indexed) {
      winkel[i] = plan.lage(s.lage) * math.pi / 4;
    }
    _zeiger = plan.ort(spiel.kerze.$1.toDouble(), spiel.kerze.$2.toDouble());
    for (final x in [..._bilder.values]) {
      x.dispose();
    }
    _bilder.clear();
    for (final x in _schrift.values) {
      x.dispose();
    }
    _schrift.clear();
    _raum?.dispose();
    _raum = rastere(pixel * _dichte, (c) {
      c.scale(einheit * _dichte);
      Spiegelsaal.raum(c, flaeche, spiel, plan);
    });
  }

  static const _form = 1.28;

  /// Das Glas eines Wandspiegels an seinem Platz, und groß vorn.
  Rect platz(int i) {
    final x = spiel.wand[i], o = plan.ort(x.x.toDouble(), x.y.toDouble()), oben = plan.kipp ? x.x == 0 : x.y == 0, w = plan.w * (oben ? 0.66 : 0.6);
    return Rect.fromCenter(center: o - Offset(0, oben ? 0.2 * plan.w : 0.06 * plan.w), width: w, height: w * _form);
  }

  Rect grossPlatz(int i) {
    final o = platz(i).center, h = math.min((frei.height) * 0.62, flaeche.width * 0.62 * _form), w = h / _form, rx = w * 0.62, ry = h * 0.62;
    final innen = Rect.fromLTRB(math.min(rx, flaeche.width / 2), math.min(frei.top + ry, frei.center.dy), math.max(flaeche.width - rx, flaeche.width / 2), math.max(flaeche.height - ry - 1, frei.center.dy));
    return Rect.fromCenter(center: Offset(o.dx.clamp(innen.left, innen.right), o.dy.clamp(innen.top, innen.bottom)), width: w, height: h);
  }

  /// Das Bild im Glas. Wer die Maske nicht abnimmt, wird jedes Mal neu gezeichnet, sonst könnte er nicht nicken.
  ui.Image? bild(int i, {bool klein = false}) {
    final x = spiel.wand[i];
    if (x.wer.isEmpty && x.was.isEmpty) return null;
    return _bilder.putIfAbsent('$i', () {
      final h = math.min(560.0, grossPlatz(i).height * einheit * _dichte), g = Size(h / _form, h);
      if (x.was == 'neunter') return rastere(g, (c) => Spiegelsaal.neunte(c, g, null));
      if (x.was.isNotEmpty) return rastere(g, (c) => Spiegelsaal.ding(c, g, x.was));
      final look = widget.leute?.call(x.wer)?.look ?? LookDef(hair: '#${x.haar}', skin: '#${x.haut}', gender: i.isEven ? 'w' : 'm');
      return rastere(g, (c) {
        final k = g.width * 1.16;
        c.translate((g.width - k) / 2, g.height - k);
        PortraitPainter(look: look, background: false, fein: true, stimmung: PortraitStimmung.freundlich).paint(c, Size(k, k));
      });
    });
  }

  TextPainter satz(String t, double gross, Color f) => _schrift.putIfAbsent('$t|$gross|${f.toARGB32()}', () => TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: gross, height: 1, color: f)), textDirection: TextDirection.ltr, maxLines: 1)..layout());

  int? spiegelBei(Offset p) {
    int? best;
    var weit = math.max(0.62 * plan.w, 22 / einheit);
    for (final (i, s) in spiel.spiegel.indexed) {
      final o = plan.ort(s.x.toDouble(), s.y.toDouble()), d = math.min((p - o).distance, (p - o + Offset(0, 0.5 * plan.w)).distance);
      if (d < weit) (best, weit) = (i, d);
    }
    return best;
  }

  @override
  Object? dingBei(Offset p) => spiel.fertig ? null : spiegelBei(p);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _hand = spiel.fertig ? null : spiegelBei(p);
    lebe();
  }

  /// Wer zieht, dreht den Spiegel dorthin, wo der Finger ist.
  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gezogen || !gedrueckt) return;
    if (_hand case final i?) {
      final s = spiel.spiegel[i], d = p - plan.ort(s.x.toDouble(), s.y.toDouble()) + Offset(0, 0.4 * plan.w);
      if (d.distance < 0.35 * plan.w || s.fest) return;
      final l = (math.atan2(-d.dy, d.dx) / (math.pi / 4)).round() % 4;
      if (spiel.stelle(i, plan.lage(l))) lebe();
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final i = _hand;
    _hand = null;
    if (i != null && kurz) spiel.drehe(i, plan.kipp ? -1 : 1);
    // Ein Tipp daneben schickt den großen Spiegel wieder an die Wand.
    if (i == null && kurz && !spiel.fertig) gross = null;
    lebe();
  }

  @override
  void verwerfe() => _hand = null;

  void _rad(double weiter) {
    if (spiegelBei(_zeiger) case final i? when !spiel.fertig) {
      spiel.drehe(i, (weiter > 0) == plan.kipp ? 1 : -1);
      lebe();
    }
  }

  @override
  bool schritt(double dt) {
    final klang = Klang.instanz;
    for (final was in spiel.schritt(dt)) {
      switch (was) {
        case Lichtding.dreht:
          klang.spiele('hand_uhrdeckel', laut: 0.35, tonhoehe: 1.3);
          Haptics.selection();
          _toene = 0;
          // Wer weiterdreht, will den Saal sehen.
          gross = null;
        case Lichtding.sitzt:
          klang.spiele('riegel', laut: 0.4);
          Haptics.light();
          melde(L.of(context).handgriff_spiegellicht_fest);
        case Lichtding.trifft || Lichtding.gefunden:
          final w = spiel.trifft!, neu = was == Lichtding.gefunden;
          gross = spiel.wand.indexOf(w);
          _grossSeit = zeit.value;
          if (neu) {
            if (!w.ziel) klang.spiele('regung_glas', laut: 0.4);
            Haptics.medium();
            zeigeEffekt(platz(gross!).center, funkeln: true);
            if (w.text.isNotEmpty) melde(w.text, wer: w.sagt.isEmpty ? null : w.sagt);
            setState(() {});
          }
        case Lichtding.geschafft:
          klang.spiele('erfolg', laut: 0.45);
          Haptics.heavy();
          setState(() {});
      }
    }
    // Jeder Spiegel auf dem Weg klingt, wenn das Licht ihn erreicht.
    var ab = 0.0, n = 0;
    for (final s in spiel.weg.take(math.max(0, spiel.weg.length - 1))) {
      ab += (s.x2 - s.x1).abs() + (s.y2 - s.y1).abs();
      if (ab > spiel.laenge) break;
      if (++n > _toene) {
        _toene = n;
        if (zeit.value > 0.4) klang.taste(const [72, 76, 79, 81, 84, 88, 91, 93, 96][(n - 1) % 9], art: 'spieluhr', laut: 0.12);
      }
    }
    for (final (i, s) in spiel.spiegel.indexed) {
      final ziel = plan.lage(s.lage) * math.pi / 4;
      // Eine halbe Umdrehung sieht gleich aus, also immer auf dem kürzeren Weg.
      var weg = (ziel - winkel[i]) % math.pi;
      if (weg > math.pi / 2) weg -= math.pi;
      winkel[i] += weg * math.min(1, dt * 16);
      hell[i] += ((spiel.beruehrt.contains(i) && _erreicht(s) ? 1 : 0) - hell[i]) * math.min(1, dt * 12);
    }
    for (final (i, w) in spiel.wand.indexed) {
      wand[i] += ((spiel.trifft == w && spiel.laenge >= spiel.ganz ? 1 : 0) - wand[i]) * math.min(1, dt * 7);
    }
    if (spiel.fertig) seitEnde += dt;
    if (gross != null && !spiel.fertig && zeit.value - _grossSeit > 3.4) gross = null;
    vorn += ((gross == null ? 0 : 1) - vorn) * math.min(1, dt * (gross == null ? 9 : 6));
    if (gross == null && vorn < 0.01) vorn = 0;
    if (gross != null) _zuletzt = gross!;
    return true;
  }

  int _zuletzt = 0;

  /// Das Licht ist schon bis zu diesem Spiegel gelaufen.
  bool _erreicht(Stehspiegel s) {
    var ab = 0.0;
    for (final x in spiel.weg) {
      final lang = (x.x2 - x.x1).abs() + (x.y2 - x.y1).abs(), hin = (s.x - x.x1).abs() + (s.y - x.y1).abs();
      final auf = x.x1 == x.x2 ? s.x == x.x1 && (s.y - x.y1) * (s.y - x.y2) <= 0.01 : s.y == x.y1 && (s.x - x.x1) * (s.x - x.x2) <= 0.01;
      if (auf) return ab + hin <= spiel.laenge + 0.01;
      ab += lang;
    }
    return false;
  }

  void _tipp() {
    final vorher = spiel.glimmt;
    spiel.tipp();
    melde(spiel.glimmt == null && vorher != null ? L.of(context).handgriff_spiegellicht_gedreht : L.of(context).handgriff_spiegellicht_falsch);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MediaQuery.sizeOf(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: '${spiel.gesehen.length}/${spiel.wand.length}',
      onZurueck: widget.onZurueck,
      onTipp: spiel.fertig ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: s.height > s.width * 0.9 ? null : 0.8,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('spiegellicht-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('spiegellicht-flaeche'), cursor: SystemMouseCursors.click, onRad: _rad, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _SpiegellichtState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z.spiel, t = z.zeit.value, b = z._raum!, p = z.plan;
    c
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    for (var i = 0; i < s.wand.length; i++) {
      _wandspiegel(c, i, z.platz(i), klein: true);
    }
    final reihe = [for (var i = 0; i < s.spiegel.length; i++) i]..sort((a, b) => _y(a).compareTo(_y(b)));
    final kerze = p.ort(s.kerze.$1.toDouble(), s.kerze.$2.toDouble()), r = p.kipp ? Offset(s.richtung.$2.toDouble(), s.richtung.$1.toDouble()) : Offset(s.richtung.$1.toDouble(), s.richtung.$2.toDouble());
    var kerzeDa = false;
    for (final i in reihe) {
      final x = s.spiegel[i], o = p.ort(x.x.toDouble(), x.y.toDouble());
      if (!kerzeDa && o.dy > kerze.dy) {
        kerzeDa = true;
        Spiegelsaal.kerze(c, kerze, p.w, p.h, r, t);
      }
      Spiegelsaal.stehspiegel(c, o, p.w, p.h, z.winkel[i], an: z.hell[i], glimmt: s.glimmt == i ? 0.65 + 0.35 * math.sin(t * 6) : 0, fest: x.fest, gewaehlt: z._hand == i);
    }
    if (!kerzeDa) Spiegelsaal.kerze(c, kerze, p.w, p.h, r, t);
    Spiegelsaal.strahl(c, s, p, t);
    if (z.vorn > 0) {
      final i = z.gross ?? z._zuletzt, f = Curves.easeInOut.transform(z.vorn.clamp(0.0, 1.0)), q = Rect.lerp(z.platz(i), z.grossPlatz(i), f)!;
      c.drawRect(Offset.zero & z.flaeche, Paint()..color = Color.fromRGBO(6, 4, 10, 0.42 * f));
      _wandspiegel(c, i, q, an: math.max(f, z.wand[i]));
      final name = s.wand[i].name;
      if (name.isNotEmpty && f > 0.5) {
        final x = z.satz(name, 3.4, Color.fromRGBO(255, 232, 190, 1)), m = Offset(q.center.dx, q.bottom + q.width * 0.02), schild = RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: x.width + 4, height: 5.6), const Radius.circular(1));
        c
          ..drawRRect(schild, Paint()..color = const Color(0xFF3A2414))
          ..drawRRect(schild, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xFFD9A93C));
        x.paint(c, m - Offset(x.width / 2, x.height / 2));
      }
    }
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  double _y(int i) => z.plan.ort(z.spiel.spiegel[i].x.toDouble(), z.spiel.spiegel[i].y.toDouble()).dy;

  void _wandspiegel(Canvas c, int i, Rect q, {bool klein = false, double? an}) {
    final s = z.spiel, x = s.wand[i], hell = an ?? z.wand[i], bekannt = s.gesehen.contains(x.id);
    // Wer nur kurz da war, ist es am Ende nicht mehr.
    final weg = x.ziel && z.widget.szene.ja('verschwindet') ? 1 - ((z.seitEnde - 3.4) / 0.5).clamp(0.0, 1.0) : 1.0;
    Spiegelsaal.wandspiegel(c, q, hell, bild: bekannt ? z.bild(i) : null, da: (bekannt ? (klein ? math.max(0.75, hell) : 1.0) : 0.0) * weg);
    if (x.was == 'neunter' && bekannt && !klein && weg > 0) {
      // Er nickt wie ein Gastgeber.
      final u = z.seitEnde - 1.1;
      if (u > 0 && u < 2.4) {
        c
          ..save()
          ..clipRRect(RRect.fromRectAndCorners(q, topLeft: Radius.elliptical(q.width / 2, q.width * 0.42), topRight: Radius.elliptical(q.width / 2, q.width * 0.42)))
          ..drawRect(q, Paint()..shader = ui.Gradient.radial(q.center - Offset(0, q.height * 0.1), q.height * 0.7, const [Color(0xFFB07A40), Color(0xFF3A2416)]))
          ..translate(q.left, q.top);
        Spiegelsaal.neunte(c, q.size, 0.82 * math.pow(math.sin(math.pi * math.min(1, u / 1.9)), 0.8).toDouble());
        c.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
