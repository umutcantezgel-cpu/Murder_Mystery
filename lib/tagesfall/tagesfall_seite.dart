import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../klang/tagesfall_stimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/rechner_datei_web.dart' if (dart.library.io) '../party/rechner_datei.dart';
import '../party/teilen.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'tagesfall.dart';

/// Wie ein Fall des Tages ausging.
String tagesfallErgebnis(L l, int ergebnis) => switch (ergebnis) {
      2 => l.tagesfall_sofort,
      1 => l.tagesfall_mit_hinweis,
      _ => l.tagesfall_entwischt,
    };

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
class TagesfallSeite extends StatefulWidget {
  const TagesfallSeite({super.key, this.tag});

  /// Kennung des Tages; ohne Angabe heute.
  final String? tag;

  @override
  State<TagesfallSeite> createState() => _TagesfallSeiteState();
}

class _TagesfallSeiteState extends State<TagesfallSeite> {
  late final Future<List<Kurzfall>> _faelle = Tagesfall.laden();
  late final DateTime _tag = Tagesfall.ausKennung(widget.tag) ?? Tagesfall.heute;
  int? _gewaehlt;

  /// Wen der erste Verdacht zu Unrecht traf.
  int? _irrtum;

  /// Jemand hört zu: Dann liest der Erzähler auch Hinweis und Auflösung.
  bool _hoert = false;

  /// Wer von den Befragten gerade spricht.
  int? _spricht;

  void _anklagen(Kurzfall f) {
    final wer = _gewaehlt;
    if (wer == null) return;
    final richtig = wer == f.loesung;
    if (!richtig && _irrtum == null) {
      setState(() {
        _irrtum = wer;
        _gewaehlt = null;
      });
      return;
    }
    context.read<MetaStore>().setzeTagesfall(Tagesfall.kennung(_tag), f.id, !richtig ? 0 : (_irrtum == null ? 2 : 1));
  }

