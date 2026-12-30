import 'package:flutter/material.dart';

import 'tokens.dart';

/// Das Material-Thema des Spiels (dunkel, Material 3) aus den Tokens.
ThemeData buildMordakteTheme({AkteStil? akte}) {
  final f = akte?.farben(MFarben.mordakte) ?? MFarben.mordakte;
  final schrift = MSchrift.fuer(f);
  final scheme = ColorScheme.dark(
    primary: f.akzent,
    onPrimary: f.akzentAuf,
    secondary: f.gefahr,
    onSecondary: f.papier,
    tertiary: f.geist,
    onTertiary: f.grund,
    error: f.gefahr,
    onError: f.papier,
    surface: f.grund2,
    onSurface: f.papier,
    onSurfaceVariant: f.papierLeise,
    surfaceContainerLowest: f.grund,
    surfaceContainerLow: f.grund2,
    surfaceContainer: f.flaeche,
    surfaceContainerHigh: f.flaecheHoch,
    surfaceContainerHighest: f.flaecheHoch,
    outline: f.linieStark,
    outlineVariant: f.linie,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: MRohSchrift.text,
    scaffoldBackgroundColor: f.grund,
    canvasColor: f.grund,
    splashFactory: InkSparkle.splashFactory,
  );
  final knopfForm = RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r10));
  const mindest = Size(MMass.tippflaeche, MMass.tippflaeche);
  return base.copyWith(
    extensions: <ThemeExtension<dynamic>>[f, schrift, const MMass(), const MBewegung()],
    textTheme: base.textTheme.apply(fontFamily: MRohSchrift.text, bodyColor: f.papier, displayColor: f.papier),
    dividerTheme: DividerThemeData(color: f.linie, space: 1, thickness: 1),
    dialogTheme: DialogThemeData(
      barrierColor: Colors.black.withValues(alpha: 0.78),
      backgroundColor: f.flaeche,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r14), side: BorderSide(color: f.linie)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: f.flaecheHoch,
      contentTextStyle: TextStyle(fontFamily: MRohSchrift.text, color: f.papier),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: f.grund2,
      hintStyle: schrift.leise,
      border: _feldRand(f.linieStark),
      enabledBorder: _feldRand(f.linieStark),
      focusedBorder: _feldRand(f.akzent, breite: 1.6),
    ),
    // Ein feiner Strich am Rand, kein Balken über dem Bild.
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith((z) => z.contains(WidgetState.hovered) || z.contains(WidgetState.dragged) ? 7 : 3),
      thumbColor: WidgetStateProperty.resolveWith((z) => z.contains(WidgetState.dragged) ? f.signal : f.papier.withValues(alpha: z.contains(WidgetState.hovered) ? 0.5 : 0.26)),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
      radius: Radius.zero,
      crossAxisMargin: 2,
      mainAxisMargin: 2,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: f.flaecheHoch,
        borderRadius: BorderRadius.circular(MMass.r6),
        border: Border.all(color: f.linie),
      ),
      textStyle: TextStyle(fontFamily: MRohSchrift.text, fontSize: 13, color: f.papier),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: f.signal,
        foregroundColor: f.signalAuf,
        disabledBackgroundColor: f.flaecheHoch,
        disabledForegroundColor: f.papierLeise,
        minimumSize: mindest,
        shape: knopfForm,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: f.papier,
        side: BorderSide(color: f.linieStark),
        minimumSize: mindest,
        shape: knopfForm,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: f.akzentHell, minimumSize: mindest, shape: knopfForm),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: f.akzent,
      inactiveTrackColor: f.flaecheHoch,
      thumbColor: f.akzent,
      overlayColor: f.akzentSchwach,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? f.akzent : f.papierLeise),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? f.akzentSchwach : f.flaecheHoch),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: f.akzent),
  );
}

