import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_core/runden.dart' show AbendErgebnis;
import 'package:provider/provider.dart';

import '../karten/katalog_laden.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/blatt_stimme.dart';
import '../stil/mappe/abend1_bausteine.dart' show MUmschlag;
import '../stil/stil.dart';
import 'nachspiel.dart';

/// Nachspiele und Figuren einer Akte.
typedef _Akte = ({Map<String, Nachspiel> blaetter, Map<String, KartenFigur> figuren});

Future<_Akte> _lade(String akte) async =>
    (blaetter: await Nachspiel.laden(akte), figuren: await ladeKartenFiguren(akte));

/// Ein Nachspiel als Blatt auf dem Schreibtisch. Die Art bestimmt Papier und Schrift: Zeitung mit
/// Kopflinie und Schlagzeile, Aushang am Reißnagel, Amtliches in Schreibmaschine, sonst ein Brief.
class NachspielBlatt extends StatelessWidget {
  const NachspielBlatt({super.key, required this.akte, required this.nachspiel, this.samen = 61});

  /// Kennung der Akte; zu ihr gehört die Aufnahme.
  final String akte;

  final Nachspiel nachspiel;
  final int samen;

  static const _amtlich = {'meldung', 'protokoll', 'rechnung', 'sendung'};

  @override
  Widget build(BuildContext context) {
    final n = nachspiel;
    final zeitung = n.art == 'zeitung';
    final aushang = n.art == 'aushang';
    final amtlich = _amtlich.contains(n.art);
    final mitte = zeitung || aushang;
    final text = amtlich ? MPapierSchrift.maschine.copyWith(fontSize: 16, height: 1.5) : MPapierSchrift.text;
    return MBlatt(
      art: switch (n.art) {
        'postkarte' => PapierArt.karteikarte,
        'rezept' => PapierArt.notiz,
        _ when amtlich => PapierArt.telegramm,
        _ => PapierArt.akte,
      },
      linien: false,
      kopfLinie: 7,
      reissnagel: aushang,
      klebestreifen: zeitung,
      klammer: n.art == 'brief',
      knick: n.art == 'brief',
      neigung: samen.isEven ? -0.006 : 0.005,
      samen: samen,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            n.datum,
            textAlign: mitte ? TextAlign.center : (amtlich ? TextAlign.start : TextAlign.end),
            style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise),
          ),
          if (zeitung) ...[
            const SizedBox(height: MMass.s8),
            Container(height: 2.4, color: MRoh.tinte.withValues(alpha: 0.85)),
            const SizedBox(height: 2),
            Container(height: 0.8, color: MRoh.tinte.withValues(alpha: 0.7)),
          ],
          const SizedBox(height: MMass.s12),
          Semantics(
            header: true,
            child: MGanzeWorte(
              n.titel,
              textAlign: mitte ? TextAlign.center : TextAlign.start,
              stil: zeitung ? MPapierSchrift.aufmacher.copyWith(fontSize: 26, height: 1.2) : MPapierSchrift.ueberschrift,
            ),
          ),
          for (final z in n.zeilen) ...[const SizedBox(height: MMass.s12), Text(z, style: text)],
          const SizedBox(height: MMass.s16),
          Text(
            n.satz,
            style: zeitung || amtlich ? MPapierSchrift.kursiv : MPapierSchrift.hand.copyWith(fontSize: 21, height: 1.25),
          ),
          BlattStimme.nachspiel(akte: akte, pfad: n.pfad, titel: n.titel, zeilen: n.zeilen, satz: n.satz),
        ],
      ),
    );
  }
}

/// „Vier Wahrheiten“ auf der Seite einer Akte: ein Umschlag je möglichem Täter. Gelöste sind offen,
/// das Foto steckt darin, und ein Tipp legt das Nachspiel auf den Tisch; die übrigen bleiben
/// versiegelt und verraten nicht, wer noch in Frage kommt.
class WahrheitenBlatt extends StatefulWidget {
  const WahrheitenBlatt({super.key, required this.akte, required this.siegel});

  final String akte;

  /// Kürzel auf dem Wachs.
  final String siegel;

  @override
  State<WahrheitenBlatt> createState() => _WahrheitenBlattState();
}

class _WahrheitenBlattState extends State<WahrheitenBlatt> {
  late final Future<_Akte> _akte = _lade(widget.akte);
  final _blatt = GlobalKey();
  String? _offen;

