import 'package:flutter/material.dart';

import 'flaeche.dart';
import 'schriften.dart';

export 'flaeche.dart';
export 'schriften.dart';

/// Rohwerte des Mordakte-Stils („Nachtkino“): dunkler Saal, Licht aus dem Projektor, ein Signalton.
/// Jede Akte ist ein Film mit eigener Farbe (siehe `AkteStil`); diese Werte gelten ohne Akte.
abstract final class MRoh {
  // Der Saal.
  static const grund = Color(0xFF0B0C16);
  static const grund2 = Color(0xFF141624);
  static const flaeche = Color(0xFF1D2032);
  static const flaecheHoch = Color(0xFF2C3047);
  static const linie = Color(0x2EFFFFFF);
  static const linieStark = Color(0x73FFFFFF);

  /// Schrift auf dunklem Grund.
  static const papier = Color(0xFFF7F2E8);
  static const papierLeise = Color(0xFFC3BECB);

  /// Leiser Text mit „Klare Schrift“.
  static const papierLeiseKlar = Color(0xFFE2DEE6);

  /// Licht des Projektors: Marken, Hervorhebungen, Links.
  static const akzent = Color(0xFFFFB94A);
  static const akzentHell = Color(0xFFFFD58C);
  static const akzentSchwach = Color(0x33FFB94A);

  /// Schriftfarbe auf einer Akzentfläche.
  static const akzentAuf = Color(0xFF1A1006);

  /// Signalton der Hauptknöpfe und seine Schrift.
  static const signal = Color(0xFFDD3A2B);
  static const signalAuf = Color(0xFFFFFFFF);

  static const gefahr = Color(0xFFE2465A);
  static const erfolg = Color(0xFF6CC579);
  static const warnung = Color(0xFFF0B45C);
  static const geist = Color(0xFFA9D6D9);

  // Seltenheiten der Karten.
  static const zinn = Color(0xFFB4BBC6);
  static const messing = Color(0xFFE2BC45);
  static const blutgold = Color(0xFFE89B3C);

  static const nachtOben = Color(0xFF171A2E);
  static const schwarz = Color(0xFF05060B);

  // Schrift und Töne auf Tafeln ([MBlatt]). Im Kino ist die Tafel dunkel, die Schrift hell.
  static const tinte = papier;
  static const tinteLeise = papierLeise;
  static const tinteBlau = akzentHell;
  static const stempelRot = Color(0xFFFF7463);
  static const blatt = flaeche;
  static const blattSchatten = grund2;
  static const karteikarte = Color(0xFF242840);
  static const manila = flaecheHoch;
  static const manilaDunkel = grund2;
  static const kork = Color(0xFF171A2A);
  static const korkDunkel = grund;

  /// Metall an Uhr, Schild und Pokal.
  static const messingHell = Color(0xFFFFE3A6);
  static const messingMitte = Color(0xFFDFAE4C);
  static const messingDunkel = Color(0xFF7A5414);

  static const leder = grund2;
  static const lederHell = flaeche;
}

/// Echtes Papier: Beweisstücke, Fotos, Urkunde, alles zum Ausdrucken. Nur dort steht dunkle
/// Schrift auf hellem Grund ([MFlaeche.papier]).
abstract final class MDruck {
  static const blatt = Color(0xFFF2EBDD);
  static const blattSchatten = Color(0xFFD9CDB5);
  static const karteikarte = Color(0xFFF7F3EA);
  static const tinte = Color(0xFF2A211B);
  static const tinteLeise = Color(0xFF6B5C4C);
  static const tinteLeiseKlar = Color(0xFF46392D);
  static const tinteBlau = Color(0xFF233F7A);
  static const rot = Color(0xFFA3242F);
  static const linieBlau = Color(0x55557BB8);
  static const linieRot = Color(0x88C2414B);
}

/// Rohwerte der Schriften: Plakat für Titel und Knöpfe, Alegreya für Erzähltes, Alegreya Sans für
/// Bedienbares. Die Schriftnamen stehen in `schriften.dart` ([MSchriftFamilie]).
abstract final class MRohSchrift {
  /// Titelschrift (Plakat, Versalien).
  static const anzeige = MSchriftFamilie.titel;

