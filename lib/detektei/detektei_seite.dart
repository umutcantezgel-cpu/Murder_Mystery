import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show KartenKatalog;
import 'package:provider/provider.dart';

import '../abend/abend_rueckkehr.dart';
import '../abend/online/rueckkehr.dart';
import '../app/rechner.dart';
import '../app/router.dart';
import '../app/vollbild_knopf.dart';
import '../geraet/fernseher.dart';
import '../geschichte/geschichte.dart';
import '../karten/katalog_laden.dart';
import '../kalender/blatt.dart' show Kalenderzettel;
import '../kasse/karte.dart' show Kassenmarke;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import '../tagesfall/tagesfall_zettel.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'dienstausweis.dart';
import 'erster_fall.dart';
import 'filmplakat.dart';
import 'name_dialog.dart';
import 'programm.dart';
import 'schreibtisch.dart';

/// Der Start des Spiels (Route `/`): Jede Akte ist ein Film. Groß im Bild stehen Raum, Leute und
/// Schriftzug der gewählten Akte, darunter die Plakate aller Akten.
///
/// Breite Bildschirme zeigen alles auf einem Blick, mit den übrigen Seiten in der Leiste oben. Am
/// Handy wischt man durch die Filme; Fall des Tages, Sammlung, Profil und PDFs folgen darunter.
class DetekteiSeite extends StatefulWidget {
  const DetekteiSeite({super.key});

  /// Zuletzt gewählter Film; wer aus einer Akte zurückkommt, steht wieder bei ihr. Beim Start ist es der zuletzt
  /// gespielte ([MetaStore.zuletztGespielt]).
  static String? zuletzt;

  /// Liest das Programm und holt die Bilder der Plakate, bevor die Seite steht. Schlägt es fehl, liest die Seite selbst
  /// und zeigt den Fehler.
  static Future<void> vorladen() async {
    try {
      final p = await Programm.laden();
      final ids = ['haelfte', 'pralinen', for (final a in p.akten) a.id, 'nacht', 'strasse', 'altstadt', 'buero', 'zeitung', 'peilwagen', 'stummfilm', 'auf_sendung', 'ohrenzeuge', 'puppenhaus', 'kabinett', 'elstern', 'passagiere', 'stammrunde', 'grosse_buehne', 'handschuh', 'rueckwaerts', 'butler', 'vogelfrei', 'gesucht', 'maulwurf', 'unruh', 'bunterabend', 'hotel', 'geruecht', 'alibi', 'augenzeuge'];
      void hole(String pfad) => AssetImage(pfad)
          .resolve(ImageConfiguration.empty)
          .addListener(ImageStreamListener((bild, _) => bild.dispose(), onError: (_, _) {}));
      hole(Kulissenbild.pfad(ids.first, 1));
      for (final id in ids) {
        hole(Plakatkunst.pfad(id));
      }
      // Die großen Bilder der übrigen Filme holt der Browser in Ruhe hinterher, damit das Umschalten nicht wartet.
      if (kIsWeb) unawaited(_grosseBilder(ids));
    } catch (e) {
      debugPrint('DETEKTEI vorladen fehler $e');
    }
  }

  static Future<void> _grosseBilder(List<String> ids) async {
    await Future<void>.delayed(const Duration(seconds: 3));
    for (final id in ids) {
      for (final pfad in [Kulissenbild.pfad(id, 1), if (id != 'haelfte' && id != 'nacht') 'assets/plakate/$id.webp']) {
        try {
          await rootBundle.load(pfad);
        } catch (_) {
          return;
        }
      }
    }
  }

  @override
  State<DetekteiSeite> createState() => _DetekteiSeiteState();
}

class _DetekteiSeiteState extends State<DetekteiSeite> {
  late Future<Programm> _programm = Programm.laden();

