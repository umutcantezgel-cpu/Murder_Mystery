import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../abend/nachspiel_blatt.dart';
import '../app/router.dart';
import '../app/wartebild.dart';
import '../klang/einladung.dart';
import '../klang/kostprobe.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'akte_bausteine.dart';
import 'akten.dart';
import 'filmplakat.dart';
import 'gastgeber_seite.dart' show GastgeberZettel;
import 'schreibtisch.dart' show GanzeWorte;

/// Seite einer Akte (Route `/akte/:id`): der Film mit Besetzung und Vorspann.
///
/// - Oben (am PC links) Schriftzug, Untertitel, Angaben und das bisherige Ergebnis.
/// - „Personen“: das Opfer und die Besetzung wie im Vorspann.
/// - „Die Lage“: Stimmung, Schauplatz, Anlass, Zeitpunkt.
/// - „Vier Wahrheiten“: ein Ende je möglichem Täter, offen nur für gelöste ([WahrheitenBlatt]).
///
/// Alles andere stammt aus öffentlichen Feldern ([AkteAuszug]); kein Blatt verrät,
/// wer als Täter in Frage kommt. Unten führt der Weg in den Assistenten, bei
/// Akten mit Steckbriefen zu Steckbriefen und Übersicht (ein Tipp, M5), bei
/// Akten mit Druckfassung auch zur Druckmappe („PDFs zum Ausdrucken“).
class AkteSeite extends StatefulWidget {
  const AkteSeite({super.key, required this.akteId});

  final String akteId;

  @override
  State<AkteSeite> createState() => _AkteSeiteState();
}

