import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'zeichen.dart';

/// Wer am Tisch sitzt, zum Zeichnen.
typedef Platz = ({LookDef look, String name});

/// Rundes Gesicht im Ring der eigenen Stiftfarbe, der Name darunter.
class Kopf extends StatelessWidget {
  const Kopf(this.platz, this.farbe, {super.key, required this.groesse, this.name = true});
  final Platz platz;
  final Color farbe;
  final double groesse;
  final bool name;

  static double hoehe(double groesse) => groesse + 24;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), g = groesse;
    final bild = AlsBild(
      rand: 4,
      child: Container(
        width: g,
        height: g,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche),
        foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: farbe, width: math.max(3, g * 0.045))),
        child: MPortrait(look: platz.look, groesse: g, rahmen: false, kreis: true, stimmung: PortraitStimmung.freundlich),
      ),
    );
    return name ? Column(mainAxisSize: MainAxisSize.min, children: [bild, _Name(platz.name, g * 1.35)]) : bild;
  }
}

class _Name extends StatelessWidget {
  const _Name(this.name, this.breite, {this.schild = false});
  final String name;
  final double breite;

  /// Auf dunklem Grund, damit kein Faden durch die Buchstaben läuft.
  final bool schild;

  @override
  Widget build(BuildContext context) {
    final text = FittedBox(fit: BoxFit.scaleDown, child: Text(name, maxLines: 1, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700)));
    return SizedBox(
      width: breite,
      height: 24,
      child: Center(
        child: schild
            ? DecoratedBox(
                decoration: BoxDecoration(color: MFarben.von(context).grund.withValues(alpha: 0.86), borderRadius: BorderRadius.circular(5)),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: text),
              )
            : text,
      ),
    );
  }
}

/// Alle rund um den Tisch, in der Mitte ist Platz.
class Tafelrunde extends StatelessWidget {
  const Tafelrunde({super.key, required this.leute, this.mitte, this.maler, this.auf, this.wichtig});
  final List<Platz> leute;

  /// Wessen Name auch dann dasteht, wenn für alle Namen kein Platz ist.
  final int? wichtig;
  final Widget? mitte;

  /// Malt zwischen die Köpfe, zum Beispiel Fäden.
  final CustomPainter Function(List<Offset> orte, double kopf)? maler;

  /// Etwas auf dem Kopf dieser Person.
  final (int, Widget)? auf;

  /// Auf niedrigen Handys flacher, damit Überschrift, Runde und Knopf zusammen auf eine Seite passen.
  static double hoeheFuer(double breite, double schirm) => breite > 620 ? (schirm - 130).clamp(470.0, breite * 0.8) : math.min(breite * 1.12, (schirm - 335).clamp(290.0, 440.0));

  static double kopfFuer(int leute, double breite, double hoehe) {
    final platz = math.min(breite > 620 ? 142.0 : 86.0, leute > 6 ? math.min(breite / 4.7, hoehe / 5.1) : math.min(breite / 4, hoehe / 4));
    if (leute < 9) return platz;
    final eng = _abstand(leute, hoehe);
    return math.min(platz, _allenamen(leute, hoehe) ? eng - 24 : eng - 5);
  }

  /// So weit sitzen links und rechts am Tisch zwei übereinander.
  static double _abstand(int leute, double hoehe) => switch (math.sin(2 * math.pi / leute)) { final s => hoehe * s / (2 + s) };

