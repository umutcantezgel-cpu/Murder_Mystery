import 'package:flutter/material.dart';

import '../ui/als_bild.dart' show Blende;
import 'tokens.dart';

/// Die schräge Kante von „Nachtkino“: Knöpfe, Marken und gewählte Reiter laufen rechts schräg aus.
class MSchraege extends OutlinedBorder {
  const MSchraege({super.side, this.schraege = 14, this.links = false});

  /// So weit läuft die rechte Kante unten ein.
  final double schraege;

  /// Auch die linke Kante schräg (Parallelogramm).
  final bool links;

  Path _pfad(Rect r) {
    final s = schraege.clamp(0, r.width / 3).toDouble();
    return Path()
      ..moveTo(r.left + (links ? s : 0), r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.right - s, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _pfad(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _pfad(rect.deflate(side.strokeInset));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_pfad(rect.deflate(side.width / 2)), side.toPaint()..style = PaintingStyle.stroke);
  }

  @override
  MSchraege copyWith({BorderSide? side}) => MSchraege(side: side ?? this.side, schraege: schraege, links: links);

  @override
  MSchraege scale(double t) => MSchraege(side: side.scale(t), schraege: schraege * t, links: links);

  @override
  bool operator ==(Object other) => other is MSchraege && other.side == side && other.schraege == schraege && other.links == links;

  @override
  int get hashCode => Object.hash(side, schraege, links);
}

/// Was in einem [AnimatedSwitcher] noch ausblendet, ohne das, was gerade wiederkommt: Wechselt
/// ein Bild schneller hin und zurück als die Blende dauert, stünde es sonst zweimal mit demselben
/// Schlüssel im Baum.
List<Widget> mVorher(Widget? jetzt, List<Widget> frueher) {
  final schon = {?jetzt?.key};
  return [
    for (final x in frueher.reversed)
      if (x.key == null || schon.add(x.key!)) x,
  ].reversed.toList();
}

/// Der übliche Stapel eines [AnimatedSwitcher] mit [mVorher].
Widget mBlendstapel(Widget? jetzt, List<Widget> frueher) => Stack(alignment: Alignment.center, children: [...mVorher(jetzt, frueher), ?jetzt]);

/// Wählt für alles darunter das Bild hinter der Seite: welche der vier Kulissen einer Akte
/// (1 bis 4), wie hell sie steht und, falls nötig, aus welcher Akte sie kommt.
class MKulisse extends InheritedWidget {
  const MKulisse({super.key, this.akte, this.bild = 1, this.offen = 0.35, required super.child});

  /// Andere Akte als die des Themas (die Startseite blättert durch alle).
  final String? akte;
  final int bild;

  /// 0: kaum zu sehen, 1: das Bild trägt die Seite (Plakat, Vorspann, Finale).
  final double offen;

  static MKulisse? von(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MKulisse>();

  @override
  bool updateShouldNotify(MKulisse alt) => alt.akte != akte || alt.bild != bild || alt.offen != offen;
}

/// Ein Raum der Spielwelt als Bild (`assets/kulissen/`, gebaut mit `tool/bild/kulissen.sh`).
/// Am PC gleitet die Kamera langsam darüber.
class Kulissenbild extends StatefulWidget {
  const Kulissenbild({super.key, required this.akte, this.bild = 1, this.ausrichtung = Alignment.center});

  final String akte;
  final int bild;
  final Alignment ausrichtung;

  /// Ohne Akte steht die Bibliothek von Ravensmoor hinter der Seite.
  static String pfad(String akte, int bild) => akte.isEmpty ? 'assets/kulissen/ravensmoor_4.webp' : 'assets/kulissen/${akte}_$bild.webp';

  /// Schaltet die Kamerafahrt ein (`main`); in Tests steht das Bild.
  static bool fahrt = false;

