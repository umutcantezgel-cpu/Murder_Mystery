import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'beweiskarte.dart';
import 'kapitel.dart';
import 'laden.dart';
import 'passtext.dart';
import 'wand.dart' show herkunftVon;

/// Ein Bild im Rückblick: ein Fakt und wer ihn gesagt oder wo man ihn gefunden hat.
typedef RueckBild = ({Fakt fakt, Sprecher? wer, String? wo});

/// So lange muss man weg gewesen sein, damit der Rückblick von selbst läuft.
const rueckblickNach = Duration(hours: 3);

/// Die fünf Bilder, die am meisten sagen: die letzten drei Gedanken und das Neueste daneben,
/// in der Reihenfolge, in der man darauf kam.
List<RueckBild> rueckblickAus(Iterable<Fakt> fakten, {Kapitel? kapitel, Sprecher? Function(String wer)? sprecher}) {
  final alle = [for (final f in fakten) if (!f.id.startsWith('blatt_') && !f.id.startsWith('riss_')) f];
  final gedanken = alle.where((f) => f.art == FaktArt.gedanke).toList(), rest = alle.where((f) => f.art != FaktArt.gedanke).toList();
  final nimm = {...gedanken.skip(math.max(0, gedanken.length - 3))};
  nimm.addAll(rest.skip(math.max(0, rest.length - (5 - nimm.length))));
  final herkunft = kapitel == null ? const <String, ({String? person, String? stelle})>{} : herkunftVon(kapitel);
  return [
    for (final f in alle.where(nimm.contains))
      (fakt: f, wer: switch (herkunft[f.id]?.person) { null => null, final p => sprecher?.call(p) }, wo: herkunft[f.id]?.stelle),
  ];
}

/// Die Akte, deren Räume und Farben zu [k] passen, auch wenn es woanders spielt.
String kulisseZu(Kapitel k) {
  if (AkteStil.fuer(k.akte).id == k.akte) return k.akte;
  final reihe = k.id.substring(0, k.id.lastIndexOf('_'));
  return reihe == 'geschichte' ? 'haelfte' : reihe;
}

/// Der Raum hinter Titel und Fenstern: Kapitel der langen Geschichte zeigen ihren eigenen Ort
/// (`tool/bild/kapitelbilder_test.dart` mit BREIT=1), die anderen einen Raum ihrer Akte.
({String akte, int bild}) titelkulisse(Kapitel k) => k.id.startsWith('geschichte_') ? (akte: k.id, bild: 1) : (akte: kulisseZu(k), bild: 1 + k.nr % 4);

/// Zeigt ein gelöstes Kapitel noch einmal als Filmstreifen, über der Seite, auf der man gerade ist.
Future<void> zeigeRueckblick(NavigatorState navigator, String kapitel) async {
  final g = await (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {});
  final k = g.kapitel;
  final bilder = rueckblickAus([for (final f in k.fakten) if (!f.amRand) f], kapitel: k, sprecher: (wer) => sprecherIn(k, g.daten, wer));
  if (!navigator.mounted || bilder.isEmpty) return;
  await navigator.push(PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (seite, _, _) => AkteThema(
      akte: kulisseZu(k),
      child: Builder(
        builder: (context) => Material(
          color: MFarben.von(context).grund,
          child: RueckblickFenster(titel: k.titel, bilder: bilder, kulisse: kulisseZu(k), schluss: L.of(context).ermittlung_schliessen, onFertig: () => Navigator.of(seite).pop()),
        ),
      ),
    ),
    transitionsBuilder: (_, auf, _, kind) => FadeTransition(opacity: auf, child: kind),
  ));
}

/// „Was bisher geschah“: Ein Filmstreifen läuft Bild für Bild durch, zuletzt steht da, was jetzt
/// zu tun ist. Tippen geht weiter; ohne Bewegung und mit Bildschirmleser steht alles untereinander.
class RueckblickFenster extends StatefulWidget {
  const RueckblickFenster({super.key, required this.titel, required this.bilder, required this.kulisse, required this.onFertig, this.ziel, this.ich, this.schluss});
  final String titel;
  final List<RueckBild> bilder;

  /// Akte, deren Bilder hinter den Leuten stehen.
  final String kulisse;