  /// Lesetext (Alegreya, mit „Klare Schrift“ Inter).
  static String get lesen => MSchriftFamilie.lesen;

  /// Einträge und Etiketten (Alegreya Sans, mit „Klare Schrift“ Inter).
  static String get maschine => MSchriftFamilie.maschine;

  /// Bedientext (Alegreya Sans).
  static const text = MSchriftFamilie.ui;

  static const titel = TextStyle(
    fontFamily: anzeige,
    fontSize: 42,
    height: 1.0,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation('wght', 900)],
    letterSpacing: 0.2,
    color: MRoh.papier,
  );
  static const ueberschrift = TextStyle(
    fontFamily: anzeige,
    fontSize: 27,
    height: 1.08,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
    letterSpacing: 0.4,
    color: MRoh.papier,
  );
  static const _fliesstext = TextStyle(
    fontFamily: MSchriftFamilie.erzaehlung,
    fontSize: 19,
    height: 1.46,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: MRoh.papier,
  );
  static const _leise = TextStyle(fontFamily: text, fontSize: 16, height: 1.36, color: MRoh.papierLeise);
  static const marke = TextStyle(
    fontFamily: anzeige,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    letterSpacing: 1.8,
    color: MRoh.akzent,
  );

  /// Erzählertext: groß und ruhig lesbar, auch für Vorlesende.
  static const _erzaehler = TextStyle(
    fontFamily: MSchriftFamilie.erzaehlung,
    fontSize: 23,
    height: 1.48,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: MRoh.papier,
  );

  /// Vorspann, Schlagzeile, Urteil.
  static const aufmacher = TextStyle(
    fontFamily: anzeige,
    fontSize: 56,
    height: 0.96,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation('wght', 900)],
    color: MRoh.papier,
  );

  /// Köpfe von Abschnitten („Was ich weiß“).
  static const _zwischentitel = TextStyle(
    fontFamily: anzeige,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    letterSpacing: 0.9,
    color: MRoh.papier,
  );

  /// Aussagen und Zitate (echte Kursive).
  static const _kursiv = TextStyle(
    fontFamily: MSchriftFamilie.erzaehlung,
    fontSize: 19.5,
    height: 1.42,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: MRoh.papier,
  );

  /// Etiketten und Einträge.
  static const _schreibmaschine = TextStyle(fontFamily: text, fontSize: 17, height: 1.35, fontWeight: FontWeight.w500, color: MRoh.papier);

  /// Meldungen aus dem Spiel (Telegramm, Funk).
  static const _telegramm = TextStyle(fontFamily: text, fontSize: 17, height: 1.4, fontWeight: FontWeight.w500, letterSpacing: 0.3, color: MRoh.papier);

  /// Randbemerkung der Ermittlung.
  static const _handschrift = TextStyle(
    fontFamily: MSchriftFamilie.erzaehlung,
    fontSize: 20,
    height: 1.3,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: MRoh.akzentHell,
  );

  /// Beschriftung der Knöpfe.
  static const knopf = TextStyle(
    fontFamily: anzeige,
    fontSize: 21,
    height: 1.1,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
    letterSpacing: 0.7,
  );

  // Die Rollen, die „Klare Schrift“ ändert.
  static TextStyle get fliesstext => MKlareSchrift.an ? _klar(_fliesstext, 17) : _fliesstext;
  static TextStyle get erzaehler => MKlareSchrift.an ? _klar(_erzaehler, 20) : _erzaehler;
  static TextStyle get kursiv => MKlareSchrift.an ? _klar(_kursiv, 17) : _kursiv;
  static TextStyle get zwischentitel => MKlareSchrift.an ? _klar(_zwischentitel, 16, FontWeight.w600) : _zwischentitel;
  static TextStyle get schreibmaschine => MKlareSchrift.an ? _klar(_schreibmaschine, 15) : _schreibmaschine;
  static TextStyle get telegramm => MKlareSchrift.an ? _klar(_telegramm, 15) : _telegramm;
  static TextStyle get handschrift => MKlareSchrift.an ? _klar(_handschrift, 17) : _handschrift;
  static TextStyle get leise => MKlareSchrift.an ? _klar(_leise, 14).copyWith(color: MRoh.papierLeiseKlar) : _leise;

  static TextStyle _klar(TextStyle s, double groesse, [FontWeight gewicht = FontWeight.w400]) => s.copyWith(
        fontFamily: MSchriftFamilie.klar,
        fontSize: groesse,
        height: 1.45,
        fontWeight: gewicht,
        fontStyle: FontStyle.normal,
        letterSpacing: 0,
        fontVariations: const [],
      );
}

