import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Text, der Wörter nie mitten im Wort umbricht: Passt das längste Wort nicht in
/// die Breite (große Schrift, schmales Handy), wird die Schrift gerade so weit
/// verkleinert, dass es passt (höchstens auf 40 Prozent). Sonst ein gewöhnlicher [Text].
class GanzeWorte extends StatelessWidget {
  const GanzeWorte(this.text, {super.key, required this.style, this.textAlign, this.maxLines, this.zeilen});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;

  /// So viele Zeilen hat der Text Platz. Braucht er mehr, wird er kleiner statt abgeschnitten.
  final int? zeilen;

  static final _trenner = RegExp(r'\s+|(?<=-)');

  /// [style], so weit verkleinert, dass das längste Wort von [text] in [breite]
  /// passt. Gemessen wird mit dem Stil, den ein [Text] an dieser Stelle wirklich
  /// hat (einschließlich [DefaultTextStyle], z. B. dessen Laufweite), und mit der
  /// Schriftgröße des Systems. Für Stellen ohne [LayoutBuilder] (etwa unter
  /// [IntrinsicHeight]), die ihre Breite selbst kennen.
  static TextStyle passend(BuildContext context, String text, TextStyle style, double breite) {
    final wirksam = DefaultTextStyle.of(context).style.merge(style);
    final groesse = wirksam.fontSize;
    if (groesse == null || !breite.isFinite || breite <= 0) return style;
    final scaler = MediaQuery.textScalerOf(context);
    var breitestes = 0.0;
    for (final wort in text.split(_trenner)) {
      if (wort.isEmpty) continue;
      final tp = TextPainter(text: TextSpan(text: wort, style: wirksam), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout();
      if (tp.width > breitestes) breitestes = tp.width;
      tp.dispose();
    }
    // Etwas Luft: Kanten der Glyphen und Rundung beim Satz.
    if (breitestes <= breite - 1) return style;
    final faktor = (breite / breitestes * 0.97).clamp(0.4, 1.0);
    return style.copyWith(fontSize: groesse * faktor, letterSpacing: (wirksam.letterSpacing ?? 0) * faktor);
  }

  /// Wie [passend], und zusätzlich so klein, dass [text] in [zeilen] Zeilen steht.
  static TextStyle inZeilen(BuildContext context, String text, TextStyle style, double breite, int zeilen) {
    var s = passend(context, text, style, breite);
    final wirksam = DefaultTextStyle.of(context).style.merge(s), scaler = MediaQuery.textScalerOf(context);
    for (var faktor = 1.0; faktor > 0.6; faktor -= 0.04) {
      s = s.copyWith(fontSize: (wirksam.fontSize ?? 14) * faktor, letterSpacing: (wirksam.letterSpacing ?? 0) * faktor);
      final tp = TextPainter(text: TextSpan(text: text, style: wirksam.merge(s)), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: zeilen)..layout(maxWidth: breite - 1);
      final passt = !tp.didExceedMaxLines;
      tp.dispose();
      if (passt) break;
    }
    return s;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: !box.hasBoundedWidth
              ? style
              : zeilen == null
                  ? passend(context, text, style, box.maxWidth)
                  : inZeilen(context, text, style, box.maxWidth, zeilen!),
        ),
      );
}

/// Wortmarke „MORDAKTE“: Plakatschrift, davor der schräge Balken im Signalton. [groesse] ist die
/// Schriftgröße; mit [untertitel] steht darunter, was das Spiel ist.
class MordakteWortmarke extends StatelessWidget {
  const MordakteWortmarke({super.key, this.groesse = 30, this.untertitel = false});

  final double groesse;
  final bool untertitel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(color: f.signal, shape: MSchraege(schraege: groesse * 0.16, links: true)),
                child: SizedBox(width: groesse * 0.36, height: groesse * 0.74),
              ),
              SizedBox(width: groesse * 0.24),
              Text(l.appTitle, style: MRohSchrift.titel.copyWith(fontSize: groesse, height: 1, letterSpacing: groesse * 0.02)),
            ],
          ),
          if (untertitel) ...[
            SizedBox(height: groesse * 0.12),
            Text(l.appSubtitle, style: MRohSchrift.fliesstext.copyWith(fontSize: groesse * 0.26, height: 1.2, color: MRoh.tinteLeise)),
          ],
        ],
      ),
    );
  }
}

/// Fortschritt als Balken im Licht der Akte. Nur Bild; die Zahl steht daneben.
class TintenBalken extends StatelessWidget {
  const TintenBalken({super.key, required this.wert, this.hoehe = 8, this.farbe});

  /// 0 bis 1.
  final double wert;
  final double hoehe;

  /// Farbe der Füllung; ohne Angabe das Licht der Akte.
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: hoehe,
        width: double.infinity,
        child: DecoratedBox(
          decoration: ShapeDecoration(color: Colors.white.withValues(alpha: 0.12), shape: MSchraege(schraege: hoehe)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: wert.clamp(0.0, 1.0),
            child: wert <= 0 ? null : DecoratedBox(decoration: ShapeDecoration(color: farbe ?? f.akzent, shape: MSchraege(schraege: hoehe))),
          ),
        ),
      ),
    );
  }
}
