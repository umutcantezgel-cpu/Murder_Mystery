import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/party_druck.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../party/datei_knopf.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'akte_bausteine.dart';
import 'akten.dart';
import 'schreibtisch.dart' show GanzeWorte;

/// Text der Einladungskarte: Art der Karte („Fahrkarte“), Einladung im Ton der Akte und ein
/// Schlusssatz von Hand. Nennt niemanden aus dem Fall.
typedef Einladungstext = ({String art, String text, String schluss});

/// Ideen für die Person, die einlädt, aus `content/party/zusatz/<akte>/gastgeber.json`:
/// Essen, Deko, Kleidung, Licht und Klang, passend zur Akte und ohne Spoiler.
class Gastgeberzettel {
  const Gastgeberzettel({required this.einleitung, required this.teile, this.einladung});

  final String einleitung;

  /// Text der Einladungskarte; fehlt er, gibt es keine Karte.
  final Einladungstext? einladung;

  /// Ideen je Abschnitt (`essen`, `deko`, `kleidung`, `klang`, `einfach`).
  final Map<String, List<({String name, String text})>> teile;

  /// Abschnitte in der Reihenfolge der Seite.
  static const reihe = ['essen', 'deko', 'kleidung', 'klang', 'einfach'];

  static Gastgeberzettel ausJson(Map<String, Object?> j) => Gastgeberzettel(
        einleitung: j['einleitung'] as String,
        teile: {
          for (final t in (j['teile'] as List).cast<Map<String, Object?>>())
            t['id'] as String: [
              for (final p in (t['punkte'] as List).cast<Map<String, Object?>>()) (name: p['name'] as String, text: p['text'] as String),
            ],
        },
        einladung: switch (j['einladung']) {
          final Map<String, Object?> e => (art: e['name'] as String, text: e['text'] as String, schluss: e['satz'] as String),
          _ => null,
        },
      );

