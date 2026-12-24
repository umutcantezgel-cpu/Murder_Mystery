import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../altstadt/stadt.dart';
import '../altstadt/stand.dart';
import '../app/router.dart';
import '../einsatz/bausteine.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'auftrag.dart';

/// Alle Beschattungsaufträge (Route `/beschattungen`), jeder mit dem Bild, das
/// man selbst davon gemacht hat. Einer öffnet sich, sobald der davor erledigt ist.
class BeschattungenSeite extends StatefulWidget {
  const BeschattungenSeite({super.key});

  @override
  State<BeschattungenSeite> createState() => _BeschattungenSeiteState();
}

class _BeschattungenSeiteState extends State<BeschattungenSeite> {
  late final _geladen = Beschattungen.laden();

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'strasse',
    child: FutureBuilder(
      future: _geladen,
      builder: (context, snap) {
        final l = L.of(context), meta = context.watch<MetaStore>();
        final alle = snap.data ?? const <Beschattungsauftrag>[];
        final sterne = alle.fold(0, (n, a) => n + [1, 2, 4].where((s) => meta.beschattung(a.id) & s != 0).length);
        final naechster = alle.where((a) => !meta.beschattungErledigt(a.id)).firstOrNull;
        return MKulisse(
          akte: 'strasse',
          bild: 2,
          offen: 0.3,
          child: Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MRahmen(
              weit: true,
              marke: alle.isEmpty ? null : l.beschattung_sterne(alle.length * 3, sterne),
              titel: l.beschattung_titel,
              untertitel: l.beschattung_einleitung,
              aktionen: [
                MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.start)),
                if (naechster != null) MKnopf(text: naechster.titel, icon: Icons.directions_walk_rounded, onPressed: () => context.push(Routes.beschattungVon(naechster.id))),
              ],
              child: alle.isEmpty
                  ? Text(snap.hasError ? l.beschattung_fehler : l.beschattung_laedt, style: MSchrift.von(context).leise)
                  : LayoutBuilder(
                      builder: (context, m) {
                        final spalten = m.maxWidth >= MRahmen.mehrSpaltenAb ? 3 : (m.maxWidth >= 620 ? 2 : 1), breite = (m.maxWidth - MMass.s20 * (spalten - 1)) / spalten;
                        return Wrap(
                          spacing: MMass.s20,
                          runSpacing: MMass.s20,
                          children: [
                            SizedBox(width: m.maxWidth, child: _FreieStadt(meta: meta, quer: m.maxWidth >= 620)),
                            for (final a in alle)
                              SizedBox(
                                width: breite,
                                child: _Auftrag(a, meta: meta, frei: a.nr == 1 || alle.any((x) => x.nr == a.nr - 1 && meta.beschattungErledigt(x.id))),
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        );
      },
    ),
  );
}

/// Ohne Auftrag durch die Stadt: die breite Karte über den Aufträgen.
class _FreieStadt extends StatefulWidget {
  const _FreieStadt({required this.meta, required this.quer});
  final MetaStore meta;
  final bool quer;

  @override
  State<_FreieStadt> createState() => _FreieStadtState();
}

class _FreieStadtState extends State<_FreieStadt> {
  late final _stadt = Stadt.laden();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final stand = Stadtstand.ausJson(widget.meta.altstadt ?? const {}), eigene = [for (final m in stand.motive.toList().reversed) ?widget.meta.altstadtbildVon(m)];
    final bild = SizedBox(
      height: widget.quer ? null : 170,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Kulissenbild(akte: 'strasse', bild: 1),
          for (final (i, b) in eigene.take(3).toList().reversed.indexed)
            Align(alignment: Alignment((i - 1) * (widget.quer ? 0.5 : 0.62), 0.1), child: Transform.rotate(angle: (i - 1) * 0.07, child: _Albumbild(b))),
        ],
      ),
    );
    final text = Padding(
      padding: const EdgeInsets.all(MMass.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FutureBuilder(
            future: _stadt,
            builder: (context, snap) => Text(switch (snap.data) { null => '', final s => l.altstadt_stand(stand.erledigt.length, s.gefallen.length, stand.motive.length, s.motive.length) }, style: t.marke),
          ),
          const SizedBox(height: MMass.s4),
          Text(l.altstadt_titel, style: t.titel),
          const SizedBox(height: MMass.s8),
          Text(l.altstadt_einleitung, style: t.text),
          const SizedBox(height: MMass.s16),
          MKnopf(key: const ValueKey('altstadt'), text: l.altstadt_hinaus, icon: Icons.location_city_rounded, onPressed: () => context.push(Routes.altstadt)),
        ],
      ),
    );
    return Material(
      color: f.flaeche,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(MMass.r20),
      child: widget.quer
          // Der Text gibt die Höhe vor, das Bild füllt sie.
          ? Stack(
              children: [
                Row(children: [const Spacer(flex: 5), Expanded(flex: 6, child: text)]),
                Positioned.fill(child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 5 / 11, child: bild)),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [bild, text]),
    );
  }
}