/// Die Schriftrollen für Inhalte auf Tafeln ([MBlatt]), als Konstanten.
abstract final class MPapierSchrift {
  static TextStyle get titel => MRohSchrift.titel;
  static TextStyle get ueberschrift => MRohSchrift.ueberschrift;
  static TextStyle get text => MRohSchrift.fliesstext;
  static TextStyle get leise => MRohSchrift.leise;
  static TextStyle get marke => MRohSchrift.marke;
  static TextStyle get erzaehler => MRohSchrift.erzaehler;
  static TextStyle get aufmacher => MRohSchrift.aufmacher;
  static TextStyle get zwischentitel => MRohSchrift.zwischentitel;
  static TextStyle get kursiv => MRohSchrift.kursiv;
  static TextStyle get maschine => MRohSchrift.schreibmaschine;
  static TextStyle get telegramm => MRohSchrift.telegramm;
  static TextStyle get hand => MRohSchrift.handschrift;
}

/// Schriften für echtes Papier ([MDruck]): Schreibmaschine, Buchschrift, Füller.
abstract final class MDruckSchrift {
  static TextStyle _stil(String familie, double groesse, double zeile, {Color farbe = MDruck.tinte, int gewicht = 400}) => MKlareSchrift.an
      ? mStil(MSchriftFamilie.klar, groesse: groesse, zeile: groesse * zeile, gewicht: gewicht, farbe: farbe)
      : mStil(familie, groesse: groesse, zeile: groesse * zeile, gewicht: gewicht, farbe: farbe);

  static TextStyle get text => _stil(MSchriftFamilie.papierLesen, 17, 1.5);
  static TextStyle get maschine => _stil(MSchriftFamilie.papierMaschine, 15, 1.45);
  static TextStyle get telegramm => _stil(MSchriftFamilie.papierTelegramm, 15, 1.45);
  static TextStyle get hand => _stil(MSchriftFamilie.papierHand, 22, 1.2, farbe: MDruck.tinteBlau, gewicht: 600);
  static TextStyle get leise => _stil(MSchriftFamilie.ui, 15, 1.35, farbe: MKlareSchrift.an ? MDruck.tinteLeiseKlar : MDruck.tinteLeise);
  static TextStyle get titel => MRohSchrift.titel.copyWith(color: MDruck.tinte);
  static TextStyle get ueberschrift => MRohSchrift.ueberschrift.copyWith(color: MDruck.tinte);
}

/// Farben des Spiels als ThemeExtension. Eine Akte überschreibt nur Akzent und
/// Hintergrundton (siehe `AkteStil`), die übrigen Farben bleiben gleich.
@immutable
class MFarben extends ThemeExtension<MFarben> {
  const MFarben({
    this.grund = MRoh.grund,
    this.grund2 = MRoh.grund2,
    this.flaeche = MRoh.flaeche,
    this.flaecheHoch = MRoh.flaecheHoch,
    this.linie = MRoh.linie,
    this.linieStark = MRoh.linieStark,
    this.papier = MRoh.papier,
    this.papierLeise = MRoh.papierLeise,
    this.tinte = MRoh.tinte,
    this.akzent = MRoh.akzent,
    this.akzentHell = MRoh.akzentHell,
    this.akzentSchwach = MRoh.akzentSchwach,
    this.akzentAuf = MRoh.akzentAuf,
    this.akzent2 = MRoh.akzentHell,
    this.gefahr = MRoh.gefahr,
    this.erfolg = MRoh.erfolg,
    this.warnung = MRoh.warnung,
    this.geist = MRoh.geist,
    this.zinn = MRoh.zinn,
    this.messing = MRoh.messing,
    this.blutgold = MRoh.blutgold,
    this.nachtOben = MRoh.nachtOben,
    this.schein = MRoh.akzent,
    this.signal = MRoh.signal,
    this.signalAuf = MRoh.signalAuf,
    this.akte = '',
  });