  /// In großer Runde auf einem niedrigen Handy gehen sich Köpfe und Namen ins Gehege. Dann steht nur der Name da, auf den es ankommt.
  static bool _allenamen(int leute, double hoehe) => leute < 9 || _abstand(leute, hoehe) >= 66;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = box.maxWidth, h = hoeheFuer(b, MediaQuery.sizeOf(context).height), n = leute.length, g = kopfFuer(n, b, h), hoch = Kopf.hoehe(g);
      final rx = b / 2 - g * 0.72, ry = h / 2 - hoch / 2;
      final orte = [
        for (var i = 0; i < n; i++)
          if (-math.pi / 2 + i * 2 * math.pi / n case final w) Offset(b / 2 + rx * math.cos(w), h / 2 - 12 + ry * math.sin(w)),
      ];
      return SizedBox(
        width: b,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (mitte case final m?) Positioned.fill(child: Center(child: m)),
            for (final (i, p) in leute.indexed)
              Positioned(
                left: orte[i].dx - g * 0.675,
                top: orte[i].dy - g / 2,
                width: g * 1.35,
                child: Center(child: Kopf(p, stiftfarben[i], groesse: g, name: false)),
              ),
            if (maler case final m?) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: m(orte, g)))),
            for (final (i, p) in leute.indexed)
              if (i == wichtig || _allenamen(n, h)) Positioned(left: orte[i].dx - g * 0.675, top: orte[i].dy + g / 2 + 1, child: _Name(p.name, g * 1.35, schild: maler != null)),
            // Unter dem Kinn: Das Gesicht soll man dabei sehen.
            if (auf case (final wer, final was)) Positioned(left: orte[wer].dx - 90, top: orte[wer].dy + g * 0.3 - 30, width: 180, height: 60, child: Center(child: was)),
          ],
        ),
      );
    },
  );
}

/// Die Auszählung: Ein Faden nach dem anderen zeigt, wer wen verdächtigt. Dann fällt der Stempel.
class Auszaehlung extends StatefulWidget {
  const Auszaehlung({super.key, required this.leute, required this.stimmen, required this.beschuldigt, required this.falsch, required this.onFertig, this.sofort = false});
  final List<Platz> leute;

  /// Je Platz, wen er verdächtigt. Wer nicht abgestimmt hat, spannt keinen Faden.
  final List<int?> stimmen;
  final int? beschuldigt;
  final int falsch;

  /// Der Stempel sitzt.
  final VoidCallback onFertig;
  final bool sofort;

  @override
  State<Auszaehlung> createState() => _AuszaehlungState();
}

class _AuszaehlungState extends State<Auszaehlung> with SingleTickerProviderStateMixin {
  static const _faden = 620, _pause = 900;
  late final _faeden = [for (final (i, s) in widget.stimmen.indexed) if (s != null) (i, s)];
  late final _ablauf = AnimationController(vsync: this, duration: Duration(milliseconds: _faeden.length * _faden + _pause));
  int _gesteckt = 0;
  bool _gestempelt = false;

  @override
  void initState() {
    super.initState();
    _ablauf
      ..addListener(_hoere)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _stemple();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ablauf.isAnimating || _gestempelt) return;
    if (widget.sofort || MediaQuery.disableAnimationsOf(context)) {
      _ablauf.value = 1;
      _gestempelt = true;
      scheduleMicrotask(widget.onFertig);
    } else {
      unawaited(_ablauf.forward());
    }
  }

  void _hoere() {
    final n = (_ablauf.value * _ablauf.duration!.inMilliseconds / _faden).floor().clamp(0, _faeden.length);
    if (n > _gesteckt) {
      _gesteckt = n;
      Klang.instanz.spiele('nadelstich', laut: 0.8, tonhoehe: 0.9 + n * 0.05);
    }
  }

  void _stemple() {
    if (_gestempelt || !mounted) return;
    setState(() => _gestempelt = true);
    Klang.instanz.spiele('stempel', laut: 1);
    widget.onFertig();
  }

  @override
  void dispose() {
    _ablauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), b = widget.beschuldigt, erwischt = b == widget.falsch;
    return GestureDetector(
      // Wer nicht warten mag, tippt.
      onTap: _gestempelt ? null : () => _ablauf.value = 1,
      child: Tafelrunde(
        leute: widget.leute,
        maler: (orte, kopf) => _Fadenmaler(_ablauf, orte, kopf, _faeden, _faeden.length * _faden / (_faeden.length * _faden + _pause)),
        auf: !_gestempelt
            ? null
            : b != null
            ? (b, _Stempel(erwischt ? l.alibi_falsch : l.alibi_echt, erwischt ? const Color(0xFFC62F22) : const Color(0xFF2E7D46)))
            : null,
      ),
    );
  }
}

