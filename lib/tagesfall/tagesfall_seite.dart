import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../klang/tagesfall_stimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/kopieren.dart';
import '../party/rechner_datei_web.dart' if (dart.library.io) '../party/rechner_datei.dart';
import '../party/teilen.dart';
import '../stil/stil.dart';
import 'gegenueberstellung.dart';
import 'merktext.dart';
import 'tagesfall.dart';
import 'woche.dart';

export 'woche.dart' show tagesfallErgebnis;

/// Der Fall als Nachricht, vollständig und ohne Lösung: Wer sie bekommt, kann gleich mitraten.
String tagesfallAlsText(L l, Kurzfall f, int ergebnis) => [
      '${l.tagesfall_titel}: ${f.titel}',
      f.ort,
      '',
      f.text,
      '',
      for (final p in f.personen) '${p.name}: ${l.tagesfall_zitat(p.aussage)}',
      '',
      f.frage,
      '',
      switch (ergebnis) { 2 => l.tagesfall_teilen_sofort, 1 => l.tagesfall_teilen_hinweis, _ => l.tagesfall_teilen_entwischt },
    ].join('\n');

/// „Fall des Tages“ (Route `/tagesfall`, mit `?tag=2027-01-31` ein verpasster Tag): lesen, eine
/// Person beschuldigen, bei einem Irrtum gibt es einen Hinweis und einen zweiten Versuch.
class TagesfallSeite extends StatelessWidget {
  const TagesfallSeite({super.key, this.tag, this.zurueck = Routes.detektei});

  /// Kennung des Tages; ohne Angabe heute.
  final String? tag;

  /// Wohin „Zurück“ führt.
  final String zurueck;

  @override
  Widget build(BuildContext context) {
    final t = Tagesfall.ausKennung(tag) ?? Tagesfall.heute;
    final (akte, bild) = Tagesfall.raum(t);
    return AkteThema(akte: akte, child: MKulisse(akte: akte, bild: bild, offen: 0.42, child: _Fall(key: ValueKey(t), tag: t, zurueck: zurueck)));
  }
}

class _Fall extends StatefulWidget {
  const _Fall({super.key, required this.tag, required this.zurueck});

  final DateTime tag;
  final String zurueck;

  @override
  State<_Fall> createState() => _FallState();
}

class _FallState extends State<_Fall> {
  late final Future<List<Kurzfall>> _faelle = Tagesfall.laden();
  late final DateTime _tag = widget.tag;
  final _weitergeben = GlobalKey();
  int? _gewaehlt;

  /// Wen der erste Verdacht zu Unrecht traf.
  int? _irrtum;

  void _anklagen(Kurzfall f) {
    final wer = _gewaehlt;
    if (wer == null) return;
    final richtig = wer == f.loesung;
    if (!richtig && _irrtum == null) {
      setState(() {
        _irrtum = wer;
        _gewaehlt = null;
        _spricht = null;
      });
      return;
    }
    context.read<MetaStore>().setzeTagesfall(Tagesfall.kennung(_tag), f.id, !richtig ? 0 : (_irrtum == null ? 2 : 1));
  }

  Future<void> _teilen(Kurzfall f, int ergebnis) async {
    final l = L.of(context);
    final text = tagesfallAlsText(l, f, ergebnis);
    final box = _weitergeben.currentContext?.findRenderObject() as RenderBox?;
    final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
    if (!amRechner && await nachrichtTeilen(text, betreff: '${l.tagesfall_titel}: ${f.titel}', ursprung: ort)) return;
    if (mounted) await kopiereMitMeldung(context, text, l.tagesfall_kopiert);
  }

  /// Wer gerade spricht, solange vorgelesen wird (0 ist der Erzähler, dann die Befragten).
  int? _spricht;

  /// Hat schon jemand zugehört? Dann liest der Erzähler auch Hinweis und Auflösung.
  bool _gehoert = false;

  void _waehlen(int i) => setState(() => _gewaehlt = _gewaehlt == i ? null : i);

  Stand _stand(Kurzfall f, int? ergebnis, int i) {
    if (ergebnis != null) return i == f.loesung ? Stand.ueberfuehrt : Stand.frei;
    if (_spricht == i + 1) return Stand.spricht;
    if (_irrtum == i) return Stand.ehrlich;
    return _gewaehlt == i && _spricht == null ? Stand.gewaehlt : Stand.offen;
  }

