import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../geraet/schwerkraft.dart';
import '../geraet/wach_bleiben.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'hut.dart' show Hutbericht;
import 'spiel.dart';
import 'stirn.dart';
import 'teile.dart';
import 'vorrat.dart';

enum _Lauf { anlegen, zaehlt, laeuft, aus }

/// Eine Runde: Begriff für Begriff groß auf dem Schirm, bis die Uhr klingelt.
///
/// Mit Lagesensor an der Stirn: Nicken heißt richtig, Kopf in den Nacken heißt weiter. Die Schrift dreht sich so, dass
/// sie für die anderen gerade steht, auch wenn die App selbst hochkant bleibt. Ohne Sensor mit Tasten oder Tippen.
class Stirnrunde extends StatefulWidget {
  const Stirnrunde({super.key, required this.fach, required this.stapel, required this.sekunden, this.auftrag, required this.onFertig}) : onHut = null;

  /// Zettel aus dem Hut: Was niemand errät, kommt später noch einmal hoch, und Schluss ist, wenn keiner mehr drin ist.
  const Stirnrunde.hut({super.key, required this.fach, required this.stapel, required this.sekunden, required this.onHut}) : auftrag = null, onFertig = null;
  final Fach fach;

  /// Nummern der Begriffe in der Reihenfolge, in der sie drankommen.
  final List<int> stapel;
  final int sekunden;
  final String? auftrag;
  final ValueChanged<List<Treffer>>? onFertig;
  final ValueChanged<Hutbericht>? onHut;

  @override
  State<Stirnrunde> createState() => StirnrundeState();
}

class StirnrundeState extends State<Stirnrunde> with WachBleiben {
  static const _takt = Duration(milliseconds: 200), _blitzdauer = Duration(milliseconds: 480);

  final _lage = Stirnlage();
  late final ValueNotifier<double> _rest = ValueNotifier(widget.sekunden.toDouble());
  StreamSubscription<Oben>? _abo;
  AppLifecycleListener? _leben;
  Timer? _frist, _ruhig, _zaehler, _uhr, _blitzt;

  _Lauf _lauf = _Lauf.anlegen;

  /// Der Sensor hat sich gemeldet, und niemand will lieber tippen.
  bool _kippt = false;
  bool _pause = false;
  int _drehung = 0, _bis = 3, _stelle = 0;

  /// Die letzte Entscheidung, solange sie groß zu sehen ist.
  bool? _blitz;
  final List<Treffer> treffer = [];

  late final List<int> _reihe = [...widget.stapel];

  /// Nur für den Hut: wie lange jeder Zettel schon oben war und seit wann der jetzige es ist.
  final Map<int, double> _dauer = {};
  late double _seit = widget.sekunden.toDouble();
  bool get _hut => widget.onHut != null;
  bool _leer = false;

  int get _richtige => treffer.where((t) => t.richtig).length;

  /// Nur für Tests: welche Nummer gerade zu sehen ist.
  int get begriff => _reihe[_stelle];

  @override
  void initState() {
    super.initState();
    _leben = AppLifecycleListener(onHide: _halt);
    _abo = Schwerkraft.strom.listen(_gemessen, onError: (Object _) => _ohneSensor(), onDone: _ohneSensor);
    _frist = Timer(const Duration(milliseconds: 1200), () {
      if (!_kippt) _ohneSensor();
    });
  }

  @override
  void dispose() {
    _leben?.dispose();
    unawaited(_abo?.cancel());
    for (final t in [_frist, _ruhig, _zaehler, _uhr, _blitzt]) {
      t?.cancel();
    }
    _rest.dispose();
    super.dispose();
  }

  void _gemessen(Oben oben) {
    if (!mounted) return;
    final wink = _lage.messung(oben);
    if (!_kippt || _drehung != _lage.drehung) {
      setState(() {
        _kippt = true;
        _drehung = _lage.drehung;
      });
    }
    if (_lauf == _Lauf.anlegen && !_pause) {
      if (!_lage.aufrecht) {
        _ruhig?.cancel();
        _ruhig = null;
      } else {
        _ruhig ??= Timer(const Duration(milliseconds: 900), _zaehle);
      }
    } else if (wink != null) {
      _entscheide(wink == Wink.richtig);
    }
  }

  /// Kein Sensor, keine Erlaubnis, oder jemand möchte lieber tippen.
  void _ohneSensor() {
    if (!mounted) return;
    unawaited(_abo?.cancel());
    _abo = null;
    _ruhig?.cancel();
    setState(() {
      _kippt = false;
      _drehung = 0;
    });
    if (_lauf == _Lauf.anlegen) _zaehle();
  }