class _Fadenmaler extends CustomPainter {
  _Fadenmaler(this.ablauf, this.orte, this.kopf, this.faeden, this.anteil) : super(repaint: ablauf);
  final Animation<double> ablauf;
  final List<Offset> orte;
  final double kopf;

  /// Von wem zu wem.
  final List<(int, int)> faeden;

  /// So viel vom Ablauf gehört den Fäden, der Rest ist die Pause davor, dass es knallt.
  final double anteil;

  @override
  void paint(Canvas canvas, Size size) {
    if (faeden.isEmpty) return;
    final wo = ablauf.value / anteil * faeden.length, mitte = orte.reduce((a, b) => a + b) / orte.length.toDouble();
    for (final (nr, (i, ziel)) in faeden.indexed) {
      final t = Curves.easeOut.transform((wo - nr).clamp(0.0, 1.0));
      if (t <= 0) continue;
      final a = orte[i], z = orte[ziel], weg = z - a, l = weg.distance;
      // Der Faden beginnt und endet am Rand der Köpfe und hängt ein wenig zur Mitte durch. Mehrere treffen nebeneinander.
      final quer = Offset(-weg.dy, weg.dx) / l * ((i % 3 - 1) * kopf * 0.14);
      final von = a + weg / l * kopf * 0.46, bis = z - weg / l * kopf * 0.4 + quer, durch = Offset.lerp((von + bis) / 2, mitte, 0.3)! + const Offset(0, 8);
      final faden = Path()
        ..moveTo(von.dx, von.dy)
        ..quadraticBezierTo(durch.dx, durch.dy, bis.dx, bis.dy);
      final m = faden.computeMetrics().first, stueck = m.extractPath(0, m.length * t), stift = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
      canvas
        ..drawPath(stueck.shift(const Offset(1.5, 3)), stift..strokeWidth = 3.4..color = const Color(0x55000000))
        ..drawPath(stueck, stift..strokeWidth = 3.6..color = stiftfarben[i]);
      _nadel(canvas, von, stiftfarben[i]);
      if (t >= 1) _nadel(canvas, bis, stiftfarben[i]);
    }
  }

  void _nadel(Canvas canvas, Offset o, Color farbe) => canvas
    ..drawCircle(o + const Offset(1.5, 2.5), 6.5, Paint()..color = const Color(0x66000000))
    ..drawCircle(o, 6.5, Paint()..color = farbe)
    ..drawCircle(o + const Offset(-1.8, -2), 2.1, Paint()..color = const Color(0xB3FFFFFF));

  @override
  bool shouldRepaint(_Fadenmaler alt) => alt.orte.length != orte.length || alt.kopf != kopf || alt.orte.first != orte.first;
}

class _Stempel extends StatelessWidget {
  const _Stempel(this.wort, this.farbe);
  final String wort;
  final Color farbe;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 2.1, end: 1),
    duration: const Duration(milliseconds: 190),
    curve: Curves.easeIn,
    builder: (context, g, kind) => Transform.rotate(angle: -0.13, child: Transform.scale(scale: g, child: kind)),
    child: DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xF2FBF4E4), border: Border.all(color: farbe, width: 4), borderRadius: BorderRadius.circular(5)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Text(wort.toUpperCase(), maxLines: 1, style: MRohSchrift.titel.copyWith(color: farbe, fontSize: 30, height: 1.15)),
      ),
    ),
  );
}

/// Zählt laut bis drei, dann machen alle zugleich etwas.
class AufDrei extends StatefulWidget {
  const AufDrei({super.key, required this.onJetzt, required this.groesse});
  final VoidCallback onJetzt;
  final double groesse;

