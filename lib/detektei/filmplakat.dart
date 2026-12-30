import 'dart:async';

import 'package:flutter/material.dart';

import '../einsatz/nacht_bild.dart';
import '../geschichte/haelfte_bild.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'akte_bausteine.dart' show akteTonText;
import 'akten.dart';

/// Ein Titel im Programm: eine Akte oder eine Kampagne. Mehr braucht die Startseite nicht, um
/// Plakat, Bild und Knöpfe zu zeigen; jede Akte wird mit [Filmtitel.akte] einer.
@immutable
class Filmtitel {
  const Filmtitel({
    required this.id,
    required this.titel,
    required this.zeile,
    required this.marke,
    required this.spielen,
    this.ansehen,
    this.vermerk,
    this.geloest = false,
    this.spielenText,
    this.ansehenText,
  });

  /// Kennung, zugleich Name der Bilder (`assets/kulissen/`, `assets/plakate/`) und des Stils ([AkteStil]).
  final String id;
  final String titel;

  /// Der eine Satz unter dem Titel.
  final String zeile;

  /// Kleine Angaben über dem Titel („Akte 04 · 4 bis 8 Personen“).
  final String marke;
  final VoidCallback spielen;

  /// Öffnet die eigene Seite des Titels.
  final VoidCallback? ansehen;

  /// Bisheriges Ergebnis („am besten 8 von 9“); leer, solange niemand gespielt hat.
  final String? vermerk;
  final bool geloest;

  /// Eigene Wörter auf den beiden Knöpfen, sonst „Spielen“ und „Akte ansehen“.
  final String? spielenText;
  final String? ansehenText;

  /// Derselbe Film, nur läuft [vorher], ehe er oder seine eigene Seite aufgeht.
  Filmtitel mit(VoidCallback vorher) {
    VoidCallback davor(VoidCallback tun) => () {
      vorher();
      tun();
    };
    return Filmtitel(
      id: id,
      titel: titel,
      zeile: zeile,
      marke: marke,
      spielen: davor(spielen),
      ansehen: switch (ansehen) { null => null, final a => davor(a) },
      vermerk: vermerk,
      geloest: geloest,
      spielenText: spielenText,
      ansehenText: ansehenText,
    );
  }
}

/// Der Schriftzug einer Akte. Jeder Film hat seine eigene Schrift; auf dem Plakat brechen lange Wörter an der
/// Wortfuge. Mit „Klare Schrift“ steht er in der Plakatschrift.
class MAktentitel extends StatelessWidget {
  const MAktentitel({super.key, required this.akte, required this.titel, this.groesse = 90, this.zentriert = false, this.fugen = true, this.plakat = false, this.farbe, this.schatten = true});

  final String akte;
  final String titel;

  /// Wirkungshöhe; die Schriften sind so aufeinander abgestimmt, dass sie gleich groß aussehen.
  final double groesse;
  final bool zentriert;

  /// Mehrere Wörter so auf die Zeilen verteilen, wie es am besten aussieht.
  final bool fugen;

  /// Dazu lange Wörter an der Wortfuge auf zwei Zeilen setzen.
  final bool plakat;
  final Color? farbe;
  final bool schatten;

  static const _mass = {
    'schlosskeller': (1.2, 0.84), 'gewoelbe': (1.02, 0.95), 'ravensmoor': (1.12, 0.92), 'nachtexpress': (0.94, 0.98), //
    'blue_palm': (1.2, 0.92), 'sendeschluss': (0.98, 0.98), 'abendfrieden': (0.74, 1.02), 'siegel': (0.88, 1.02), 'zartbitter': (1.04, 0.9),
    'maskenball': (0.94, 0.94),
    'pralinen': (0.88, 0.94),
  };

  /// Die lange Ermittlung trägt die Schrift ihrer Akte.
  static const _schrift = {'pralinen': 'zartbitter'};

  /// Nur auf dem schmalen Plakat. Groß über einer Seite läse sich „Schloss keller“ wie ein Fehler.
  static const _plakatfugen = {
    'Schlosskeller': 'Schloss\nkeller',
    'Nachtexpress': 'Nacht\nexpress',
    'Sendeschluss': 'Sende\nschluss',
    'Abendfrieden': 'Abend\nfrieden',
    'Zartbitter': 'Zart\nbitter',
    'NACHTEINSÄTZE': 'NACHT\nEINSÄTZE',
  };

