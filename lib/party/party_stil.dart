import 'package:flutter/material.dart';

import '../stil/stil.dart';

export '../stil/widgets/roll_flaeche.dart' show RollFlaeche;

/// Schreibweisen des Partymodus (Gewölbekeller bei Nacht, warmes Kerzenlicht).
///
/// Die Werte kommen aus dem Designsystem `lib/stil/` ([MRoh], [MRohSchrift]);
/// diese Namen bleiben, damit die Party-Bildschirme nicht umgeschrieben
/// werden müssen. Neue Bildschirme verwenden [MFarben], [MSchrift] und
/// [MKnopf] direkt.
abstract final class Keller {
  static const nacht = MRoh.grund;
  static const nacht2 = MRoh.grund2;
  static const stein = MRoh.flaeche;
  static const steinHell = MRoh.flaecheHoch;
  static const linie = MRoh.linie;
  static const linieStark = MRoh.linieStark;
  static const kerze = MRoh.akzent;
  static const kerzeHell = MRoh.akzentHell;
  static const kerzeSchwach = MRoh.akzentSchwach;
  static const papier = MRoh.papier;
  static const papierGedaempft = MRoh.papierLeise;
  static const blaugrau = Color(0xFF6E7F92);
  static const gefahr = MRoh.gefahr;
  static const notlicht = Color(0xFF2FBF5A);

  static const schreibmaschine = MRohSchrift.anzeige;
  static const schrift = MRohSchrift.text;

  static const titel = MRohSchrift.titel;
  static const ueberschrift = MRohSchrift.ueberschrift;
  static TextStyle get text => MRohSchrift.fliesstext;
  static TextStyle get leise => MRohSchrift.leise;
  static const marke = MRohSchrift.marke;

  /// Erzählertext: groß und ruhig lesbar, auch für Vorlesende.
  static TextStyle get erzaehler => MRohSchrift.erzaehler;

  /// Maximale Inhaltsbreite auf großen Bildschirmen.
  static const breite = MMass.breite;
}

/// Seitenrahmen: Hintergrund, Kopf (Marke, Titel, Untertitel), Inhalt, Fuß mit
/// Aktionen. Dünner Mantel um [MRahmen].
class PartyRahmen extends StatelessWidget {
  const PartyRahmen({
    super.key,
    required this.child,
    this.marke,
    this.titel,
    this.untertitel,
    this.aktionen = const [],
    this.scroll = true,
    this.linkeSpalte,
    this.buehne = false,
    this.weit = false,
  });

  final Widget child;
  final String? marke;
  final String? titel;
  final String? untertitel;
  final List<Widget> aktionen;
  final bool scroll;

  /// Wie bei [MRahmen]: feste linke Spalte und Szene über die ganze rechte Seite.
  final Widget? linkeSpalte;
  final bool buehne;
  final bool weit;

  @override
  Widget build(BuildContext context) => MRahmen(
    marke: marke,
    titel: titel,
    untertitel: untertitel,
    aktionen: _mitHinweis(context, aktionen),
    scroll: scroll,
    linkeSpalte: linkeSpalte,
    buehne: buehne,
    weit: weit,
    child: child,
  );
}

/// Eine Filmszene des Abends ([MFilmszene]): wie [PartyRahmen] mit dem Satz im Fuß, dazu oben der
/// Verlauf der Nacht. [offen] lässt mehr oder weniger von der Kulisse sehen.
class PartySzene extends StatelessWidget {
  const PartySzene({
    super.key,
    this.bild,
    this.figuren,
    this.marke,
    this.titel,
    required this.text,
    this.aktionen = const [],
    this.onTippen,
    this.textBreite = 860,
    this.kulisse = 1,
    this.offen = 0.9,
    this.figurenTippbar = false,
    this.durchsichtig = false,
  });

  final Widget? bild;
  final Widget? figuren;
  final String? marke;
  final String? titel;
  final Widget text;
  final List<Widget> aktionen;
  final VoidCallback? onTippen;
  final double textBreite;

  /// Welche der vier Kulissen der Akte dahinter steht, solange es kein [bild] gibt.
  final int kulisse;
  final double offen;
  final bool figurenTippbar;

  /// Die Szene liegt über einer Karte: Der Ort dort ist das Bild.
  final bool durchsichtig;

  @override
  Widget build(BuildContext context) {
    final szene = MFilmszene(
      bild: bild,
      figuren: figuren,
      marke: marke,
      titel: titel,
      oben: MRahmenBeilage.streifenVon(context),
      text: text,
      aktionen: _mitHinweis(context, aktionen),
      onTippen: onTippen,
      textBreite: textBreite,
      figurenTippbar: figurenTippbar,
      durchsichtig: durchsichtig,
    );
    return durchsichtig ? szene : MKulisse(bild: kulisse, offen: offen, child: szene);
  }
}

/// Überschrift eines Abschnitts mitten auf einer Seite, darunter leise der [hinweis].
class Abschnittstitel extends StatelessWidget {
  const Abschnittstitel(this.titel, {super.key, this.hinweis});