class _AkteSeiteState extends State<AkteSeite> {
  late Future<List<AkteInfo>> _akten = AktenKatalog.laden();
  late final Future<AkteAuszug> _auszug = AkteAuszug.laden(widget.akteId);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AkteThema(
      akte: widget.akteId,
      child: Builder(
        builder: (context) {
          final f = MFarben.von(context);
          final zurueck = MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.start));
          return Scaffold(
            backgroundColor: f.grund,
            body: FutureBuilder<List<AkteInfo>>(
              future: _akten,
              builder: (context, snap) {
                if (snap.hasError) {
                  return MRahmen(
                    aktionen: [zurueck],
                    child: MBlatt(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l.detektei_akten_fehler, style: MPapierSchrift.text),
                          const SizedBox(height: MMass.s12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: MKnopf(text: l.detektei_nochmal, art: MKnopfArt.zweit, onPressed: () => setState(() { _akten = AktenKatalog.laden(); })),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final liste = snap.data;
                if (liste == null) return Wartebild(onZurueck: () => context.go(Routes.start));
                final index = liste.indexWhere((a) => a.id == widget.akteId);
                if (index < 0) {
                  return MRahmen(
                    aktionen: [zurueck],
                    child: MBlatt(child: Text(l.detektei_akte_unbekannt, style: MPapierSchrift.text)),
                  );
                }
                final akte = liste[index];
                final breit = MRahmen.doppelseite(context);
                final werkzeuge = [
                  if (akte.hat('steckbriefe'))
                    MKnopf(text: l.detektei_akte_steckbriefe, art: MKnopfArt.zweit, icon: Icons.badge_outlined, onPressed: () => context.go(Routes.steckbriefeVon(akte.id))),
                  if (akte.druckbar)
                    MKnopf(
                      text: l.detektei_druck_pdfs,
                      art: MKnopfArt.zweit,
                      icon: Icons.print_rounded,
                      ganzeWorte: true,
                      onPressed: () => context.go(Routes.druckmappeVon(akte.id)),
                    ),
                ];
                final vorher = breit && werkzeuge.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 36),
                        child: _VorbereitenBlatt(akte: akte, knoepfe: werkzeuge),
                      )
                    : null;
                return MKulisse(
                  bild: breit ? 2 : 1,
                  offen: breit ? 0.5 : 0.75,
                  child: MRahmen(
                    linkeSpalte: breit ? _Deckblatt(akte: akte, index: index) : null,
                    aktionen: [
                      zurueck,
                      MKnopf(text: l.detektei_akte_spielen, icon: Icons.play_arrow_rounded, onPressed: () => context.go(Routes.abendNeuMit(akte.id))),
                    ],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Am Handy gleich unter dem Titel: Bei zwanzig Personen läge es sonst weit unten.
                        if (!breit) ...[const SizedBox(height: MMass.s8), _Deckblatt(akte: akte, index: index), if (werkzeuge.isNotEmpty) _VorbereitenBlatt(akte: akte, knoepfe: werkzeuge, kopf: false)],
                        FutureBuilder<AkteAuszug>(
                          future: _auszug,
                          builder: (context, snap) {
                            final a = snap.data;
                            if (a == null || a.leer) return vorher ?? const SizedBox.shrink();
                            final lage = a.lage;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (a.personen.isNotEmpty || a.opfer != null) ...[SizedBox(height: breit ? MMass.s4 : MMass.s32), _PersonenBlatt(auszug: a)],
                                if (lage != null) ...[const SizedBox(height: 44), _LageBlatt(lage: lage)],
                                ?vorher,
                                WahrheitenBlatt(akte: akte.id),
                                GastgeberZettel(akte: akte.id),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: MMass.s16),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Der Titel wie auf dem Plakat: Schriftzug, Untertitel, Angaben und das bisherige Ergebnis. Am Handy
/// stehen die Leute der Akte darüber.
class _Deckblatt extends StatelessWidget {
  const _Deckblatt({required this.akte, required this.index});

  final AkteInfo akte;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context);
    final stand = context.watch<MetaStore>().akten[akte.id];
    final geloest = akteGeloest(stand);
    final worte = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte('${l.start_akte_nummer(akteNummer(index))}  ·  ${aktenAngaben(l, akte)}', stil: MPapierSchrift.marke.copyWith(color: f.akzentHell)),
        const SizedBox(height: MMass.s8),
        MAktentitel(akte: akte.id, titel: akte.titel, groesse: breit ? 76 : 66),
        const SizedBox(height: MMass.s12),
        MGanzeWorte(akte.untertitel, stil: MPapierSchrift.erzaehler),
        const SizedBox(height: MMass.s12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(geloest ? Icons.check_circle_rounded : Icons.help_outline_rounded, size: 20, color: f.akzentHell),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                [
                  geloest ? l.verdict_stamp_solid : l.verdict_stamp_unsolved,
                  if (stand != null && stand.gespielt > 0) l.detektei_akte_stand(stand.gespielt, stand.bestPunkte),
                ].join(', '),
                style: MPapierSchrift.leise.copyWith(color: f.akzentHell, fontSize: 17),
              ),
            ),
          ],
        ),
        const SizedBox(height: MMass.s8),
        KostprobeKnopf(akte: akte.id),
      ],
    );
    if (breit) return worte;
    return LayoutBuilder(
      builder: (context, box) {
        final figuren = math.min(box.maxWidth * 0.72, 380.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -box.maxWidth * 0.08,
              right: -box.maxWidth * 0.08,
              top: 0,
              height: figuren,
              child: Plakatfiguren(akte: akte.id),
            ),
            Positioned(
              left: -40,
              right: -40,
              top: figuren * 0.5,
              height: figuren * 0.55,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.9), f.grund.withValues(alpha: 0)],
                    stops: const [0, 0.88, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: figuren * 0.8),
              child: worte,
            ),
          ],
        );
      },
    );
  }
}

/// Was sich vor dem Abend tun lässt, auf der rechten Seite der Doppelseite.
class _VorbereitenBlatt extends StatelessWidget {
  const _VorbereitenBlatt({required this.akte, required this.knoepfe, this.kopf = true});

  final AkteInfo akte;
  final bool kopf;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (kopf) _Kopf(L.of(context).detektei_akte_vorher) else const SizedBox(height: MMass.s16),
      Wrap(
        spacing: MMass.s12,
        runSpacing: MMass.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...knoepfe,
          EinladungKnopf(akte: akte.id, titel: akte.titel),
        ],
      ),
    ],
  );
}