  /// Holt im Browser schon das Bild hinter dem Titel des nächsten Kapitels, damit es dort gleich steht.
  Future<void> _naechsterOrt(Geschichte? g) async {
    if (!mounted) return;
    final weiter = g?.naechstes(context.read<MetaStore>());
    if (weiter == null || !weiter.id.startsWith('geschichte_')) return;
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) await precacheImage(AssetImage(Kulissenbild.pfad(weiter.id, 1)), context, onError: (_, _) {});
  }

  /// Katalog der Sammelkarten für den Fortschritt der Sammlung.
  KartenKatalog? _katalog;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) unawaited(_programm.then((p) => _naechsterOrt(p.geschichte), onError: (_) {}));
    kartenBereit(context.read<MetaStore>())
        .then((k) {
          if (mounted) setState(() => _katalog = k);
        })
        .catchError((Object e) {
          debugPrint('DETEKTEI karten fehler $e');
        });
    // Beim ersten Start fragt das Spiel nach dem Namen. Ist es zugleich das erste Bild überhaupt, zeigt es gleich die
    // Frage, statt die Startseite zu zeichnen und sofort zu verdecken.
    if (!context.read<MetaStore>().hasName) {
      final bindung = WidgetsBinding.instance..deferFirstFrame();
      bindung.addPostFrameCallback((_) {
        if (mounted) showNameDialog(context, first: true);
        bindung.addPostFrameCallback((_) => bindung.allowFirstFrame());
        bindung.scheduleFrame();
      });
    }
  }

  /// Am Rechner: das Programm schließen, nach einer Rückfrage.
  Future<void> _beenden() async {
    final l = L.of(context);
    final ja = await frageKarteikarte(context, titel: l.rechner_beenden_titel, text: l.rechner_beenden_text, ja: l.rechner_beenden, nein: l.rechner_beenden_nein);
    if (ja) await Rechner.instanz.beenden();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Programm>(
    initialData: Programm.da,
    future: _programm,
    builder: (context, snap) {
      final l = L.of(context);
      final meta = context.watch<MetaStore>();
      final programm = snap.data ?? Programm.leer;
      final gruppen = programm.gruppen(context, l, meta);
      final filme = [
        for (final (_, titel) in gruppen)
          for (final f in titel) f.mit(() => meta.merkeGespielt(f.id)),
      ];
      final abschnitte = <int, String>{};
      var erstes = 0;
      for (final (schild, titel) in gruppen) {
        abschnitte[erstes] = schild;
        erstes += titel.length;
      }
      final stelle = filme.indexWhere((f) => f.id == (DetekteiSeite.zuletzt ?? meta.zuletztGespielt));
      final wahl = stelle < 0 ? 0 : stelle;
      final film = filme.isEmpty ? null : filme[wahl];
      final katalog = _katalog;
      final sicht = _Sicht(
        filme: filme,
        abschnitte: abschnitte,
        wahl: wahl,
        onWahl: (i) => setState(() => DetekteiSeite.zuletzt = filme[i].id),
        druck: switch (programm.akten.where((a) => a.druckbar).firstOrNull) {
          final a? when !Fernseher.ist => () => context.go(Routes.druckmappeVon(a.id, ausDetektei: true)),
          _ => null,
        },
        karten: katalog == null ? null : (katalog.alle.where((k) => meta.besitztKarte(k.id)).length, katalog.alle.length),
        neueste: katalog == null || meta.neuesteKarte == null ? null : katalog[meta.neuesteKarte!]?.titel,
        beenden: Rechner.aktiv ? _beenden : null,
        fehler: snap.hasError
            ? () => setState(() {
                _programm = Programm.laden();
              })
            : null,
      );
      final g = MediaQuery.sizeOf(context);
      final breit = g.width >= 900 && g.height >= 560 && g.width > g.height;
      return AkteThema(
        akte: film?.id ?? '',
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MKulisse(akte: film?.id, offen: 0.92, child: breit ? _Leinwand(sicht) : _Handzettel(sicht)),
          ),
        ),
      );
    },
  );
}

/// Was beide Fassungen der Startseite zeigen.
class _Sicht {
  const _Sicht({required this.filme, required this.abschnitte, required this.wahl, required this.onWahl, this.druck, this.karten, this.neueste, this.beenden, this.fehler});

  final List<Filmtitel> filme;
  final Map<int, String> abschnitte;
  final int wahl;
  final ValueChanged<int> onWahl;