  final String titel;
  final String? hinweis;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MMass.s16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const MSignalstrich(),
        const SizedBox(height: MMass.s8),
        Semantics(
          header: true,
          child: MGanzeWorte(titel, stil: context.schrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 34 : 27, height: 1.08)),
        ),
        if (hinweis case final h?) ...[const SizedBox(height: MMass.s4), Text(h, style: context.schrift.leise)],
      ],
    ),
  );
}

/// Ein Stichpunkt: ein kurzer Strich im Signalton, daneben der Text.
class Strichpunkt extends StatelessWidget {
  const Strichpunkt(this.text, {super.key, this.stil});

  final String text;
  final TextStyle? stil;

  @override
  Widget build(BuildContext context) {
    final s = stil ?? context.schrift.text;
    final linie = MediaQuery.textScalerOf(context).scale(s.fontSize ?? 17) * (s.height ?? 1.3);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: linie,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(width: 13, height: 3, color: context.farben.signal),
            ),
          ),
          Expanded(child: Text(text, style: s)),
        ],
      ),
    );
  }
}

/// Eine eigene Zeile vor den Knöpfen: Sie erklärt, warum „Weiter“ hier ruht.
List<Widget> _mitHinweis(BuildContext context, List<Widget> aktionen) {
  final hinweis = aktionen.isEmpty ? null : PartyFussHinweis.von(context);
  return [
    if (hinweis != null)
      Container(
        key: MRahmen.hinweisSchluessel,
        constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
        alignment: Alignment.centerLeft,
        child: Text(hinweis, style: context.schrift.leise),
      ),
    ...aktionen,
  ];
}

/// Ein Satz im Fuß jedes [PartyRahmen] vor den Knöpfen. Online sagt er etwa
/// „Dora führt weiter.“, wenn der Abschnitt fertig ist, aber ein anderes Gerät
/// den Abend weiterführt (Langer Abend M3). Ohne diesen Baustein darüber
/// bleibt der Fuß, wie er ist.
class PartyFussHinweis extends InheritedWidget {
  const PartyFussHinweis({super.key, required this.text, required super.child});

  /// Der Satz, sonst `null`.
  final String? text;

  static String? von(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PartyFussHinweis>()?.text;

  @override
  bool updateShouldNotify(PartyFussHinweis alt) => alt.text != text;
}

/// Knopf im Kellerstil. [haupt] ist der warme Hauptknopf, sonst ein ruhiger
/// Rahmenknopf. Dünner Mantel um [MKnopf] ([ganzeWorte] und [semantik] wie dort).
class PartyKnopf extends StatelessWidget implements RahmenKnopf {
  const PartyKnopf({super.key, required this.text, required this.onPressed, this.haupt = true, this.icon, this.ganzeWorte = false, this.semantik});

  final String text;
  final VoidCallback? onPressed;
  final bool haupt;
  final IconData? icon;
  final bool ganzeWorte;
  final String? semantik;

  @override
  bool get hauptaktion => haupt;

  @override
  bool get gesperrt => onPressed == null;

  @override
  Widget build(BuildContext context) =>
      MKnopf(text: text, onPressed: onPressed, art: haupt ? MKnopfArt.haupt : MKnopfArt.zweit, icon: icon, ganzeWorte: ganzeWorte, semantik: semantik);
}

/// Tafel: Fläche für zusammengehörige Inhalte. Dünner Mantel um [MTafel].
class PartyTafel extends StatelessWidget {
  const PartyTafel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.akzent});

  final Widget child;
  final EdgeInsets padding;

  /// Farbiger linker Rand (z. B. Farbcode einer Figur).
  final Color? akzent;

  @override
  Widget build(BuildContext context) => MTafel(padding: padding, akzent: akzent, child: child);
}

/// Kleiner Farbpunkt mit dem Farbcode einer Figur.
class FarbPunkt extends StatelessWidget {
  const FarbPunkt(this.farbe, {super.key, this.groesse = 14});
  final Color farbe;
  final double groesse;

  @override
  Widget build(BuildContext context) => Container(
    width: groesse,
    height: groesse,
    // Heller Rand, damit auch sehr dunkle Farbcodes auf dem dunklen Grund sichtbar sind (B7).
    decoration: BoxDecoration(
      color: farbe,
      shape: BoxShape.circle,
      border: Border.all(color: Keller.papierGedaempft, width: 1.5),
    ),
  );
}

/// Farben und Schriften des Themas: in einer Akte mit deren Akzent (Kerzenorange,
/// Spukcyan, Mondblau, Messing, Neon), sonst im Grundton Kerzenmessing. Die
/// Konstanten in [Keller] bleiben der Grundton; Bildschirme des Abends nehmen
/// diese Zugriffe, damit der Akzent der Akte sichtbar wird.
extension KellerThema on BuildContext {
  MFarben get farben => MFarben.von(this);
  MSchrift get schrift => MSchrift.von(this);
}
