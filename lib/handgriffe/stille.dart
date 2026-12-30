import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/ahornbank.dart';
import 'bild/pudding.dart';
import 'bild/reling.dart';
import 'bild/sessel.dart';
import 'bild/kesselstille.dart';
import 'bild/sonnentanz.dart';
import 'bild/trennwand.dart';
import 'bild/zehner.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Ganz still halten. Oben auf dem Zehner sitzt ein junger Falke und überlegt.
/// Mit jeder ruhigen Weile geht er einen Schritt nach vorn, dann springt er. Wer
/// unterwegs irgendetwas drückt, erschreckt ihn, und er geht einen Schritt zurück.
/// Mit `bild: bank` sitzt statt des Falken ein Mann auf einer Bank, der lange nichts gesagt hat.
/// Mit `bild: sessel` sitzt dort Hedda und sieht aus dem Fenster: Sie dreht sich
/// nur um, wenn man nach seiner Frage wirklich nichts mehr sagt. Mit `bild: reling`
/// steht Arne an Deck und liest ein Wort; wer ihn lässt, dem antwortet er mit der Lampe.
/// Mit `bild: pudding` steht dort ein Pudding, den man nur ansehen darf. Mit `bild: trennwand` stehen zwei
/// (`leute`) in zwei Zimmern und kommen einer Tür näher, solange sich niemand einmischt. Mit `bild: kessel` stehen alle (`leute`)
/// um ein Feuer, das nur eines nicht braucht: noch eine Schaufel. Mit `bild: sonne` ist man selbst eine Statue und sieht durch
/// die Maske zu, wie eine goldene Sonne durch den Saal tanzt, näher kommt und wieder geht.
class Stille extends StatefulWidget {
  const Stille({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Stille> createState() => _StilleState();
}

class _StilleState extends AufgabeZustand<Stille> {
  /// Was einen in Versuchung führt: `text` sagt, was geschieht, `knopf`, was man jetzt gern täte, `klang`, was man dabei hört.
  late final List<Map<String, Object?>> _momente = szene.liste('momente');

  int _schritt = 0;

  /// Wie lange es schon ruhig ist, seit wann er sich duckt, wie weit er geflogen ist.
  double _ruhe = 0, _schreck = 9, _flug = 0, _uhr = 0, _wo = 0;
  VoidCallback? _danach;

  late final double _weile = szene.zahl('weile', 5.5);
  late final String _wer = szene.text('bild');
  late final bool _bank = _wer == 'bank';
  double get _flugzeit => switch (_wer) { 'sessel' => 3.4, 'pudding' => 2.6, 'reling' => 6.4, 'trennwand' => 5.6, 'kessel' => 6.2, 'sonne' => 6.8, _ => 5.2 };

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  // Jeder hält für sich still; einen Stand gibt es nicht zu teilen.
  @override
  ValueChanged<Object>? get onStand => null;
  @override
  Object? get vorher => null;
  @override
  Object get stand => _schritt;
  @override
  void uebernimm() {}
  @override
  bool get richtig => _schritt >= _momente.length;
  @override
  String anleitung(L l) => l.handgriff_stille_hilfe;
  @override
  String? hilf(L l) => l.handgriff_stille_hilfe;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.06, const Duration(milliseconds: 1200));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    super.dispose();
  }

  @override
  void feiere(VoidCallback danach) {
    _danach = danach;
    Haptics.light();
    lebe();
  }