  /// Der Saal ohne Film.
  static const mordakte = MFarben();

  final Color grund;
  final Color grund2;
  final Color flaeche;
  final Color flaecheHoch;
  final Color linie;
  final Color linieStark;
  final Color papier;
  final Color papierLeise;

  /// Tintenfarbe auf Papier.
  final Color tinte;
  final Color akzent;
  final Color akzentHell;
  final Color akzentSchwach;

  /// Schrift auf einer Akzentfläche.
  final Color akzentAuf;

  /// Zweiter Akzent einer Akte (z. B. das Neon-Rosa von Blue Palm).
  final Color akzent2;
  final Color gefahr;
  final Color erfolg;
  final Color warnung;
  final Color geist;
  final Color zinn;
  final Color messing;
  final Color blutgold;

  /// Obere Tönung des Hintergrunds.
  final Color nachtOben;

  /// Farbe des warmen Scheins am oberen Rand.
  final Color schein;

  /// Fläche und Schrift der Hauptknöpfe.
  final Color signal;
  final Color signalAuf;

  /// Kennung der Akte, deren Farben das sind; leer ohne Akte. Der Hintergrund wählt danach das Bild.
  final String akte;

  /// Farben des nächsten [Theme]; ohne Erweiterung der Grundton. Auf Papier
  /// ([MFlaeche] hell) die Tintenfarben ([aufPapier]).
  static MFarben von(BuildContext context) {
    final f = Theme.of(context).extension<MFarben>() ?? mordakte;
    return MFlaeche.hellVon(context) ? f.aufPapier() : f;
  }

  /// Dieselben Rollen auf hellem Papier: Text wird Tinte, Akzente werden zur
  /// dunklen Akzenttinte, Flächen werden Papiertöne. So lesen Bildschirme, die
  /// `papier` als Schriftfarbe nehmen, auf einem Blatt automatisch richtig.
  MFarben aufPapier() {
    final tinteAkzent = Color.lerp(signal, MDruck.tinte, 0.35)!;
    return copyWith(
      grund: MDruck.karteikarte,
      grund2: MDruck.blatt,
      flaeche: Color.lerp(MDruck.blatt, MDruck.blattSchatten, 0.45),
      flaecheHoch: Color.lerp(MDruck.blatt, MDruck.blattSchatten, 0.75),
      linie: MDruck.tinte.withValues(alpha: 0.18),
      linieStark: MDruck.tinte.withValues(alpha: 0.38),
      papier: MDruck.tinte,
      papierLeise: MDruck.tinteLeise,
      tinte: MDruck.tinte,
      akzent: tinteAkzent,
      akzentHell: tinteAkzent,
      akzentSchwach: akzent.withValues(alpha: 0.22),
      akzent2: Color.lerp(akzent2, MDruck.tinte, 0.45),
      gefahr: MDruck.rot,
      erfolg: const Color(0xFF2F6B37),
      warnung: const Color(0xFF9A5B12),
      geist: const Color(0xFF2F6F76),
    );
  }

  /// Farbe einer Seltenheit (zinn, messing, blutgold).
  Color seltenheit(int stufe) => switch (stufe) {
        0 => zinn,
        1 => messing,
        _ => blutgold,
      };