  Future<void> _teilen(BuildContext knopf, Kurzfall f, int ergebnis) async {
    final l = L.of(context);
    final text = tagesfallAlsText(l, f, ergebnis);
    final box = knopf.findRenderObject() as RenderBox?;
    final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
    if (!amRechner && await nachrichtTeilen(text, betreff: '${l.tagesfall_titel}: ${f.titel}', ursprung: ort)) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.tagesfall_kopiert)));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: FutureBuilder(
        future: _faelle,
        builder: (context, snap) {
          final alle = snap.data;
          final stand = meta.tagesfall(Tagesfall.kennung(_tag));
          final fall = alle == null ? null : Tagesfall.fuer(alle, _tag, gespielt: stand?.fall);
          return MRahmen(
            aktionen: [
              MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.detektei)),
            ],
            linkeSpalte: fall == null ? null : _akte(l, fall),
            child: fall == null
                ? Text(snap.hasError ? l.tagesfall_fehler : l.abend_laedt, style: MSchrift.von(context).leise)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _aussagen(l, fall, stand?.ergebnis),
                      if (stand != null) ...[const SizedBox(height: MMass.s24), _aufloesung(l, fall, stand.ergebnis, meta)],
                      const SizedBox(height: MMass.s24),
                      _Rueckblick(alle: alle!, offen: _tag),
                      const SizedBox(height: MMass.s16),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _akte(L l, Kurzfall f) => Padding(
        padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
        child: MBlatt(
          klammer: true,
          kopfLinie: 7,
          neigung: -0.003,
          samen: 60 + f.id.length,
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l.tagesfall_titel}, ${MaterialLocalizations.of(context).formatMediumDate(_tag)}',
                style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot, fontSize: 14),
              ),
              const SizedBox(height: MMass.s4),
              Semantics(header: true, child: MGanzeWorte(f.titel, stil: MPapierSchrift.titel, minimum: 18)),
              const SizedBox(height: MMass.s4),
              Text(f.ort, style: MPapierSchrift.maschine.copyWith(fontSize: 14, color: MRoh.tinteLeise)),
              const SizedBox(height: MMass.s16),
              Text(f.text, style: MPapierSchrift.text),
              TagesfallStimme(
                folge: TagesfallStimme.fall(f.id, titel: f.titel, text: f.text, frage: f.frage, leute: [for (final p in f.personen) (p.name, p.beschreibung, p.aussage)]),
                onSchalten: (ja) => _hoert = ja,
                onSpricht: (teil) => setState(() => _spricht = teil == null || teil == 0 ? null : teil - 1),
              ),
            ],
          ),
        ),
      );

  Widget _aussagen(L l, Kurzfall f, int? ergebnis) => MBlatt(
        art: PapierArt.karteikarte,
        linien: false,
        kopfLinie: 7,
        samen: 73,
        neigung: 0.002,
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(f.frage, style: MPapierSchrift.ueberschrift)),
            if (ergebnis == null) ...[
              const SizedBox(height: MMass.s4),
              Text(l.tagesfall_anleitung, style: MPapierSchrift.leise),
            ],
            const SizedBox(height: MMass.s8),
            for (final (i, p) in f.personen.indexed) _zeuge(l, f, i, p, ergebnis),
            if (ergebnis == null) ...[
              if (_irrtum case final wer?)
                Padding(
                  padding: const EdgeInsets.only(top: MMass.s12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text.rich(
                      key: const ValueKey('tagesfall-hinweis'),
                      TextSpan(children: [
                        TextSpan(text: '${l.tagesfall_irrtum(f.personen[wer].name)} ', style: MPapierSchrift.text.copyWith(color: MRoh.stempelRot)),
                        TextSpan(text: f.tipp, style: MPapierSchrift.text),
                      ]),
                    ),
                  ),
                ),
              if (_irrtum != null) TagesfallStimme(folge: TagesfallStimme.tipp(f.id, f.tipp), gleich: _hoert, knopf: false),
              const SizedBox(height: MMass.s16),
              MKnopf(
                text: _gewaehlt == null ? l.tagesfall_waehlen : l.tagesfall_anklagen(f.personen[_gewaehlt!].name),
                icon: Icons.gavel_rounded,
                breit: true,
                onPressed: _gewaehlt == null ? null : () => _anklagen(f),
              ),
            ],
          ],
        ),
      );

  Widget _zeuge(L l, Kurzfall f, int i, Kurzzeuge p, int? ergebnis) {
    final frei = ergebnis == null && _irrtum != i;
    final gewaehlt = _gewaehlt == i;
    final stempel = ergebnis != null && i == f.loesung ? l.tagesfall_ueberfuehrt : (ergebnis == null && _irrtum == i ? l.tagesfall_ehrlich : null);
    return Semantics(
      button: frei,
      selected: gewaehlt,
      label: '${p.name}, ${p.beschreibung}. ${l.tagesfall_zitat(p.aussage)}${stempel == null ? '' : ' $stempel.'}',
      excludeSemantics: true,
      onTap: frei ? () => setState(() => _gewaehlt = i) : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('zeuge-$i'),
          onTap: frei ? () => setState(() => _gewaehlt = i) : null,
          splashFactory: NoSplash.splashFactory,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            margin: const EdgeInsets.only(top: MMass.s8),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: BoxDecoration(
              color: gewaehlt ? MRoh.stempelRot.withValues(alpha: 0.07) : MRoh.tinte.withValues(alpha: _spricht == i ? 0.11 : 0.03),
              border: Border.all(color: gewaehlt ? MRoh.stempelRot : MRoh.tinte.withValues(alpha: 0.2), width: gewaehlt ? 2 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MFotoabzug(look: p.look, groesse: 66, neigung: i.isEven ? -0.03 : 0.025, gedaempft: ergebnis == null && _irrtum == i),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MGanzeWorte(p.name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 18), minimum: 13),
                      Text(p.beschreibung, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise)),
                      const SizedBox(height: MMass.s4),
                      Text(l.tagesfall_zitat(p.aussage), style: MPapierSchrift.text),
                      if (stempel != null)
                        Padding(
                          padding: const EdgeInsets.only(top: MMass.s8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: MStempel(text: stempel, farbe: i == f.loesung ? MRoh.stempelRot : const Color(0xFF2F6B37), groesse: 14, winkel: -0.04),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: MMass.s8),
                if (frei) MKaestchen(gewaehlt: gewaehlt, samen: 30 + i),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _aufloesung(L l, Kurzfall f, int ergebnis, MetaStore meta) {
    final serie = meta.tagesserie(Tagesfall.heute);
    return MBlatt(
      key: const ValueKey('tagesfall-aufloesung'),
      art: PapierArt.notiz,
      klebestreifen: true,
      samen: 74,
      neigung: -0.004,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            header: true,
            child: Text(tagesfallErgebnis(l, ergebnis), style: MPapierSchrift.titel.copyWith(fontSize: 24)),
          ),
          const SizedBox(height: MMass.s8),
          Text(f.erklaerung, style: MPapierSchrift.text),
          TagesfallStimme(folge: TagesfallStimme.loesung(f.id, f.erklaerung), gleich: _hoert),
          const SizedBox(height: MMass.s12),
          if (serie > 1) Text(l.tagesfall_serie(serie), style: MPapierSchrift.hand.copyWith(fontSize: 21)),
          if (_tag == Tagesfall.heute) Text(l.tagesfall_morgen, style: MPapierSchrift.leise),
          const SizedBox(height: MMass.s16),
          Align(
            alignment: Alignment.centerLeft,
            child: Builder(
              builder: (knopf) => MKnopf(
                text: amRechner ? l.tagesfall_kopieren : l.tagesfall_teilen,
                art: MKnopfArt.zweit,
                icon: amRechner ? Icons.copy_rounded : Icons.ios_share_rounded,
                ganzeWorte: true,
                onPressed: () => unawaited(_teilen(knopf, f, ergebnis)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Die letzten Tage: was gelöst ist, und was sich noch nachholen lässt.
class _Rueckblick extends StatelessWidget {
  const _Rueckblick({required this.alle, required this.offen});

  final List<Kurzfall> alle;

  /// Der Tag, der gerade aufgeschlagen ist.
  final DateTime offen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final datum = MaterialLocalizations.of(context);
    return MBlatt(
      samen: 75,
      neigung: 0.003,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MBlattKopf(zeile: l.tagesfall_rueckblick),
          for (var i = 0; i <= Tagesfall.rueckblick; i++)
            if (Tagesfall.vor(i) case final tag when tag != offen)
              Builder(
                builder: (context) {
                  final kennung = Tagesfall.kennung(tag);
                  final stand = meta.tagesfall(kennung);
                  final fall = Tagesfall.fuer(alle, tag, gespielt: stand?.fall);
                  return InkWell(
                    key: ValueKey('tag-$kennung'),
                    onTap: () => context.go(Routes.tagesfallVon(kennung)),
                    splashFactory: NoSplash.splashFactory,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: MMass.s8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(fall.titel, style: MPapierSchrift.text.copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              '${datum.formatMediumDate(tag)}, ${stand == null ? l.tagesfall_offen : tagesfallErgebnis(l, stand.ergebnis)}',
                              style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: stand == null ? MRoh.stempelRot : MRoh.tinteLeise),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}