OutlineInputBorder _feldRand(Color farbe, {double breite = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(MMass.r10),
      borderSide: BorderSide(color: farbe, width: breite),
    );

/// Die Farben einer Akte. Jede Akte ist ein eigener Film: Nacht, Licht und Signalton gehören ihr
/// allein; Schriften und Maße bleiben überall gleich.
@immutable
class AkteStil {
  const AkteStil({
    required this.id,
    required this.akzent,
    required this.akzentHell,
    required this.hintergrund,
    required this.nacht,
    required this.signal,
    this.signalAuf = MRoh.signalAuf,
    this.akzent2,
    this.sigel = '',
  });

  /// Kennung der Akte (`schlosskeller`, `gewoelbe`, …).
  final String id;

  /// Licht dieser Nacht: Marken, Hervorhebungen, Links.
  final Color akzent;
  final Color akzentHell;

  /// Farbe des Filmplakats und des oberen Bildrands.
  final Color hintergrund;

  /// Der dunkle Grund aller Seiten.
  final Color nacht;

  /// Fläche und Schrift der Hauptknöpfe.
  final Color signal;
  final Color signalAuf;

  /// Zweiter Akzent (z. B. das Rosa von Blue Palm); sonst der helle Akzent.
  final Color? akzent2;

  /// Kürzel für das Siegel der Akte (zwei Buchstaben, kein Satz).
  final String sigel;

  Color get akzentSchwach => akzent.withValues(alpha: 0.2);

  static const _dunkleSchrift = Color(0xFF1B1204);

  /// Der leere Saal, wenn keine Akte bekannt ist.
  static const kerzenmessing = AkteStil(
    id: '',
    akzent: MRoh.akzent,
    akzentHell: MRoh.akzentHell,
    hintergrund: MRoh.nachtOben,
    nacht: MRoh.grund,
    signal: MRoh.signal,
    sigel: 'M',
  );

  /// Die lange Geschichte „Die andere Hälfte“: ein Schwarzweißfilm mit einem roten Faden.
  static const haelfte = AkteStil(
    id: 'haelfte',
    akzent: Color(0xFFE6D6BC),
    akzentHell: Color(0xFFF6ECDA),
    hintergrund: Color(0xFF2B2C31),
    nacht: Color(0xFF0C0C0F),
    signal: Color(0xFFC8142D),
    sigel: 'DH',
  );

  /// Beschattungen: nasses Pflaster, Laternen und ein Schwarzweißfilm in der Kamera.
  static const strasse = AkteStil(
    id: 'strasse',
    akzent: Color(0xFFE8AE4A),
    akzentHell: Color(0xFFFFD58A),
    hintergrund: Color(0xFF2B3B40),
    nacht: Color(0xFF0A1013),
    signal: Color(0xFFE0533F),
    sigel: 'BS',
  );

  /// Freie Altstadt: ein heller Nachmittag, blauer Himmel über roten Dächern.
  static const altstadt = AkteStil(
    id: 'altstadt',
    akzent: Color(0xFFF2C14E),
    akzentHell: Color(0xFFFFE09A),
    hintergrund: Color(0xFF2F7391),
    nacht: Color(0xFF0B1A22),
    signal: Color(0xFFC64A2B),
    sigel: 'FA',
  );

  /// Das Puppenhaus: Tapete auf einem Dachboden, Lampenlicht aus sechsunddreißig kleinen Zimmern.
  static const puppenhaus = AkteStil(
    id: 'puppenhaus',
    akzent: Color(0xFFF5B95C),
    akzentHell: Color(0xFFFFDDA0),
    hintergrund: Color(0xFF6B3358),
    nacht: Color(0xFF140A12),
    signal: Color(0xFFD8472F),
    sigel: 'PH',
  );

  /// Der Ohrenzeuge: dunkles Studio, das Licht der Aussteuerung.
  static const ohrenzeuge = AkteStil(
    id: 'ohrenzeuge',
    akzent: Color(0xFFE8A24A),
    akzentHell: Color(0xFFFFD79A),
    hintergrund: Color(0xFF173A3C),
    nacht: Color(0xFF070F11),
    signal: Color(0xFFC8502E),
    akzent2: Color(0xFFE77F8E),
    sigel: 'OZ',
  );

  /// Auf Sendung: Holz und Vorhang im Funkhaus, die rote Lampe über der Tür.
  static const aufSendung = AkteStil(
    id: 'auf_sendung',
    akzent: Color(0xFFF2B04E),
    akzentHell: Color(0xFFFFE0A3),
    hintergrund: Color(0xFF7A3420),
    nacht: Color(0xFF150A08),
    signal: Color(0xFFE0402C),
    akzent2: Color(0xFF8FC7B4),
    sigel: 'AS',
  );

  /// Der Peilwagen: Schneelicht über der Stadt, gelbe Fenster, der Zeiger rot.
  static const peilwagen = AkteStil(
    id: 'peilwagen',
    akzent: Color(0xFFE9A84C),
    akzentHell: Color(0xFFFFDC9A),
    hintergrund: Color(0xFF1D4358),
    nacht: Color(0xFF070E14),
    signal: Color(0xFFD8452E),
    akzent2: Color(0xFF8FE0C8),
    sigel: 'PW',
  );

  /// Dein Büro: grüne Tapete, Messing und der Kachelofen.
  static const buero = AkteStil(
    id: 'buero',
    akzent: Color(0xFFF0B45A),
    akzentHell: Color(0xFFFFDC9C),
    hintergrund: Color(0xFF2C5A4B),
    nacht: Color(0xFF0C130F),
    signal: Color(0xFFD24A2C),
    sigel: 'DB',
  );

  /// Das Rätselkabinett: Nussbaum, Messing und ein grün bespannter Tisch.
  static const kabinett = AkteStil(
    id: 'kabinett',
    akzent: Color(0xFFE9B04E),
    akzentHell: Color(0xFFFFDE9E),
    hintergrund: Color(0xFF5A3420),
    nacht: Color(0xFF150C08),
    signal: Color(0xFFD9552F),
    sigel: 'RK',
  );

  /// Das falsche Alibi: Ziegelrot wie ein Bühnenvorhang, dazu das Türkis der verdeckten Karten.
  static const alibi = AkteStil(
    id: 'alibi',
    akzent: Color(0xFFFFCB6B),
    akzentHell: Color(0xFFFFE6B0),
    hintergrund: Color(0xFF85372C),
    nacht: Color(0xFF1A0B0A),
    signal: Color(0xFF177C79),
    sigel: 'FL',
  );

  /// Der Augenzeuge: Nachtblau über den Gleisen, dazu das warme Licht aus den Zugfenstern.
  static const augenzeuge = AkteStil(
    id: 'augenzeuge',
    akzent: Color(0xFFFFC766),
    akzentHell: Color(0xFFFFE7B4),
    hintergrund: Color(0xFF243766),
    nacht: Color(0xFF080C1B),
    signal: Color(0xFFC8402F),
    sigel: 'AZ',
  );

  /// Der bunte Abend: ein pflaumenfarbener Vorhang, goldene Fransen und Rampenlicht.
  static const bunterabend = AkteStil(
    id: 'bunterabend',
    akzent: Color(0xFFFFCB5C),
    akzentHell: Color(0xFFFFE9B0),
    hintergrund: Color(0xFF6C2650),
    nacht: Color(0xFF170A14),
    signal: Color(0xFFD9482F),
    akzent2: Color(0xFF6CC4B8),
    sigel: 'BA',
  );

  /// Die große Bühne: das Wohnzimmer am Abend, Nussbaum und das warme Licht vom Fernseher.
  static const grosseBuehne = AkteStil(
    id: 'grosse_buehne',
    akzent: Color(0xFFFFC65A),
    akzentHell: Color(0xFFFFE6AE),
    hintergrund: Color(0xFF7A3560),
    nacht: Color(0xFF1A0A17),
    signal: Color(0xFFD9482F),
    akzent2: Color(0xFF5DB3A8),
    sigel: 'GB',
  );

  /// Das Haus Unruh: Pflaumenblau und Messing, wie die Tapete im Flur.
  static const unruh = AkteStil(
    id: 'unruh',
    akzent: Color(0xFFE2B45A),
    akzentHell: Color(0xFFF9E2AA),
    hintergrund: Color(0xFF4A3168),
    nacht: Color(0xFF140D1C),
    signal: Color(0xFFC8402F),
    akzent2: Color(0xFF8FBF8A),
    sigel: 'HU',
  );

  /// Das Gerücht: Petrol wie die Tinte in der Druckerei, dazu Koralle und gelbes Lampenlicht.
  static const geruecht = AkteStil(
    id: 'geruecht',
    akzent: Color(0xFFFFCB5E),
    akzentHell: Color(0xFFFFE8AE),
    hintergrund: Color(0xFF14595C),
    nacht: Color(0xFF071617),
    signal: Color(0xFFD9512F),
    akzent2: Color(0xFFF08A6B),
    sigel: 'GR',
  );

  /// Hotel Sonderbar: Weinrot wie die Uniform des Nachtportiers, Messing und die grüne Lampe.
  static const hotel = AkteStil(
    id: 'hotel',
    akzent: Color(0xFFF0B750),
    akzentHell: Color(0xFFFFE6AC),
    hintergrund: Color(0xFF6E1F2C),
    nacht: Color(0xFF18080C),
    signal: Color(0xFFCB4630),
    akzent2: Color(0xFF6FC29B),
    sigel: 'HS',
  );

  /// Gesucht!: Kork und Packpapier wie die Wand mit den Steckbriefen, dazu das Grün der Schreibtischlampe.
  static const gesucht = AkteStil(
    id: 'gesucht',
    akzent: Color(0xFFFFCF66),
    akzentHell: Color(0xFFFFEBB8),
    hintergrund: Color(0xFF8E4C17),
    nacht: Color(0xFF190D05),
    signal: Color(0xFF1C7A68),
    akzent2: Color(0xFF9CCB7A),
    sigel: 'GE',
  );

  /// Blinde Passagiere: das Petrol des Meeres am Abend, Messing und das Rot des Rettungsrings.
  static const passagiere = AkteStil(
    id: 'passagiere',
    akzent: Color(0xFFF2C14E),
    akzentHell: Color(0xFFFFE9AE),
    hintergrund: Color(0xFF0E5A66),
    nacht: Color(0xFF04161C),
    signal: Color(0xFFD9533C),
    akzent2: Color(0xFF7FC8C2),
    sigel: 'BP',
  );

  /// Die Elstern: das Königsblau der Schlafwagen, Messing und das Rot des Signals.
  static const elstern = AkteStil(
    id: 'elstern',
    akzent: Color(0xFFF0BE48),
    akzentHell: Color(0xFFFFE7A8),
    hintergrund: Color(0xFF1F3F7D),
    nacht: Color(0xFF090F24),
    signal: Color(0xFFC8402E),
    akzent2: Color(0xFF93B4E8),
    sigel: 'EL',
  );

  /// Vogelfrei: Winterabend im Wartesaal, Nussholz, Ofenglut und das Blau der Schneenacht hinter den Scheiben.
  static const vogelfrei = AkteStil(
    id: 'vogelfrei',
    akzent: Color(0xFFF2B24C),
    akzentHell: Color(0xFFFFE2A6),
    hintergrund: Color(0xFF6A4027),
    nacht: Color(0xFF1C0F0A),
    signal: Color(0xFFCF4A2B),
    akzent2: Color(0xFFA9C7E8),
    sigel: 'VF',
  );

  /// Der Butler war’s!: Pflaumenblau wie die Tapete im Salon, Messing vom Klingelbrett und das Rot der Fliege.
  static const butler = AkteStil(
    id: 'butler',
    akzent: Color(0xFFF2C14E),
    akzentHell: Color(0xFFFFE9A8),
    hintergrund: Color(0xFF5B3480),
    nacht: Color(0xFF170A22),
    signal: Color(0xFFD8423A),
    akzent2: Color(0xFF7FCBB8),
    sigel: 'BW',
  );

  /// Der Fehdehandschuh: der Fechtsaal bei Mondlicht, eine blaue Planche und das Rot der gekränkten Ehre.
  static const handschuh = AkteStil(
    id: 'handschuh',
    akzent: Color(0xFFFF9A7D),
    akzentHell: Color(0xFFFFD4C5),
    hintergrund: Color(0xFF34507E),
    nacht: Color(0xFF0C1424),
    signal: Color(0xFFD2344C),
    akzent2: Color(0xFF8CC4EE),
    sigel: 'FH',
  );

  /// Einbruch rückwärts: ein schlafendes Haus in Nachtblau, das Licht der Taschenlampe und Omas rosa Pantoffeln.
  static const rueckwaerts = AkteStil(
    id: 'rueckwaerts',
    akzent: Color(0xFFFFD166),
    akzentHell: Color(0xFFFFEDB8),
    hintergrund: Color(0xFF2E3C82),
    nacht: Color(0xFF0B1028),
    signal: Color(0xFFE8615A),
    akzent2: Color(0xFFF6A9BC),
    sigel: 'ER',
  );

  /// Maulwurf im Haus: Moosgrün bei Nacht, Laternenlicht und die rosa Nase.
  static const maulwurf = AkteStil(
    id: 'maulwurf',
    akzent: Color(0xFFFFCB62),
    akzentHell: Color(0xFFFFE9B0),
    hintergrund: Color(0xFF47561F),
    nacht: Color(0xFF0D1207),
    signal: Color(0xFFC94F2E),
    akzent2: Color(0xFFF0A08C),
    sigel: 'MH',
  );

  /// Die Stammrunde: petrolblaue Tapete, rotes Tischtuch, Messing und Ofenlicht.
  static const stammrunde = AkteStil(
    id: 'stammrunde',
    akzent: Color(0xFFF4C35A),
    akzentHell: Color(0xFFFFE6A8),
    hintergrund: Color(0xFF1F5A5E),
    nacht: Color(0xFF07191C),
    signal: Color(0xFFC43C28),
    akzent2: Color(0xFF7FC4B2),
    sigel: 'SR',
  );

  /// Der Laternenbote: Papier unter einer Straßenlaterne, ringsum blaue Stunde.
  static const zeitung = AkteStil(
    id: 'zeitung',
    akzent: Color(0xFFF0C04E),
    akzentHell: Color(0xFFFFE7A8),
    hintergrund: Color(0xFF2E4356),
    nacht: Color(0xFF0B1118),
    signal: Color(0xFFC23A2B),
    sigel: 'LB',
  );

  /// Nachteinsätze: Mondblau, und irgendwo brennt noch Licht.
  static const nachteinsatz = AkteStil(
    id: 'nacht',
    akzent: Color(0xFFFFC65C),
    akzentHell: Color(0xFFFFE3A6),
    hintergrund: Color(0xFF18234F),
    nacht: Color(0xFF070A18),
    signal: Color(0xFFFFC24A),
    signalAuf: _dunkleSchrift,
    sigel: 'NE',
  );

  /// Schlosskeller: Kerzen auf altem Stein.
  static const schlosskeller = AkteStil(
    id: 'schlosskeller',
    akzent: Color(0xFFFFA04A),
    akzentHell: Color(0xFFFFCB94),
    hintergrund: Color(0xFF3A1D12),
    nacht: Color(0xFF180B07),
    signal: Color(0xFFD94A12),
    sigel: 'SK',
  );

  /// Gewölbe: Spuklicht im Schnee.
  static const gewoelbe = AkteStil(
    id: 'gewoelbe',
    akzent: Color(0xFF74DAD5),
    akzentHell: Color(0xFFB9F1ED),
    hintergrund: Color(0xFF0E2C30),
    nacht: Color(0xFF061416),
    signal: Color(0xFF0D857F),
    akzent2: Color(0xFFFFB866),
    sigel: 'GW',
  );

  /// Ravensmoor: Weinrot und Kaminlicht.
  static const ravensmoor = AkteStil(
    id: 'ravensmoor',
    akzent: Color(0xFFF3B66E),
    akzentHell: Color(0xFFFFDBA6),
    hintergrund: Color(0xFF3A0E1C),
    nacht: Color(0xFF17060D),
    signal: Color(0xFFC01A3C),
    sigel: 'RM',
  );

  /// Nachtexpress: Nachtblau, Lampenlicht, Signalrot.
  static const nachtexpress = AkteStil(
    id: 'nachtexpress',
    akzent: Color(0xFFFFC765),
    akzentHell: Color(0xFFFFE0A3),
    hintergrund: Color(0xFF0F1E46),
    nacht: Color(0xFF080E1F),
    signal: Color(0xFFDD3A2B),
    akzent2: Color(0xFF9DB9F2),
    sigel: 'NE',
  );

  /// Blue Palm: Neon in Türkis und Rosa.
  static const blauePalme = AkteStil(
    id: 'blue_palm',
    akzent: Color(0xFF4FE3DB),
    akzentHell: Color(0xFFA8F5F0),
    hintergrund: Color(0xFF3F1157),
    nacht: Color(0xFF150624),
    signal: Color(0xFFE3247F),
    akzent2: Color(0xFFFF7CBB),
    sigel: 'BP',
  );

  /// Sendeschluss: Blaugrau der Bildröhre, Gelb der Scheinwerfer.
  static const sendeschluss = AkteStil(
    id: 'sendeschluss',
    akzent: Color(0xFFA5D3E9),
    akzentHell: Color(0xFFD6EDF8),
    hintergrund: Color(0xFF21333F),
    nacht: Color(0xFF0A1117),
    signal: Color(0xFFF3BE1A),
    signalAuf: _dunkleSchrift,
    akzent2: Color(0xFFFF7A66),
    sigel: 'SE',
  );

  /// Abendfrieden: Heckengrün und das Orange der Lampions.
  static const abendfrieden = AkteStil(
    id: 'abendfrieden',
    akzent: Color(0xFFBCDD79),
    akzentHell: Color(0xFFDFF2B5),
    hintergrund: Color(0xFF123A22),
    nacht: Color(0xFF07150C),
    signal: Color(0xFFF59B23),
    signalAuf: _dunkleSchrift,
    akzent2: Color(0xFFFFB45E),
    sigel: 'AF',
  );

  /// Das rote Siegel: Wüstensand, Siegelwachs, Fayence.
  static const siegel = AkteStil(
    id: 'siegel',
    akzent: Color(0xFFF2C47E),
    akzentHell: Color(0xFFFFE2B0),
    hintergrund: Color(0xFF4A2B12),
    nacht: Color(0xFF1A0F06),
    signal: Color(0xFF127E77),
    akzent2: Color(0xFFFF8B73),
    sigel: 'RS',
  );

  /// Zartbitter 1908: Kakao, Minze und Himbeere wie auf einer alten Pralinenschachtel.
  static const zartbitter = AkteStil(
    id: 'zartbitter',
    akzent: Color(0xFFA6DEC2),
    akzentHell: Color(0xFFD9F5E6),
    hintergrund: Color(0xFF3B2016),
    nacht: Color(0xFF150A06),
    signal: Color(0xFFBF3565),
    akzent2: Color(0xFFF2BC7E),
    sigel: 'ZB',
  );

  /// Letzter Tanz 1764: Nachtblau über dem Kanal, das Gold der Sonnenmaske, Lagune.
  static const maskenball = AkteStil(
    id: 'maskenball',
    akzent: Color(0xFFF7CE68),
    akzentHell: Color(0xFFFFE9B3),
    hintergrund: Color(0xFF332C7C),
    nacht: Color(0xFF0B0A22),
    signal: Color(0xFFC23B5E),
    akzent2: Color(0xFF8FD6D2),
    sigel: 'LT',
  );

  /// Kurbel und Klavier: roter Samt, Messing, das Licht des Projektors.
  static const stummfilm = AkteStil(
    id: 'stummfilm',
    akzent: Color(0xFFE8A83E),
    akzentHell: Color(0xFFFFDD9A),
    hintergrund: Color(0xFF6E1E1C),
    nacht: Color(0xFF120605),
    signal: Color(0xFFC8322A),
    akzent2: Color(0xFF7FB9B0),
    sigel: 'KK',
  );

  /// „Wie schmeckt sie?“, die lange Ermittlung in der Schokoladenfabrik: Himbeersatin und Goldpapier.
  static const pralinen = AkteStil(
    id: 'pralinen',
    akzent: Color(0xFFF3CC86),
    akzentHell: Color(0xFFFFE8BE),
    hintergrund: Color(0xFF5E1634),
    nacht: Color(0xFF1B070E),
    signal: Color(0xFFCE2F63),
    akzent2: Color(0xFFA6DEC2),
    sigel: 'WS',
  );

  /// Stil einer Akte nach Kennung; unbekannte Akten bekommen den leeren Saal.
  static AkteStil fuer(String akteId) => switch (akteId) {
        'schlosskeller' => schlosskeller,
        'gewoelbe' => gewoelbe,
        'ravensmoor' => ravensmoor,
        'nachtexpress' => nachtexpress,
        'blue_palm' => blauePalme,
        'sendeschluss' => sendeschluss,
        'abendfrieden' => abendfrieden,
        'siegel' => siegel,
        'zartbitter' => zartbitter,
        'maskenball' => maskenball,
        'pralinen' => pralinen,
        'haelfte' => haelfte,
        'nacht' => nachteinsatz,
        'strasse' => strasse,
        'altstadt' => altstadt,
        'puppenhaus' => puppenhaus,
        'ohrenzeuge' => ohrenzeuge,
        'auf_sendung' => aufSendung,
        'peilwagen' => peilwagen,
        'buero' => buero,
        'kabinett' => kabinett,
        'zeitung' => zeitung,
        'alibi' => alibi,
        'augenzeuge' => augenzeuge,
        'bunterabend' => bunterabend,
        'unruh' => unruh,
        'stummfilm' => stummfilm,
        'geruecht' => geruecht,
        'maulwurf' => maulwurf,
        'stammrunde' => stammrunde,
        'hotel' => hotel,
        'gesucht' => gesucht,
        'passagiere' => passagiere,
        'elstern' => elstern,
        'vogelfrei' => vogelfrei,
        'butler' => butler,
        'handschuh' => handschuh,
        'rueckwaerts' => rueckwaerts,
        'grosse_buehne' => grosseBuehne,
        _ => kerzenmessing,
      };

  /// [basis] in den Farben dieser Akte.
  MFarben farben(MFarben basis) => basis.copyWith(
        grund: nacht,
        grund2: Color.lerp(nacht, hintergrund, 0.45),
        flaeche: Color.lerp(nacht, hintergrund, 0.8),
        flaecheHoch: Color.lerp(hintergrund, Colors.white, 0.12),
        akzent: akzent,
        akzentHell: akzentHell,
        akzentSchwach: akzentSchwach,
        akzent2: akzent2 ?? akzentHell,
        nachtOben: hintergrund,
        schein: akzent2 ?? akzent,
        signal: signal,
        signalAuf: signalAuf,
        akte: id,
      );

  /// [thema] mit dem Akzent dieser Akte (Material-Farben und Tokens).
  ThemeData anwenden(ThemeData thema) {
    final f = farben(thema.extension<MFarben>() ?? MFarben.mordakte);
    return thema.copyWith(
      colorScheme: thema.colorScheme.copyWith(primary: akzent),
      scaffoldBackgroundColor: nacht,
      canvasColor: nacht,
      extensions: <ThemeExtension<dynamic>>[
        f,
        MSchrift.fuer(f),
        thema.extension<MMass>() ?? MMass.standard,
        thema.extension<MBewegung>() ?? MBewegung.standard,
      ],
      filledButtonTheme: FilledButtonThemeData(
        style: (thema.filledButtonTheme.style ?? const ButtonStyle()).merge(
          FilledButton.styleFrom(
            backgroundColor: f.signal,
            foregroundColor: f.signalAuf,
            disabledBackgroundColor: f.flaecheHoch,
            disabledForegroundColor: f.papierLeise,
          ),
        ),
      ),
      sliderTheme: thema.sliderTheme.copyWith(activeTrackColor: f.akzent, thumbColor: f.akzent, overlayColor: f.akzentSchwach),
    );
  }
}

/// Färbt alles darunter im Stil einer Akte (Akzent, Hintergrundton).
/// Das abgeleitete Thema bleibt erhalten, solange Akte und Grundthema gleich sind;
/// so bauen sich die Bildschirme darunter nicht bei jedem Neuzeichnen um.
class AkteThema extends StatefulWidget {
  const AkteThema({super.key, required this.akte, required this.child});

  /// Kennung der Akte.
  final String akte;
  final Widget child;

  @override
  State<AkteThema> createState() => _AkteThemaState();
}

class _AkteThemaState extends State<AkteThema> {
  ThemeData? _basis;
  String? _akte;
  late ThemeData _thema;

  @override
  Widget build(BuildContext context) {
    final basis = Theme.of(context);
    if (!identical(basis, _basis) || _akte != widget.akte) {
      _basis = basis;
      _akte = widget.akte;
      _thema = AkteStil.fuer(widget.akte).anwenden(basis);
    }
    return Theme(data: _thema, child: widget.child);
  }
}
