import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../handgriffe/handgriff_szene.dart';
import '../handgriffe/raetsel_szene.dart';
import '../klang/geschichte.dart';
import '../klang/poststimme.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'frage.dart';

typedef Postspur = ({String titel, String art, List<String> text, List<String> liste});

/// Ein Schritt auf dem Weg zur anderen Hälfte: eine Frage oder eine Aufgabe für die Hände.
typedef Postschritt = ({GeschichteFrage? frage, Postaufgabe? aufgabe});

/// Eine Szene aus `lib/handgriffe/`: [szene] für [HandgriffSzene], [erklaerung] steht da, wenn sie geschafft ist.
typedef Postaufgabe = ({String titel, List<String> text, Map<String, Object?> szene, String erklaerung});

Postschritt _schrittAusJson(Map<String, Object?> j) {
  if (j['art'] is! String) return (frage: frageAusJson(j), aufgabe: null);
  final daten = j['daten'] as Map<String, Object?>;
  return (
    frage: null,
    aufgabe: (
      titel: j['titel'] as String,
      text: (j['zeilen'] as List).cast<String>(),
      szene: raetselSzene(j['art'] as String, daten) ?? daten['szene'] as Map<String, Object?>,
      erklaerung: j['erklaerung'] as String,
    ),
  );
}

/// Ein Nebenfall: ein halbes Blatt aus dem Archiv, das noch jemandem fehlt. Spuren lesen, Fragen
/// beantworten und Hand anlegen, das Blatt zusammensetzen, zustellen und die Antwort bekommen.
class Zustellung {
  const Zustellung({
    required this.id,
    required this.nach,
    required this.titel,
    required this.fundort,
    required this.text,
    required this.halb,
    required this.spuren,
    required this.schritte,
    required this.ganz,
    required this.absender,
    required this.antwort,
  });

  final String id;

  /// Der Teil der Geschichte, nach dem sie im Archiv auftaucht.
  final String nach;
  final String titel;
  final String fundort;
  final List<String> text;
  final List<String> halb;
  final List<Postspur> spuren;
  final List<Postschritt> schritte;
  final List<String> ganz;
  final String absender;
  final List<String> antwort;

  String get zugestellt => 'post_$id';
  String schritt(int i) => 'post_${id}_$i';

  static const datei = 'content/geschichte/zustellungen.json';

  static Future<List<Zustellung>> laden([AssetBundle? bundle]) async {
    final j = jsonDecode(await inhalte(bundle ?? rootBundle).loadString(datei)) as Map<String, Object?>;
    List<String> texte(Object? l) => [for (final x in l as List) (x as Map)['text'] as String];
    return [
      for (final f in (j['faelle'] as List).cast<Map<String, Object?>>())
        Zustellung(
          id: f['id'] as String,
          nach: f['nach'] as String,
          titel: f['titel'] as String,
          fundort: f['untertitel'] as String,
          text: (f['zeilen'] as List).cast<String>(),
          halb: texte(f['halb']),
          spuren: [
            for (final s in (f['spuren'] as List).cast<Map<String, Object?>>())
              (titel: s['titel'] as String, art: s['untertitel'] as String, text: (s['zeilen'] as List).cast<String>(), liste: texte(s['liste'])),
          ],
          schritte: [for (final s in (f['schritte'] as List).cast<Map<String, Object?>>()) _schrittAusJson(s)],
          ganz: texte(f['ganz']),
          absender: (f['antwort'] as Map)['wer'] as String,
          antwort: ((f['antwort'] as Map)['zeilen'] as List).cast<String>(),
        ),
    ];
  }
}

/// Eine Zustellung bearbeiten (Route `/geschichte/post/<id>`).
class ZustellungSeite extends StatefulWidget {
  const ZustellungSeite({super.key, required this.id});

  final String id;

  @override
  State<ZustellungSeite> createState() => _ZustellungSeiteState();
}

class _ZustellungSeiteState extends State<ZustellungSeite> {
  late final Future<Zustellung?> _fall = Zustellung.laden().then((l) => l.where((z) => z.id == widget.id).firstOrNull);
  final Set<int> _offen = {};
  final Set<int> _gelesen = {};
  final Map<int, Object> _staende = {};
  Poststimme? _stimme;

  @override
  void initState() {
    super.initState();
    unawaited(_fall.then((z) {
      if (z == null || !mounted) return;
      final meta = context.read<MetaStore>();
      setState(() => _stimme = Poststimme(id: z.id, nach: z.nach, text: z.text, halb: z.halb, ganz: z.ganz, antwort: z.antwort));
      if (!meta.geschichteGetan(z.schritt(0))) _stimme!.gleich(Poststelle.zettel, const Duration(milliseconds: 1200));
    }));
  }

