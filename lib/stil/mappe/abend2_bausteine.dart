import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tokens.dart';
import 'blatt.dart';
import 'material.dart';

/// Bausteine der Abendbildschirme (Karte, Würfel, Funde, Anklage, Finale):
/// Beweisanhänger mit Öse und Schnur, gemalte Würfel, eine rollbare Karteikarte
/// als Dialog, ein Korkbrett mit freier Höhe und das Erinnerungsfoto in Sepia.
///
/// Alles ist reine Darstellung: Zierde bleibt für den Bildschirmleser stumm,
/// Muster kommen aus [MaterialZufall] und hängen nie vom Spielstand ab.

/// Papier eines Beweisanhängers: heller Karton zwischen Manila und Aktenpapier.
const _anhaengerKarton = Color(0xFFE6D2AB);

/// Beweisanhänger: ein Kartonetikett mit abgeschrägten Ecken, Messingöse und
/// Schnur. Oben steht eine Schreibmaschinenzeile (z. B. „Beweisstück Nr. 03“),
/// darunter eine Perforation und der Inhalt in Tinte.
class MBeweisanhaenger extends StatelessWidget {
  const MBeweisanhaenger({super.key, required this.child, this.kopf, this.neigung = 0, this.samen = 5});

  final Widget child;

  /// Schreibmaschinenzeile unter der Öse, in Originalschreibung.
  final String? kopf;
  final double neigung;
  final int samen;

  /// Platz über dem Etikett, in dem die Schnur hängt.
  static const fadenRaum = 24.0;