  /// Öffnet die Druckmappe der ersten Akte mit Druckfassung.
  final VoidCallback? druck;

  /// Karten im Besitz und Karten insgesamt.
  final (int, int)? karten;
  final String? neueste;
  final VoidCallback? beenden;

  /// Nochmal laden, wenn die Akten nicht zu lesen waren.
  final VoidCallback? fehler;

  Filmtitel? get film => filme.isEmpty ? null : filme[wahl];

  void blaettern(int um) {
    if (filme.isEmpty) return;
    onWahl((wahl + um) % filme.length);
  }
}

/// Das kleine Kalenderblatt oben: ein Tipp führt zu den drei Aufgaben des Tages.
class _Kalender extends StatelessWidget {
  const _Kalender({required this.hoehe});
  final double hoehe;

  @override
  Widget build(BuildContext context) {
    final heute = Nachtkalender.heute, ab = context.select<MetaStore, bool>((m) => m.kalender.zuletzt == Nachtkalender.schreibe(heute));
    return Kalenderzettel(key: const ValueKey('zum-kalender'), tag: heute, fertig: ab, hoehe: hoehe, onTap: () => context.go(Routes.heute));
  }
}

/// PC, Steam Deck und Tablet quer.
class _Leinwand extends StatelessWidget {
  const _Leinwand(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final rand = (g.width * 0.035).clamp(28.0, 72.0);
    final zahl = math.max(s.filme.length, 1);
    final plakat = math.min((g.width - 2 * rand - Plakatreihe.zwischenraum(zahl, s.abschnitte)) / zahl, g.height * 0.17).clamp(88.0, 200.0);
    final streifen = Plakatreihe.hoehe(plakat);
    final titel = math.min(g.width * 0.082, g.height * (g.height < 860 ? 0.12 : 0.145)).clamp(54.0, 170.0);
    // Text und Knöpfe links, das Bild rechts daneben und unter der Leiste: Helle Schrift auf dem hellen Blatt wäre nicht zu lesen.
    final textbreite = (g.width * 0.52).clamp(580.0, 860.0);
    final bildhoehe = math.min(g.height * 0.8, g.height - streifen * 0.62 - MediaQuery.paddingOf(context).top - 74);
    final bildbreite = math.min(math.min(g.width * 0.66, g.height * 1.2), (g.width * 1.02 - rand - textbreite) / 0.79);
    final film = s.film;
    final leiste = Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: MordakteWortmarke(groesse: (g.height * 0.038).clamp(28.0, 44.0)),
          ),
        ),
        // Mit sehr großer Schrift brechen die Knöpfe in eine zweite Zeile um.
        Expanded(
          flex: 5,
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (s.druck != null) MKnopf(text: l.detektei_druck_pdfs, art: MKnopfArt.leise, onPressed: s.druck),
              const _Kalender(hoehe: 58),
              const SizedBox(width: 8),
              MKnopf(text: l.detektei_sammlung, art: MKnopfArt.leise, onPressed: () => context.go(Routes.sammlung)),
              MKnopf(text: l.detektei_profil, art: MKnopfArt.leise, onPressed: () => context.go(Routes.profile)),
            ],
          ),
        ),
        const VollbildKnopf(),
        MTonSchalter(an: l.ton_an, aus: l.ton_aus),
        if (s.beenden != null) IconButton(tooltip: l.rechner_beenden, color: f.papier, icon: const Icon(Icons.power_settings_new_rounded), onPressed: s.beenden),
      ],
    );
    return MHintergrund(
      child: Stack(
        children: [
          Positioned(
            right: -g.width * 0.02,
            bottom: streifen * 0.62,
            width: bildbreite,
            height: bildhoehe,
            child: IgnorePointer(
              child: _Auftritt(film?.id ?? '', child: Plakatfiguren(akte: film?.id ?? '')),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: streifen * 1.7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.9), f.grund],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: EdgeInsets.fromLTRB(rand, 14, rand - 12, 0), child: leiste),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final inhalt = ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: textbreite),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.fehler != null) _Fehler(s.fehler!),
                            if (film != null) ...[
                              _Auftritt(film.id, frei: true, child: _Titelblock(film, groesse: titel)),
                              const SizedBox(height: MMass.s20),
                              const _Rueckkehr(),
                              ErsterFall(gewaehlt: film.id, sonst: _Knoepfe(film)),
                            ],
                          ],
                        ),
                      );
                      // Steht noch „Abend fortsetzen“ dabei, wird es in kleinen Fenstern eng: Dann rückt alles ein wenig zusammen,
                      // statt an die Plakate zu stoßen. Wer große Schrift braucht, rollt lieber.
                      if (MediaQuery.textScalerOf(context).scale(10) <= 11.5) {
                        return Padding(
                          padding: EdgeInsets.only(left: rand, top: 6, bottom: 14),
                          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: inhalt),
                        );
                      }
                      return SingleChildScrollView(
                        padding: EdgeInsets.only(left: rand, bottom: 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 14)), child: inhalt),
                        ),
                      );
                    },
                  ),
                ),
                if (s.filme.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Plakatreihe(titel: s.filme, abschnitte: s.abschnitte, gewaehlt: s.wahl, onWahl: s.onWahl, breite: plakat, rand: rand, daneben: Kassenmarke(key: const ValueKey('zur-kasse'), onTap: () => context.go(Routes.kasse))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Handy und Tablet hochkant: das Plakat bildschirmgroß, darunter alles Weitere.
class _Handzettel extends StatelessWidget {
  const _Handzettel(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final oben = MediaQuery.paddingOf(context).top;
    final film = s.film;
    final quer = g.width > g.height;
    final buehne = quer ? g.height * 0.9 : math.min(g.height * 0.64, g.width * 1.42);
    final rand = g.width >= 600 ? 36.0 : 20.0;
    final titel = math.min(g.width * 0.165, buehne * 0.17).clamp(44.0, 120.0);
    final karten = s.karten;
    final wort = Padding(
      padding: EdgeInsets.fromLTRB(rand, oben + 8, rand - 10, 0),
      child: Row(
        children: [
          const Expanded(
            child: Align(alignment: Alignment.centerLeft, child: MordakteWortmarke(groesse: 27)),
          ),
          if (s.druck != null)
            IconButton(
              tooltip: l.detektei_druck_pdfs,
              color: f.papier,
              icon: const Icon(Icons.print_rounded),
              constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
              onPressed: s.druck,
            ),
          const _Kalender(hoehe: 50),
          const SizedBox(width: 2),
          MTonSchalter(an: l.ton_an, aus: l.ton_aus),
        ],
      ),
    );
    final held = SizedBox(
      height: buehne,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: Kulissenbild(akte: film?.id ?? '')),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0.72), f.nachtOben.withValues(alpha: 0.2), f.grund.withValues(alpha: 0.1), f.grund],
                  stops: const [0, 0.24, 0.5, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: quer ? g.width * 0.36 : -g.width * 0.14,
            right: quer ? 0 : -g.width * 0.14,
            bottom: quer ? 0 : buehne * 0.2,
            top: oben + 44,
            child: _Auftritt(film?.id ?? '', child: Plakatfiguren(akte: film?.id ?? '')),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: buehne * 0.6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.8), f.grund],
                  stops: const [0, 0.55, 0.72],
                ),
              ),
            ),
          ),
          if (film != null)
            Positioned(
              left: rand,
              right: rand,
              bottom: 0,
              child: _Auftritt(film.id, frei: true, child: _Titelblock(film, groesse: titel, zeile: false)),
            ),
          Positioned(left: 0, right: 0, top: 0, child: wort),
        ],
      ),
    );
    return ColoredBox(
      color: f.grund,
      child: RollFlaeche(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (film == null)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s24),
                child: wort,
              )
            else
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: film.ansehen,
                excludeFromSemantics: true,
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() > 120) s.blaettern(v < 0 ? 1 : -1);
                },
                child: held,
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760 + 2 * rand),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(rand, MMass.s12, rand, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (s.fehler != null) _Fehler(s.fehler!),
                      if (film != null) ...[
                        Text(film.zeile, style: MPapierSchrift.erzaehler),
                        if (film.vermerk != null) _Vermerk(film),
                        const SizedBox(height: MMass.s16),
                        const _Rueckkehr(),
                        ErsterFall(gewaehlt: film.id, sonst: _Knoepfe(film, breit: true)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (s.filme.isNotEmpty) ...[
              const SizedBox(height: MMass.s24),
              Plakatreihe(titel: s.filme, abschnitte: s.abschnitte, gewaehlt: s.wahl, onWahl: s.onWahl, breite: g.width >= 600 ? 150 : 112, rand: rand),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760 + 2 * rand),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(rand, 0, rand, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Eintrag(bild: const Icon(Icons.confirmation_number_rounded, size: 30), titel: l.start_kasse, hinweis: l.start_kasse_text, onTap: () => context.go(Routes.kasse)),
                      const SizedBox(height: MMass.s16),
                      const TagesfallZettel(),
                      const SizedBox(height: MMass.s16),
                      _Eintrag(
                        bild: const Icon(Icons.style_outlined, size: 30),
                        titel: l.detektei_sammlung,
                        hinweis: karten == null ? l.detektei_sammlung_hinweis : l.karten_sammlung_fortschritt(karten.$1, karten.$2),
                        zusatz: s.neueste == null ? null : l.karten_detektei_neueste(s.neueste!),
                        onTap: () => context.go(Routes.sammlung),
                      ),
                      const _ProfilEintrag(),
                      if (s.druck != null) _Eintrag(bild: const Icon(Icons.print_rounded, size: 30), titel: l.detektei_druck_pdfs, onTap: s.druck!),
                      if (s.beenden != null) _Eintrag(bild: const Icon(Icons.power_settings_new_rounded, size: 30), titel: l.rechner_beenden, onTap: s.beenden!),
                    ],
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

/// Blendet beim Wechsel des Films weich über.
class _Auftritt extends StatelessWidget {
  const _Auftritt(this.id, {required this.child, this.frei = false});

  final String id;
  final Widget child;

  /// Der scheidende Titel darf höher sein als der neue. Figuren füllen dagegen ihren Platz und brauchen seine Höhe.
  final bool frei;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MBewegung.normal(context),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: const Interval(0.5, 1, curve: Curves.easeIn),
    layoutBuilder: (jetzt, frueher) => Stack(
      alignment: Alignment.bottomLeft,
      children: [
        for (final k in mVorher(jetzt, frueher))
          Positioned.fill(
            child: OverflowBox(
              alignment: Alignment.bottomLeft,
              maxHeight: frei ? double.infinity : null,
              child: ExcludeSemantics(child: k),
            ),
          ),
        ?jetzt,
      ],
    ),
    transitionBuilder: (kind, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0.03, 0), end: Offset.zero).animate(a),
        child: kind,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(id), child: child),
  );
}

