import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_rahmen.dart' show RahmenNebensache;

/// Bausteine für Formulare auf Papier: Ankreuzfelder, Formularzeilen, ein
/// Regler mit Messingknauf, Registerreiter für Schritte und eine Messingskala.
/// Sie gehören zur Ermittlungsmappe (siehe `lib/stil/stil.dart`), werden aber
/// direkt importiert.

/// Eine Wahl auf einem Formular: „Zutreffendes ankreuzen“. Jede Möglichkeit ist
/// ein Kästchen mit Schreibmaschinentext; die gewählte trägt ein Tintenkreuz.
///
/// Für den Bildschirmleser ist jede Möglichkeit ein Knopf mit ihrem Text, der
/// gewählte ist ausgewählt (wie die Segmente eines Auswahlknopfs).
class MAnkreuzWahl<T> extends StatelessWidget {
  const MAnkreuzWahl({super.key, required this.optionen, required this.gewaehlt, required this.onWahl});

  /// Werte und Beschriftungen in Lesereihenfolge.
  final List<(T, String)> optionen;
  final T gewaehlt;
  final ValueChanged<T> onWahl;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: MMass.s20,
    runSpacing: 0,
    children: [for (final (wert, text) in optionen) MAnkreuzFeld(text: text, gewaehlt: wert == gewaehlt, onTap: () => onWahl(wert))],
  );
}

/// Ein einzelnes Ankreuzfeld (siehe [MAnkreuzWahl]).
class MAnkreuzFeld extends StatelessWidget {
  const MAnkreuzFeld({super.key, required this.text, required this.gewaehlt, required this.onTap});

  final String text;
  final bool gewaehlt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final papier = MFlaeche.hellVon(context);
    final schrift = papier ? MPapierSchrift.maschine : MRohSchrift.schreibmaschine;
    return Semantics(
      button: true,
      selected: gewaehlt,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      label: text,
      onTap: onTap,
      excludeSemantics: true,
      // Eigene durchsichtige Fläche: der Druckschatten liegt auf dem Papier, nicht unter ihm.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: (papier ? MRoh.tinte : MRoh.papier).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(3),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
            child: Padding(
              padding: const EdgeInsets.only(right: MMass.s4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MKaestchen(gewaehlt: gewaehlt),
                  const SizedBox(width: 10),
                  Flexible(child: Text(text, style: schrift)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Formularkopf auf Papier in roter Schreibmaschine (z. B. „PERSONEN AM TISCH“).
///
/// Der Text erscheint unverändert (Versalien setzt der Aufrufer). Lange Wörter
/// brechen nicht mitten im Wort (siehe [MWortfest]).
class MFormkopf extends StatelessWidget {
  const MFormkopf(this.text, {super.key, this.textAlign = TextAlign.start});

  final String text;
  final TextAlign textAlign;

  static TextStyle _stil(BuildContext context) => MPapierSchrift.zwischentitel.copyWith(color: MFarben.von(context).akzent);

  @override
  Widget build(BuildContext context) => MWortfest(text, style: _stil(context), textAlign: textAlign);
}

/// Ein Text, der nie mitten im Wort bricht: Mehrere Wörter umbrechen wie
/// gewohnt; ist ein einzelnes Wort breiter als die Zeile (schmaler Bildschirm,
/// große Schrift, lange deutsche Wörter wie „Grundschullehrerin“), wird der
/// ganze Text so weit kleiner gesetzt, dass dieses Wort passt.
class MWortfest extends StatelessWidget {
  const MWortfest(this.text, {super.key, required this.style, this.textAlign = TextAlign.start});

  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var stil = style;
      final groesse = style.fontSize;
      if (groesse != null && box.maxWidth.isFinite && box.maxWidth > 0) {
        final scaler = MediaQuery.textScalerOf(context);
        final richtung = Directionality.of(context);
        var breitestes = 0.0;
        for (final wort in text.split(RegExp(r'\s+'))) {
          if (wort.isEmpty) continue;
          final tp = TextPainter(text: TextSpan(text: wort, style: style), textDirection: richtung, textScaler: scaler, maxLines: 1)..layout();
          breitestes = math.max(breitestes, tp.width);
          tp.dispose();
        }
        if (breitestes > box.maxWidth) {
          // Etwas Luft, damit Rundungen der Schriftbreite das Wort nicht doch umbrechen.
          final faktor = box.maxWidth / breitestes * 0.97;
          final abstand = style.letterSpacing;
          stil = style.copyWith(fontSize: groesse * faktor, letterSpacing: abstand == null ? null : abstand * faktor);
        }
      }
      return Text(text, textAlign: textAlign, style: stil);
    },
  );
}
/// Ankreuzkästchen: leer umrandet, gewählt gefüllt mit Haken.
class MKaestchen extends StatelessWidget {
  const MKaestchen({super.key, required this.gewaehlt, this.groesse = 24});

  final bool gewaehlt;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        width: groesse,
        height: groesse,
        decoration: BoxDecoration(
          color: gewaehlt ? f.akzent : null,
          borderRadius: BorderRadius.circular(MMass.r6),
          border: Border.all(color: gewaehlt ? f.akzent : f.linieStark, width: 1.6),
        ),
        child: gewaehlt ? Icon(Icons.check_rounded, size: groesse * 0.8, color: f.akzentAuf) : null,
      ),
    );
  }
}