  @override
  Widget build(BuildContext context) {
    final inhalt = MFlaeche.papier(
      child: Builder(
        builder: (context) => DefaultTextStyle.merge(
          style: MSchrift.von(context).text,
          child: IconTheme.merge(
            data: IconThemeData(color: MFarben.von(context).papier),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (kopf != null) ...[
                  Text(
                    kopf!,
                    textAlign: TextAlign.center,
                    style: MDruckSchrift.maschine.copyWith(fontSize: 13, letterSpacing: 1.4, color: MDruck.rot),
                  ),
                  const SizedBox(height: 8),
                  const MPerforation(),
                  const SizedBox(height: 14),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
    Widget etikett = CustomPaint(
      painter: _AnhaengerMaler(samen: samen),
      child: Padding(padding: const EdgeInsets.fromLTRB(20, fadenRaum + 42, 20, 20), child: inhalt),
    );
    etikett = RepaintBoundary(child: etikett);
    return neigung == 0 ? etikett : Transform.rotate(angle: neigung, child: etikett);
  }
}

class _AnhaengerMaler extends CustomPainter {
  _AnhaengerMaler({required this.samen});

  final int samen;

  static const _fase = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const oben = MBeweisanhaenger.fadenRaum;
    final w = size.width;
    final h = size.height;
    final form = Path()
      ..moveTo(_fase, oben)
      ..lineTo(w - _fase, oben)
      ..lineTo(w, oben + _fase)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..lineTo(0, oben + _fase)
      ..close();
    canvas.drawShadow(form, Colors.black, 7, false);
    final flaeche = Rect.fromLTRB(0, oben, w, h);
    final grund = _anhaengerKarton;
    canvas.save();
    canvas.clipPath(form);
    canvas.drawRect(
      flaeche,
      Paint()
        ..shader = ui.Gradient.linear(
          flaeche.topLeft,
          flaeche.bottomRight,
          [Color.lerp(grund, Colors.white, 0.3)!, grund, Color.lerp(grund, const Color(0xFFB08A4A), 0.35)!],
          const [0, 0.55, 1],
        ),
    );
    // Kartonfasern.
    final z = MaterialZufall(samen * 4099 + w.round() * 7 + h.round());
    final faser = Paint()
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;
    final n = (w * (h - oben) / 240).clamp(20, 900).toInt();
    for (var i = 0; i < n; i++) {
      final p = Offset(z.naechste() * w, oben + z.naechste() * (h - oben));
      final l = z.zwischen(3, 9);
      faser.color = (z.naechste() < 0.5 ? const Color(0xFFB08A4A) : Colors.white).withValues(alpha: z.zwischen(0.05, 0.14));
      canvas.drawLine(p, p + Offset(l, l * z.zwischen(-0.12, 0.12)), faser);
    }
    // Verstärkungsring um die Öse.
    final oese = Offset(w / 2, oben + 20);
    canvas.drawCircle(oese, 14, Paint()..color = Color.lerp(grund, const Color(0xFFB08A4A), 0.3)!);
    canvas.drawCircle(
      oese,
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = MDruck.tinte.withValues(alpha: 0.2),
    );
    // Abgegriffener Rand.
    canvas.drawPath(
      form,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0x3A8A6A3A),
    );
    canvas.restore();
    // Messingöse mit Loch.
    final ring = Rect.fromCircle(center: oese, radius: 7.5);
    canvas.drawCircle(oese, 7.5, Paint()..shader = messingVerlauf().createShader(ring));
    canvas.drawCircle(
      oese,
      7.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = MRoh.messingDunkel,
    );
    canvas.drawCircle(oese, 3.6, Paint()..color = MRoh.schwarz.withValues(alpha: 0.9));
    // Schnur: zwei Stränge aus dem Loch, die oben aus dem Bild laufen.
    final schnur = [
      Path()
        ..moveTo(oese.dx - 1, oese.dy)
        ..cubicTo(oese.dx - 6, oese.dy - 16, oese.dx - 24, oben - 6, oese.dx - 40, 0),
      Path()
        ..moveTo(oese.dx + 1, oese.dy - 2)
        ..cubicTo(oese.dx + 10, oben - 2, oese.dx - 12, 10, oese.dx - 28, 0),
    ];
    for (final s in schnur) {
      canvas.drawPath(
        s.shift(const Offset(1.5, 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = Colors.black.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
      );
      canvas.drawPath(
        s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFE7DBBE),
      );
      canvas.drawPath(
        s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = const Color(0xFF9C8A62),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnhaengerMaler alt) => alt.samen != samen;
}

/// Gestrichelte Tintenlinie (Perforation eines Etiketts, Abriss eines Belegs).
class MPerforation extends StatelessWidget {
  const MPerforation({super.key, this.farbe});

  final Color? farbe;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 2,
        child: CustomPaint(painter: _PerforationMaler(farbe ?? MDruck.tinte.withValues(alpha: 0.35))),
      );
}

class _PerforationMaler extends CustomPainter {
  _PerforationMaler(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = farbe
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var x = 1.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(math.min(x + 3.5, size.width), size.height / 2), p);
    }
  }

  @override
  bool shouldRepaint(covariant _PerforationMaler alt) => alt.farbe != farbe;
}

/// Karteikarte als rollbarer Dialog: Schreibmaschinenzeile, Titel in Playfair,
/// darunter rollender Inhalt und Knöpfe. Anders als `MKarteikartenDialog`
/// darf der Inhalt lang sein (Listen, Notizbuch) und der Titel umbrechen.
class MKarteiFenster extends StatelessWidget {
  const MKarteiFenster({
    super.key,
    required this.titel,
    required this.inhalt,
    this.marke,
    this.aktionen = const [],
    this.art = PapierArt.karteikarte,
  });

  final String titel;
  final Widget inhalt;

  /// Schreibmaschinenzeile über dem Titel (Formularkopf).
  final String? marke;
  final List<Widget> aktionen;

  /// Karteikarte oder Notizblock.
  final PapierArt art;

  @override
  Widget build(BuildContext context) {
    final breite = MediaQuery.sizeOf(context).width;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: titel,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: breite < 400 ? 12 : 40, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: MBlatt(
            art: art,
            padding: EdgeInsets.fromLTRB(breite < 400 ? 18 : 26, 22, breite < 400 ? 18 : 26, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (marke != null) ...[
                  Text(marke!, style: MSchrift.von(context).marke),
                  const SizedBox(height: 4),
                ],
                MGanzwortText(titel, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 30)),
                const SizedBox(height: 12),
                Flexible(child: SingleChildScrollView(child: inhalt)),
                if (aktionen.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 8, children: aktionen),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/// Überschrift, die nie mitten im Wort bricht: Passt ihr längstes Wort nicht
/// in die Breite (schmale Geräte, große Schrift), wird die Schrift so weit
/// kleiner, dass es passt, höchstens bis [minFaktor]. Umbrochen wird nur
/// zwischen Wörtern. Sonst ein gewöhnlicher [Text] mit [style].
class MGanzwortText extends StatelessWidget {
  const MGanzwortText(this.text, {super.key, required this.style, this.textAlign, this.minFaktor = 0.55});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  /// Kleinster Anteil der Schriftgröße, auf den verkleinert wird.
  final double minFaktor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final stil = DefaultTextStyle.of(context).style.merge(style);
          final groesse = stil.fontSize ?? 14;
          var faktor = 1.0;
          if (box.hasBoundedWidth && box.maxWidth > 0) {
            final scaler = MediaQuery.textScalerOf(context);
            final richtung = Directionality.of(context);
            var breitestes = 0.0;
            for (final wort in text.split(RegExp(r'\s+'))) {
              if (wort.isEmpty) continue;
              final tp = TextPainter(text: TextSpan(text: wort, style: stil), textDirection: richtung, textScaler: scaler, maxLines: 1)..layout();
              breitestes = math.max(breitestes, tp.width);
              tp.dispose();
            }
            // Ein Hauch Luft, damit Rundungen beim Umbruch das Wort nicht doch teilen.
            if (breitestes > box.maxWidth) faktor = math.max(minFaktor, box.maxWidth / breitestes * 0.97);
          }
          return Text(text, textAlign: textAlign, style: faktor == 1 ? style : style.copyWith(fontSize: groesse * faktor));
        },
      );
}