  /// Was jetzt zu tun ist.
  final String? ziel;
  final Sprecher? ich;
  final VoidCallback onFertig;

  /// Was auf dem letzten Knopf steht, sonst „Weiter ermitteln“.
  final String? schluss;

  @override
  State<RueckblickFenster> createState() => _RueckblickFensterState();
}

class _RueckblickFensterState extends State<RueckblickFenster> with TickerProviderStateMixin, RuhigerTakt {
  late final _transport = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final _zeit = AnimationController(vsync: ruhig)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _weiter();
    });
  late final _flimmern = AnimationController(vsync: ruhig, duration: const Duration(seconds: 7));
  int _nr = 0;
  bool _an = false;

  int get _zahl => widget.bilder.length + (widget.ziel == null ? 0 : 1);
  bool get _letztes => _nr >= _zahl - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_an || MBewegung.ruhig(context)) return;
    _an = true;
    Klang.instanz.spiele('spule', laut: 0.5);
    _flimmern.repeat();
    _transport.value = 1;
    _laufe();
  }

  @override
  void dispose() {
    _transport.dispose();
    _zeit.dispose();
    _flimmern.dispose();
    super.dispose();
  }

  void _laufe() {
    final laenge = _nr < widget.bilder.length ? widget.bilder[_nr].fakt.titel.length + widget.bilder[_nr].fakt.text.length : widget.ziel!.length;
    _zeit
      ..duration = Duration(milliseconds: (2200 + laenge * 42).clamp(3000, 9000))
      ..forward(from: 0);
  }

  void _weiter() {
    if (_letztes) {
      // Das letzte Bild bleibt stehen, bis man selbst weitergeht.
      if (_zeit.isAnimating) _zeit.value = 1;
      return;
    }
    Klang.instanz.spiele('dia', varianten: 3, laut: 0.7);
    setState(() => _nr++);
    _transport.forward(from: 0);
    _laufe();
  }

  void _tippe() => _letztes ? widget.onFertig() : _weiter();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (MBewegung.ruhig(context) || MediaQuery.accessibleNavigationOf(context) || MediaQuery.textScalerOf(context).scale(10) > 15 || MediaQuery.sizeOf(context).height < 520) {
      return ErmittlungsFenster(
        titel: l.ermittlung_rueck,
        unter: widget.titel,
        breite: 720,
        onZu: widget.onFertig,
        kinder: [
          for (final b in widget.bilder) FaktKarte(b.fakt),
          if (widget.ziel case final z?) Padding(padding: const EdgeInsets.only(top: MMass.s20), child: Text('${l.ermittlung_rueck_jetzt}: $z', style: MSchrift.von(context).text)),
        ],
        knoepfe: [MKnopf(text: widget.schluss ?? l.ermittlung_rueck_weiter, onPressed: widget.onFertig)],
      );
    }
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final b = _nr < widget.bilder.length ? widget.bilder[_nr] : null;
    final (marke, titel, text) = b == null ? (l.ermittlung_rueck_jetzt, widget.ziel!, '') : (b.wer?.name ?? b.wo ?? widget.titel, b.fakt.titel, b.fakt.text);
    return MFokusFang(
      onZurueck: widget.onFertig,
      child: ColoredBox(
        color: f.grund,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            final oben = rand.top + (breit ? 116 : 112);
            // Unter dem Bild braucht der Text auch auf einem kleinen Handy seinen Platz, ohne Ziel dazu der Knopf.
            final bildH = breit ? math.min(h * 0.56, h - oben - 230) : math.min(h - oben - rand.bottom - (widget.ziel == null ? 312 : 236), w * 1.3);
            final bildB = breit ? math.min(bildH * 1.9, w * 0.72) : w - 60;
            return GestureDetector(
              key: const ValueKey('rueckblick-tippen'),
              behavior: HitTestBehavior.opaque,
              onTap: _tippe,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Der Streifen läuft über die ganze Höhe, das Bild davon steht im Licht.
                  Positioned(
                    left: (w - bildB) / 2 - 30,
                    width: bildB + 60,
                    top: 0,
                    bottom: 0,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_transport, _flimmern]),
                      builder: (context, _) {
                        final v = Curves.easeInOutCubic.transform(_transport.value);
                        final lauf = _nr - 1 + v;
                        final schritt = bildH + 22;
                        // Ein echter Projektor steht nie ganz still.
                        final zittern = math.sin(_flimmern.value * 2 * math.pi * 9) * 0.7 + (_transport.isAnimating ? math.sin(v * math.pi * 7) * 2.4 : 0);
                        return CustomPaint(
                          painter: _Streifen(versatz: oben - lauf * schritt, farbe: Color.lerp(f.grund, Colors.black, 0.55)!, licht: f.akzentHell),
                          child: Stack(
                            clipBehavior: Clip.hardEdge,
                            children: [
                              for (var i = math.max(0, _nr - 2); i < math.min(_zahl, _nr + 2); i++)
                                Positioned(
                                  key: ValueKey(i),
                                  left: 30 + zittern,
                                  width: bildB,
                                  top: oben + (i - lauf) * schritt,
                                  height: bildH,
                                  child: Opacity(opacity: (1 - (i - lauf).abs() * 0.72).clamp(0.0, 1.0), child: _bild(context, i, Size(bildB, bildH), breit)),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Kratzer und Flackern.
                  Positioned.fill(child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _Kratzer(_flimmern))))),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: oben - 8,
                    child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund, f.grund.withValues(alpha: 0.94), f.grund.withValues(alpha: 0)], stops: const [0, 0.7, 1])))),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: oben + bildH + 4,
                    bottom: 0,
                    child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.96), f.grund], stops: const [0, 0.14, 1])))),
                  ),
                  Positioned(
                    left: breit ? 56 : MMass.s20,
                    right: breit ? 56 : MMass.s20,
                    top: rand.top + (breit ? MMass.s24 : MMass.s12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fortschritt(f),
                        const SizedBox(height: MMass.s12),
                        Row(
                          children: [
                            Expanded(child: Semantics(header: true, child: MGanzeWorte(l.ermittlung_rueck, minimum: 20, stil: s.titel.copyWith(fontSize: breit ? 44 : 29, height: 1)))),
                            if (!_letztes) MKnopf(text: l.ermittlung_rueck_ueberspringen, art: MKnopfArt.leise, onPressed: widget.onFertig),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: breit ? (w - math.min(w * 0.72, 980)) / 2 : MMass.s20,
                    right: breit ? (w - math.min(w * 0.72, 980)) / 2 : MMass.s20,
                    top: oben + bildH + (breit ? 30 : 26),
                    bottom: rand.bottom + (breit ? 32 : MMass.s20),
                    child: AnimatedSwitcher(
                      duration: MBewegung.schnell(context),
                      layoutBuilder: (jetzt, frueher) => Stack(alignment: breit ? Alignment.topCenter : Alignment.topLeft, children: [...frueher, ?jetzt]),
                      child: Column(
                        key: ValueKey(_nr),
                        crossAxisAlignment: breit ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                        children: [
                          Text(marke, style: s.marke),
                          const SizedBox(height: 4),
                          // Der Titel eines Gedankens steht schon groß auf seinem Zettel.
                          if (b?.fakt.art != FaktArt.gedanke || text.isEmpty) MGanzeWorte(titel, minimum: 18, textAlign: breit ? TextAlign.center : null, stil: s.ueberschrift.copyWith(fontSize: breit ? 38 : 26, height: 1.06)),
                          if (text.isNotEmpty)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(top: MMass.s8),
                                child: Passtext(
                                  text,
                                  textAlign: breit ? TextAlign.center : null,
                                  stil: s.erzaehler.copyWith(height: 1.3, color: b?.fakt.art == FaktArt.gedanke ? f.papier : f.papierLeise),
                                  stufen: breit ? [if (b?.fakt.art == FaktArt.gedanke) (28, 3), (23, 3), (20, 4), (18, 5)] : [if (b?.fakt.art == FaktArt.gedanke) (22, 6), (18, 6), (16, 8), (14.5, 10)],
                                ),
                              ),
                            ),
                          if (_letztes) Padding(padding: const EdgeInsets.only(top: MMass.s20), child: MKnopf(text: widget.schluss ?? l.ermittlung_rueck_weiter, icon: Icons.play_arrow_rounded, onPressed: widget.onFertig)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Ein Strich je Bild; der aktuelle füllt sich.
  Widget _fortschritt(MFarben f) => ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < _zahl; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                  child: ClipPath(
                    clipper: const ShapeBorderClipper(shape: MSchraege(schraege: 4)),
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: 0.2),
                      child: SizedBox(
                        height: 5,
                        child: i > _nr
                            ? null
                            : AnimatedBuilder(
                                animation: _zeit,
                                builder: (context, kind) => FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: i < _nr ? 1 : _zeit.value, child: kind),
                                child: ColoredBox(color: f.signal),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  /// Grau mit warmem Stich, wie eine alte Kopie.
  static const _alt = ColorFilter.matrix([0.36, 0.42, 0.1, 0, 10, 0.3, 0.4, 0.1, 0, 2, 0.24, 0.34, 0.1, 0, -8, 0, 0, 0, 1, 0]);

  Widget _bild(BuildContext context, int i, Size g, bool breit) {
    final f = MFarben.von(context);
    final b = i < widget.bilder.length ? widget.bilder[i] : null;
    final wer = b == null ? widget.ich : b.wer;
    final karte = b == null
        ? null
        : Transform.rotate(
            angle: i.isEven ? 0.05 : -0.045,
            child: SizedBox(
              width: g.height * (wer == null ? 0.62 : 0.4),
              child: FittedBox(
                child: SizedBox(
                  width: Beweiskarte.breite,
                  height: Beweiskarte.hoehe(b.fakt, b.wo, TextScaler.noScaling),
                  child: MediaQuery.withNoTextScaling(child: Beweispapier(art: b.fakt.art, hell: false, child: Beweiskarte(b.fakt, unter: b.wo, wer: b.wer, nummer: i + 1))),
                ),
              ),
            ),
          );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColorFiltered(
                colorFilter: _alt,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.scale(scale: 1.25, child: Kulissenbild(akte: widget.kulisse, bild: 1 + i % 4)),
                    if (wer != null)
                      Positioned(
                        left: karte == null ? (g.width - g.height) / 2 : (breit ? g.width * 0.06 : -g.height * 0.14),
                        bottom: -g.height * 0.04,
                        child: LebendesPortrait(look: wer.look, size: g.height * 0.96, kante: Colors.white, accent: Colors.white),
                      ),
                  ],
                ),
              ),
              DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: 0.9, colors: [f.signal.withValues(alpha: 0.05), Colors.black.withValues(alpha: 0.55)], stops: const [0.4, 1]))),
              if (karte != null) Align(alignment: wer == null ? Alignment.center : Alignment(breit ? 0.62 : 0.8, breit ? 0.3 : 0.88), child: karte),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der Filmstreifen: schwarzes Band mit Löchern an beiden Rändern.
class _Streifen extends CustomPainter {
  const _Streifen({required this.versatz, required this.farbe, required this.licht});
  final double versatz;
  final Color farbe, licht;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = farbe);
    const abstand = 34.0;
    final loch = Paint()..color = licht.withValues(alpha: 0.2);
    for (var y = versatz % abstand - abstand; y < size.height; y += abstand) {
      for (final x in [8.0, size.width - 22]) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y + 8, 14, 19), const Radius.circular(3.5)), loch);
      }
    }
  }

  @override
  bool shouldRepaint(_Streifen alt) => alt.versatz != versatz || alt.farbe != farbe;
}

/// Kratzer, Staub und das Flackern der Lampe, zwölfmal in der Sekunde neu.
class _Kratzer extends CustomPainter {
  _Kratzer(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final wurf = math.Random((t.value * 84).floor() * 7 + 3);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: 0.02 + wurf.nextDouble() * 0.05));
    if (wurf.nextDouble() < 0.4) {
      final x = wurf.nextDouble() * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x + wurf.nextDouble() * 6 - 3, size.height), Paint()..color = Colors.white.withValues(alpha: 0.07 + wurf.nextDouble() * 0.06)..strokeWidth = 1);
    }
    canvas.drawPoints(
      ui.PointMode.points,
      [for (var i = 0; i < 5; i++) Offset(wurf.nextDouble() * size.width, wurf.nextDouble() * size.height)],
      Paint()..color = Colors.white.withValues(alpha: 0.2)..strokeWidth = 2..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Kratzer alt) => false;
}