  @override
  bool takt(double dt) {
    _uhr += dt;
    _schreck += dt;
    if (ende) {
      final vor = _flug;
      _flug = math.min(1, _flug + (ruhig ? dt * 2 : dt / _flugzeit));
      if (_wer == 'reling') {
        // Einmal lang, zweimal kurz. Kurz, lang. Die Lampe klingt im selben Takt, in dem sie leuchtet.
        if (vor == 0) Klang.instanz.einmal('szene_lampeda', laut: 0.9);
      } else if (_wer == 'trennwand') {
        // Beide klopfen im selben Augenblick, dann geht die Tür auf.
        if (vor == 0) Klang.instanz.einmal('klopfen1', laut: 0.8);
        if (vor < 0.09 && _flug >= 0.09) Klang.instanz.einmal('tuer2', laut: 0.7);
      } else if (_wer == 'kessel') {
        // Klonk. Erst hier, dann weiter weg, und zuletzt im ganzen Haus.
        for (final (wann, ton, laut) in const [(0.0, 57, 1.0), (0.22, 63, 0.7), (0.4, 69, 0.55), (0.52, 63, 0.4), (0.62, 75, 0.3)]) {
          if (vor <= wann && _flug > wann) Klang.instanz.einmal('taste_rohr_$ton', laut: laut);
        }
      } else if (vor < 0.3 && _flug >= 0.3) {
        Klang.instanz.spiele('blatt', laut: 0.7);
      }
      if (vor < 1 && _flug == 1) _danach?.call();
      return _flug < 1;
    }
    final hin = _schritt / math.max(1, _momente.length);
    _wo += (hin - _wo) * math.min(1, dt * 3.2);
    if (_schreck < 1.2) return true;
    if (_ruhe == 0) {
      if (_momente[_schritt].text('klang') case final k when k.isNotEmpty) Klang.instanz.einmal(k, laut: 0.6);
    }
    _ruhe += dt;
    if (_ruhe < _weile) return true;
    _ruhe = 0;
    _schritt++;
    if (richtig) pruefe();
    return true;
  }

  /// Irgendetwas hat sich bewegt, geknackt oder gehustet.
  void _stoere() {
    if (ende || _schreck < 0.7) return;
    fehler++;
    setState(() {
      _schreck = 0;
      _ruhe = 0;
      _schritt = math.max(0, _schritt - 1);
    });
    Haptics.heavy();
    Klang.instanz.spiele('pech', laut: 0.35);
    lebe();
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.gameButtonB || k == LogicalKeyboardKey.keyT || k == LogicalKeyboardKey.keyN) return false;
    if (e is KeyDownEvent) _stoere();
    return true;
  }

  late final List<FigureLook> _looks = [
    for (final id in [for (final x in szene['leute'] as List? ?? const []) '$x'])
      switch (widget.leute?.call(id)?.look) { final l? => FigureLook.fromLook(l), _ => FigureLook.detective(id.length, 'none', id) },
  ];
  FigureLook _look(int i) => i < _looks.length ? _looks[i] : FigureLook.detective(i + 2, 'none', '$i');

  double get _geduckt => _schreck < 1.6 ? math.min(1, _schreck * 6) * (1 - math.max(0, _schreck - 1) / 0.6).clamp(0.0, 1.0) : 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), m = richtig ? null : _momente[_schritt];
    final knopf = m?.text('knopf') ?? '';
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', l.handgriff_stille_hilfe),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: const [],
      werkzeuge: [
        if (knopf.isNotEmpty && _ruhe > 0.8) HandgriffWerkzeug(knopf, Icons.touch_app_outlined, gewaehlt: false, onTap: _stoere),
      ],
      meldung: meldung ?? (ende ? null : _schreck < 2.4 ? szene.text('schreck', _bank ? l.handgriff_stille_schreck_bank : l.handgriff_stille_schreck) : m?.text('text')),
      szene: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _stoere(),
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: switch (_wer) {
              'bank' => _BankMaler(schritt: _schritt, wo: _wo, uhr: ruhig ? 0 : _uhr, duckt: _geduckt, rede: _flug, sorge: ruhig ? 0 : _ruhe / _weile),
              'pudding' => _PuddingMaler(wo: _wo, uhr: ruhig ? 0 : _uhr, weg: _geduckt, fall: _flug),
              'reling' => _RelingMaler(wo: _wo, uhr: ruhig ? 0 : _uhr, weg: (2.2 - _schreck).clamp(0.0, 1.0), gibt: _flug),
              'sessel' => _SesselMaler(wo: _wo, uhr: ruhig ? 0 : _uhr, weg: (2.2 - _schreck).clamp(0.0, 1.0), gibt: _flug),
              'kessel' => _KesselMaler(leute: _looks, wo: _wo, uhr: ruhig ? 0 : _uhr, weg: _geduckt, da: _flug),
              'sonne' => _SonnenMaler(wo: _wo, uhr: ruhig ? 0 : _uhr, weg: _geduckt, gibt: _flug),
              'trennwand' => _TrennwandMaler(links: _look(0), rechts: _look(1), wo: _wo, uhr: ruhig ? 0 : _uhr, weg: _geduckt, auf: _flug),
              _ => _StilleMaler(wo: _wo, uhr: ruhig ? 0 : _uhr, duckt: _geduckt, flug: _flug, sorge: ruhig ? 0 : _ruhe / _weile),
            },
          ),
        ),
      ),
    );
  }
}