class _Auftrag extends StatelessWidget {
  const _Auftrag(this.auftrag, {required this.meta, required this.frei});
  final Beschattungsauftrag auftrag;
  final MetaStore meta;
  final bool frei;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), a = auftrag;
    final bild = meta.beschattungsbildVon(a.id), sterne = [for (final s in const [1, 2, 4]) meta.beschattung(a.id) & s != 0];
    final wer = a.anfang.map((z) => z.wer).where((w) => w != 'marlies' && a.leute.containsKey(w)).firstOrNull;
    return Semantics(
      button: true,
      enabled: frei,
      child: Material(
        color: f.flaeche,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(MMass.r20),
        child: InkWell(
          key: ValueKey('auftrag-${a.id}'),
          onTap: frei ? () => context.push(Routes.beschattungVon(a.id)) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 170,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Kulissenbild(akte: 'strasse', bild: (a.nr - 1) % 4 + 1),
                    if (bild == null) ColoredBox(color: f.flaeche.withValues(alpha: frei ? 0.25 : 0.7)),
                    if (bild != null)
                      Center(child: Transform.rotate(angle: (a.nr.isEven ? 1 : -1) * 0.035, child: _Albumbild(bild)))
                    else if (frei && wer != null)
                      ExcludeSemantics(child: Align(alignment: Alignment.bottomCenter, child: LebendesPortrait(look: a.leute[wer]!.look, size: 164, kante: f.akzent, accent: f.akzent)))
                    else
                      Icon(Icons.lock_outline_rounded, size: 42, color: f.papierLeise),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s16, MMass.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(l.beschattung_nr(a.nr), style: t.marke)),
                        if (frei) Sternreihe(sterne),
                      ],
                    ),
                    const SizedBox(height: MMass.s4),
                    Text(a.titel, style: t.zwischentitel.copyWith(color: frei ? f.akzentHell : f.papierLeise)),
                    const SizedBox(height: MMass.s4),
                    Text(frei ? a.untertitel : l.beschattung_verschlossen(a.nr - 1), style: t.text.copyWith(color: frei ? null : f.papierLeise)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Albumbild extends StatefulWidget {
  const _Albumbild(this.daten);
  final String daten;

  @override
  State<_Albumbild> createState() => _AlbumbildState();
}

class _AlbumbildState extends State<_Albumbild> {
  late Uint8List _bytes = base64Decode(widget.daten);

  @override
  void didUpdateWidget(_Albumbild alt) {
    super.didUpdateWidget(alt);
    if (alt.daten != widget.daten) _bytes = base64Decode(widget.daten);
  }

  @override
  Widget build(BuildContext context) => Container(
    width: 188,
    padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
    decoration: const BoxDecoration(color: Color(0xFFF4EFE4), boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 14, offset: Offset(0, 6))]),
    child: AspectRatio(aspectRatio: 4 / 3, child: Image.memory(_bytes, fit: BoxFit.cover, gaplessPlayback: true, isAntiAlias: true, errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF22262A)))),
  );
}
