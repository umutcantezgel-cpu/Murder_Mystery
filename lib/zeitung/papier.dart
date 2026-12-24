import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../stil/schonung.dart';
import '../stil/stil.dart';

/// Ein Strich mit gelbem Textmarker.
const textmarker = Color(0xFFFBE7A1);

/// Zeitungspapier: grauer als das Papier der Akten.
const zeitungspapier = Color(0xFFEDE6D6);

const rotstift = Color(0xFFB3261E);

/// Zwei Linien, eine dick, eine dünn, wie zwischen den Spalten einer Zeitung.
class Druckstrich extends StatelessWidget {
  const Druckstrich({super.key, this.doppelt = false, this.luft = 5});
  final bool doppelt;
  final double luft;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: luft),
    child: Container(
      height: doppelt ? 5 : 1.2,
      decoration: doppelt ? const BoxDecoration(border: Border(top: BorderSide(color: MDruck.tinte, width: 2.6), bottom: BorderSide(color: MDruck.tinte))) : const BoxDecoration(color: MDruck.tinte),
    ),
  );
}

/// Eine aufgeschlagene Zeitungsseite, die fast den ganzen Bildschirm füllt: oben Zurück, Titel und zwei Hilfen.
class Zeitungsrahmen extends StatelessWidget {
  const Zeitungsrahmen({super.key, required this.titel, required this.unter, required this.onZu, required this.knoepfe, this.pad = const {}, required this.child});
  final String titel, unter;
  final VoidCallback onZu;
  final List<(IconData, String, VoidCallback, String key)> knoepfe;

  /// Welcher Knopf am Controller dasselbe tut, je `key` aus [knoepfe].
  final Map<String, String> pad;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: CustomPaint(
        painter: const Blattmaler(),
        child: SafeArea(
          child: Padding(
            padding: breit ? const EdgeInsets.fromLTRB(40, 16, 40, 22) : const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('zeitung-zurueck'),
                      onPressed: onZu,
                      icon: const Icon(Icons.arrow_back_rounded, size: 28),
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      style: IconButton.styleFrom(foregroundColor: MDruck.tinte, minimumSize: const Size.square(48)),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(header: true, child: Text(titel, maxLines: 1, overflow: TextOverflow.ellipsis, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 32 : 22, height: 1.1))),
                          Text(unter, maxLines: 1, overflow: TextOverflow.ellipsis, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 14.5, height: 1.2, color: MDruck.tinteLeiseKlar)),
                        ],
                      ),
                    ),
                    for (final (icon, text, tu, key) in knoepfe)
                      breit
                          ? Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: OutlinedButton.icon(
                                key: ValueKey(key),
                                onPressed: tu,
                                icon: Icon(icon, size: 22),
                                label: switch (pad[key]) {
                                  final taste? => ValueListenableBuilder(
                                    valueListenable: Eingabe.pad,
                                    builder: (context, amPad, _) => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: [Text(text), if (amPad) MTaste(taste, farbe: MDruck.tinte)]),
                                  ),
                                  _ => Text(text),
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: MDruck.tinte,
                                  side: const BorderSide(color: MDruck.tinte, width: 1.5),
                                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
                                  textStyle: MDruckSchrift.leise.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                                  minimumSize: const Size(0, 48),
                                ),
                              ),
                            )
                          : IconButton(
                              key: ValueKey(key),
                              onPressed: tu,
                              tooltip: text,
                              icon: Icon(icon, size: 26),
                              style: IconButton.styleFrom(foregroundColor: MDruck.tinte, minimumSize: const Size.square(48)),
                            ),
                  ],
                ),
                const Druckstrich(doppelt: true),
                SizedBox(height: breit ? 12 : 4),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Knopf auf Zeitungspapier; rot, wenn er gewählt ist oder der nächste Schritt wäre.
class Papierknopf extends StatelessWidget {
  const Papierknopf({super.key, required this.text, required this.icon, required this.onTap, this.gewaehlt = false});
  final String text;
  final IconData icon;
  final VoidCallback? onTap;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 21),
    label: Text(text),
    style: OutlinedButton.styleFrom(
      foregroundColor: gewaehlt ? const Color(0xFFFDF8EE) : MDruck.tinte,
      disabledForegroundColor: MDruck.tinteLeiseKlar,
      backgroundColor: gewaehlt ? rotstift : null,
      side: BorderSide(color: gewaehlt ? rotstift : MDruck.tinte, width: 1.4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      textStyle: MDruckSchrift.leise.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      minimumSize: const Size(48, 48),
    ),
  );
}