  @override
  MFarben copyWith({
    Color? grund,
    Color? grund2,
    Color? flaeche,
    Color? flaecheHoch,
    Color? linie,
    Color? linieStark,
    Color? papier,
    Color? papierLeise,
    Color? tinte,
    Color? akzent,
    Color? akzentHell,
    Color? akzentSchwach,
    Color? akzentAuf,
    Color? akzent2,
    Color? gefahr,
    Color? erfolg,
    Color? warnung,
    Color? geist,
    Color? zinn,
    Color? messing,
    Color? blutgold,
    Color? nachtOben,
    Color? schein,
    Color? signal,
    Color? signalAuf,
    String? akte,
  }) =>
      MFarben(
        grund: grund ?? this.grund,
        grund2: grund2 ?? this.grund2,
        flaeche: flaeche ?? this.flaeche,
        flaecheHoch: flaecheHoch ?? this.flaecheHoch,
        linie: linie ?? this.linie,
        linieStark: linieStark ?? this.linieStark,
        papier: papier ?? this.papier,
        papierLeise: papierLeise ?? this.papierLeise,
        tinte: tinte ?? this.tinte,
        akzent: akzent ?? this.akzent,
        akzentHell: akzentHell ?? this.akzentHell,
        akzentSchwach: akzentSchwach ?? this.akzentSchwach,
        akzentAuf: akzentAuf ?? this.akzentAuf,
        akzent2: akzent2 ?? this.akzent2,
        gefahr: gefahr ?? this.gefahr,
        erfolg: erfolg ?? this.erfolg,
        warnung: warnung ?? this.warnung,
        geist: geist ?? this.geist,
        zinn: zinn ?? this.zinn,
        messing: messing ?? this.messing,
        blutgold: blutgold ?? this.blutgold,
        nachtOben: nachtOben ?? this.nachtOben,
        schein: schein ?? this.schein,
        signal: signal ?? this.signal,
        signalAuf: signalAuf ?? this.signalAuf,
        akte: akte ?? this.akte,
      );

  @override
  MFarben lerp(ThemeExtension<MFarben>? other, double t) {
    if (other is! MFarben) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return MFarben(
      grund: l(grund, other.grund),
      grund2: l(grund2, other.grund2),
      flaeche: l(flaeche, other.flaeche),
      flaecheHoch: l(flaecheHoch, other.flaecheHoch),
      linie: l(linie, other.linie),
      linieStark: l(linieStark, other.linieStark),
      papier: l(papier, other.papier),
      papierLeise: l(papierLeise, other.papierLeise),
      tinte: l(tinte, other.tinte),
      akzent: l(akzent, other.akzent),
      akzentHell: l(akzentHell, other.akzentHell),
      akzentSchwach: l(akzentSchwach, other.akzentSchwach),
      akzentAuf: l(akzentAuf, other.akzentAuf),
      akzent2: l(akzent2, other.akzent2),
      gefahr: l(gefahr, other.gefahr),
      erfolg: l(erfolg, other.erfolg),
      warnung: l(warnung, other.warnung),
      geist: l(geist, other.geist),
      zinn: l(zinn, other.zinn),
      messing: l(messing, other.messing),
      blutgold: l(blutgold, other.blutgold),
      nachtOben: l(nachtOben, other.nachtOben),
      schein: l(schein, other.schein),
      signal: l(signal, other.signal),
      signalAuf: l(signalAuf, other.signalAuf),
      akte: t < 0.5 ? akte : other.akte,
    );
  }
}

/// Schriften des Spiels als ThemeExtension (Rollen wie [MRohSchrift]), in den Farben der Akte.
/// Auf echtem Papier ([MFlaeche.papier]) in Tinte.
@immutable
class MSchrift extends ThemeExtension<MSchrift> {
  const MSchrift({
    required this.titel,
    required this.ueberschrift,
    required this.text,
    required this.leise,
    required this.marke,
    required this.erzaehler,
    required this.aufmacher,
    required this.zwischentitel,
    required this.kursiv,
    required this.maschine,
    required this.telegramm,
    required this.hand,
    required this.knopf,
  });

  static MSchrift get standard => MSchrift.fuer(MFarben.mordakte);