  static const _zeilen = {
    'Die andere Hälfte': 'DIE ANDERE\nHÄLFTE',
    'The Other Half': 'THE OTHER\nHALF',
    'Nachteinsätze': 'NACHTEINSÄTZE',
    'Night jobs': 'NIGHT\nJOBS',
    'Freie Altstadt': 'FREIE\nALTSTADT',
    'Old town stroll': 'OLD TOWN\nSTROLL',
    'Das Puppenhaus': 'DAS\nPUPPENHAUS',
    'The Dollhouse': 'THE\nDOLLHOUSE',
    'Wie schmeckt sie?': 'Wie\nschmeckt sie?',
    'How does it taste?': 'How does\nit taste?',
  };

  @override
  Widget build(BuildContext context) {
    final (mass, zeile) = MKlareSchrift.an ? (1.0, 0.96) : _mass[akte] ?? (1.0, 0.96);
    var text = titel;
    if (fugen) {
      for (final f in [..._zeilen.entries, if (plakat) ..._plakatfugen.entries]) {
        text = text.replaceAll(f.key, f.value);
      }
    }
    return Semantics(
      header: true,
      label: titel,
      excludeSemantics: true,
      child: AlsBild(
        rand: schatten ? groesse * 0.5 : groesse * 0.2,
        child: MGanzeWorte(
          text,
          textAlign: zentriert ? TextAlign.center : TextAlign.start,
          minimum: 12,
          stil: TextStyle(
            fontFamily: MKlareSchrift.an || !_mass.containsKey(akte) ? MSchriftFamilie.titel : MSchriftFamilie.aktentitel(_schrift[akte] ?? akte),
            fontWeight: akte == 'schlosskeller' ? FontWeight.w700 : FontWeight.w400,
            fontVariations: akte == 'schlosskeller' ? const [FontVariation('wght', 700)] : null,
            fontSize: groesse * mass,
            height: zeile,
            color: farbe ?? Colors.white,
            shadows: schatten ? [Shadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: groesse * 0.22, offset: Offset(0, groesse * 0.03))] : null,
          ),
        ),
      ),
    );
  }
}

/// Die drei Leute vom Plakat einer Akte, freigestellt (`tool/bild/plakate.sh`).
class Plakatfiguren extends StatelessWidget {
  const Plakatfiguren({super.key, required this.akte});

  final String akte;

  @override
  Widget build(BuildContext context) => switch (akte) {
    '' => const SizedBox.shrink(),
    // Die lange Geschichte hat keine Leute auf dem Plakat, nur einen halben Schattenriss.
    'haelfte' => const HaelfteBild(),
    'nacht' => const NachtBild(),
    _ => Image.asset(
      'assets/plakate/$akte.webp',
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  };
}

/// Die Bilder, die ein Plakat braucht: Wer es abseits des Bildschirms zeichnet, lädt sie vorher.
List<ImageProvider> plakatBilder(String akte) => [AssetImage(Kulissenbild.pfad(akte, 1)), AssetImage('assets/plakate/$akte.webp')];

/// Raum und Leute eines Plakats ohne Schrift. Bis [klein] Punkte Breite liegt das Bild fertig bereit
/// (`tool/bild/plakate_klein.sh`): Zwölf Plakate aus ihren großen Einzelbildern belegten auf der Startseite über
/// hundert Megabyte in der Grafikkarte.
class Plakatkunst extends StatelessWidget {
  const Plakatkunst({super.key, required this.akte, required this.breite, this.fertig = true});

  final String akte;
  final double breite;

  /// Aus: immer aus den Einzelbildern, für das Werkzeug.
  final bool fertig;

  static const klein = 220.0;
  static String pfad(String akte) => 'assets/plakate/klein/$akte.webp';

  @override
  Widget build(BuildContext context) => fertig && breite <= klein
      ? Image.asset(
          pfad(akte),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _gross(),
        )
      : _gross();

  Widget _gross() {
    final farbe = AkteStil.fuer(akte).hintergrund;
    return ColoredBox(
      color: farbe,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Kulissenbild(akte: akte),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [farbe.withValues(alpha: 0.94), farbe.withValues(alpha: 0.5), farbe.withValues(alpha: 0.05), farbe.withValues(alpha: 0.75)],
                stops: const [0, 0.38, 0.62, 1],
              ),
            ),
          ),
          Positioned(
            left: -breite * 0.34,
            right: -breite * 0.34,
            bottom: -2,
            // Der halbe Schattenriss steht frei, damit der Hut nicht in den Titel ragt.
            height: breite * switch (akte) { 'haelfte' => 0.9, 'nacht' => 1.04, _ => 1.12 },
            child: Plakatfiguren(akte: akte),
          ),
        ],
      ),
    );
  }
}

/// Das Filmplakat einer Akte: Raum, Leute, Schriftzug.
class Filmplakat extends StatelessWidget {
  const Filmplakat({super.key, required this.akte, required this.titel, required this.breite, this.gewaehlt = false, this.geloest = false});