/// Eingabefeld als Formularzeile auf Papier: ein heller Hauch mit Tintenlinie
/// darunter, im Fokus eine Linie in Füllertinte.
InputDecoration mPapierFeld(String platzhalter) {
  OutlineInputBorder rand(Color farbe, double breite) =>
      OutlineInputBorder(borderSide: BorderSide(color: farbe, width: breite), borderRadius: BorderRadius.circular(MMass.r6));
  return InputDecoration(
    hintText: platzhalter,
    hintStyle: MPapierSchrift.leise,
    isDense: true,
    filled: true,
    fillColor: Colors.black.withValues(alpha: 0.28),
    contentPadding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
    border: rand(MRoh.linieStark, 1),
    enabledBorder: rand(MRoh.linieStark.withValues(alpha: 0.35), 1.2),
    disabledBorder: rand(MRoh.linie, 1),
    focusedBorder: rand(MRoh.akzentHell, 2),
    errorBorder: rand(MRoh.stempelRot, 1.4),
    focusedErrorBorder: rand(MRoh.stempelRot, 2),
  );
}
/// Schieberegler in den Farben der Akte.
class MPapierRegler extends StatelessWidget {
  const MPapierRegler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 6,
        activeTrackColor: f.akzent,
        inactiveTrackColor: f.papier.withValues(alpha: 0.2),
        activeTickMarkColor: f.akzentAuf.withValues(alpha: 0.6),
        inactiveTickMarkColor: f.papier.withValues(alpha: 0.4),
        tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 1.6),
        thumbColor: f.papier,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
        overlayColor: f.akzentSchwach,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
      ),
      child: child,
    );
  }
}
/// Schrittanzeige: Balken je Schritt, der aktuelle breit und benannt.
class MRegisterSchritte extends StatelessWidget implements RahmenNebensache {
  const MRegisterSchritte({super.key, required this.namen, required this.aktuell, this.semantik, this.farbe});

  final List<String> namen;
  final int aktuell;
  final String? semantik;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final licht = farbe ?? f.akzent;
    // Die Schrift wächst nur begrenzt mit, die volle Angabe steht in [semantik].
    return Semantics(
      container: true,
      label: semantik,
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${aktuell + 1}/${namen.length}  ${namen[aktuell]}', maxLines: 1, overflow: TextOverflow.ellipsis, style: MRohSchrift.zwischentitel.copyWith(color: f.papier)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < namen.length; i++)
                  Expanded(
                    flex: i == aktuell ? 3 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: AnimatedContainer(
                        duration: MBewegung.normal(context),
                        height: 6,
                        decoration: ShapeDecoration(color: i <= aktuell ? licht : f.papier.withValues(alpha: 0.2), shape: const MSchraege(schraege: 5)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
/// Balken mit Teilstrichen für einen Wert von 0 bis 1.
class MMessingSkala extends StatelessWidget {
  const MMessingSkala({super.key, required this.wert, this.hoehe = 14, this.fuellung = MRoh.akzent, this.teile = 10});

  final double wert;
  final double hoehe;
  final Color fuellung;
  final int teile;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: hoehe,
      width: double.infinity,
      child: CustomPaint(painter: _SkalaMaler(wert: wert.clamp(0.0, 1.0), fuellung: fuellung, teile: teile)),
    ),
  );
}
class _SkalaMaler extends CustomPainter {
  _SkalaMaler({required this.wert, required this.fuellung, required this.teile});

  final double wert;
  final Color fuellung;
  final int teile;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final feld = (size.width + 3) / teile;
    for (var i = 0; i < teile; i++) {
      final x = i * feld;
      final form = const MSchraege(schraege: 5, links: true).getOuterPath(Rect.fromLTWH(x, 0, feld - 1, size.height));
      canvas.drawPath(form, Paint()..color = fuellung.withValues(alpha: 0.18));
      final voll = (wert * teile - i).clamp(0.0, 1.0);
      if (voll <= 0) continue;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x, 0, (feld - 1) * voll, size.height));
      canvas.drawPath(form, Paint()..color = fuellung);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SkalaMaler alt) => alt.wert != wert || alt.fuellung != fuellung || alt.teile != teile;
}