/// Eine Bank im Hof, von hinten. Er rückt mit jeder ruhigen Weile ein Stück näher, zuletzt sieht er her und redet.
class _BankMaler extends CustomPainter {
  _BankMaler({required this.schritt, required this.wo, required this.uhr, required this.duckt, required this.rede, required this.sorge});

  final int schritt;
  final double wo, uhr, duckt, rede, sorge;

  @override
  void paint(Canvas c, Size s) {
    // Hochkant rückt das Bild näher an die Bank, dafür gibt es mehr Himmel und mehr Laub.
    final hoch = s.height > s.width, k = hoch ? s.width / 66 : math.max(s.width / 112, s.height / 100);
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (hoch ? 0.51 : 0.5))
      ..scale(k)
      ..translate(-Ahornbank.mitte.dx, -(hoch ? 56.0 : Ahornbank.mitte.dy))
      ..drawPicture(Ahornbank.hinten);
    // Der Arm mit dem Hammer wird langsam müde.
    Ahornbank.hammer(c, 0.75 + 0.25 * math.sin(uhr * 0.8) - 0.2 * wo);
    // Kurz bevor er näher rückt, holt er Luft.
    final mut = ((sorge - 0.7) / 0.3).clamp(0.0, 1.0);
    final dreht = rede > 0 ? Curves.easeInOut.transform(math.min(1, rede * 3)) : (duckt > 0 ? 0.0 : 0.22 * wo + 0.18 * mut * wo);
    Ahornbank.traeger(c, wo: wo, dreht: dreht, duckt: duckt, atmet: math.sin(uhr * 1.3) + mut * 2.4, redet: rede > 0.36 && rede < 0.92 ? (0.5 + 0.5 * math.sin(rede * 70)) : 0);
    Ahornbank.roehre(c, schritt >= 5 || rede > 0 ? 1 : (schritt == 4 ? (sorge * 2.5).clamp(0.0, 1.0) : 0));
    Ahornbank.du(c, atmet: math.sin(uhr * 1.1 + 1));
    c.drawPicture(Ahornbank.vorn);
    if (schritt == 2 && duckt == 0) Ahornbank.igel(c, sorge);
    Ahornbank.laubfall(c, uhr, wirbel: rede > 0 ? math.sin(rede * math.pi) : 0);
    c.restore();
  }

  @override
  bool shouldRepaint(_BankMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.duckt != duckt || alt.rede != rede || alt.sorge != sorge || alt.schritt != schritt;
}

class _SesselMaler extends CustomPainter {
  _SesselMaler({required this.wo, required this.uhr, required this.weg, required this.gibt});

  final double wo, uhr, weg, gibt;

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 118, s.height / 74) : s.width / 53;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (quer ? 0.5 : 0.49))
      ..scale(k)
      ..translate(-Sesselbild.mitte.dx, -Sesselbild.mitte.dy)
      ..drawPicture(Sesselbild.stehend);
    Sesselbild.draussen(c, uhr);
    Sesselbild.hedda(c, uhr, wo: wo, weg: weg, gibt: gibt);
    Sesselbild.licht(c, wo);
    c.restore();
  }

  @override
  bool shouldRepaint(_SesselMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.gibt != gibt;
}

class _SonnenMaler extends CustomPainter {
  _SonnenMaler({required this.wo, required this.uhr, required this.weg, required this.gibt});