  String? _stempel(L l, Kurzfall f, int? ergebnis, int i) =>
      ergebnis != null ? (i == f.loesung ? l.tagesfall_ueberfuehrt : null) : (_irrtum == i ? l.tagesfall_ehrlich : null);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final zurueck = MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(widget.zurueck));
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: FutureBuilder(
        future: _faelle,
        builder: (context, snap) {
          final alle = snap.data;
          final stand = meta.tagesfall(Tagesfall.kennung(_tag));
          final fall = alle == null ? null : Tagesfall.fuer(alle, _tag, gespielt: stand?.fall);
          final marke = '${l.tagesfall_titel}  ·  ${MaterialLocalizations.of(context).formatMediumDate(_tag)}';
          if (fall == null) {
            return MRahmen(marke: marke, aktionen: [zurueck], child: Text(snap.hasError ? l.tagesfall_fehler : l.abend_laedt, style: MSchrift.von(context).leise));
          }
          final breit = MRahmen.doppelseite(context);
          final woche = TagesfallWoche(alle: alle!, offen: _tag);
          return MRahmen(
            marke: marke,
            titel: fall.titel,
            untertitel: fall.ort,
            weit: true,
            aktionen: [
              zurueck,
              if (stand == null)
                MKnopf(
                  text: _gewaehlt == null ? l.tagesfall_waehlen : l.tagesfall_anklagen(fall.personen[_gewaehlt!].name),
                  icon: Icons.gavel_rounded,
                  ganzeWorte: true,
                  onPressed: _gewaehlt == null ? null : () => _anklagen(fall),
                )
              else
                MKnopf(
                  key: _weitergeben,
                  text: amRechner ? l.tagesfall_kopieren : l.tagesfall_teilen,
                  icon: amRechner ? Icons.copy_rounded : Icons.ios_share_rounded,
                  ganzeWorte: true,
                  onPressed: () => unawaited(_teilen(fall, stand.ergebnis)),
                ),
            ],
            linkeSpalte: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _lage(l, fall, stand?.ergebnis),
                if (breit) ...[const SizedBox(height: MMass.s32), woche],
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _befragung(l, fall, stand?.ergebnis),
                if (stand != null) ...[const SizedBox(height: MMass.s24), _aufloesung(l, fall, stand.ergebnis, meta)],
                if (!breit) ...[const SizedBox(height: MMass.s32), woche],
                const SizedBox(height: MMass.s16),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Was geschah: Sätze lassen sich anstreichen, und auf Wunsch lesen alle vor.
  Widget _lage(L l, Kurzfall f, int? ergebnis) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Merktext(f.text, stil: MSchrift.von(context).text.copyWith(fontSize: 18, height: 1.5)),
          if (ergebnis == null) ...[const SizedBox(height: MMass.s8), Text(l.tagesfall_markieren, style: MSchrift.von(context).leise)],
          const SizedBox(height: MMass.s4),
          TagesfallStimme(
            folge: TagesfallStimme.fall(f.id, titel: f.titel, text: f.text, frage: f.frage, leute: [for (final p in f.personen) (p.name, p.beschreibung, p.aussage)]),
            onSpricht: (i) => setState(() => _spricht = i),
            onSchalten: (an) => _gehoert = an,
          ),
        ],
      );

  /// Die Frage, die drei in einer Reihe und darunter, was sie sagen.
  Widget _befragung(L l, Kurzfall f, int? ergebnis) {
    final t = MSchrift.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final skala = MediaQuery.textScalerOf(context).scale(1);
        final nebeneinander = box.maxWidth >= 640 * skala;
        final hoch = MediaQuery.sizeOf(context).height;
        final aussagen = [for (final (i, p) in f.personen.indexed) _aussage(l, f, i, p, ergebnis, spalte: nebeneinander)];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: MGanzeWorte(f.frage, stil: t.ueberschrift.copyWith(fontSize: nebeneinander ? 38 : 30, height: 1.1), minimum: 18)),
            if (ergebnis == null) ...[const SizedBox(height: MMass.s4), Text(l.tagesfall_anleitung, style: t.leise)],
            const SizedBox(height: MMass.s16),
            Gegenueberstellung(
              personen: f.personen,
              stand: (i) => _stand(f, ergebnis, i),
              stempel: (i) => _stempel(l, f, ergebnis, i),
              onWahl: ergebnis == null ? _waehlen : null,
              hoehe: nebeneinander ? (hoch * 0.4).clamp(200.0, 380.0) : (hoch * 0.2).clamp(130.0, 210.0),
            ),
            const SizedBox(height: MMass.s8),
            if (nebeneinander)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final a in aussagen) Expanded(child: a)])
            else
              ...aussagen,
            if (_irrtum case final wer? when ergebnis == null) ...[
              const SizedBox(height: MMass.s16),
              Semantics(
                liveRegion: true,
                child: Text.rich(
                  key: const ValueKey('tagesfall-hinweis'),
                  TextSpan(children: [
                    TextSpan(text: '${l.tagesfall_irrtum(f.personen[wer].name)} ', style: t.text.copyWith(color: MFarben.von(context).akzentHell, fontWeight: FontWeight.w700)),
                    TextSpan(text: f.tipp),
                  ]),
                  style: t.text.copyWith(fontSize: 19),
                ),
              ),
              TagesfallStimme(folge: TagesfallStimme.tipp(f.id, f.tipp), gleich: _gehoert, knopf: false),
            ],
          ],
        );
      },
    );
  }

  Widget _aussage(L l, Kurzfall f, int i, Kurzzeuge p, int? ergebnis, {required bool spalte}) {
    final farben = MFarben.von(context);
    final t = MSchrift.von(context);
    final frei = ergebnis == null && _irrtum != i;
    final stand = _stand(f, ergebnis, i);
    final hell = stand == Stand.gewaehlt || stand == Stand.spricht || stand == Stand.ueberfuehrt;
    final leise = !hell && (stand == Stand.ehrlich || stand == Stand.frei);
    final strich = switch (stand) { Stand.gewaehlt || Stand.ueberfuehrt => farben.signal, Stand.spricht => farben.akzent, _ => farben.linieStark };
    final stempel = _stempel(l, f, ergebnis, i);
    return Semantics(
      button: frei,
      selected: frei ? _gewaehlt == i : null,
      label: '${p.name}, ${p.beschreibung}. ${l.tagesfall_zitat(p.aussage)}${stempel == null ? '' : ' $stempel.'}',
      excludeSemantics: true,
      onTap: frei ? () => _waehlen(i) : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('zeuge-$i'),
          onTap: frei ? () => _waehlen(i) : null,
          splashFactory: NoSplash.splashFactory,
          child: AnimatedContainer(
            duration: MBewegung.schnell(context),
            margin: spalte ? EdgeInsets.only(right: i < 2 ? MMass.s16 : 0) : const EdgeInsets.only(top: MMass.s4),
            padding: EdgeInsets.fromLTRB(MMass.s16, MMass.s8, MMass.s8, spalte ? MMass.s24 : MMass.s8),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: strich, width: hell ? 5 : 2)),
              gradient: LinearGradient(colors: [strich.withValues(alpha: hell ? 0.26 : 0), strich.withValues(alpha: 0)]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(children: [
                    if (!spalte) TextSpan(text: '${p.name}  ', style: t.marke.copyWith(color: hell ? farben.papier : farben.akzentHell)),
                    TextSpan(text: p.beschreibung, style: t.leise),
                  ]),
                ),
                const SizedBox(height: 2),
                Text(
                  l.tagesfall_zitat(p.aussage),
                  style: t.kursiv.copyWith(fontSize: spalte ? 21 : 18, height: 1.36, color: leise ? farben.papierLeise : farben.papier),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _aufloesung(L l, Kurzfall f, int ergebnis, MetaStore meta) {
    final serie = meta.tagesserie(Tagesfall.heute);
    final t = MSchrift.von(context);
    return Column(
      key: const ValueKey('tagesfall-aufloesung'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
        const SizedBox(height: MMass.s12),
        Semantics(
          liveRegion: true,
          header: true,
          child: MGanzeWorte(tagesfallErgebnis(l, ergebnis), stil: t.titel.copyWith(fontSize: 42), minimum: 20),
        ),
        const SizedBox(height: MMass.s12),
        Text(f.erklaerung, style: t.text.copyWith(fontSize: 19, height: 1.5)),
        TagesfallStimme(folge: TagesfallStimme.loesung(f.id, f.erklaerung), gleich: _gehoert),
        const SizedBox(height: MMass.s12),
        if (serie > 1) Text(l.tagesfall_serie(serie), style: t.zwischentitel.copyWith(color: MFarben.von(context).akzentHell)),
        if (_tag == Tagesfall.heute) Text(l.tagesfall_morgen, style: t.leise),
      ],
    );
  }
}