/// Marke, Schriftzug und der eine Satz.
class _Titelblock extends StatelessWidget {
  const _Titelblock(this.film, {required this.groesse, this.zeile = true});

  final Filmtitel film;
  final double groesse;
  final bool zeile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(film.marke, style: MPapierSchrift.marke.copyWith(color: MFarben.von(context).akzentHell)),
      SizedBox(height: groesse * 0.1),
      MAktentitel(akte: film.id, titel: film.titel, groesse: groesse),
      if (zeile) ...[
        SizedBox(height: groesse * 0.14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(film.zeile, style: MPapierSchrift.erzaehler.copyWith(fontSize: 23)),
        ),
        if (film.vermerk != null) _Vermerk(film),
      ],
    ],
  );
}

/// Bisheriges Ergebnis einer Akte.
class _Vermerk extends StatelessWidget {
  const _Vermerk(this.film);

  final Filmtitel film;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final l = L.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: Row(
        children: [
          if (film.geloest) ...[Icon(Icons.check_circle_rounded, size: 20, color: f.akzentHell), const SizedBox(width: 7)],
          Flexible(
            child: Text([if (film.geloest) l.verdict_stamp_solid, film.vermerk!].join(', '), style: MPapierSchrift.leise.copyWith(color: f.akzentHell, fontSize: 17)),
          ),
        ],
      ),
    );
  }
}

