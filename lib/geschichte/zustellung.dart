import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'frage.dart';

typedef Postspur = ({String titel, String art, List<String> text, List<String> liste});

/// Ein Nebenfall: ein halbes Blatt aus dem Archiv, das noch jemandem fehlt. Spuren lesen, drei
/// Fragen beantworten, das Blatt zusammensetzen, zustellen und die Antwort bekommen.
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
  final List<GeschichteFrage> schritte;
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
          schritte: [for (final s in (f['schritte'] as List).cast<Map<String, Object?>>()) frageAusJson(s)],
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
            return MRahmen(
              aktionen: [zurueck],
              linkeSpalte: _links(l, z, ganz: geschafft == z.schritte.length),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in z.spuren.indexed) _spur(l, i, s),
                  const SizedBox(height: MMass.s16),
                  if (!alleGelesen)
                    Text(l.geschichte_erst_lesen, style: MSchrift.von(context).leise)
                  else
                    for (final (i, s) in z.schritte.indexed)
                      if (i <= geschafft)
                        Padding(
                          padding: const EdgeInsets.only(bottom: MMass.s16),
                          child: FragenBlatt(
                            key: ValueKey('schritt-$i'),
                            frage: s,
                            marke: l.geschichte_schritt(i + 1, z.schritte.length),
                            geloest: i < geschafft,
                            samen: 110 + i,
                            onRichtig: (_) {
                              meta.setzeGeschichte(z.schritt(i));
                              i == z.schritte.length - 1 ? Kapitelton.haelfte() : Kapitelton.fund();
                            },
                          ),
                        ),
                  if (geschafft == z.schritte.length && !fertig)
                    MKnopf(
                      text: l.geschichte_zustellen,
                      icon: Icons.mark_email_read_rounded,
                      breit: true,
                      gross: true,
                      onPressed: () => meta.setzeGeschichte(z.zugestellt),
                    ),
                  if (fertig) _antwort(l, z),
                  const SizedBox(height: MMass.s16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _links(L l, Zustellung z, {required bool ganz}) => Padding(
        padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.geschichte_zustellung, style: MSchrift.von(context).marke),
            const SizedBox(height: MMass.s4),
            Semantics(header: true, child: MGanzeWorte(z.titel, stil: MSchrift.von(context).titel, minimum: 18)),
            const SizedBox(height: MMass.s4),
            Text(z.fundort, style: MSchrift.von(context).leise),
            const SizedBox(height: MMass.s16),
            for (final t in z.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(t, style: MSchrift.von(context).text)),
            const SizedBox(height: MMass.s8),
            HalbesBlatt(zeilen: ganz ? z.ganz : z.halb, oben: z.halb.length, ganz: ganz),
          ],
        ),
      );

  Widget _spur(L l, int i, Postspur s) {
    final auf = _offen.contains(i);
    void um() => setState(() {
          auf ? _offen.remove(i) : _offen.add(i);
          _gelesen.add(i);
        });
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: MBlatt(
        key: ValueKey('spur-$i'),
        art: i.isEven ? PapierArt.notiz : PapierArt.akte,
        samen: 120 + i,
        neigung: auf ? 0 : (i.isEven ? -0.004 : 0.004),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: auf,
              child: InkWell(
                onTap: um,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.titel, style: MPapierSchrift.ueberschrift),
                          Text(s.art, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise)),
                        ],
                      ),
                    ),
                    Icon(auf ? Icons.expand_less_rounded : (_gelesen.contains(i) ? Icons.done_rounded : Icons.expand_more_rounded), color: MRoh.tinteLeise),
                  ],
                ),
              ),
            ),
            if (auf) ...[
              for (final t in s.text) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(t, style: MPapierSchrift.text)),
              if (s.liste.isNotEmpty) const SizedBox(height: MMass.s8),
              for (final t in s.liste) Padding(padding: const EdgeInsets.only(top: 2), child: Text(t, style: MPapierSchrift.maschine.copyWith(fontSize: 15))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _antwort(L l, Zustellung z) => MBlatt(
        key: const ValueKey('post-antwort'),
        art: PapierArt.notiz,
        klebestreifen: true,
        samen: 131,
        neigung: -0.004,
        stempel: l.geschichte_zugestellt,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.geschichte_antwort_von(z.absender), style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot, fontSize: 14)),
            for (final t in z.antwort) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(t, style: MPapierSchrift.hand.copyWith(fontSize: 21))),
          ],
        ),
      );
}

/// Ein Blatt, das jemand mit einem geraden Schnitt geteilt hat. [ganz]: Beide Teile liegen wieder
/// aneinander, der Schnitt bleibt sichtbar. [oben] Zeilen gehören zur bekannten Hälfte, sofern sie
/// am Anfang oder Ende stehen; sonst zeigt die Farbe, was neu ist.
class HalbesBlatt extends StatelessWidget {
  const HalbesBlatt({super.key, required this.zeilen, this.oben = 0, this.ganz = false});

  final List<String> zeilen;
  final int oben;
  final bool ganz;

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: ganz ? null : const _Schnitt(),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, 22, 20, ganz ? 22 : 34),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF7F0DF), Color(0xFFE9DCC0)]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final z in zeilen) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(z, style: MPapierSchrift.hand.copyWith(fontSize: 23))),
            ],
          ),
        ),
      );
}

/// Ein gerader, leicht schräger Schnitt am unteren Rand: Schere, nicht Riss.
class _Schnitt extends CustomClipper<Path> {
  const _Schnitt();

  @override
  Path getClip(Size s) => Path()
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height - 16)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> alt) => false;
}
