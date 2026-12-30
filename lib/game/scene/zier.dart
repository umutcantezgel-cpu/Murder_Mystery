import 'dart:ui';

/// Kleine Dinge, an denen man eine Figur wiedererkennt. Sie stehen im Kanon
/// (`visualSpecs.outfit`, `distinguishingFeature`, `silhouette`) und werden am
/// Körper oder am Kopf gezeichnet, auf der Karte wie im Porträt.
enum Zier {
  stola,
  stoppuhr,
  anhaenger,
  stempelkette,
  brilleAnKette,
  uhrkette,
  kamera,
  kameragurt,
  umhaengetasche,
  posttasche,
  mappe,
  klemmbrett,
  werkzeugguertel,
  geraetAmGuertel,
  schluesselbund,
  hosentraeger,
  handtuch,
  brosche,
  anstecker,
  einstecktuch,
  stiftRevers,
  weisserKragen,
  armbanduhr,
  klebeband,
  nadelkissen,
  stiftOhr,
  stiftHaar,
  stirnlampe,
  schutzbrille,
  sonnenbrille,
  schleier,
  haarnetz,
  imkernetz,
  hutFliegen,
  hutFeder,
  hutStift,
  pflasterNase,
  pfeife,
  jabot,
  tressen,
  halsmaske,
  schnabelmaske,
  gesichtsmaske,
  wolldecken,
  federputz,
  schreibfeder,
  faecher,
  schoenheitsfleck,
}

/// Was eine Figur in der herabhängenden Hand trägt.
enum Last { koffer, arzttasche, laterne, taschenlampe, aktentasche, paket, umschlag, blumen, korb, buecher, geigenkasten, tuete, schirm, schirmzu }

/// Merkmale, die der Text nennt. `null` heißt: Der Text sagt nichts dazu, dann
/// bleibt es bei der Ableitung aus den Farben der Figur.
class Merkmale {
  const Merkmale._(this.zier, this.last, this.stiftFarbe, this.kopfhoererAmHals, this.brille, this.bart, this.frisur, this.schal);

  final Set<Zier> zier;
  final Last? last;
  final Color stiftFarbe;
  final bool kopfhoererAmHals;
  final bool? brille;

  /// 0 kein Bart, 1 Schnurrbart, 2 Vollbart.
  final int? bart;

  /// Name der Frisur (`locken`, `zopf`, `lang`, `zurueck`, `kurz`, `glatze`).
  final String? frisur;
  final bool? schal;

  static const leer = Merkmale._({}, null, Color(0xFFE0B23C), false, null, null, null, null);

  static final _zier = <(RegExp, Zier)>[
    (RegExp(r'\bstola\b'), Zier.stola),
    (RegExp(r'stoppuhr'), Zier.stoppuhr),
    (RegExp(r'lupe an einer|medaillon'), Zier.anhaenger),
    (RegExp(r'stempel[^.]*\bkette'), Zier.stempelkette),
    (RegExp(r'brille an einer kette'), Zier.brilleAnKette),
    (RegExp(r'uhrkette'), Zier.uhrkette),
    (RegExp(r'kamera vor dem bauch'), Zier.kamera),
    (RegExp(r'kameragurt'), Zier.kameragurt),
    (RegExp(r'umhängetasche|ledertasche(?! neben)'), Zier.umhaengetasche),
    (RegExp(r'posttasche'), Zier.posttasche),
    (RegExp(r'ledermappe|aktenmappe'), Zier.mappe),
    (RegExp(r'klemmbrett'), Zier.klemmbrett),
    (RegExp(r'werkzeuggürtel|multitool am gürtel'), Zier.werkzeugguertel),
    (RegExp(r'(walkman|kassettenrekorder|maßband) am (gürtel|gurt|hosenbund)'), Zier.geraetAmGuertel),
    (RegExp(r'schlüsselring|schlüsselbund|vierkantschlüssel'), Zier.schluesselbund),
    (RegExp(r'hosenträger'), Zier.hosentraeger),
    (RegExp(r'geschirrtuch über der schulter'), Zier.handtuch),
    (RegExp(r'brosche'), Zier.brosche),
    (RegExp(r'anstecker'), Zier.anstecker),
    (RegExp(r'einstecktuch'), Zier.einstecktuch),
    (RegExp(r'kugelschreiber im revers'), Zier.stiftRevers),
    (RegExp(r'weiße[mnr]? kragen'), Zier.weisserKragen),
    (RegExp(r'armbanduhr|digitaluhr'), Zier.armbanduhr),
    (RegExp(r'klebeband am'), Zier.klebeband),
    (RegExp(r'kissen voller nadeln'), Zier.nadelkissen),
    (RegExp(r'(stift|kuli|schraubenzieher|pinsel)[^,.;]* hinter (dem|jedem)( rechten| linken)? ohr'), Zier.stiftOhr),
    (RegExp(r'(kugelschreiber|stifte) im haar'), Zier.stiftHaar),
    (RegExp(r'stirnlampe[^,.;]* um den hals'), Zier.stirnlampe),
    (RegExp(r'schutzbrille auf der stirn'), Zier.schutzbrille),
    (RegExp(r'sonnenbrille im haar'), Zier.sonnenbrille),
    (RegExp(r'schleier'), Zier.schleier),
    (RegExp(r'haarnetz'), Zier.haarnetz),
    (RegExp(r'imkerhut'), Zier.imkernetz),
    (RegExp(r'angelfliegen'), Zier.hutFliegen),
    (RegExp(r'hut[^.]*feder\b'), Zier.hutFeder),
    (RegExp(r'stift im hutband'), Zier.hutStift),
    (RegExp(r'pflaster auf der nase'), Zier.pflasterNase),
    (RegExp(r'spitzenjabot|spitzenkragen'), Zier.jabot),
    (RegExp(r'\btressen\b'), Zier.tressen),
    (RegExp(r'maske an einem band um den hals'), Zier.halsmaske),
    (RegExp(r'schnabelmaske'), Zier.schnabelmaske),
    (RegExp(r'gesichtsmaske'), Zier.gesichtsmaske),
    (RegExp(r'wolldecken'), Zier.wolldecken),
    (RegExp(r'perücke[^.]*\bfedern\b'), Zier.federputz),
    (RegExp(r'haarnadeln wie schreibfedern'), Zier.schreibfeder),
    (RegExp(r'fächer aus'), Zier.faecher),
    (RegExp(r'schönheitsfleck'), Zier.schoenheitsfleck),
    (RegExp(r'(?<!triller)pfeife[^.]*seifenblasen'), Zier.pfeife),
  ];