  final double wo, uhr, weg, gibt;

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 116, s.height / 72) : s.width / 58, m = Offset(s.width / 2, s.height * (quer ? 0.5 : 0.48));
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(m.dx, m.dy)
      ..scale(k)
      ..translate(-Sonnentanzbild.mitte.dx, -Sonnentanzbild.mitte.dy);
    Sonnentanzbild.male(c, uhr, wo: wo, weg: weg, gibt: gibt, sicht: Rect.fromLTWH(Sonnentanzbild.mitte.dx - m.dx / k, Sonnentanzbild.mitte.dy - m.dy / k, s.width / k, s.height / k));
    c.restore();
  }

  @override
  bool shouldRepaint(_SonnenMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.gibt != gibt;
}

class _RelingMaler extends CustomPainter {
  _RelingMaler({required this.wo, required this.uhr, required this.weg, required this.gibt});

  final double wo, uhr, weg, gibt;

  /// Lang, kurz, kurz, dann kurz, lang: zwei Buchstaben, von wann bis wann.
  static const _da = [(0.24, 0.36), (0.41, 0.45), (0.5, 0.54), (0.67, 0.71), (0.76, 0.88)];

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 118, s.height / 74) : s.width / 56;
    final hell = _da.any((x) => x.$1 <= gibt && gibt < x.$2) ? 1.0 : 0.0;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (quer ? 0.5 : 0.47) + math.sin(uhr * 0.7) * 3)
      ..scale(k)
      ..translate(-Relingbild.mitte.dx, -Relingbild.mitte.dy);
    Relingbild.draussen(c, uhr);
    c.drawPicture(Relingbild.wand);
    Relingbild.arne(c, uhr, wo: wo, weg: weg, gibt: gibt, hell: hell);
    Relingbild.licht(c, wo);
    Relingbild.schnee(c, uhr);
    c.restore();
  }

  @override
  bool shouldRepaint(_RelingMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.gibt != gibt;
}

class _TrennwandMaler extends CustomPainter {
  _TrennwandMaler({required this.links, required this.rechts, required this.wo, required this.uhr, required this.weg, required this.auf});

  final FigureLook links, rechts;
  final double wo, uhr, weg, auf;

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 100, s.height / 66) : s.width / 52;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (quer ? 0.5 : 0.47))
      ..scale(k)
      ..translate(-Trennwandbild.mitte.dx, -Trennwandbild.mitte.dy);
    Trennwandbild.male(c, uhr, links, rechts, wo: wo, weg: weg, auf: auf);
    c.restore();
  }

  @override
  bool shouldRepaint(_TrennwandMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.auf != auf;
}

class _KesselMaler extends CustomPainter {
  _KesselMaler({required this.leute, required this.wo, required this.uhr, required this.weg, required this.da});

  final List<FigureLook> leute;
  final double wo, uhr, weg, da;

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 112, s.height / 72) : s.width / 54;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (quer ? 0.5 : 0.44))
      ..scale(k)
      ..translate(-Kesselstillebild.mitte.dx, -Kesselstillebild.mitte.dy);
    Kesselstillebild.male(c, uhr, leute, hoch: !quer, wo: wo, weg: weg, da: da);
    c.restore();
  }

  @override
  bool shouldRepaint(_KesselMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.da != da;
}

class _PuddingMaler extends CustomPainter {
  _PuddingMaler({required this.wo, required this.uhr, required this.weg, required this.fall});

  final double wo, uhr, weg, fall;

  @override
  void paint(Canvas c, Size s) {
    final quer = s.width > s.height, k = quer ? math.max(s.width / 110, s.height / 68) : s.width / 54;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * (quer ? 0.52 : 0.47))
      ..scale(k)
      ..translate(-Puddingbild.mitte.dx, -Puddingbild.mitte.dy);
    Puddingbild.male(c, uhr, wo: wo, weg: weg, fall: fall);
    c.restore();
  }

  @override
  bool shouldRepaint(_PuddingMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.weg != weg || alt.fall != fall;
}

class _StilleMaler extends CustomPainter {
  _StilleMaler({required this.wo, required this.uhr, required this.duckt, required this.flug, required this.sorge});

  /// 0 steht er ganz hinten, 1 an der Kante.
  final double wo, uhr, duckt, flug, sorge;