  @override
  void dispose() {
    _stimme?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.raetsel,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: FutureBuilder(
          future: _fall,
          builder: (context, snap) {
            final z = snap.data;
            final zurueck = MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.geschichte));
            if (z == null) {
              return MRahmen(
                aktionen: [zurueck],
                child: Text(snap.connectionState == ConnectionState.done ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise),
              );
            }
            final fertig = meta.geschichteGetan(z.zugestellt);
            final geschafft = fertig ? z.schritte.length : z.schritte.indexed.takeWhile((s) => meta.geschichteGetan(z.schritt(s.$1))).length;
            final alleGelesen = fertig || geschafft > 0 || _gelesen.length == z.spuren.length;
            final ganz = geschafft == z.schritte.length;
            return MKulisse(
              akte: '',
              offen: 0.3,
              child: MRahmen(
                weit: true,
                marke: l.geschichte_zustellung,
                titel: z.titel,
                untertitel: z.fundort,
                aktionen: [
                  zurueck,
                  if (ganz && !fertig)
                    MKnopf(
                      text: l.geschichte_zustellen,
                      icon: Icons.mark_email_read_rounded,
                      onPressed: () {
                        meta.setzeGeschichte(z.zugestellt);
                        Kapitelton.fund();
                        _stimme?.gleich(Poststelle.antwort, const Duration(milliseconds: 1600));
                      },
                    ),
                ],
                linkeSpalte: _links(l, z, ganz: ganz),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (fertig) ...[_antwort(l, z), PostVorlesen(stimme: _stimme, stelle: Poststelle.antwort), const SizedBox(height: MMass.s32)],
                    _tisch(l, z),
                    const SizedBox(height: MMass.s24),
                    if (!alleGelesen)
                      Text(l.geschichte_erst_lesen, style: MSchrift.von(context).erzaehler)
                    else
                      for (final (i, s) in z.schritte.indexed)
                        if (i <= geschafft)
                          Padding(
                            padding: const EdgeInsets.only(bottom: MMass.s32),
                            child: _schritt(l, meta, z, i, s, geloest: i < geschafft),
                          ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _schritt(L l, MetaStore meta, Zustellung z, int i, Postschritt s, {required bool geloest}) {
    final marke = l.geschichte_schritt(i + 1, z.schritte.length);
    void richtig() {
      meta.setzeGeschichte(z.schritt(i));
      if (i < z.schritte.length - 1) return Kapitelton.fund();
      // Das Blatt ist ganz: Jetzt hört man, wer es geschrieben hat.
      Kapitelton.haelfte();
      _stimme?.gleich(Poststelle.ganz, const Duration(milliseconds: 2600));
    }

    if (s.aufgabe case final a?) {
      return AufgabenBlatt(key: ValueKey('schritt-$i'), aufgabe: a, marke: marke, geloest: geloest, onAnfassen: () => _anfassen(i, a, richtig));
    }
    return FragenBlatt(key: ValueKey('schritt-$i'), frage: s.frage!, marke: marke, geloest: geloest, onRichtig: (_) => richtig());
  }

  /// Öffnet die Szene über dem ganzen Bildschirm. Wer zurückgeht, findet seinen Zwischenstand wieder.
  Future<void> _anfassen(int i, Postaufgabe a, VoidCallback richtig) async {
    _stimme?.halt();
    final geschafft = await Navigator.of(context).push<bool>(
      PageRouteBuilder(
        transitionDuration: MBewegung.langsam(context),
        reverseTransitionDuration: MBewegung.normal(context),
        pageBuilder: (seite, _, _) => ColoredBox(
          color: MFarben.von(seite).grund,
          child: HandgriffSzene(
            szene: a.szene,
            stand: _staende[i],
            onStand: (w) => _staende[i] = w,
            onFertig: (_) => Navigator.of(seite).pop(true),
            onAbgeben: () => Navigator.of(seite).pop(true),
            onZurueck: () => Navigator.of(seite).pop(false),
          ),
        ),
        transitionsBuilder: (_, auf, _, kind) => FadeTransition(opacity: CurvedAnimation(parent: auf, curve: Curves.easeInOut), child: kind),
      ),
    );
    if (geschafft == true && mounted) richtig();
  }

  Widget _links(L l, Zustellung z, {required bool ganz}) => Padding(
        padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HalbesBlatt(halb: z.halb, zeilen: z.ganz, unten: z.halb.last == z.ganz.last, ganz: ganz),
            PostVorlesen(stimme: _stimme, stelle: ganz ? Poststelle.ganz : Poststelle.zettel),
            const SizedBox(height: MMass.s20),
            for (final t in z.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(t, style: MSchrift.von(context).text)),
          ],
        ),
      );

  /// Die Fundstücke liegen als Papiere nebeneinander, am PC in zwei Spalten.
  Widget _tisch(L l, Zustellung z) => LayoutBuilder(
        builder: (context, box) {
          final spalten = box.maxWidth >= 720 ? 2 : 1;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var n = 0; n < spalten; n++) ...[
                if (n > 0) const SizedBox(width: MMass.s24),
                Expanded(child: Column(children: [for (final (i, s) in z.spuren.indexed) if (i % spalten == n) _spur(l, i, s)])),
              ],
            ],
          );
        },
      );

  Widget _spur(L l, int i, Postspur s) {
    final auf = _offen.contains(i);
    void um() => setState(() {
          auf ? _offen.remove(i) : _offen.add(i);
          _gelesen.add(i);
        });
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s20),
      child: Semantics(
        button: true,
        expanded: auf,
        child: AnimatedRotation(
          turns: auf ? 0 : const [-0.004, 0.003, -0.002, 0.004, -0.003][i % 5],
          duration: MBewegung.normal(context),
          child: MBlatt(
            key: ValueKey('spur-$i'),
            echt: true,
            art: const [PapierArt.akte, PapierArt.karteikarte, PapierArt.akte][i % 3],
            kopfLinie: 7,
            linien: false,
            klammer: i % 3 == 0,
            samen: 120 + i * 17 + s.titel.length,
            padding: const EdgeInsets.fromLTRB(22, 20, 18, 18),
            onTap: um,
            child: AnimatedSize(
              duration: MBewegung.normal(context),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.titel, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.15)),
                            const SizedBox(height: 2),
                            Text(s.art, style: MDruckSchrift.maschine.copyWith(fontSize: 13, color: MDruck.tinteLeise)),
                          ],
                        ),
                      ),
                      Icon(auf ? Icons.expand_less_rounded : (_gelesen.contains(i) ? Icons.done_rounded : Icons.expand_more_rounded), color: MDruck.tinteLeise),
                    ],
                  ),
                  if (auf) ...[
                    for (final t in s.text) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(t, style: MDruckSchrift.text)),
                    if (s.liste.isNotEmpty) const SizedBox(height: MMass.s8),
                    for (final t in s.liste) Padding(padding: const EdgeInsets.only(top: 3), child: Text(t, style: MDruckSchrift.maschine)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _antwort(L l, Zustellung z) => Padding(
        padding: const EdgeInsets.only(top: MMass.s12),
        child: MBlatt(
          key: const ValueKey('post-antwort'),
          echt: true,
          klebestreifen: true,
          samen: 131,
          neigung: -0.006,
          stempel: l.geschichte_zugestellt,
          padding: const EdgeInsets.fromLTRB(26, 34, 26, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.geschichte_antwort_von(z.absender), style: MDruckSchrift.leise),
              for (final t in z.antwort) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(t, style: MDruckSchrift.hand.copyWith(fontSize: 24))),
            ],
          ),
        ),
      );
}