  /// Liest die Merkmale aus der Kleidung [kleidung] und den übrigen Angaben
  /// [merkmal] (Erkennungszeichen und Gestalt).
  factory Merkmale.lies(String? kleidung, String? merkmal) {
    if (merkmal == null) return leer;
    final t = '${kleidung ?? ''}. $merkmal'.toLowerCase();
    bool hat(String muster) => RegExp(muster).hasMatch(t);
    return Merkmale._(
      {for (final (m, z) in _zier) if (m.hasMatch(t)) z},
      hat(r'aktenkoffer in der hand')
          ? Last.koffer
          : hat(r'arzttasche')
              ? Last.arzttasche
              : hat(r'laterne am arm')
                  ? Last.laterne
                  : hat(r'(große|schwere) taschenlampe')
                      ? Last.taschenlampe
                      : null,
      hat(r'rotstift') ? const Color(0xFFC23A32) : hat(r'kuli|kugelschreiber') ? const Color(0xFF2E5FA8) : hat(r'schraubenzieher') ? const Color(0xFFE05A2A) : const Color(0xFFE0B23C),
      hat(r'kopfhörer[^,.;]* um den hals'),
      hat(r'ohne[ -]brille')
          ? false
          : hat(r'(?<!sonnen|schutz)brille(?! an einer kette)|kneifer')
              ? true
              : null,
      hat(r'glatt rasiert|bartlos')
          ? 0
          : hat(r'schnurrbart')
              ? 1
              : hat(r'vollbart|spitzbart|dreitagebart|bärtig|\bbart\b')
                  ? 2
                  : null,
      hat(r'gepuderte\w* perücke|lockenperücke')
          ? 'peruecke'
          : hat(r'glatze|kahl(er|em)? kopf')
          ? 'glatze'
          : hat(r'zopf|zöpfe|pferdeschwanz')
              ? 'zopf'
              : hat(r'locken|lockig|wuschelig')
                  ? 'locken'
                  : hat(r'lange,?( \w+)* haare|haare bis zur schulter')
                      ? 'lang'
                      : hat(r'zurückgekämmt|nach[ -]hinten[ -]gebunden')
                          ? 'zurueck'
                          : hat(r'gescheitelt')
                              ? 'seitenscheitel'
                              : hat(r'kurzer [\w ]*haarschnitt')
                                  ? 'kurz'
                                  : null,
      hat(r'\bschal\b|\w+schal\b|halstuch') ? true : (kleidung == null ? null : false),
    );
  }

  /// Kopfbedeckung nach dem Text; ohne Angabe gilt [hut] aus dem Kanon.
  static String kopf(String hut, String? kleidung, String? merkmal) {
    if (merkmal == null) return hut;
    final t = '${kleidung ?? ''}. $merkmal'.toLowerCase();
    bool hat(String muster) => RegExp(muster).hasMatch(t);
    if (hat(r'dreispitz')) return 'dreispitz';
    if (hat(r'breiter hut') && hat(r'schnabelmaske')) return 'pesthut';
    if (hat(r'strohhut')) return 'strohhut';
    if (hat(r'tropenhut|tropenhelm')) return 'tropenhut';
    if (hat(r'\bhaube\b|häubchen')) return 'haube';
    if (hat(r'staubtuch um das haar')) return 'haartuch';
    if (hat(r'lederhut|im hutband')) return 'fedora';
    if (hut == 'none' && hat(r'\bdutt\b')) return 'bun';
    return hut;
  }
}