  void _zaehle() {
    _ruhig = null;
    setState(() {
      _lauf = _Lauf.zaehlt;
      _bis = 3;
    });
    Klang.instanz.spiele('ticken', laut: 0.8);
    _zaehler?.cancel();
    _zaehler = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (_bis > 1) {
        Klang.instanz.spiele('ticken', laut: 0.8);
        Haptics.selection();
        return setState(() => _bis--);
      }
      t.cancel();
      Klang.instanz.spiele('klopfen', laut: 0.8);
      Haptics.medium();
      setState(() => _lauf = _Lauf.laeuft);
      _uhr = Timer.periodic(_takt, _tick);
    });
  }

  void _tick(Timer t) {
    final vorher = _rest.value.ceil();
    _rest.value = math.max(0, _rest.value - _takt.inMilliseconds / 1000);
    final jetzt = _rest.value.ceil();
    // So fein wie die Uhr zählt, bleibt am Ende kein Rest stehen.
    if (_rest.value < 0.001) return _ende();
    if (jetzt < vorher) Musikregie.instanz.spieldruck(jetzt > 30 ? 0.4 : 1 - 0.02 * jetzt);
    if (jetzt < vorher && jetzt <= 10) {
      Klang.instanz.spiele('ticken', laut: jetzt <= 3 ? 1 : 0.7);
      Haptics.selection();
    }
  }

  void _entscheide(bool richtig) {
    if (_lauf != _Lauf.laeuft || _pause || _blitz != null) return;
    treffer.add((nr: begriff, richtig: richtig));
    _stoppe();
    Klang.instanz.spiele(richtig ? 'gesucht_richtig' : 'gesucht_weiter');
    richtig ? Haptics.heavy() : Haptics.light();
    setState(() => _blitz = richtig);
    _blitzt = Timer(_blitzdauer, () {
      if (_lauf == _Lauf.aus) return;
      if (_hut) {
        final nr = _reihe.removeAt(0);
        if (!richtig) _reihe.add(nr);
        if (_reihe.isEmpty) {
          _leer = true;
          return _ende();
        }
        _seit = _rest.value;
        return setState(() => _blitz = null);
      }
      if (_stelle + 1 >= _reihe.length) return _ende();
      setState(() {
        _blitz = null;
        _stelle++;
      });
    });
  }

  void _ende() {
    _uhr?.cancel();
    _blitzt?.cancel();
    // Was gerade noch auf der Stirn stand, kommt mit auf die Liste: Vielleicht rief es jemand im letzten Augenblick.
    if (_blitz == null) {
      treffer.add((nr: begriff, richtig: false));
      _stoppe();
    }
    Klang.instanz.spiele(_leer ? 'bunt_tusch' : 'gesucht_aus');
    Haptics.heavy();
    setState(() {
      _lauf = _Lauf.aus;
      _blitz = null;
      _pause = false;
    });
    _blitzt = Timer(const Duration(milliseconds: 1600), _melde);
  }

  void _stoppe() {
    if (_hut) _dauer[begriff] = (_dauer[begriff] ?? 0) + math.max(0, _seit - _rest.value);
  }

  void _melde() => _hut ? widget.onHut!((treffer: treffer, rest: _leer ? _rest.value : 0, dauer: _dauer)) : widget.onFertig!(treffer);

  void _halt() {
    if (_pause || _lauf == _Lauf.aus) return;
    _uhr?.cancel();
    _zaehler?.cancel();
    _ruhig?.cancel();
    _ruhig = null;
    setState(() => _pause = true);
  }

  void _weiter() {
    setState(() {
      _pause = false;
      _lauf = _Lauf.anlegen;
    });
    if (!_kippt) _zaehle();
  }

  void _brichAb() {
    _blitzt?.cancel();
    _melde();
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || _lauf != _Lauf.laeuft || _pause) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
      _entscheide(true);
    } else if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      _entscheide(false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final farbe = fachbild(widget.fach.id).farbe;
    return SpielMusik(
      ort: gesuchtAnDerStirn,
      child: MZurueck(
        onZurueck: _halt,
        child: Focus(
          skipTraversal: true,
          autofocus: true,
          onKeyEvent: _taste,
          child: Scaffold(
            backgroundColor: Color.lerp(farbe, Colors.black, 0.35),
            body: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: 1.1, colors: [Color.lerp(farbe, Colors.white, 0.1)!, Color.lerp(farbe, Colors.black, 0.45)!]))),
                ),
                Positioned.fill(
                  child: SafeArea(
                    child: RotatedBox(
                      quarterTurns: _drehung,
                      child: Padding(padding: const EdgeInsets.all(14), child: _pause ? _pausiert(context) : _bild(context)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bild(BuildContext context) {
    final l = L.of(context);
    return switch (_lauf) {
      _Lauf.anlegen => _Ansage(
        titel: _kippt || anDieStirn ? l.gesucht_anlegen : l.gesucht_wegsehen,
        text: _kippt || anDieStirn ? l.gesucht_anlegen_text : null,
        unten: MKnopf(key: const ValueKey('gesucht-tippen'), text: l.gesucht_ohne, art: MKnopfArt.zweit, icon: Icons.touch_app_rounded, onPressed: _ohneSensor),
      ),
      _Lauf.zaehlt => _Ansage(titel: '$_bis', text: _kippt ? null : l.gesucht_wegsehen),
      _Lauf.laeuft => _laufend(context),
      _Lauf.aus => _Ansage(titel: _leer ? l.hut_leer : l.gesucht_zeitum, text: l.gesucht_treffer(_richtige)),
    };
  }

  Widget _laufend(BuildContext context) {
    final l = L.of(context), wort = widget.fach.begriffe[begriff], s = MSchrift.von(context);
    final klein = s.text.copyWith(fontSize: 17, height: 1.15, fontWeight: FontWeight.w700, color: const Color(0xFFFFF1D2));
    return Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF9FE08A), size: 28),
                        const SizedBox(width: 8),
                        Text('$_richtige', style: MRohSchrift.titel.copyWith(fontSize: 32)),
                      ],
                    ),
                  ),
                  Rundenuhr(rest: _rest, ganz: widget.sekunden),
                  Expanded(
                    child: Text(widget.auftrag ?? artname(l, widget.fach.art), textAlign: TextAlign.right, maxLines: 3, overflow: TextOverflow.ellipsis, style: klein.copyWith(fontSize: MRahmen.doppelseite(context) ? 23 : (widget.auftrag == null ? 17 : 15.5))),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Riesenwort(wort, key: const ValueKey('gesucht-wort'))),
              ),
            ),
            if (_kippt)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _pausenknopf(l),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: MKnopf(key: const ValueKey('gesucht-weiter'), text: l.gesucht_weiter, art: MKnopfArt.zweit, icon: Icons.redo_rounded, taste: '←', breit: true, gross: true, ganzeWorte: true, onPressed: () => _entscheide(false))),
                  _pausenknopf(l),
                  Expanded(child: MKnopf(key: const ValueKey('gesucht-richtig'), text: l.gesucht_richtig, icon: Icons.check_rounded, taste: '→', breit: true, gross: true, ganzeWorte: true, onPressed: () => _entscheide(true))),
                ],
              ),
          ],
        ),
        if (_blitz case final richtig?)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(color: richtig ? const Color(0xFF2E7D3C) : const Color(0xFFB4641A), borderRadius: BorderRadius.circular(18)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(richtig ? Icons.check_circle_rounded : Icons.redo_rounded, size: 88, color: const Color(0xFFFFF8E8)),
                    // Hochkant füllt das Wort nur die Breite: Zeichen und Wort sollen beieinander stehen.
                    Flexible(child: SizedBox(height: MediaQuery.sizeOf(context).aspectRatio < 1 ? 150 : null, child: Riesenwort(richtig ? l.gesucht_richtig : l.gesucht_weiter))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _pausenknopf(L l) => IconButton(
    key: const ValueKey('gesucht-pause'),
    tooltip: l.gesucht_pause,
    onPressed: _halt,
    icon: const Icon(Icons.pause_circle_outline_rounded, size: 34),
    color: const Color(0xCCFFF1D2),
    constraints: const BoxConstraints.tightFor(width: 56, height: 56),
  );

  Widget _pausiert(BuildContext context) {
    final l = L.of(context);
    return _Ansage(
      titel: l.gesucht_pause,
      text: l.gesucht_pause_text,
      unten: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          MKnopf(key: const ValueKey('gesucht-weiterspielen'), text: l.gesucht_weiterspielen, icon: Icons.play_arrow_rounded, onPressed: _weiter),
          MKnopf(key: const ValueKey('gesucht-abbruch'), text: l.gesucht_runde_aus, art: MKnopfArt.zweit, icon: Icons.stop_rounded, onPressed: _brichAb),
        ],
      ),
    );
  }
}