  /// Der Zettel einer Akte; ohne Datei (oder bei Fehlern) `null`.
  static Future<Gastgeberzettel?> laden(String akte, [AssetBundle? bundle]) async {
    try {
      final text = await inhalte(bundle ?? rootBundle).loadString('content/party/zusatz/$akte/gastgeber.json');
      return ausJson(jsonDecode(text) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }
}

String _teilTitel(L l, String id) => switch (id) {
      'essen' => l.gastgeber_essen,
      'deko' => l.gastgeber_deko,
      'kleidung' => l.gastgeber_kleidung,
      'klang' => l.gastgeber_klang,
      _ => l.gastgeber_einfach,
    };

/// Der Zeitplan, für jede Akte gleich: Zeitpunkt und Schritte mit ihrer Kennung im [MetaStore].
List<({String wann, List<(String, String)> schritte})> gastgeberPlan(L l) => [
      (
        wann: l.gastgeber_plan_wochen,
        schritte: [('einladen', l.gastgeber_schritt_einladen), ('steckbriefe', l.gastgeber_schritt_steckbriefe), ('fragen', l.gastgeber_schritt_fragen)],
      ),
      (wann: l.gastgeber_plan_tag, schritte: [('einkaufen', l.gastgeber_schritt_einkaufen), ('geraete', l.gastgeber_schritt_geraete)]),
      (
        wann: l.gastgeber_plan_stunde,
        schritte: [('tisch', l.gastgeber_schritt_tisch), ('licht', l.gastgeber_schritt_licht), ('strom', l.gastgeber_schritt_strom)],
      ),
      (wann: l.gastgeber_plan_start, schritte: [('essen', l.gastgeber_schritt_essen), ('pause', l.gastgeber_schritt_pause)]),
    ];

/// „Ideen für euren Abend“ (Route `/akte/:id/ideen`): Essen, Deko, Kleidung und Klang zur Akte, der
/// Zeitplan zum Abhaken und alles zusammen als Blatt zum Ausdrucken.
class GastgeberSeite extends StatefulWidget {
  const GastgeberSeite({super.key, required this.akteId});

  final String akteId;

  @override
  State<GastgeberSeite> createState() => _GastgeberSeiteState();
}

class _GastgeberSeiteState extends State<GastgeberSeite> {
  late final Future<(AkteInfo?, int, Gastgeberzettel?)> _daten = () async {
    final akten = await AktenKatalog.laden().catchError((Object _) => const <AkteInfo>[]);
    final i = akten.indexWhere((a) => a.id == widget.akteId);
    return (i < 0 ? null : akten[i], i, await Gastgeberzettel.laden(widget.akteId));
  }();

  Future<FertigeDatei> _blatt(L l, String fallTitel, Gastgeberzettel z) async {
    Future<Uint8List> schrift(String name) async => (await rootBundle.load('assets/fonts/$name')).buffer.asUint8List();
    final datei = await gastgeberDatei(
      DruckStil(
        regular: await schrift('Inter-Regular.ttf'),
        fett: await schrift('Inter-Bold.ttf'),
        schreibmaschine: await schrift('SpecialElite-Regular.ttf'),
      ),
      fallTitel: fallTitel,
      titel: l.gastgeber_titel,
      einleitung: z.einleitung,
      teile: [for (final id in Gastgeberzettel.reihe) if (z.teile[id] case final p?) (titel: _teilTitel(l, id), punkte: p)],
      planTitel: l.gastgeber_plan,
      plan: [for (final a in gastgeberPlan(l)) (wann: a.wann, schritte: [for (final (_, text) in a.schritte) text])],
    );
    return (name: datei.name, bytes: datei.bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AkteThema(
      akte: widget.akteId,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: MFarben.von(context).grund,
          body: FutureBuilder(
            future: _daten,
            builder: (context, snap) {
              final (akte, index, zettel) = snap.data ?? (null, -1, null);
              return MRahmen(
                aktionen: [
                  MKnopf(
                    text: l.common_back,
                    art: MKnopfArt.zweit,
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => context.go(Routes.akteVon(widget.akteId)),
                  ),
                ],
                linkeSpalte: Padding(
                  padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s32),
                  child: _Deckel(akteId: widget.akteId, akte: akte, index: index, einleitung: zettel?.einleitung),
                ),
                child: zettel == null
                    ? Text(snap.connectionState == ConnectionState.done ? l.detektei_akte_unbekannt : l.abend_laedt, style: MSchrift.von(context).leise)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ideen(l, zettel, const ['essen'], samen: 81, neigung: -0.004, klammer: true),
                          _ideen(l, zettel, const ['deko'], samen: 82, neigung: 0.003),
                          _ideen(l, zettel, const ['kleidung', 'klang'], samen: 83, neigung: -0.002),
                          _ideen(l, zettel, const ['einfach'], samen: 84, neigung: 0.006, art: PapierArt.notiz),
                          _Plan(akte: widget.akteId),
                          const SizedBox(height: MMass.s24),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: DateiKnopf(
                              text: l.gastgeber_drucken,
                              icon: Icons.print_rounded,
                              bauen: () => _blatt(l, akte?.titel ?? '', zettel),
                            ),
                          ),
                          const SizedBox(height: MMass.s16),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _ideen(L l, Gastgeberzettel z, List<String> ids, {required int samen, required double neigung, bool klammer = false, PapierArt art = PapierArt.akte}) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s24),
        child: MBlatt(
          art: art,
          klammer: klammer,
          klebestreifen: art == PapierArt.notiz,
          samen: samen,
          neigung: neigung,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final id in ids) ...[
                if (id != ids.first) const SizedBox(height: MMass.s8),
                MBlattKopf(zeile: _teilTitel(l, id)),
                for (final p in z.teile[id] ?? const <({String name, String text})>[]) ...[
                  MGanzeWorte(p.name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 18), minimum: 13),
                  const SizedBox(height: 2),
                  Text(p.text, style: MPapierSchrift.text),
                  const SizedBox(height: MMass.s16),
                ],
              ],
            ],
          ),
        ),
      );
}

/// Der Zeitplan zum Abhaken; die Kreuze merkt sich das Gerät je Akte.
class _Plan extends StatelessWidget {
  const _Plan({required this.akte});

