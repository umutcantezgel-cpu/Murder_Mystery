import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bemerkungen.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'nahaufnahme_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Stelle aus der Nähe absuchen: Dinge wegschieben, mit der Lupe suchen,
/// schräg anleuchten, unter UV-Licht halten, Staub wegpinseln. Jeder Fund wird
/// groß gezeigt und gesichert.
class Nahaufnahme extends StatefulWidget {
  const Nahaufnahme({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Nahaufnahme> createState() => _NahaufnahmeState();
}

class _NahaufnahmeState extends HandgriffZustand<Nahaufnahme> {
  late final NahaufnahmeSpiel _spiel = NahaufnahmeSpiel(widget.szene);
  _Bilder? _bilder;
  SuchDing? _fund;
  bool _ende = false;

  @override
  void dispose() {
    _bilder?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _spiel.zeiger;

  @override
  bool schritt(double dt) => _spiel.tippZiel != null;

  /// Lupe und Lichter stehen beim Finger etwas darüber, damit man sie sieht.
  Offset _versetzt(Offset p) {
    if (!finger) return p;
    return switch (_spiel.werkzeug) {
      Suchwerkzeug.lupe => p - const Offset(0, NahaufnahmeSpiel.lupenRadius * 1.1),
      Suchwerkzeug.uv || Suchwerkzeug.lampe => p - const Offset(0, 8),
      _ => p,
    };
  }

  /// Wo die Hand ansetzte, ohne etwas Loses zu greifen.
  Offset? _angesetzt;

  @override
  void druecke(Offset p) {
    final w = _spiel.werkzeug;
    _angesetzt = null;
    if (w == Suchwerkzeug.hand) {
      if (_spiel.druecke(p, rand: rand * 0.6)) {
        Haptics.selection();
        Klang.instanz.spiele('blatt', laut: 0.35);
      } else {
        _angesetzt = p;
      }
    } else if (w == Suchwerkzeug.pinsel) {
      _spiel.druecke(p);
      streicht();
    }
  }

  @override
  void bewege(Offset p) {
    if (gedrueckt && _spiel.werkzeug == Suchwerkzeug.pinsel) {
      _spiel.wische(p);
      streicht();
    } else {
      _spiel.bewege(_versetzt(p));
    }
  }

  @override
  Offset? raste(Offset p) => _spiel.werkzeug == Suchwerkzeug.pinsel ? null : _spiel.raste(p);

  @override
  bool get springt => false;

  @override
  Object? get getippt => _spiel.tippZiel?.ort;

  @override
  Object? dingBei(Offset p) => _spiel.werkzeug != Suchwerkzeug.pinsel && _spiel.greifbar(p, rand: rand) ? _spiel : null;

  @override
  void verwerfe() => _spiel.lasse();

  @override
  void lasse(Offset p, {required bool kurz}) {
    _spiel.lasse();
    if (kurz) {
      _tippe(p);
    } else if (_angesetzt case final von? when !(_spiel.dunkel && gezogen)) {
      // Im Dunkeln führt Ziehen nur die Lampe. Sonst gilt: Auch wer an einem Fund zieht oder ihn lange drückt, nimmt ihn auf. Was fest liegt, sagt es.
      _tippe(von);
    } else if (_spiel.werkzeug == Suchwerkzeug.lupe) {
      // Lupe über der Spur losgelassen: gefunden.
      for (final f in _spiel.funde) {
        if (!f.gefunden && f.sicht == Sicht.lupe && _spiel.sichtbar(f) && (f.ort - _spiel.zeiger).distance < NahaufnahmeSpiel.lupenRadius * 0.4) {
          _oeffne(f);
          break;
        }
      }
    }
  }

  /// Wie oft eine Art Ding schon angetippt wurde: Beim zweiten Mal klingt es anders.
  final Map<String, int> _angetippt = {};
  bool _geschoben = false;

  void _tippe(Offset p) {
    final r = _spiel.tippe(p, rand: rand);
    switch (r.folge) {
      case Tippfolge.fund:
        _oeffne(r.ding!);
      case Tippfolge.bemerkung:
        Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
        melde(r.ding!.text);
      case Tippfolge.ding:
        final d = r.ding!, l = L.of(context);
        Klang.instanz.spiele('tippen', varianten: 3, laut: 0.3);
        zeigeEffekt(p);
        // Was sich schieben lässt, sagt es beim ersten Mal.
        if (d.lose && !_geschoben) {
          _geschoben = true;
          return melde(l.handgriff_ding_lose);
        }
        melde(bemerkungZu(d.was, _angetippt.update(d.was, (n) => n + 1, ifAbsent: () => 0)) ?? l.handgriff_ding_nichts);
      case Tippfolge.nichts:
        zeigeEffekt(p);
    }
  }

  void _oeffne(SuchDing f) {
    Haptics.medium();
    Klang.instanz.spiele('erfolg', laut: 0.5);
    ruheTasten();
    melde(null);
    setState(() => _fund = f);
  }

  void _sichere() {
    final f = _fund!;
    Klang.instanz.spiele('stempel', laut: 0.6);
    _spiel.sichere(f);
    zeigeEffekt(f.ort, funkeln: true);
    // Kurze Szenen enden mit dem letzten Fund, ohne eigene Schlusskarte.
    if (_spiel.alles && widget.szene.ja('kurz')) return widget.onFertig(_spiel.ergebnis);
    setState(() {
      _fund = null;
      _ende = _spiel.alles;
    });
  }

  void _tipp() {
    final f = _spiel.tipp();
    if (f == null) return;
    lebe();
    final l = L.of(context);
    melde(
      _spiel.verdeckt(f)
          ? l.handgriff_tipp_unter
          : _spiel.begraben(f)
          ? l.handgriff_tipp_pinsel
          // Schon freigelegt oder beleuchtet: Dann fehlt nur noch der Tipp darauf.
          : _spiel.sichtbar(f)
          ? l.handgriff_tipp_offen
          : switch (f.sicht) {
              Sicht.offen => l.handgriff_tipp_offen,
              Sicht.lupe => l.handgriff_tipp_lupe,
              Sicht.lampe => l.handgriff_tipp_lampe,
              Sicht.uv => l.handgriff_tipp_uv,
              Sicht.pinsel => l.handgriff_tipp_pinsel,
            },
    );
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    _spiel.vermesse(flaeche, frei);
    if (_bilder?.groesse != pixel) {
      _bilder?.dispose();
      _bilder = _Bilder(_spiel, pixel, einheit, dichte);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fund = _fund;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: l.handgriff_stand(_spiel.geschafft, _spiel.anzahl),
      onZurueck: widget.onZurueck,
      onTipp: mitTipp(_tipp),
      meldung: meldung,
      onTaste: verarbeiteTaste,
      werkzeuge: _spiel.werkzeuge.length < 2
          ? const []
          : [
              for (final w in _spiel.werkzeuge)
                HandgriffWerkzeug(
                  switch (w) {
                    Suchwerkzeug.hand => l.handgriff_hand,
                    Suchwerkzeug.lupe => l.handgriff_lupe,
                    Suchwerkzeug.lampe => l.handgriff_lampe,
                    Suchwerkzeug.uv => l.handgriff_uv,
                    Suchwerkzeug.pinsel => l.handgriff_pinsel,
                  },
                  switch (w) {
                    Suchwerkzeug.hand => Icons.pan_tool_alt_outlined,
                    Suchwerkzeug.lupe => Icons.search_rounded,
                    Suchwerkzeug.lampe => Icons.flashlight_on_outlined,
                    Suchwerkzeug.uv => Icons.wb_iridescent_outlined,
                    Suchwerkzeug.pinsel => Icons.brush_outlined,
                  },
                  gewaehlt: _spiel.werkzeug == w,
                  onTap: () => setState(() => _spiel.waehle(w)),
                ),
            ],
      fertig: _spiel.genug && !_spiel.alles ? HandgriffFertig(l.handgriff_genug, () => widget.onFertig(_spiel.ergebnis), schluessel: const Key('nahaufnahme-fertig')) : null,
      auflage: fund != null
          ? HandgriffAuflage(
              key: ValueKey(fund.id),
              titel: fund.name,
              text: fund.text,
              bild: FundBild(fund.was, fund.samen, farbe: fund.farbe),
              knopf: l.handgriff_sichern,
              onKnopf: _sichere,
            )
          : _ende
          ? HandgriffAuflage(
              titel: l.handgriff_alles,
              text: widget.szene.text('ende'),
              bild: _Fundreihe([for (final f in _spiel.funde) f]),
              bildHoehe: 150,
              knopf: l.handgriff_weiter,
              onKnopf: () => widget.onFertig(_spiel.ergebnis),
            )
          : null,
      szene: spielflaeche(
        flaechenKey: const Key('nahaufnahme-flaeche'),
        cursor: switch (_spiel.werkzeug) {
          Suchwerkzeug.lupe || Suchwerkzeug.pinsel => SystemMouseCursors.none,
          _ => SystemMouseCursors.basic,
        },
        maler: () => _NahMaler(_spiel, _bilder!, einheit, zeit, effekte, tasten: zeigerSichtbar),
      ),
    );
  }
}

/// Alle gesicherten Spuren nebeneinander am Ende.
class _Fundreihe extends StatelessWidget {
  const _Fundreihe(this.funde);

  final List<SuchDing> funde;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [for (final f in funde) Flexible(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 130), child: FundBild(f.was, f.samen, farbe: f.farbe)))],
  );
}