  @override
  State<AufDrei> createState() => _AufDreiState();
}

class _AufDreiState extends State<AufDrei> {
  int _n = 1;
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    _schlage();
    _takt = Timer.periodic(const Duration(milliseconds: 850), (t) {
      if (_n >= 4) return;
      setState(() => _n++);
      _schlage();
      if (_n == 4) {
        t.cancel();
        widget.onJetzt();
      }
    });
  }

  void _schlage() => _n < 4 ? Klang.instanz.spiele('ticken', laut: 0.9, tonhoehe: 0.8 + _n * 0.12, streuung: 0) : Klang.instanz.spiele('glocke', laut: 0.9);

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), g = widget.groesse, jetzt = _n == 4;
    return Semantics(
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_n),
        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 1.5, end: 1),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, s, kind) => Transform.scale(scale: s, child: kind),
        child: Container(
          width: g,
          height: g,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: jetzt ? f.signal : f.flaecheHoch, border: Border.all(color: f.akzent, width: 4)),
          padding: EdgeInsets.all(g * 0.1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(jetzt ? L.of(context).alibi_jetzt : '$_n', style: MRohSchrift.titel.copyWith(fontSize: g * (jetzt ? 0.32 : 0.6), height: 1.05, color: jetzt ? f.signalAuf : f.papier)),
          ),
        ),
      ),
    );
  }
}

/// Eine Stoppuhr, die rückwärts läuft. Antippen hält sie an.
class Bedenkzeit extends StatefulWidget {
  const Bedenkzeit({super.key, required this.sekunden, required this.groesse, this.haelt = true, this.onUm});
  final int sekunden;
  final double groesse;

  /// Lässt sich antippen, um anzuhalten. An mehreren Geräten zugleich liefe die Zeit sonst auseinander.
  final bool haelt;

  /// Die Zeit ist um.
  final VoidCallback? onUm;

  @override
  State<Bedenkzeit> createState() => _BedenkzeitState();
}

class _BedenkzeitState extends State<Bedenkzeit> {
  late int _rest = widget.sekunden;
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    _laufe();
  }

  void _laufe() => _takt = Timer.periodic(const Duration(seconds: 1), (t) {
    setState(() => _rest--);
    if (_rest <= 0) {
      t.cancel();
      Klang.instanz.spiele('glocke', laut: 0.8);
      widget.onUm?.call();
    } else if (_rest <= 5) {
      Klang.instanz.spiele('ticken', laut: 0.7);
    }
  });

  void _schalte() => setState(() {
    if (_takt?.isActive ?? false) {
      _takt!.cancel();
    } else if (_rest > 0) {
      _laufe();
    }
  });

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), g = widget.groesse, zeit = '${_rest ~/ 60}:${'${_rest % 60}'.padLeft(2, '0')}', laeuft = _takt?.isActive ?? false;
    return Semantics(
      button: widget.haelt,
      label: _rest <= 0 ? l.alibi_zeit_um : zeit,
      excludeSemantics: true,
      onTap: widget.haelt ? _schalte : null,
      child: MTipp(
        onTap: widget.haelt ? _schalte : null,
        child: SizedBox.square(
          dimension: g,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche)),
              Padding(
                padding: const EdgeInsets.all(5),
                child: CircularProgressIndicator(value: _rest / widget.sekunden, strokeWidth: 7, color: _rest <= 10 ? f.signal : f.akzent, backgroundColor: f.linieStark, strokeCap: StrokeCap.round),
              ),
              Padding(
                padding: EdgeInsets.all(g * 0.17),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(_rest <= 0 ? l.alibi_zeit_um : zeit, textAlign: TextAlign.center, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: _rest <= 0 ? 20 : math.max(40, g * 0.27), height: 1)),
                      ),
                    ),
                    if (_rest > 0 && widget.haelt) Icon(laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded, color: f.akzentHell, size: 22),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
