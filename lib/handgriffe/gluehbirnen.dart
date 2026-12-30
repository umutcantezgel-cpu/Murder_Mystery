import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart' show LebendesPortrait, PortraitStimmung;
import 'bild/schminkspiegel.dart';
import 'bild/stift.dart' show rastere;
import 'gluehbirnen_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein Schminkspiegel mit vierundzwanzig Glühbirnen, darin jemand, dem es zu hell ist ([GluehbirnenSpiel]).
/// Man dreht eine Seite heraus, Birne für Birne, und das Licht geht auch im Gesicht zurück.
class Gluehbirnen extends StatefulWidget {
  const Gluehbirnen({super.key, required this.szene, this.wer, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;

  /// Wer vor dem Spiegel sitzt.
  final Sprecher? wer;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Gluehbirnen> createState() => _GluehbirnenState();
}

class _GluehbirnenState extends HandgriffZustand<Gluehbirnen> {
  late final _spiel = GluehbirnenSpiel(widget.szene);
  late Spiegelmass _mass = Spiegelmass(const Size(390, 844), EdgeInsets.zero);
  ui.Image? _zimmer;
  Size? _zimmerGroesse;

  /// Wohin die Augen im Spiegel gehen: zur Hand, solange sie dreht.
  final _schaut = ValueNotifier<Offset?>(null);

  Offset _zeiger = Offset.zero;
  int? _hand;
  bool _begonnen = false, _ende = false;
  double _viertel = 0;

  @override
  void dispose() {
    _zimmer?.dispose();
    _schaut.dispose();
    _spiel.dispose();
    super.dispose();
  }

  Offset? _getippt;

  @override
  Object? get getippt => _getippt;

  @override
  Object? dingBei(Offset p) => _birneBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    _mass = Spiegelmass(pixel, MediaQuery.paddingOf(context));
    if (_zeiger == Offset.zero) _zeiger = _mass.birne(_spiel.seite, 2) / einheit;
  }

  ui.Image _raum(Size s, Spiegelmass m) {
    if (_zimmerGroesse != s) {
      _zimmer?.dispose();
      _zimmerGroesse = s;
      final d = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
      _zimmer = rastere(s * d, (c) {
        c.scale(d);
        Schminkspiegel.zimmer(c, m);
      });
    }
    return _zimmer!;
  }

  /// Die nächste Birne unter [p], mit etwas Luft für den Finger.
  int? _birneBei(Offset p) {
    int? wahl;
    var nah = math.max(_mass.birnenradius * 2.1, 24.0);
    for (var i = 0; i < GluehbirnenSpiel.jeSeite; i++) {
      if (_spiel.birnen[i].draussen) continue;
      final d = (_mass.birne(_spiel.seite, i) - p * einheit).distance;
      if (d < nah) (nah, wahl) = (d, i);
    }
    return wahl;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _hand = _birneBei(p);
    _viertel = 0;
    if (_hand != null && !_begonnen) setState(() => _begonnen = true);
    _blicke();
    lebe();
  }

  void _blicke() {
    if (_hand == null) return _schaut.value = null;
    final d = (_mass.birne(_spiel.seite, _hand!) - _mass.gesicht) / (_mass.glas.shortestSide * 0.6);
    _schaut.value = Offset(d.dx.clamp(-1, 1), d.dy.clamp(-1, 1));
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    final i = _hand;
    if (!gedrueckt || i == null) return _spiel.beruehre();
    // Gedreht wird im Kreis um die Birne, egal wie weit außen der Finger läuft.
    final m = _mass.birne(_spiel.seite, i) / einheit, a = von - m, b = p - m;
    if (a.distance < 0.6 || b.distance < 0.6) return;
    var w = b.direction - a.direction;
    if (w > math.pi) w -= math.pi * 2;
    if (w < -math.pi) w += math.pi * 2;
    // Quer über die Mitte gerutscht ist nicht gedreht.
    if (w.abs() > 1.9) return;
    _drehe(i, w);
  }

  void _drehe(int i, double w) {
    final war = _spiel.drehe(i, w);
    if (war == true) return _heraus(i);
    if (war == false) {
      Klang.instanz.spiele('pech', laut: 0.3);
      return melde(L.of(context).handgriff_birne_falsch);
    }
    if (w < 0 && (_viertel -= w) > math.pi / 2) {
      _viertel = 0;
      Haptics.selection();
      Klang.instanz.spiele('hand_birnedreht', laut: 0.7, tonhoehe: 0.9 + 0.012 * i, streuung: 0.05, spuerbar: false);
    }
  }

  void _heraus(int i) {
    if (_hand == i) _hand = null;
    _schaut.value = null;
    Haptics.medium();
    Klang.instanz.spiele('hand_birneraus', laut: 0.8, tonhoehe: 0.94 + 0.01 * i);
    if (_spiel.alle) melde(null);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    // Mit Tasten dreht sie sich, solange man gedrückt hält.
    if (gedrueckt && zeigerSichtbar && _hand != null) _drehe(_hand!, -dt * 5.5);
    final heraus = <int>[], war = _spiel.fertig, lebt = _spiel.schritt(dt, heraus);
    heraus.forEach(_heraus);
    if (_spiel.fertig && !war) {
      ruheTasten();
      setState(() {});
    }
    return lebt || (gedrueckt && zeigerSichtbar && _hand != null);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final i = _hand;
    _hand = null;
    _schaut.value = null;
    if (kurz && i != null && !zeigerSichtbar) {
      _spiel.stosse(i);
      Klang.instanz.spiele('hand_birnedreht', laut: 0.6, spuerbar: false);
      lebe();
    }
  }

  @override
  void verwerfe() {
    _hand = null;
    _schaut.value = null;
  }

  void _tipp() {
    final i = _spiel.tipp();
    if (i == null) return;
    if (!_begonnen) setState(() => _begonnen = true);
    zeigeEffekt(_getippt = _mass.birne(_spiel.seite, i) / einheit, funkeln: true);
    melde(L.of(context).handgriff_birne_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  PortraitStimmung get _miene {
    PortraitStimmung? lies(String feld) => PortraitStimmung.values.where((m) => m.name == widget.szene[feld]).firstOrNull;
    return (_spiel.draussen > 3 ? lies('nachher') : null) ?? lies('miene') ?? PortraitStimmung.ruhig;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: l.handgriff_stand(_spiel.draussen, GluehbirnenSpiel.jeSeite),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.alle ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_birne_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('gluehbirnen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, m = Spiegelmass(s, MediaQuery.paddingOf(context));
          return Stack(
            fit: StackFit.expand,
            children: [
              RawImage(image: _raum(s, m), fit: BoxFit.fill),
              if (widget.wer case final w?)
                Positioned.fromRect(
                  rect: m.glas,
                  child: ExcludeSemantics(
                    child: ClipRect(
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        maxHeight: double.infinity,
                        alignment: Alignment.bottomCenter,
                        // Mit jeder Birne sinken die Schultern ein wenig.
                        child: AnimatedSlide(
                          duration: const Duration(milliseconds: 1400),
                          curve: Curves.easeInOut,
                          offset: Offset(0, 0.11 + 0.003 * (_spiel.draussen + _spiel.dunkel.length * GluehbirnenSpiel.jeSeite)),
                          child: LebendesPortrait(look: w.look, size: m.bueste, stimmung: _miene, schaut: _schaut),
                        ),
                      ),
                    ),
                  ),
                ),
              RepaintBoundary(
                child: spielflaeche(
                  flaechenKey: const Key('gluehbirnen-flaeche'),
                  cursor: _spiel.alle ? SystemMouseCursors.basic : SystemMouseCursors.grab,
                  maler: () => _Maler(this, tasten: zeigerSichtbar),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Auf hellem Lack und vor hellen Birnen muss der Ring dunkler sein als sonst.
const _glut = Color(0xFFD9480F);

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.tasten}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _GluehbirnenState z;
  final bool tasten;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, uhr = z.zeit.value;
    final lichter = <Birnenlicht>[
      for (final s in Spiegelseite.values)
        for (var i = 0; i < GluehbirnenSpiel.jeSeite; i++)
          if (s != spiel.seite)
            (ort: z._mass.birne(s, i), hell: spiel.dunkel.contains(s) ? 0 : 1, dreh: i * 0.9, raus: 0, da: !spiel.dunkel.contains(s), weg: 1)
          else
            _eigene(i, spiel.birnen[i], uhr),
    ];
    c
      ..save()
      ..clipRect(Offset.zero & size);
    Schminkspiegel.licht(c, size, z._mass, lichter);
    if (!spiel.alle) _ring(c, uhr);
    c.scale(z.einheit);
    maleEffekte(c, z.effekte, uhr);
    if (tasten) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  Birnenlicht _eigene(int i, Birne b, double uhr) {
    // Kurz vor dem Ende flackert sie, danach glüht der Faden noch einen Moment nach.
    final zuckt = math.sin(uhr * 31 + i * 5) + math.sin(uhr * 47.3 + i) > 0.7 ? 0.35 : 1.0;
    return (
      ort: z._mass.birne(z._spiel.seite, i),
      hell: b.draussen ? math.max(0, 0.5 - b.weg * 1.6) : (b.wackelt ? zuckt : 1),
      dreh: i * 0.9 - b.gedreht,
      raus: b.gedreht / GluehbirnenSpiel.gewinde,
      da: b.weg < 1,
      weg: b.weg,
    );
  }

  /// Wie weit die Birne unter der Hand schon ist, und am Anfang ein Pfeil, wohin man dreht.
  void _ring(Canvas c, double uhr) {
    final spiel = z._spiel, r = z._mass.birnenradius * 1.75;
    final i = z._hand ?? (z._begonnen ? null : 2);
    if (i == null) return;
    final m = z._mass.birne(spiel.seite, i), b = spiel.birnen[i], strich = r * 0.16;
    final linie = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = strich;
    c.drawCircle(m, r, linie..color = const Color(0x40241408));
    if (z._hand != null) {
      c.drawArc(Rect.fromCircle(center: m, radius: r), -math.pi / 2, -math.max(0.02, b.gedreht / GluehbirnenSpiel.gewinde) * math.pi * 2, false, linie..color = _glut);
      return;
    }
    const ende = -math.pi / 2 - 2.2;
    c.drawArc(Rect.fromCircle(center: m, radius: r), -math.pi / 2 + 0.6, ende - (-math.pi / 2 + 0.6), false, linie..color = _glut);
    final spitze = m + Offset.fromDirection(ende, r), hin = Offset.fromDirection(ende - math.pi / 2);
    final quer = Offset(-hin.dy, hin.dx) * strich * 2.1;
    c.drawPath(Path()..addPolygon([spitze + hin * strich * 3, spitze + quer, spitze - quer], true), Paint()..color = _glut);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
