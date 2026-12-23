import 'package:flutter/widgets.dart';

/// Die Schriftfamilien der Ermittlungsmappe. Nur hier stehen Schriftnamen.
///
/// - **Playfair** (Playfair Display, OFL): Titel, Schlagzeilen und Messingschilder.
/// - **Lora** (OFL): Lesetext mit echter Kursive.
/// - **SpecialElite** (Apache 2.0): Schreibmaschine, die Identität von Mordakte.
/// - **CourierPrime** (OFL): klare Schreibmaschine für Telegramme und „Klare Schrift“.
/// - **Caveat** (OFL): Handschrift für Randnotizen des Detektivs.
/// - **Inter** (OFL): kleine funktionale Texte, mit „Klare Schrift“ auch Lesetext und Schreibmaschine.
/// - **KlarHand**: Inter in der Laufweite von Caveat (`tool/schrift_klar.py`), für Randnotizen mit „Klare Schrift“.
///
/// Playfair, Lora und Caveat sind variable Schriften. Jede Rolle setzt deshalb
/// das Gewicht doppelt: als [FontWeight] und als Achse `wght`.
abstract final class MSchriftFamilie {
  static const titel = 'Playfair';
  static const lesenLora = 'Lora';
  static const maschineElite = 'SpecialElite';
  static const telegrammCourier = 'CourierPrime';
  static const handCaveat = 'Caveat';
  static const ui = 'Inter';
  static const handKlar = 'KlarHand';

  // Diese Rollen wechselt „Klare Schrift“.
  static String get lesen => MKlareSchrift.an ? ui : lesenLora;
  static String get maschine => MKlareSchrift.an ? ui : maschineElite;
  static String get telegramm => MKlareSchrift.an ? ui : telegrammCourier;
  static String get hand => MKlareSchrift.an ? handKlar : handCaveat;
}

/// „Klare Schrift“: Schreibmaschine, Handschrift und Lesetext erscheinen in Inter, leise Texte
/// kräftiger. Für alle, denen verspielte Schriften schwerfallen, und für den Blick vom Sofa.
/// Die Ersatzschriften laufen so breit wie die Originale, die Aufteilung der Seiten bleibt.
abstract final class MKlareSchrift {
  static final ValueNotifier<bool> schalter = ValueNotifier(false);

  static bool get an => schalter.value;

  /// Kursive für ganze Absätze; mit „Klare Schrift“ steht der Text gerade.
  static FontStyle get kursive => an ? FontStyle.normal : FontStyle.italic;

  /// Schaltet um und baut alles Sichtbare neu: Die meisten Stile kommen nicht über das Theme.
  static void setze(bool wert) {
    if (schalter.value == wert) return;
    schalter.value = wert;
    void neu(Element e) {
      e.markNeedsBuild();
      e.visitChildren(neu);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(neu);
  }
}

/// Ein Stil mit Gewicht als [FontWeight] und als variable Achse.
TextStyle mStil(
  String familie, {
  required double groesse,
  double? zeile,
  int gewicht = 400,
  double laufweite = 0,
  bool kursiv = false,
  Color? farbe,
}) =>
    TextStyle(
      fontFamily: familie,
      fontSize: groesse,
      height: zeile == null ? null : zeile / groesse,
      fontWeight: FontWeight.values[((gewicht ~/ 100) - 1).clamp(0, 8)],
      fontVariations: familie == MSchriftFamilie.titel || familie == MSchriftFamilie.lesen || familie == MSchriftFamilie.hand
          ? [FontVariation('wght', gewicht.toDouble())]
          : null,
      letterSpacing: laufweite,
      fontStyle: kursiv ? FontStyle.italic : FontStyle.normal,
      color: farbe,
    );