/// Spielen, Akte ansehen, Beitreten. Ein Film ohne eigene Seite hat keinen Knopf dafür.
class _Knoepfe extends StatelessWidget {
  const _Knoepfe(this.film, {this.breit = false});

  final Filmtitel film;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final spielen = MKnopf(text: film.spielenText ?? l.start_spielen, icon: Icons.play_arrow_rounded, gross: true, breit: breit, ganzeWorte: true, onPressed: film.spielen);
    final ansehen = film.ansehen == null ? null : MKnopf(text: film.ansehenText ?? l.start_ansehen, art: MKnopfArt.zweit, breit: breit, ganzeWorte: true, onPressed: film.ansehen);
    final beitreten = MKnopf(
      text: l.detektei_beitreten,
      art: breit ? MKnopfArt.zweit : MKnopfArt.leise,
      breit: breit,
      ganzeWorte: true,
      semantik: '${l.detektei_beitreten}. ${l.detektei_beitreten_hinweis}',
      onPressed: () => context.go(Routes.beitreten),
    );
    if (!breit) return Wrap(spacing: MMass.s12, runSpacing: MMass.s12, crossAxisAlignment: WrapCrossAlignment.center, children: [spielen, ?ansehen, beitreten]);
    return LayoutBuilder(
      builder: (context, box) {
        final neben = box.maxWidth > 250 * MediaQuery.textScalerOf(context).scale(1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            spielen,
            const SizedBox(height: MMass.s12),
            if (ansehen == null)
              beitreten
            else if (neben)
              Row(
                children: [
                  Expanded(child: ansehen),
                  const SizedBox(width: MMass.s12),
                  Expanded(child: beitreten),
                ],
              )
            else ...[
              ansehen,
              const SizedBox(height: MMass.s12),
              beitreten,
            ],
          ],
        );
      },
    );
  }
}