  /// Schriften mit den Farben von [f] (eine Akte färbt Titel und Marke um).
  factory MSchrift.fuer(MFarben f) => MSchrift(
        titel: MRohSchrift.titel.copyWith(color: f.papier),
        ueberschrift: MRohSchrift.ueberschrift.copyWith(color: f.papier),
        text: MRohSchrift.fliesstext.copyWith(color: f.papier),
        leise: MRohSchrift.leise.copyWith(color: _leise(f)),
        marke: MRohSchrift.marke.copyWith(color: f.akzent),
        erzaehler: MRohSchrift.erzaehler.copyWith(color: f.papier),
        aufmacher: MRohSchrift.aufmacher.copyWith(color: f.papier),
        zwischentitel: MRohSchrift.zwischentitel.copyWith(color: f.papier),
        kursiv: MRohSchrift.kursiv.copyWith(color: f.papier),
        maschine: MRohSchrift.schreibmaschine.copyWith(color: f.papier),
        telegramm: MRohSchrift.telegramm.copyWith(color: f.papier),
        hand: f.papier == MDruck.tinte ? MDruckSchrift.hand : MRohSchrift.handschrift.copyWith(color: f.akzentHell),
        knopf: MRohSchrift.knopf,
      );

  static Color _leise(MFarben f) => switch (f.papierLeise) {
        final c when !MKlareSchrift.an => c,
        MDruck.tinteLeise => MDruck.tinteLeiseKlar,
        _ => MRoh.papierLeiseKlar,
      };

  /// Titel einer Seite.
  final TextStyle titel;

  /// Überschrift.
  final TextStyle ueberschrift;

  /// Fließtext.
  final TextStyle text;

  /// Leiser Text.
  final TextStyle leise;

  /// Marke über einem Titel.
  final TextStyle marke;

  /// Erzählertext.
  final TextStyle erzaehler;

  /// Vorspann, Schlagzeile, Urteil.
  final TextStyle aufmacher;

  /// Köpfe von Abschnitten.
  final TextStyle zwischentitel;

  /// Aussagen und Zitate.
  final TextStyle kursiv;

  /// Etiketten und Einträge.
  final TextStyle maschine;

  /// Meldungen aus dem Spiel.
  final TextStyle telegramm;

  /// Randbemerkung der Ermittlung.
  final TextStyle hand;

  /// Beschriftung der Knöpfe.
  final TextStyle knopf;

  /// Schriften des nächsten [Theme]; auf Papier in Tintenfarben.
  static MSchrift von(BuildContext context) {
    if (MFlaeche.hellVon(context)) return MSchrift.fuer(MFarben.von(context));
    return Theme.of(context).extension<MSchrift>() ?? standard;
  }

  @override
  MSchrift copyWith({
    TextStyle? titel,
    TextStyle? ueberschrift,
    TextStyle? text,
    TextStyle? leise,
    TextStyle? marke,
    TextStyle? erzaehler,
    TextStyle? aufmacher,
    TextStyle? zwischentitel,
    TextStyle? kursiv,
    TextStyle? maschine,
    TextStyle? telegramm,
    TextStyle? hand,
    TextStyle? knopf,
  }) =>
      MSchrift(
        titel: titel ?? this.titel,
        ueberschrift: ueberschrift ?? this.ueberschrift,
        text: text ?? this.text,
        leise: leise ?? this.leise,
        marke: marke ?? this.marke,
        erzaehler: erzaehler ?? this.erzaehler,
        aufmacher: aufmacher ?? this.aufmacher,
        zwischentitel: zwischentitel ?? this.zwischentitel,
        kursiv: kursiv ?? this.kursiv,
        maschine: maschine ?? this.maschine,
        telegramm: telegramm ?? this.telegramm,
        hand: hand ?? this.hand,
        knopf: knopf ?? this.knopf,
      );