/// Ein Schritt zum Anfassen: worum es geht und der Knopf in die Szene, danach die Auflösung.
class AufgabenBlatt extends StatelessWidget {
  const AufgabenBlatt({super.key, required this.aufgabe, required this.marke, required this.geloest, required this.onAnfassen});

  final Postaufgabe aufgabe;
  final String marke;
  final bool geloest;
  final VoidCallback onAnfassen;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(marke, style: s.marke),
        Semantics(header: true, child: Text(aufgabe.titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.15))),
        const SizedBox(height: MMass.s8),
        if (geloest)
          Semantics(liveRegion: true, child: Text(aufgabe.erklaerung, key: const ValueKey('aufgabe-erklaerung'), style: s.erzaehler))
        else ...[
          for (final t in aufgabe.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s4), child: Text(t, style: s.text)),
          const SizedBox(height: MMass.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(key: const ValueKey('anfassen'), text: L.of(context).geschichte_anfassen, icon: Icons.back_hand_rounded, breit: !breit, onPressed: onAnfassen),
          ),
        ],
      ],
    );
  }
}

/// Ein Blatt, das jemand mit einem geraden Schnitt geteilt hat. [ganz]: Beide Teile liegen wieder
/// aneinander, die gefundenen Zeilen stehen in anderer Tinte. [unten]: Bekannt ist das Ende des
/// Blatts, der Schnitt liegt also oben.
class HalbesBlatt extends StatelessWidget {
  const HalbesBlatt({super.key, required this.halb, required this.zeilen, this.unten = false, this.ganz = false});

  final List<String> halb;
  final List<String> zeilen;
  final bool unten;
  final bool ganz;

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: ganz ? null : _Schnitt(oben: unten),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, ganz || !unten ? 22 : 34, 20, ganz || unten ? 22 : 34),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF7F0DF), Color(0xFFE9DCC0)]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final z in ganz ? zeilen : halb)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(z, style: MDruckSchrift.hand.copyWith(fontSize: 25, color: ganz && !halb.contains(z) ? MDruck.rot : null)),
                ),
            ],
          ),
        ),
      );
}

/// Ein gerader, leicht schräger Schnitt am unteren oder oberen Rand: Schere, nicht Riss.
class _Schnitt extends CustomClipper<Path> {
  const _Schnitt({required this.oben});

  final bool oben;

  @override
  Path getClip(Size s) => oben
      ? (Path()
        ..moveTo(0, 16)
        ..lineTo(s.width, 0)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close())
      : (Path()
        ..lineTo(s.width, 0)
        ..lineTo(s.width, s.height - 16)
        ..lineTo(0, s.height)
        ..close());

  @override
  bool shouldReclip(covariant _Schnitt alt) => alt.oben != oben;
}