/// Ein abgelegter Abend (Solo oder reihum) und ein Platz in einem Online-Abend.
class _Rueckkehr extends StatelessWidget {
  const _Rueckkehr();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [AbendRueckkehr(), OnlineRueckkehr()]),
  );
}

class _Fehler extends StatelessWidget {
  const _Fehler(this.nochmal);

  final VoidCallback nochmal;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.detektei_akten_fehler, style: MPapierSchrift.text),
          const SizedBox(height: MMass.s12),
          MKnopf(text: l.detektei_nochmal, art: MKnopfArt.zweit, onPressed: nochmal),
        ],
      ),
    );
  }
}

/// Zeile unter den Plakaten: Bild, Titel, Hinweis.
class _Eintrag extends StatelessWidget {
  const _Eintrag({required this.bild, required this.titel, required this.onTap, this.hinweis, this.zusatz});

  final Widget bild;
  final String titel;
  final String? hinweis;
  final String? zusatz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s12),
      child: Semantics(
        button: true,
        child: MBlatt(
          onTap: onTap,
          padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: f.akzent),
                child: SizedBox(width: 46, child: Center(child: bild)),
              ),
              const SizedBox(width: MMass.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(titel, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 23)),
                    if (hinweis != null) GanzeWorte(hinweis!, style: MPapierSchrift.leise),
                    if (zusatz != null) GanzeWorte(zusatz!, style: MPapierSchrift.leise.copyWith(color: f.akzentHell)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: f.papierLeise),
            ],
          ),
        ),
      ),
    );
  }
}

/// Das eigene Gesicht mit Rang; führt ins Profil.
class _ProfilEintrag extends StatelessWidget {
  const _ProfilEintrag();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final name = meta.name ?? l.name_default;
    return MergeSemantics(
      child: _Eintrag(
        bild: MPortrait(look: detektivAussehen(meta), groesse: 46, stimmung: PortraitStimmung.freundlich),
        titel: l.detektei_profil,
        hinweis: '$name, ${l.rankName(meta.rank)}',
        onTap: () => context.go(Routes.profile),
      ),
    );
  }
}