/// Malt sein Kind im Browser erst einige Bilder später. So steht die Seite sofort da, und das Aufwendige kommt eins nach dem
/// anderen dazu, statt alles in einem Bild zu verlangen. Überall sonst ist es gleich da.
class Nachgereicht extends StatefulWidget {
  const Nachgereicht({super.key, required this.nach, required this.child});
  final int nach;
  final Widget child;

  @override
  State<Nachgereicht> createState() => _NachgereichtState();
}

class _NachgereichtState extends State<Nachgereicht> {
  late bool _da = !Schonung.an;

  @override
  void initState() {
    super.initState();
    if (!_da) unawaited(_warte());
  }

  Future<void> _warte() async {
    for (var i = 0; i < widget.nach && mounted; i++) {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) setState(() => _da = true);
  }

  @override
  Widget build(BuildContext context) => _da ? widget.child : const ColoredBox(color: Color(0x18000000), child: SizedBox.expand());
}

/// Das Druckraster: feine Punkte in versetzten Reihen. Eine Kachel wird wiederholt, statt Tausende Punkte zu malen.
void maleRaster(Canvas canvas, Rect r, {required Color farbe, required double dicke}) {
  const breite = 3.0, hoehe = 6.0, fein = 4.0;
  final kachel = _kacheln.putIfAbsent((farbe, dicke), () {
    final rekorder = ui.PictureRecorder();
    final c = Canvas(rekorder)..scale(fein);
    final p = Paint()..color = farbe;
    c.drawCircle(const Offset(1.5, 1.5), dicke / 2, p);
    for (final x in [0.0, breite]) {
      c.drawCircle(Offset(x, 4.5), dicke / 2, p);
    }
    final bild = rekorder.endRecording();
    final fertig = bild.toImageSync((breite * fein).round(), (hoehe * fein).round());
    bild.dispose();
    return fertig;
  });
  canvas.drawRect(
    r,
    Paint()..shader = ui.ImageShader(kachel, TileMode.repeated, TileMode.repeated, Matrix4.diagonal3Values(1 / fein, 1 / fein, 1).storage, filterQuality: FilterQuality.medium),
  );
}

final _kacheln = <(Color, double), ui.Image>{};

/// Das leere Zeitungsblatt mit Knick in der Mitte und etwas Druckerschwärze, die durchscheint.
class Blattmaler extends CustomPainter {
  const Blattmaler({this.knick = true});
  final bool knick;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..color = zeitungspapier);
    // Die Rückseite scheint durch: blasse Zeilen, die nie jemand lesen kann.
    final z = math.Random(4);
    final zeilen = <Offset>[];
    for (var y = 30.0; y < size.height; y += 11) {
      for (var x = 20.0; x < size.width - 60; x += 190) {
        if (z.nextDouble() < 0.12) continue;
        zeilen
          ..add(Offset(x, y))
          ..add(Offset(x + 90 + z.nextDouble() * 78, y));
      }
    }
    canvas.drawPoints(
      ui.PointMode.lines,
      zeilen,
      Paint()
        ..color = const Color(0x06000000)
        ..strokeWidth = 3.4,
    );
    if (knick) {
      final m = size.height * 0.5;
      canvas.drawRect(
        Rect.fromLTWH(0, m - 26, size.width, 52),
        Paint()..shader = ui.Gradient.linear(Offset(0, m - 26), Offset(0, m + 26), const [Color(0x00000000), Color(0x10000000), Color(0x22FFFFFF), Color(0x00FFFFFF)], const [0, 0.5, 0.52, 1]),
      );
    }
    canvas.drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.72, const [Color(0x00000000), Color(0x2A5A3A10)], const [0.55, 1]));
  }

  @override
  bool shouldRepaint(Blattmaler alt) => alt.knick != knick;
}

/// Für Seiten, auf denen die ganze Zeitung liegt.
class ZuEcke extends StatelessWidget {
  const ZuEcke({super.key, required this.onZu});
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) => Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: onZu));
}