/// Groß in der Mitte, was gerade gilt.
class _Ansage extends StatelessWidget {
  const _Ansage({required this.titel, this.text, this.unten});
  final String titel;
  final String? text;
  final Widget? unten;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(child: Semantics(liveRegion: true, child: Riesenwort(titel))),
      if (text case final t?) Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(t, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 20, height: 1.25, color: const Color(0xFFFFF1D2)))),
      ?unten,
    ],
  );
}

/// Die Uhr: ein Ring, der sich leert, darin die Sekunden.
class Rundenuhr extends StatelessWidget {
  const Rundenuhr({super.key, required this.rest, required this.ganz});
  final ValueNotifier<double> rest;
  final int ganz;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 64,
    child: RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: rest,
        builder: (context, r, _) => CustomPaint(
          painter: _Ring(r / ganz, knapp: r <= 10),
          child: Center(
            child: Text('${r.ceil()}', textScaler: TextScaler.noScaling, style: MRohSchrift.titel.copyWith(fontSize: 26)),
          ),
        ),
      ),
    ),
  );
}

class _Ring extends CustomPainter {
  const _Ring(this.anteil, {required this.knapp});
  final double anteil;
  final bool knapp;

  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromCircle(center: s.center(Offset.zero), radius: s.shortestSide / 2 - 4), p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    c
      ..drawCircle(r.center, r.width / 2, Paint()..color = const Color(0x66000000))
      ..drawArc(r, 0, math.pi * 2, false, p..color = const Color(0x44FFFFFF))
      ..drawArc(r, -math.pi / 2, math.pi * 2 * anteil, false, p..color = knapp ? const Color(0xFFFF6B4A) : const Color(0xFFFFCF66));
  }

  @override
  bool shouldRepaint(_Ring alt) => alt.anteil != anteil || alt.knapp != knapp;
}
