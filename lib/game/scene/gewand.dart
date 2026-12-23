import 'dart:ui';

import 'palette.dart';

/// Schnitt des Oberteils, wie ihn der Kanon beschreibt.
enum Schnitt { anzug, mantel, gehrock, kleid, pulli, kapuzenpulli, strickjacke, jacke, weste, hemd, schuerze, latzhose, uniform }

/// Was unter dem Oberteil am Hals zu sehen ist.
enum Unterteil { hemd, rollkragen, shirt, kapuze }

/// Schuhwerk.
enum Schuhwerk { halbschuh, turnschuh, stiefel, pumps }

/// Kleidung einer Figur in Farben und Schnitt. Sie folgt dem Text des Kanons
/// (`visualSpecs.outfit`): Wer dort einen Kapuzenpulli trägt, trägt ihn auch im
/// Bild. Ohne Text entscheidet das Aussehen (Kleid, Hut), nie der Abend.
class Gewand {
  const Gewand({
    required this.schnitt,
    required this.farbe,
    required this.unter,
    required this.unterteil,
    required this.hose,
    required this.schuh,
    this.schuhwerk = Schuhwerk.halbschuh,
    this.weiteHose = false,
    this.engeHose = false,
    this.gesteppt = false,
    this.leder = false,
    this.strick = false,
    this.kariert = false,
    this.glitzer = false,
    this.guertel = false,
    this.fliege = false,
    this.hochgekrempelt = false,
    this.handschuhe = false,
    this.taschen = false,
    this.weste,
    this.schuerze,
    this.offeneJacke,
    this.schal,
    this.kordel,
    this.kopfhoerer = false,
    this.kappeVerkehrt = false,
    this.strickmuetze = false,
  });

  final Schnitt schnitt;

  /// Farbe des Oberteils (Mantelfarbe der Figur).
  final Color farbe;
  final Color unter;
  final Unterteil unterteil;
  final Color hose;
  final Color schuh;
  final Schuhwerk schuhwerk;
  final bool weiteHose, engeHose, gesteppt, leder, strick, kariert, glitzer, guertel, fliege, hochgekrempelt, handschuhe, taschen, kopfhoerer, kappeVerkehrt, strickmuetze;

  /// Anzugweste unter Jacke oder Gehrock.
  final Color? weste;

  /// Schürze über dem Kleid.
  final Color? schuerze;

  /// Offene lange Strickjacke über dem Kleid.
  final Color? offeneJacke;

  /// Farbe des Schals, wenn der Text sie nennt.
  final Color? schal;

  /// Kordeln der Kapuze.
  final Color? kordel;

  bool get kleid => schnitt == Schnitt.kleid;

  /// Ärmel gehören zum Unterteil (Weste, Schürze, Latzhose).
  bool get aermelUnten => schnitt == Schnitt.weste || schnitt == Schnitt.schuerze || schnitt == Schnitt.latzhose;

  /// Saumhöhe über dem Boden (Statur „normal“).
  double get saum => switch (schnitt) {
        Schnitt.mantel => 11.5,
        Schnitt.gehrock => 12.5,
        Schnitt.kleid => 8.5,
        Schnitt.schuerze => 12.5,
        Schnitt.strickjacke => 18.5,
        Schnitt.latzhose => 23.5,
        Schnitt.kapuzenpulli || Schnitt.pulli => 21.0,
        _ => 20.0,
      };