  @override
  MSchrift lerp(ThemeExtension<MSchrift>? other, double t) {
    if (other is! MSchrift) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return MSchrift(
      titel: l(titel, other.titel),
      ueberschrift: l(ueberschrift, other.ueberschrift),
      text: l(text, other.text),
      leise: l(leise, other.leise),
      marke: l(marke, other.marke),
      erzaehler: l(erzaehler, other.erzaehler),
      aufmacher: l(aufmacher, other.aufmacher),
      zwischentitel: l(zwischentitel, other.zwischentitel),
      kursiv: l(kursiv, other.kursiv),
      maschine: l(maschine, other.maschine),
      telegramm: l(telegramm, other.telegramm),
      hand: l(hand, other.hand),
      knopf: l(knopf, other.knopf),
    );
  }
}

/// Maße des Spiels: Abstände 4/8/12/16/20/24/32, kleine Radien 3/4/6/8, Inhaltsbreite
/// 760 und das Seitenverhältnis einer Spielkarte (63:88).
@immutable
class MMass extends ThemeExtension<MMass> {
  const MMass({this.inhaltsBreite = breite, this.kartenVerhaeltnis = kartenSeiten});

  static const standard = MMass();

  // Abstände.
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  // Radien.
  static const r6 = 3.0;
  static const r10 = 4.0;
  static const r14 = 6.0;
  static const r20 = 8.0;

  /// Größte Inhaltsbreite auf großen Bildschirmen.
  static const breite = 760.0;

  /// Breite zu Höhe einer Spielkarte (63 × 88 mm).
  static const kartenSeiten = 63 / 88;

  /// Mindestgröße einer Tippfläche.
  static const tippflaeche = 48.0;

  final double inhaltsBreite;
  final double kartenVerhaeltnis;

  static MMass von(BuildContext context) => Theme.of(context).extension<MMass>() ?? standard;

  @override
  MMass copyWith({double? inhaltsBreite, double? kartenVerhaeltnis}) =>
      MMass(inhaltsBreite: inhaltsBreite ?? this.inhaltsBreite, kartenVerhaeltnis: kartenVerhaeltnis ?? this.kartenVerhaeltnis);

  @override
  MMass lerp(ThemeExtension<MMass>? other, double t) => other is MMass ? other : this;
}

/// Bewegung des Spiels: 150 / 280 / 450 ms. Mit „Bewegung reduzieren“
/// ([ruhig]) sind alle Dauern null; kein Schimmern, kein Flackern.
@immutable
class MBewegung extends ThemeExtension<MBewegung> {
  const MBewegung({
    this.dauerSchnell = const Duration(milliseconds: 150),
    this.dauerNormal = const Duration(milliseconds: 280),
    this.dauerLangsam = const Duration(milliseconds: 450),
    this.kurve = Curves.easeOutCubic,
  });

  static const standard = MBewegung();

  final Duration dauerSchnell;
  final Duration dauerNormal;
  final Duration dauerLangsam;
  final Curve kurve;

  static MBewegung von(BuildContext context) => Theme.of(context).extension<MBewegung>() ?? standard;

  /// Soll sich nichts bewegen? Gilt, wenn das System „Bewegung reduzieren“ meldet.
  static bool ruhig(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// 150 ms, ruhig: 0.
  static Duration schnell(BuildContext context) => ruhig(context) ? Duration.zero : von(context).dauerSchnell;

  /// 280 ms, ruhig: 0.
  static Duration normal(BuildContext context) => ruhig(context) ? Duration.zero : von(context).dauerNormal;

  /// 450 ms, ruhig: 0.
  static Duration langsam(BuildContext context) => ruhig(context) ? Duration.zero : von(context).dauerLangsam;

  @override
  MBewegung copyWith({Duration? dauerSchnell, Duration? dauerNormal, Duration? dauerLangsam, Curve? kurve}) => MBewegung(
        dauerSchnell: dauerSchnell ?? this.dauerSchnell,
        dauerNormal: dauerNormal ?? this.dauerNormal,
        dauerLangsam: dauerLangsam ?? this.dauerLangsam,
        kurve: kurve ?? this.kurve,
      );

  @override
  MBewegung lerp(ThemeExtension<MBewegung>? other, double t) => other is MBewegung ? other : this;
}
