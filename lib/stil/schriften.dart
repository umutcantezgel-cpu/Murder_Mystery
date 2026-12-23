import 'package:flutter/widgets.dart';

/// Die Schriftfamilien des Spiels. Nur hier stehen Schriftnamen.
///
/// - **Plakat** (Big Shoulders Display, OFL): Titel, Knöpfe, Marken. Die Datei enthält nur
///   Versalien (`tool/schrift_plakat.py`), der Text selbst bleibt normal geschrieben.
/// - **Alegreya** (OFL): Erzählung, Aussagen, Zitate.
/// - **AlegreyaSans** (OFL): alles Bedienbare.
/// - **Inter** (OFL): mit „Klare Schrift“ für jeden Lese- und Bedientext.
/// - **Titel_…** (`assets/fonts/titel/`): je Akte ein eigener Schriftzug, siehe [aktentitel].
///
/// Für echte Papiere (Beweisstücke, Urkunde, Druck) bleiben **SpecialElite**, **CourierPrime**,
/// **Lora** und **Caveat** (alle OFL oder Apache 2.0).
///
/// Plakat, Alegreya, Lora und Caveat sind variable Schriften. Jede Rolle setzt deshalb
/// das Gewicht doppelt: als [FontWeight] und als Achse `wght`.
abstract final class MSchriftFamilie {
  static const titel = 'Plakat';
  static const erzaehlung = 'Alegreya';
  static const ui = 'AlegreyaSans';
  static const klar = 'Inter';

  // Nur auf echtem Papier (MDruckSchrift).
  static const papierLesen = 'Lora';
  static const papierMaschine = 'SpecialElite';
  static const papierTelegramm = 'CourierPrime';
  static const papierHand = 'Caveat';

  // Diese Rollen wechselt „Klare Schrift“.
  static String get lesen => MKlareSchrift.an ? klar : erzaehlung;
  static String get maschine => MKlareSchrift.an ? klar : ui;

  /// Der Schriftzug einer Akte auf ihrem Filmplakat; ohne Akte die Plakatschrift.
  static String aktentitel(String akte) => akte.isEmpty ? titel : 'Titel_$akte';
}

/// „Klare Schrift“: Lese- und Bedientexte erscheinen in Inter, leise Texte kräftiger.
/// Für alle, denen verspielte Schriften schwerfallen, und für den Blick vom Sofa.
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
      fontVariations: const {MSchriftFamilie.titel, MSchriftFamilie.erzaehlung, MSchriftFamilie.papierLesen, MSchriftFamilie.papierHand}.contains(familie)
          ? [FontVariation('wght', gewicht.toDouble())]
          : null,
      letterSpacing: laufweite,
      fontStyle: kursiv ? FontStyle.italic : FontStyle.normal,
      color: farbe,
    );