  final String akte;
  final String titel;
  final double breite;
  final bool gewaehlt;
  final bool geloest;

  static const verhaeltnis = 1.42;

  @override
  Widget build(BuildContext context) {
    final stil = AkteStil.fuer(akte);
    final farbe = stil.hintergrund;
    return AnimatedContainer(
      duration: MBewegung.schnell(context),
      width: breite,
      height: breite * verhaeltnis,
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: gewaehlt ? Colors.white : Colors.white.withValues(alpha: 0.12), width: gewaehlt ? 4 : 1),
      ),
      decoration: BoxDecoration(
        color: farbe,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16)],
      ),
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Plakatkunst(akte: akte, breite: breite),
            Positioned(
              left: 6,
              right: 6,
              top: breite * 0.08,
              child: MediaQuery.withNoTextScaling(
                child: MAktentitel(akte: akte, titel: titel, groesse: breite * 0.19, zentriert: true, plakat: true),
              ),
            ),
            if (geloest)
              Positioned(
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: stil.signal),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(Icons.check_rounded, size: breite * 0.13, color: stil.signalAuf),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Alle Titel nebeneinander. Fokus (Pfeiltasten, Controller) oder Tipp wählt; ein Tipp auf das
/// gewählte Plakat öffnet dessen Seite. Die Schilder darüber bleiben stehen, wenn die Reihe rollt,
/// und springen zum ersten Plakat ihres Abschnitts.
class Plakatreihe extends StatefulWidget {
  const Plakatreihe({super.key, required this.titel, required this.gewaehlt, required this.onWahl, required this.breite, this.rand = 0, this.abschnitte = const {}, this.daneben});

  final List<Filmtitel> titel;
  final int gewaehlt;
  final ValueChanged<int> onWahl;
  final double breite;

  /// Abstand zum Bildrand; die Reihe rollt bis an die Kante.
  final double rand;

  /// Womit an dieser Stelle etwas Neues beginnt („Krimiabende“): steht als Schild über der Reihe, davor bleibt mehr Platz.
  final Map<int, String> abschnitte;

  /// Steht rechts neben den Schildern.
  final Widget? daneben;

  static const luecke = 12.0;
  static const _absatz = 34.0;
  static const _schild = 40.0;

  static double hoehe(double breite) => breite * Filmplakat.verhaeltnis * 1.1 + _schild + 2;

  /// Breite der ganzen Reihe ohne die Plakate selbst.
  static double zwischenraum(int zahl, Map<int, String> abschnitte) =>
      zahl < 2 ? 0 : (zahl - 1) * luecke + abschnitte.keys.where((i) => i > 0).length * (_absatz - luecke);

  @override
  State<Plakatreihe> createState() => _PlakatreiheState();
}

class _PlakatreiheState extends State<Plakatreihe> {
  final _rolle = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.gewaehlt > 0) WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen(sofort: true));
  }

  @override
  void didUpdateWidget(Plakatreihe alt) {
    super.didUpdateWidget(alt);
    if (alt.gewaehlt != widget.gewaehlt) WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen());
  }

  @override
  void dispose() {
    _rolle.dispose();
    super.dispose();
  }

  void _zeigen({bool sofort = false}) {
    if (!mounted || !_rolle.hasClients) return;
    final p = _rolle.position;
    final davor = {for (final MapEntry(:key, :value) in widget.abschnitte.entries) if (key <= widget.gewaehlt) key: value};
    final links = widget.rand + widget.gewaehlt * widget.breite + Plakatreihe.zwischenraum(widget.gewaehlt + 1, davor);
    final mitte = links + widget.breite / 2 - p.viewportDimension / 2;
    final ziel = mitte.clamp(0.0, p.maxScrollExtent);
    sofort || MBewegung.ruhig(context) ? _rolle.jumpTo(ziel) : _rolle.animateTo(ziel, duration: MBewegung.normal(context), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final reihe = SizedBox(
      height: Plakatreihe.hoehe(widget.breite) - Plakatreihe._schild,
      child: ListView.separated(
        controller: _rolle,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: widget.rand),
        itemCount: widget.titel.length,
        separatorBuilder: (_, i) => SizedBox(width: widget.abschnitte.containsKey(i + 1) ? Plakatreihe._absatz : Plakatreihe.luecke),
        itemBuilder: (context, i) {
          final f = widget.titel[i];
          final an = i == widget.gewaehlt;
          void tippen() => an ? (f.ansehen ?? f.spielen)() : widget.onWahl(i);
          return Align(
            alignment: Alignment.bottomCenter,
            // Eigener Knoten: Sonst liest der Bildschirmleser das Schild darüber als Teil des Knopfs vor.
            child: Semantics(
              container: true,
              button: true,
              selected: an,
              label: [f.titel, if (f.geloest) l.verdict_stamp_solid].join(', '),
              onTap: tippen,
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('plakat-${f.id}'),
                onTap: tippen,
                onFocusChange: (hat) => hat && !an ? widget.onWahl(i) : null,
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                child: AnimatedScale(
                  scale: an ? 1.08 : 1,
                  alignment: Alignment.bottomCenter,
                  duration: MBewegung.schnell(context),
                  curve: Curves.easeOutCubic,
                  child: Filmplakat(akte: f.id, titel: f.titel, breite: widget.breite, gewaehlt: an, geloest: f.geloest),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (widget.abschnitte.isEmpty) return reihe;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _Schilder(abschnitte: widget.abschnitte, gewaehlt: widget.gewaehlt, onWahl: widget.onWahl, rand: widget.rand)),
            if (widget.daneben case final d?) Padding(padding: EdgeInsets.only(right: widget.rand), child: d),
          ],
        ),
        reihe,
      ],
    );
  }
}