  /// Legt das Nachspiel zu [pfad] hin (und rollt es ins Bild) oder, wenn es schon daliegt, wieder weg.
  void _tippen(String pfad) {
    final hin = _offen != pfad;
    setState(() => _offen = hin ? pfad : null);
    if (!hin) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final blatt = _blatt.currentContext;
      if (blatt == null || !blatt.mounted) return;
      Scrollable.ensureVisible(blatt, alignment: 0.04, duration: MBewegung.langsam(blatt), curve: Curves.easeInOutCubic);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stand = context.watch<MetaStore>().akten[widget.akte] ?? const AkteStand();
    return FutureBuilder<_Akte>(
      future: _akte,
      builder: (context, snap) {
        final akte = snap.data;
        if (akte == null || akte.blaetter.isEmpty) return const SizedBox.shrink();
        final l = L.of(context);
        final n = akte.blaetter.length;
        final geloest = [for (final p in stand.wahrheiten) if (akte.blaetter.containsKey(p)) p];
        final entwischt = [for (final p in stand.gesehen) if (!geloest.contains(p) && akte.blaetter.containsKey(p)) p].length;
        final offen = akte.blaetter[_offen];
        final hinweis = switch ((n, geloest.length)) {
          (1, 0) => l.wahrheit_hinweis_eine,
          (1, _) => l.wahrheit_hinweis_eine_offen,
          (_, 0) => l.wahrheit_hinweis_start('$n'),
          _ when geloest.length == n => l.wahrheit_hinweis_alle,
          _ => l.wahrheit_hinweis_weiter,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: MMass.s32),
            MBlatt(
              art: PapierArt.karteikarte,
              linien: false,
              kopfLinie: 7,
              neigung: -0.004,
              samen: 58,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MBlattKopf(zeile: n == 1 ? l.wahrheit_titel_eine : l.wahrheit_titel('$n')),
                  Text(hinweis, style: MPapierSchrift.text),
                  if (n > 1 && geloest.isNotEmpty) ...[
                    const SizedBox(height: MMass.s8),
                    Text(l.wahrheit_stand(geloest.length, n), style: MPapierSchrift.maschine.copyWith(color: MRoh.stempelRot)),
                  ],
                  const SizedBox(height: MMass.s16),
                  LayoutBuilder(
                    builder: (context, box) {
                      const abstand = MMass.s12;
                      final spalten = math.min(n, box.maxWidth >= 560 * MediaQuery.textScalerOf(context).scale(1) ? 4 : 2);
                      final breite = math.min(180.0, (box.maxWidth - abstand * (spalten - 1)) / spalten);
                      return Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: abstand,
                        runSpacing: MMass.s16,
                        children: [
                          for (final p in geloest)
                            SizedBox(width: breite, child: _offenerUmschlag(p, akte.figuren[p], gewaehlt: p == _offen)),
                          for (var i = geloest.length; i < n; i++)
                            SizedBox(
                              width: breite,
                              child: _Versiegelt(siegel: widget.siegel, text: i - geloest.length < entwischt ? l.wahrheit_entwischt : l.wahrheit_versiegelt),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: MBewegung.normal(context),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: offen == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: _blatt,
                      padding: const EdgeInsets.only(top: MMass.s24),
                      child: NachspielBlatt(key: ValueKey('nachspiel-${offen.pfad}'), akte: widget.akte, nachspiel: offen),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _offenerUmschlag(String pfad, KartenFigur? figur, {required bool gewaehlt}) {
    final l = L.of(context);
    final name = figur?.name ?? '';
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: l.wahrheit_umschlag_offen(name),
      onTap: () => _tippen(pfad),
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey('wahrheit-$pfad'),
        onTap: () => _tippen(pfad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MUmschlag(
              rand: 22,
              einstecken: 26,
              child: Center(child: MFotoabzug(look: figur?.look ?? const LookDef(), groesse: 84, neigung: gewaehlt ? 0 : -0.03, akzent: figur?.farbe)),
            ),
            const SizedBox(height: MMass.s8),
            MGanzeWorte(name, textAlign: TextAlign.center, stil: MPapierSchrift.hand.copyWith(fontSize: 20, height: 1.1)),
            Text(
              gewaehlt ? l.wahrheit_weglegen : l.wahrheit_lesen,
              textAlign: TextAlign.center,
              style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.stempelRot),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ein Umschlag, der noch zu ist; [text] steht darunter.
class _Versiegelt extends StatelessWidget {
  const _Versiegelt({required this.siegel, required this.text, this.tinte = MRoh.tinteLeise});

  final String siegel;
  final String text;
  final Color tinte;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MUmschlag(offen: false, siegel: siegel, child: const SizedBox(width: double.infinity, height: 26)),
          const SizedBox(height: MMass.s8),
          MGanzeWorte(text, textAlign: TextAlign.center, stil: MPapierSchrift.maschine.copyWith(fontSize: 13, color: tinte)),
        ],
      );
}

/// Das Nachspiel auf der Belohnungsseite: Stimmte die Anklage, geht der Umschlag dieses Täters auf;
/// sonst liegt er versiegelt da. Darunter steht, wie viele Wahrheiten der Akte gelöst sind.
class AbendNachspiel extends StatefulWidget {
  const AbendNachspiel({super.key, required this.ergebnis});

  final AbendErgebnis ergebnis;

  @override
  State<AbendNachspiel> createState() => _AbendNachspielState();
}

class _AbendNachspielState extends State<AbendNachspiel> {
  late final Future<Map<String, Nachspiel>> _blaetter = Nachspiel.laden(widget.ergebnis.akte);

  @override
  Widget build(BuildContext context) {
    final stand = context.watch<MetaStore>().akten[widget.ergebnis.akte] ?? const AkteStand();
    return FutureBuilder<Map<String, Nachspiel>>(
      future: _blaetter,
      builder: (context, snap) {
        final blaetter = snap.data;
        final blatt = blaetter?[widget.ergebnis.pfad];
        if (blaetter == null || blatt == null) return const SizedBox.shrink();
        final l = L.of(context);
        final t = MSchrift.von(context);
        final n = blaetter.length;
        final geloest = stand.wahrheiten.where(blaetter.containsKey).length;
        return Padding(
          padding: const EdgeInsets.only(top: MMass.s32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.nachspiel_marke.toUpperCase(), style: t.marke),
              const SizedBox(height: MMass.s16),
              if (widget.ergebnis.anklageRichtig)
                NachspielBlatt(akte: widget.ergebnis.akte, nachspiel: blatt)
              else
                Center(
                  child: SizedBox(width: 260, child: _Versiegelt(siegel: AkteStil.fuer(widget.ergebnis.akte).sigel, text: l.nachspiel_zu, tinte: MFarben.von(context).papier)),
                ),
              if (n > 1) ...[
                const SizedBox(height: MMass.s16),
                Text(l.wahrheit_stand(geloest, n), style: t.text),
                Text(geloest == n ? l.wahrheit_hinweis_alle : l.wahrheit_hinweis_weiter, style: t.leise),
              ],
            ],
          ),
        );
      },
    );
  }
}