/// Einmal gerasterte Bilder: der Grund samt Beiwerk, der Belag und jedes Ding.
class _Bilder {
  _Bilder(NahaufnahmeSpiel spiel, this.groesse, double u, double dichte) {
    // Etwas feiner als der Bildschirm, damit die Lupe scharf bleibt.
    massstab = math.min(math.min(dichte, 3) * 1.4, 2600 / groesse.longestSide);
    final samen = spiel.funde.isEmpty ? 1 : spiel.funde.first.samen;
    grund = _flaeche((c) {
      final g = Untergrund(c, spiel.flaeche, samen, farbe: _farbe(spiel.szene.text('grundfarbe')))..male(spiel.szene.text('grund', 'schreibtisch'));
      final rahmen = spiel.szene.text('rahmen');
      if (rahmen.isNotEmpty) g.fasse(rahmen);
      for (final d in [...spiel.beiwerk]..sort((a, b) => (a.bild.spur ? 0 : 1).compareTo(b.bild.spur ? 0 : 1))) {
        _setze(c, d, () => d.bild.male(Stift(c, d.samen, farbe: d.farbe)));
      }
    }, u);
    final belag = spiel.belag;
    if (belag != null) {
      this.belag = _flaeche((c) {
        if (belag == 'staub') {
          c.drawRect(Offset.zero & spiel.flaeche, Paint()..color = const Color(0xD9A89E90));
          final z = Stift(c, samen + 5);
          z.koernung(Path()..addRect(Offset.zero & spiel.flaeche), 9000, const Color(0x55FFFFFF), const Color(0x44503E2C), r: 0.12);
          for (var i = 0; i < 30; i++) {
            z.hauch(Offset(z.z.zwischen(0, spiel.flaeche.width), z.z.zwischen(0, spiel.flaeche.height)), z.z.zwischen(4, 14), i.isEven ? const Color(0x33E8DECC) : const Color(0x22504030));
          }
        } else {
          final g = Untergrund(c, spiel.flaeche, samen + 5);
          // Was in einer Kiste liegt, bedeckt ihre Wände nicht.
          final rahmen = spiel.szene.text('rahmen'), inKiste = rahmen.isNotEmpty && rahmen != 'grube';
          if (inKiste) c.clipPath(g.oeffnung(rahmen));
          g.male(belag);
          if (inKiste) g.wandschatten(rahmen);
        }
      }, u);
    }
    for (final d in [...spiel.funde, ...spiel.decken]) {
      dinge[d] = _ding(d, u);
    }
  }

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;