/// Die Schilder über der Reihe. Das helle gehört zum gewählten Plakat.
class _Schilder extends StatefulWidget {
  const _Schilder({required this.abschnitte, required this.gewaehlt, required this.onWahl, required this.rand});

  final Map<int, String> abschnitte;
  final int gewaehlt;
  final ValueChanged<int> onWahl;
  final double rand;

  @override
  State<_Schilder> createState() => _SchilderState();
}

class _SchilderState extends State<_Schilder> {
  final _an = GlobalKey();
  int? _fokus;

  /// Das erste Plakat des Abschnitts, in dem das gewählte hängt.
  int get _hier => widget.abschnitte.keys.where((i) => i <= widget.gewaehlt).last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen(sofort: true));
  }

  @override
  void didUpdateWidget(_Schilder alt) {
    super.didUpdateWidget(alt);
    if (alt.gewaehlt != widget.gewaehlt) WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen());
  }

  /// Am Handy passen nicht alle Schilder nebeneinander.
  void _zeigen({bool sofort = false}) {
    final c = _an.currentContext;
    if (!mounted || c == null) return;
    // Nur die Schilder selbst rollen, nicht die Seite.
    final rolle = Scrollable.of(c), o = c.findRenderObject()!;
    unawaited(rolle.position.ensureVisible(o, alignment: 0.5, duration: sofort || MBewegung.ruhig(context) ? Duration.zero : MBewegung.normal(context), curve: Curves.easeOutCubic));
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SizedBox(
      height: Plakatreihe._schild,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: widget.rand),
        child: Row(
          children: [
            for (final MapEntry(key: i, value: schild) in widget.abschnitte.entries)
              Padding(
                key: i == _hier ? _an : null,
                padding: const EdgeInsets.only(right: 26),
                child: Semantics(
                  container: true,
                  button: true,
                  selected: i == _hier,
                  child: InkWell(
                    key: ValueKey('schild-$i'),
                    onTap: () => widget.onWahl(i),
                    onFocusChange: (hat) => setState(() => _fokus = hat ? i : (_fokus == i ? null : _fokus)),
                    onHover: (hat) => setState(() => _fokus = hat ? i : (_fokus == i ? null : _fokus)),
                    splashFactory: NoSplash.splashFactory,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    focusColor: Colors.transparent,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        padding: const EdgeInsets.only(bottom: 3),
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(width: 3, color: i == _fokus ? f.akzentHell : (i == _hier ? f.signal : Colors.transparent)))),
                        child: Text(
                          schild,
                          softWrap: false,
                          textScaler: TextScaler.noScaling,
                          style: MPapierSchrift.marke.copyWith(color: i == _hier || i == _fokus ? f.akzentHell : f.papierLeise),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


/// Angaben einer Akte für ihre Marke: Nummer und Besetzung.
String aktenmarke(L l, AkteInfo a, int index) =>
    [l.start_akte_nummer(akteNummer(index)), if (a.minRollen != null && a.maxRollen != null) l.detektei_personen(a.minRollen!, a.maxRollen!)].join('  ·  ');

/// Ton und Besetzung einer Akte („Noir  ·  4 bis 8 Personen“).
String aktenAngaben(L l, AkteInfo a) =>
    [if (a.ton.isNotEmpty) akteTonText(l, a.ton), if (a.minRollen != null && a.maxRollen != null) l.detektei_personen(a.minRollen!, a.maxRollen!)].join('  ·  ');