  @override
  State<Kulissenbild> createState() => _KulissenbildState();
}

class _KulissenbildState extends State<Kulissenbild> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 48));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final faehrt = Kulissenbild.fahrt && !MBewegung.ruhig(context) && MediaQuery.sizeOf(context).width >= 1100;
    if (faehrt && !_c.isAnimating) _c.repeat(reverse: true);
    if (!faehrt) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bild = Image.asset(
      Kulissenbild.pfad(widget.akte, widget.bild),
      key: ValueKey('${widget.akte}${widget.bild}'),
      fit: BoxFit.cover,
      alignment: widget.ausrichtung,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
    return ClipRect(
      child: AnimatedSwitcher(
        duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 700),
        layoutBuilder: (jetzt, frueher) => Stack(fit: StackFit.expand, children: [...mVorher(jetzt, frueher), ?jetzt]),
        transitionBuilder: (kind, auf) => Blende(deckung: auf, child: kind),
        child: AnimatedBuilder(
          key: ValueKey('${widget.akte}${widget.bild}'),
          animation: _c,
          child: bild,
          builder: (context, kind) {
            final t = Curves.easeInOut.transform(_c.value);
            return Transform.scale(scale: 1.03 + 0.07 * t, alignment: Alignment(-0.5 + t, 0.3 - 0.4 * t), child: kind);
          },
        ),
      ),
    );
  }
}

/// Steht vor einem Ort, bis er gezeichnet ist (`GameView.vorhang`): gedämpfte Kulisse, dazu
/// [text], wenn gerade nichts anderes auf der Seite steht. Ohne [akte] gilt das Bild hinter der Seite.
class MLadevorhang extends StatelessWidget {
  const MLadevorhang({super.key, this.akte, this.bild, this.text});

  final String? akte;
  final int? bild;
  final String? text;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Kulissenbild(
        akte: akte ?? MKulisse.von(context)?.akte ?? MFarben.von(context).akte,
        bild: bild ?? (akte == null ? MKulisse.von(context)?.bild : null) ?? 1,
      ),
      ColoredBox(color: MFarben.von(context).grund.withValues(alpha: 0.6)),
      // Unten, auf dunklem Grund: Mitten im Bild läge der Satz über Gesichtern und Möbeln.
      if (text case final text?)
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(MMass.s24, 72, MMass.s24, MMass.s32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [MFarben.von(context).grund.withValues(alpha: 0), MFarben.von(context).grund],
              ),
            ),
            child: Text(text, textAlign: TextAlign.center, style: MSchrift.von(context).text),
          ),
        ),
    ],
  );
}

/// Fläche einer Tafel: dunkles Glas in der Farbe der Akte.
class MTafelGrund extends StatelessWidget {
  const MTafelGrund({super.key, required this.child, this.ton, this.staerke = 0.92, this.gewaehlt = false, this.rand});

  final Widget child;

  /// Mischt die Fläche mit dieser Farbe (z. B. eine Meldung im Licht der Akte).
  final Color? ton;

  /// Deckkraft; über einem offenen Bild etwas weniger.
  final double staerke;
  final bool gewaehlt;
  final Color? rand;

  @override
  Widget build(BuildContext context) {
    final f = MFlaeche.hellVon(context) ? Theme.of(context).extension<MFarben>() ?? MFarben.mordakte : MFarben.von(context);
    var grund = gewaehlt ? f.flaecheHoch : f.flaeche;
    if (ton != null) grund = Color.lerp(grund, ton, 0.16)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(grund, Colors.white, 0.05)!.withValues(alpha: staerke),
            grund.withValues(alpha: staerke),
          ],
        ),
        borderRadius: BorderRadius.circular(MMass.r6),
        border: Border.all(color: gewaehlt ? f.akzent : rand ?? Colors.white.withValues(alpha: 0.09), width: gewaehlt ? 2 : 1),
        boxShadow: gewaehlt ? [BoxShadow(color: f.akzent.withValues(alpha: 0.28), blurRadius: 24)] : null,
      ),
      child: child,
    );
  }
}

/// Der kleine schräge Balken im Signalton, der über Titeln steht.
class MSignalstrich extends StatelessWidget {
  const MSignalstrich({super.key, this.breite = 46, this.hoehe = 7, this.farbe});

  final double breite;
  final double hoehe;
  final Color? farbe;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: farbe ?? MFarben.von(context).signal,
      shape: MSchraege(schraege: hoehe * 0.9),
    ),
    child: SizedBox(width: breite, height: hoehe),
  );
}