  /// Luft um ein Ding herum für seinen Schatten, in Einheiten vor der Vergrößerung.
  static const luft = 2.4;

  final Size groesse;
  late final double massstab;
  late final ui.Image grund;
  ui.Image? belag;
  final Map<SuchDing, ui.Image> dinge = {};

  void _setze(Canvas c, SuchDing d, VoidCallback male) {
    c
      ..save()
      ..translate(d.ort.dx, d.ort.dy)
      ..rotate(d.dreh)
      ..scale(d.gross);
    male();
    c.restore();
  }

  ui.Image _flaeche(void Function(Canvas c) male, double u) {
    final r = ui.PictureRecorder(), c = Canvas(r)..scale(u * massstab);
    male(c);
    final p = r.endRecording();
    final b = p.toImageSync((groesse.width * massstab).ceil(), (groesse.height * massstab).ceil());
    p.dispose();
    return b;
  }

  ui.Image _ding(SuchDing d, double u) {
    final f = d.bild, k = u * massstab * d.gross;
    final b = (f.breite + luft * 2) * k, h = (f.hoehe + luft * 2) * k;
    final r = ui.PictureRecorder(), c = Canvas(r)
      ..translate(b / 2, h / 2)
      ..scale(k);
    f.male(Stift(c, d.samen, farbe: d.farbe));
    final p = r.endRecording(), bild = p.toImageSync(math.max(1, b.ceil()), math.max(1, h.ceil()));
    p.dispose();
    return bild;
  }