/// Überschrift eines Abschnitts der Seite.
class _Kopf extends StatelessWidget {
  const _Kopf(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MMass.s12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MSignalstrich(),
        const SizedBox(height: MMass.s8),
        MGanzeWorte(text, stil: MPapierSchrift.titel.copyWith(fontSize: 34)),
      ],
    ),
  );
}

/// „Die Lage“: die Stimmung groß, daneben Schauplatz, Anlass und Zeitpunkt (am Handy darunter).
class _LageBlatt extends StatelessWidget {
  const _LageBlatt({required this.lage});

  final AkteLage lage;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final felder = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lage.schauplatz.isNotEmpty) _Feld(name: l.detektei_akte_schauplatz, wert: lage.schauplatz),
        if (lage.anlass.isNotEmpty) _Feld(name: l.detektei_akte_anlass, wert: lage.anlass),
        if (lage.datum.isNotEmpty) _Feld(name: l.detektei_akte_zeitpunkt, wert: lage.datum),
      ],
    );
    final stimmung = lage.atmosphaere.isEmpty ? null : GanzeWorte(lage.atmosphaere.join(' '), style: MPapierSchrift.erzaehler);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Kopf(l.detektei_akte_lage),
        LayoutBuilder(
          builder: (context, box) {
            if (stimmung == null) return felder;
            if (box.maxWidth < 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  stimmung,
                  const SizedBox(height: MMass.s16),
                  felder,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: stimmung),
                const SizedBox(width: MMass.s32),
                Expanded(child: felder),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Feldname und Wert am Signalstrich; auch bei großer Schrift bleibt jedes Wort ganz.
class _Feld extends StatelessWidget {
  const _Feld({required this.name, required this.wert});

  final String name;
  final String wert;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: MMass.s12),
    padding: const EdgeInsets.only(left: 12),
    decoration: BoxDecoration(
      border: Border(left: BorderSide(color: MFarben.von(context).signal, width: 4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GanzeWorte(name, style: MPapierSchrift.leise),
        GanzeWorte(wert, style: MPapierSchrift.text),
      ],
    ),
  );
}

/// „Personen“: die Besetzung wie im Vorspann, zuerst das Opfer. Jede Figur sieht gleich aus.
class _PersonenBlatt extends StatelessWidget {
  const _PersonenBlatt({required this.auszug});

  final AkteAuszug auszug;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final opfer = auszug.opfer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Kopf(l.abend_start_personen),
        LayoutBuilder(
          builder: (context, box) {
            const abstand = 14.0;
            final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
            final wunsch = (box.maxWidth > 700 ? 168 : 146) * skala;
            final spalten = ((box.maxWidth + abstand) / (wunsch + abstand)).round().clamp(1, 7);
            final breite = ((box.maxWidth - abstand * (spalten - 1)) / spalten).floorToDouble();
            return Wrap(
              spacing: abstand,
              runSpacing: MMass.s20,
              children: [
                if (opfer != null) _Person(person: opfer, breite: breite, opfer: l.intro_victim),
                for (final p in auszug.personen) _Person(person: p, breite: breite),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Eine Figur der Besetzung: großes Bild, Name, Rolle. [opfer] beschriftet das Opfer.
class _Person extends StatelessWidget {
  const _Person({required this.person, required this.breite, this.opfer});

  final KartenFigur person;
  final double breite;
  final String? opfer;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: breite,
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: MFotoabzug(look: person.look ?? const LookDef(), groesse: breite - 16, gedaempft: opfer != null, akzent: person.farbe),
          ),
          const SizedBox(height: MMass.s8),
          if (opfer != null) GanzeWorte(opfer!, style: MPapierSchrift.marke.copyWith(color: MRoh.stempelRot)),
          GanzeWorte(person.name, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 24, height: 1.1)),
          if (person.titel.isNotEmpty) GanzeWorte(person.titel, style: MPapierSchrift.leise),
        ],
      ),
    ),
  );
}