  static const _farben = <(String, Color)>[
    ('knallgelb', Color(0xFFF2C814)),
    ('signalgelb', Color(0xFFF2C814)),
    ('senfgelb', Color(0xFFC79A2A)),
    ('dunkelblau', Color(0xFF243250)),
    ('marineblau', Color(0xFF22304E)),
    ('nachtblau', Color(0xFF1C2744)),
    ('taubenblau', Color(0xFF6E86A4)),
    ('stahlblau', Color(0xFF45688C)),
    ('dunkelgrau', Color(0xFF3E4048)),
    ('hellgrau', Color(0xFFB4B6BC)),
    ('aschgrau', Color(0xFF8A8D94)),
    ('schiefergrau', Color(0xFF56606C)),
    ('anthrazit', Color(0xFF35373E)),
    ('dunkelbraun', Color(0xFF42291A)),
    ('dunkelrot', Color(0xFF6E1C24)),
    ('dunkelgrün', Color(0xFF274434)),
    ('elfenbein', Color(0xFFEFE8D6)),
    ('khaki', Color(0xFF8B7B52)),
    ('beige', Color(0xFFD3C1A0)),
    ('schwarz', Color(0xFF1E1D22)),
    ('weiß', Color(0xFFF0ECE4)),
    ('grau', Color(0xFF7D8088)),
    ('braun', Color(0xFF6A4630)),
    ('blau', Color(0xFF34548A)),
    ('rosa', Color(0xFFE3A6B4)),
    ('rot', Color(0xFFA02A2E)),
    ('grün', Color(0xFF3F6B45)),
    ('gelb', Color(0xFFD9B23A)),
    ('orange', Color(0xFFCF7430)),
    ('violett', Color(0xFF6A3E86)),
    ('dunkel', Color(0xFF2B2932)),
    ('heller', Color(0xFFD9CFB8)),
    ('helle', Color(0xFFD9CFB8)),
  ];

  /// Erste Farbe in [s] oder `null`.
  static Color? _farbeIn(String s) {
    (int, Color)? beste;
    for (final (wort, f) in _farben) {
      final i = s.indexOf(wort);
      if (i >= 0 && (beste == null || i < beste.$1)) beste = (i, f);
    }
    return beste?.$2;
  }