  void dispose() {
    grund.dispose();
    belag?.dispose();
    for (final b in dinge.values) {
      b.dispose();
    }
  }
}

class _NahMaler extends CustomPainter {
  _NahMaler(this.spiel, this.bilder, this.u, this.zeit, this.effekte, {required this.tasten}) : super(repaint: Listenable.merge([spiel, zeit]));

  final NahaufnahmeSpiel spiel;
  final _Bilder bilder;
  final double u;
  final ValueNotifier<double> zeit;
  final List<HandgriffEffekt> effekte;

  /// Der Zeiger wird mit Tasten gelenkt und muss sichtbar sein.
  final bool tasten;

  static final _filter = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(u);
    _welt(canvas, lupe: false);
    if (spiel.werkzeug == Suchwerkzeug.lupe) _lupe(canvas);
    if (spiel.werkzeug == Suchwerkzeug.pinsel) _pinsel(canvas);
    _marken(canvas);
    if (tasten && spiel.werkzeug != Suchwerkzeug.lupe) maleZeiger(canvas, spiel.zeiger, an: spiel.werkzeug != Suchwerkzeug.pinsel && spiel.greifbar(spiel.zeiger, rand: 22 / u));
    canvas.restore();
  }

  void _bild(Canvas c, ui.Image b, Rect ziel, [Paint? p]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), ziel, p ?? _filter);

  void _ding(Canvas c, SuchDing d, {Paint? p, double hoch = 0}) {
    final f = d.bild;
    c
      ..save()
      ..translate(d.ort.dx, d.ort.dy)
      ..rotate(d.dreh)
      ..scale(d.gross * (1 + hoch));
    _bild(c, bilder.dinge[d]!, Rect.fromCenter(center: Offset.zero, width: f.breite + _Bilder.luft * 2, height: f.hoehe + _Bilder.luft * 2), p);
    c.restore();
  }

  void _welt(Canvas c, {required bool lupe}) {
    final alles = Offset.zero & spiel.flaeche, w = spiel.werkzeug;
    _bild(c, bilder.grund, alles);
    // Zuerst, was unter Staub und Sand liegt, dann der Belag, dann alles, was darauf liegt.
    if (bilder.belag != null) {
      _funde(c, lupe: lupe, unter: true);
      _belag(c, alles);
    }
    _funde(c, lupe: lupe, unter: false);
    for (final d in spiel.decken) {
      final oben = spiel.gegriffen == d;
      if (oben) {
        // Angehoben: der Schatten rückt ab.
        c
          ..save()
          ..translate(1.1, 1.7);
        _ding(c, d, p: Paint()..filterQuality = FilterQuality.low..colorFilter = const ColorFilter.mode(Color(0x66060403), BlendMode.srcIn), hoch: 0.03);
        c.restore();
      }
      _ding(c, d, hoch: oben ? 0.03 : 0);
    }
    if (w == Suchwerkzeug.uv) {
      _uv(c, alles);
    } else if (spiel.dunkel || w == Suchwerkzeug.lampe) {
      _dunkel(c, alles);
    }
  }

  void _funde(Canvas c, {required bool lupe, required bool unter}) {
    for (final f in spiel.funde) {
      if (f.unter != unter || f.gefunden && !f.bild.spur) continue;
      switch (f.sicht) {
        case Sicht.offen || Sicht.pinsel:
          _ding(c, f);
        case Sicht.lupe:
          _ding(c, f, p: lupe ? null : (Paint()..filterQuality = FilterQuality.medium..color = const Color(0x8CFFFFFF)));
        case Sicht.lampe:
          _relief(c, f);
        case Sicht.uv:
          break;
      }
    }
  }

  /// Eine Vertiefung im Streiflicht: Licht auf der abgewandten Kante, Schatten auf der nahen.
  /// Was wirklich daliegt oder eigene Farbe hat, sieht im Licht aus wie es selbst.
  void _relief(Canvas c, SuchDing f) {
    if (spiel.dunkel && (!f.bild.spur || f.bild.eben)) return _ding(c, f);
    if (!spiel.dunkel && spiel.werkzeug != Suchwerkzeug.lampe) return;
    final s = f.gefunden ? 0.7 : spiel.streiflicht(f);
    if (s <= 0) return;
    if (!f.bild.spur || f.bild.eben) return _ding(c, f, p: Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, s));
    final d = f.ort - spiel.lampe, r = d.distance < 0.1 ? const Offset(0, 1) : d / d.distance;
    void lage(Offset o, Color farbe) {
      c
        ..save()
        ..translate(o.dx, o.dy);
      _ding(c, f, p: Paint()..filterQuality = FilterQuality.medium..colorFilter = ColorFilter.mode(farbe, BlendMode.srcIn));
      c.restore();
    }

    lage(r * -0.34, Color.fromRGBO(6, 4, 2, 0.85 * s));
    lage(r * 0.34, Color.fromRGBO(255, 236, 200, 0.6 * s));
    lage(Offset.zero, Color.fromRGBO(40, 28, 18, 0.5 * s));
  }

  void _belag(Canvas c, Rect alles) {
    c.saveLayer(alles, Paint());
    _bild(c, bilder.belag!, alles);
    for (final (breit, staerke) in const [(1.08, 0.12), (1.0, 0.2), (0.92, 0.28), (0.84, 0.36), (0.76, 0.5), (0.66, 1.0)]) {
      final p = Paint()
        ..blendMode = BlendMode.dstOut
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = NahaufnahmeSpiel.pinselRadius * 2 * breit
        ..color = Color.fromRGBO(0, 0, 0, staerke);
      for (final s in spiel.striche) {
        if (s.length == 1) {
          c.drawPoints(ui.PointMode.points, s, p);
        } else {
          c.drawPath(Path()..addPolygon(s, false), p);
        }
      }
    }
    c.restore();
  }

  void _dunkel(Canvas c, Rect alles) {
    final m = spiel.lampe, r = NahaufnahmeSpiel.lichtRadius, tief = spiel.dunkel ? 0.95 : 0.62;
    final kreis = Rect.fromCircle(center: m, radius: r * 1.35);
    c.drawRect(
      alles,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0x00060509), Color.fromRGBO(6, 5, 9, tief * 0.12), Color.fromRGBO(6, 5, 9, tief * 0.72), Color.fromRGBO(6, 5, 9, tief)],
          stops: const [0, 0.5, 0.82, 1],
        ).createShader(kreis),
    );
    c.drawRect(kreis, Paint()..blendMode = BlendMode.softLight..shader = const RadialGradient(colors: [Color(0xAAFFE9B8), Color(0x44FFD890), Color(0x00FFD890)], stops: [0, 0.5, 1]).createShader(kreis));
  }

  void _uv(Canvas c, Rect alles) {
    final m = spiel.zeiger, r = NahaufnahmeSpiel.lichtRadius, kreis = Rect.fromCircle(center: m, radius: r);
    // Außen fast schwarz, innen violett überstrahlt.
    c.drawRect(alles, Paint()..blendMode = BlendMode.multiply..shader = const RadialGradient(colors: [Color(0xFF8F6CFF), Color(0xFF5A38C8), Color(0xFF140C30)], stops: [0, 0.62, 1]).createShader(kreis));
    c.drawRect(kreis, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x663A18C8), Color(0x44280E90), Color(0x00180850)], stops: [0, 0.6, 1]).createShader(kreis));
    final leuchtend = [for (final f in spiel.funde) if (f.sicht == Sicht.uv && !spiel.verdeckt(f) && (f.ort - m).distance < r + 12) f];
    if (leuchtend.isEmpty) return;
    c.saveLayer(kreis, Paint()..blendMode = BlendMode.plus);
    for (final f in leuchtend) {
      _ding(c, f, p: Paint()..filterQuality = FilterQuality.medium..colorFilter = const ColorFilter.mode(Color(0xFF5CF2FF), BlendMode.srcIn)..imageFilter = ui.ImageFilter.blur(sigmaX: 0.5 * u, sigmaY: 0.5 * u));
      _ding(c, f, p: Paint()..filterQuality = FilterQuality.medium..colorFilter = const ColorFilter.mode(Color(0xFFB8FBFF), BlendMode.srcIn));
    }
    c.drawRect(kreis, Paint()..blendMode = BlendMode.dstIn..shader = const RadialGradient(colors: [Color(0xFFFFFFFF), Color(0xD9FFFFFF), Color(0x00FFFFFF)], stops: [0, 0.6, 1]).createShader(kreis));
    c.restore();
  }

  void _lupe(Canvas c) {
    const r = NahaufnahmeSpiel.lupenRadius, zoom = 2.3;
    final m = spiel.zeiger, kreis = kreisPfad(m, r);
    c.drawPath(kreis.shift(const Offset(1.2, 2)), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
    // Griff nach rechts unten.
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(math.pi / 3.4);
    final s = Stift(c, 1);
    s.koerper(eckPfad(const Offset(r + 9, 0), 14, 2.6, 1.2), const Color(0xFF3A2418), h: 0.8, glanz: 0.35);
    s.metall(eckPfad(const Offset(r + 1.8, 0), 3, 2, 0.3), const Color(0xFFC79A3F), h: 0.5);
    c
      ..restore()
      ..save()
      ..clipPath(kreis)
      ..translate(m.dx, m.dy)
      ..scale(zoom)
      ..translate(-m.dx, -m.dy);
    _welt(c, lupe: true);
    c.restore();
    final feld = Rect.fromCircle(center: m, radius: r);
    c.drawPath(kreis, Paint()..shader = const RadialGradient(colors: [Color(0x00000000), Color(0x00000000), Color(0x66000000)], stops: [0, 0.78, 1]).createShader(feld));
    c.drawPath(kreis, Paint()..shader = const LinearGradient(begin: Alignment(-0.9, -1), end: Alignment(0.1, 0.2), colors: [Color(0x55FFFFFF), Color(0x00FFFFFF)]).createShader(feld));
    final ring = Path()..fillType = PathFillType.evenOdd..addOval(feld.inflate(0.9))..addOval(feld.deflate(0.1));
    Stift(c, 1).metall(ring, const Color(0xFFC79A3F), h: 0);
  }

  void _pinsel(Canvas c) {
    c
      ..save()
      ..translate(spiel.zeiger.dx, spiel.zeiger.dy)
      ..rotate(-2.2)
      ..scale(2.1)
      ..translate(-6, 0);
    fundstuecke['pinsel']!.male(Stift(c, 4));
    c.restore();
  }

  void _marken(Canvas c) {
    final t = zeit.value;
    for (final f in spiel.funde) {
      if (!f.gefunden) continue;
      _tafel(c, f.ort + (f.bild.spur ? Offset(f.halbeBreite * 0.7 + 1.5, 0) : Offset.zero), f.nummer);
    }
    final z = spiel.tippZiel;
    if (z != null) maleTippRing(c, z.ort, t);
    maleEffekte(c, effekte, t);
  }

  /// Gelbes Spurenschild mit seiner Nummer.
  void _tafel(Canvas c, Offset o, int n) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    final s = Stift(c, n);
    s.koerper(vieleck(const [Offset(-1.7, 1.5), Offset(-1.1, -1.9), Offset(1.1, -1.9), Offset(1.7, 1.5)]), const Color(0xFFF2C230), h: 0.7, glanz: 0.3);
    c.restore();
    final t = TextPainter(
      text: TextSpan(text: '$n', style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 2.5, fontWeight: FontWeight.w700, color: Color(0xFF1A1408))),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(c, o + Offset(-t.width / 2, -t.height / 2 - 0.1));
    t.dispose();
  }

  @override
  bool shouldRepaint(_NahMaler alt) => alt.bilder != bilder || alt.u != u || alt.tasten != tasten;
}