  static final _bilder = <Ebene, ui.Picture>{};
  static ui.Picture _bild(Ebene e) => _bilder[e] ??= () {
    final r = ui.PictureRecorder();
    Zehnerbild.male(Canvas(r), e);
    return r.endRecording();
  }();

  @override
  void paint(Canvas c, Size s) {
    // Hochkant sieht man weniger Himmel zur Seite, dafür mehr darunter.
    final k = s.width > s.height ? s.width / 62 : s.width / 34;
    const kante = Offset(Zehnerbild.kante, Zehnerbild.plattform);
    // Fliegt er, geht der Blick mit.
    final auge = Offset.lerp(kante + const Offset(6, -4), flug <= 0 ? kante : _bahn(flug), 0.8 * Curves.easeInOut.transform(math.min(1, flug * 2.2)))!;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height * 0.52)
      ..scale(k)
      ..translate(-auge.dx, -auge.dy)
      ..drawPicture(_bild(Ebene.fern))
      ..drawPicture(_bild(Ebene.mitte));
    // Hitzeflimmern: zwei helle Schlieren, die langsam wandern.
    for (var i = 0; i < 3; i++) {
      final y = 8.0 + i * 13 + math.sin(uhr * 0.5 + i) * 1.4;
      c.drawLine(Offset(96, y), Offset(172, y + math.sin(uhr * 0.7 + i * 2) * 2), Paint()..strokeWidth = 1.6..color = const Color(0x0EFFFFFF));
    }
    if (flug <= 0) {
      final x = ui.lerpDouble(Zehnerbild.kante + 13.5, Zehnerbild.kante + 1.9, wo)!;
      // Kurz bevor er einen Schritt macht, hebt er die Flügel ein wenig.
      final mut = ((sorge - 0.72) / 0.28).clamp(0.0, 1.0) * (0.35 + 0.65 * wo);
      Zehnerbild.falke(c, Offset(x, Zehnerbild.plattform), gross: 0.98, duckt: math.max(duckt, 0.12 + 0.1 * math.sin(uhr * 1.7)), hebt: duckt > 0 ? 0 : mut, nick: math.sin(uhr * 0.9) * 0.16 + (math.sin(uhr * 0.37) > 0.8 ? 0.2 : 0));
    } else {
      _fliegt(c);
    }
    c.restore();
  }

  static const _ab = Offset(Zehnerbild.kante + 1.9, Zehnerbild.plattform);

  /// Wo er ist: Er lässt sich fallen, fängt sich und kommt in einem weiten Bogen über den Turm zurück.
  static Offset _bahn(double flug) {
    if (flug < 0.12) return _ab + Offset(-1.6, -0.6) * (flug / 0.12);
    final t = (flug - 0.12) / 0.88;
    if (t < 0.24) {
      final u = t / 0.24;
      return _ab + Offset(-1.6 - u * 7, -4 + u * u * 19);
    }
    final b = Curves.easeInOutSine.transform((t - 0.24) / 0.76);
    return _ab + Offset(-8.6 - math.sin(b * math.pi * 0.92) * 22 + b * 16, 15 - b * 34);
  }

  void _fliegt(Canvas c) {
    if (flug < 0.12) {
      return Zehnerbild.falke(c, _bahn(flug), gross: 0.98, hebt: 0.5 + flug / 0.24, nick: -0.2);
    }
    final o = _bahn(flug), d = _bahn(math.min(1, flug + 0.012)) - _bahn(flug - 0.012), t = (flug - 0.12) / 0.88;
    // Er schaut dorthin, wohin er fliegt.
    final rechts = d.dx > 0.02;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(rechts ? -1 : 1, 1);
    Zehnerbild.flug(
      c,
      Offset.zero,
      gross: 0.86 - 0.3 * t,
      schlag: t < 0.24 ? 1 - t * 0.6 : math.sin((t - 0.24) * 30 + 1.5) * (0.95 - t * 0.25),
      neigung: math.atan2(-d.dy, math.max(d.dx.abs(), 0.05)).clamp(-1.1, 0.6) * 0.8,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_StilleMaler alt) => alt.wo != wo || alt.uhr != uhr || alt.duckt != duckt || alt.flug != flug || alt.sorge != sorge;
}