  /// Leitet die Kleidung aus dem Text [text] und den Farben der Figur ab.
  factory Gewand.fuer({
    required String? text,
    required Color mantel,
    required Color hemd,
    required Color hose,
    required Color schuh,
    required bool kleid,
    required bool weiblich,
    required String hut,
    required int variante,
  }) {
    if (text == null || text.trim().isEmpty) {
      final schnitt = switch (hut) {
        _ when kleid => Schnitt.kleid,
        'top' => Schnitt.gehrock,
        'fedora' => Schnitt.mantel,
        'cap' => Schnitt.jacke,
        _ => Schnitt.anzug,
      };
      return Gewand(
        schnitt: schnitt,
        farbe: mantel,
        unter: hemd,
        unterteil: Unterteil.hemd,
        hose: hose,
        schuh: schuh,
        schuhwerk: kleid ? Schuhwerk.pumps : Schuhwerk.halbschuh,
        guertel: schnitt == Schnitt.mantel,
        weste: hut == 'top' || hut == 'bowler' ? shade(mantel, -0.35) : null,
      );
    }
    // Nur der erste Satz beschreibt, was die Figur trägt.
    final t = text.toLowerCase().split('.').first;
    // Teile wie „dunkelblaue Daunenweste“, „über weißem T-Shirt“, „dunkle Jeans“.
    final teile = t.split(RegExp(r',|;| und | über | mit ')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    bool hat(String muster) => RegExp(muster).hasMatch(t);
    String? teil(String muster) => teile.where((s) => RegExp(muster).hasMatch(s)).firstOrNull;
    Color? farbeVon(String muster) => switch (teil(muster)) { null => null, final s => _farbeIn(s) };

    final traegtMantel = hat(r'mantel|trenchcoat|hausrock');
    final traegtKleid = hat(r'kleid(?!ung)|kostüm|kittel');
    final Schnitt schnitt;
    if (hat(r'latzhose')) {
      schnitt = Schnitt.latzhose;
    } else if (traegtMantel) {
      schnitt = Schnitt.mantel;
    } else if (traegtKleid) {
      schnitt = Schnitt.kleid;
    } else if (hat(r'schürze')) {
      schnitt = Schnitt.schuerze;
    } else if (hat(r'gehrock|frack')) {
      schnitt = Schnitt.gehrock;
    } else if (hat(r'uniform')) {
      schnitt = Schnitt.uniform;
    } else if (hat(r'anzug|sakko|blazer|jackett|kellnerjacke')) {
      schnitt = Schnitt.anzug;
    } else if (hat(r'weste')) {
      schnitt = Schnitt.weste;
    } else if (hat(r'cardigan|strickjacke')) {
      schnitt = Schnitt.strickjacke;
    } else if (hat(r'jacke')) {
      schnitt = Schnitt.jacke;
    } else if (hat(r'kapuzenpulli|hoodie')) {
      schnitt = Schnitt.kapuzenpulli;
    } else if (hat(r'pulli|pullover|sweatshirt')) {
      schnitt = Schnitt.pulli;
    } else if (hat(r'hemd')) {
      schnitt = Schnitt.hemd;
    } else {
      schnitt = kleid ? Schnitt.kleid : Schnitt.anzug;
    }

    // Unterteil: der Teil mit Hemd, Bluse, Rollkragen, Shirt oder Pulli, der
    // nicht selbst das Oberteil ist.
    final selbst = switch (schnitt) {
      Schnitt.pulli => r'pulli|pullover|sweatshirt',
      Schnitt.kapuzenpulli => r'kapuzenpulli|hoodie',
      Schnitt.hemd => r'hemd',
      Schnitt.kleid => r'kleid|kostüm|kittel',
      _ => r'^$',
    };
    final drunter = teile.where((s) => RegExp(r'hemd|bluse|rollkragen|shirt|\btop\b|pulli|pullover|hoodie').hasMatch(s) && !RegExp(selbst).hasMatch(s)).firstOrNull;
    final unterteil = switch (drunter) {
      null => schnitt == Schnitt.latzhose || schnitt == Schnitt.weste ? Unterteil.shirt : Unterteil.hemd,
      final s when s.contains('rollkragen') => Unterteil.rollkragen,
      final s when RegExp('kapuzenpulli|hoodie').hasMatch(s) => Unterteil.kapuze,
      final s when RegExp('t-shirt|sweatshirt|shirt|top|pulli|pullover').hasMatch(s) => Unterteil.shirt,
      _ => Unterteil.hemd,
    };
    final unter = (drunter == null ? null : _farbeIn(drunter)) ?? hemd;

    // Hose: eigene Angabe, sonst passend zum Oberteil.
    final hosenTeil = teil(r'(?<!latz)hose|jeans(?!hemd)|leggings');
    final Color hosenFarbe;
    if (schnitt == Schnitt.latzhose || hat(r'hosenanzug|pastellanzug|leinenanzug') || (hat(r'uniform') && hosenTeil == null)) {
      hosenFarbe = shade(mantel, -0.08);
    } else if (hosenTeil == null) {
      hosenFarbe = hose;
    } else if (hosenTeil.contains('jeans')) {
      hosenFarbe = hosenTeil.contains('helle')
          ? const Color(0xFF7F9ABA)
          : hosenTeil.contains('dunkle')
              ? const Color(0xFF26324A)
              : hosenTeil.contains('schwarz')
                  ? const Color(0xFF23232A)
                  : const Color(0xFF3F5878);
    } else {
      hosenFarbe = _farbeIn(hosenTeil) ??
          (hosenTeil.contains('arbeit')
              ? const Color(0xFF5B4F40)
              : hosenTeil.contains('cargo')
                  ? const Color(0xFF5C5A44)
                  : hosenTeil.contains('cord')
                      ? const Color(0xFF5E4A34)
                      : hose);
    }

    final schuhTeil = teil(r'(?<!hand)schuh|stiefel|pumps|pantoffel') ?? '';
    final schuhwerk = schuhTeil.contains('stiefel')
        ? Schuhwerk.stiefel
        : schuhTeil.contains('turnschuh')
            ? Schuhwerk.turnschuh
            : schuhTeil.contains(RegExp('pumps|absatz|seidenschuh'))
                ? Schuhwerk.pumps
                : kleid && traegtKleid && schuhTeil.isEmpty
                    ? Schuhwerk.pumps
                    : Schuhwerk.halbschuh;
    final schuhFarbe = switch (schuhTeil) {
      final s when s.contains('bunt') => const Color(0xFFD2543C),
      final s when s.contains('gummi') => const Color(0xFF2E3B2C),
      final s when s.contains('cowboy') || s.contains('leder') => const Color(0xFF6A4326),
      final s when s.contains('lack') => const Color(0xFF17161A),
      final s => _farbeIn(s) ?? (schuhwerk == Schuhwerk.turnschuh ? const Color(0xFFE6E2DA) : schuh),
    };

    final schuerzenFarbe = farbeVon('schürze');
    // Schürze oder Weste in anderer Farbe als die Figurenfarbe: Dann trägt das
    // Unterteil die Figurenfarbe nicht, sondern seine eigene.
    final farbe = switch (schnitt) {
      Schnitt.schuerze when schuerzenFarbe != null && (luminance(schuerzenFarbe) - luminance(mantel)).abs() > 0.35 => schuerzenFarbe,
      // „Violette Schürze über dunklem Kleid“: Die Figurenfarbe trägt die Schürze.
      Schnitt.kleid when hat(r'schürze.* über .*kleid') => farbeVon('kleid') ?? shade(mantel, -0.6),
      _ => mantel,
    };
    return Gewand(
      schnitt: schnitt,
      farbe: farbe,
      unter: unter,
      unterteil: unterteil,
      hose: traegtKleid && !traegtMantel ? hose : hosenFarbe,
      schuh: schuhFarbe,
      schuhwerk: schuhwerk,
      weiteHose: hat(r'weite (hellgraue )?(jeans|hose)|jogging|cargo'),
      engeHose: hat(r'leggings'),
      gesteppt: hat(r'stepp|daunen'),
      leder: hat(r'lederjacke|wachsjacke'),
      strick: hat(r'strick(?!mütze)|cardigan'),
      kariert: hat(r'kariertes (flanell)?hemd'),
      glitzer: hat(r'pailletten'),
      guertel: hat(r'trenchcoat|regenmantel|reisemantel') || (schnitt == Schnitt.kleid && !hat(r'abendkleid|kittel')),
      fliege: hat(r'fliege') || hat(r'frack'),
      hochgekrempelt: hat(r'hochgekrempelt'),
      handschuhe: hat(r'handschuhe(?! in)'),
      taschen: hat(r'taschen'),
      weste: !hat(r'weste') && !hat(r'frack')
          ? null
          : hat(r'gehrock|anzug|frack')
              ? (hat(r'frack') ? const Color(0xFFEDE8DC) : farbeVon('weste') ?? shade(mantel, -0.3))
              : null,
      schuerze: schnitt == Schnitt.kleid && hat(r'schürze') ? (hat(r'schürze.* über .*kleid') ? mantel : schuerzenFarbe ?? const Color(0xFFF1EDE4)) : null,
      offeneJacke: schnitt == Schnitt.kleid && hat(r'cardigan|strickjacke') ? farbeVon(r'cardigan|strickjacke') ?? shade(mantel, -0.5) : null,
      schal: farbeVon('schal|halstuch'),
      kordel: hat(r'kordel') ? (hat(r'neongrün') ? const Color(0xFF7BE04A) : const Color(0xFFE8E2D6)) : null,
      kopfhoerer: hat(r'kopfhörer'),
      kappeVerkehrt: hat(r'verkehrt'),
      strickmuetze: hat(r'strickmütze'),
    );
  }
}