  final String akte;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final fertig = meta.vorbereitet(akte);
    return MBlatt(
      art: PapierArt.karteikarte,
      linien: false,
      kopfLinie: 7,
      reissnagel: true,
      samen: 85,
      neigung: -0.003,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MBlattKopf(zeile: l.gastgeber_plan),
          Text(l.gastgeber_plan_hinweis, style: MPapierSchrift.leise),
          for (final (i, a) in gastgeberPlan(l).indexed) ...[
            const SizedBox(height: MMass.s16),
            Text(a.wann, style: MPapierSchrift.maschine.copyWith(fontSize: 15, color: MRoh.stempelRot)),
            for (final (j, (id, text)) in a.schritte.indexed)
              Semantics(
                checked: fertig.contains(id),
                label: text,
                excludeSemantics: true,
                onTap: () => meta.setzeVorbereitet(akte, id, !fertig.contains(id)),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: ValueKey('schritt-$id'),
                    onTap: () => meta.setzeVorbereitet(akte, id, !fertig.contains(id)),
                    splashFactory: NoSplash.splashFactory,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
                      child: Row(
                        children: [
                          MKaestchen(gewaehlt: fertig.contains(id), samen: 10 * i + j + 1),
                          const SizedBox(width: MMass.s12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: MMass.s8),
                              child: Text(text, style: MPapierSchrift.text.copyWith(color: fertig.contains(id) ? MRoh.tinteLeise : null)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (i == 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: MMass.s4),
                  child: _EinladungKnopf(akte: akte),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Führt zur Einladungskarte der Akte.
class _EinladungKnopf extends StatelessWidget {
  const _EinladungKnopf({required this.akte});

  final String akte;

  @override
  Widget build(BuildContext context) => MKnopf(
        text: L.of(context).gastkarte_schreiben,
        art: MKnopfArt.zweit,
        icon: Icons.mail_outline_rounded,
        ganzeWorte: true,
        onPressed: () => context.push(Routes.einladungVon(akte)),
      );
}

/// Mappe mit Falltitel, Seitentitel und dem Satz zur Stimmung des Abends.
class _Deckel extends StatelessWidget {
  const _Deckel({required this.akteId, required this.akte, required this.index, required this.einleitung});

  final String akteId;
  final AkteInfo? akte;
  final int index;
  final String? einleitung;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final a = akte;
    return LayoutBuilder(
      builder: (context, aussen) => MAktenmappe(
        reiter: a == null ? l.gastgeber_titel : l.case_file_no(akteNummer(index)),
        farbe: AkteStil.fuer(akteId).akzent,
        siegel: a == null ? null : akteSigel(a),
        blaetter: mappenBlaetter(aussen.maxWidth),
        neigung: 0.003,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (a != null) ...[
              GanzeWorte(a.titel, style: MPapierSchrift.zwischentitel.copyWith(color: MFarben.von(context).akzent)),
              const SizedBox(height: MMass.s4),
              Container(height: 1, color: MFarben.von(context).linieStark),
              const SizedBox(height: 10),
            ],
            Semantics(header: true, child: GanzeWorte(l.gastgeber_titel, style: MPapierSchrift.titel)),
            if (einleitung case final e?) ...[const SizedBox(height: MMass.s12), Text(e, style: MPapierSchrift.text)],
          ],
        ),
      ),
    );
  }
}

/// Zettel auf der Seite der Akte, der zu den Ideen führt; ohne Ideen nichts.
class GastgeberZettel extends StatefulWidget {
  const GastgeberZettel({super.key, required this.akte});

  final String akte;

  @override
  State<GastgeberZettel> createState() => _GastgeberZettelState();
}

class _GastgeberZettelState extends State<GastgeberZettel> {
  late final Future<Gastgeberzettel?> _zettel = Gastgeberzettel.laden(widget.akte);

  @override
  Widget build(BuildContext context) => FutureBuilder<Gastgeberzettel?>(
        future: _zettel,
        builder: (context, snap) {
          if (snap.data == null) return const SizedBox.shrink();
          final l = L.of(context);
          return Padding(
            padding: const EdgeInsets.only(top: MMass.s32),
            child: MBlatt(
              art: PapierArt.notiz,
              klebestreifen: true,
              samen: 86,
              neigung: 0.005,
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MBlattKopf(zeile: l.gastgeber_titel),
                  Text(l.gastgeber_zettel, style: MPapierSchrift.text),
                  const SizedBox(height: MMass.s12),
                  Wrap(
                    spacing: MMass.s8,
                    runSpacing: MMass.s8,
                    children: [
                      MKnopf(
                        text: l.gastgeber_ansehen,
                        art: MKnopfArt.zweit,
                        icon: Icons.restaurant_rounded,
                        ganzeWorte: true,
                        onPressed: () => context.go(Routes.ideenVon(widget.akte)),
                      ),
                      if (snap.data!.einladung != null) _EinladungKnopf(akte: widget.akte),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}
