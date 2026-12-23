import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_core/runden.dart' show AbendErgebnis;
import 'package:provider/provider.dart';

import '../karten/katalog_laden.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/blatt_stimme.dart';
import '../party/personenkachel.dart' show PersonenKachel;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'nachspiel.dart';

/// Nachspiele und Figuren einer Akte.
typedef _Akte = ({Map<String, Nachspiel> blaetter, Map<String, KartenFigur> figuren});

Future<_Akte> _lade(String akte) async =>
    (blaetter: await Nachspiel.laden(akte), figuren: await ladeKartenFiguren(akte));

/// Ein Nachspiel als Abspann: vorn die Person, um die es geht, daneben, was aus allem wurde. Das
/// Zeichen vor dem Datum sagt, ob es in der Zeitung stand, als Brief kam oder am Brett hing.
class NachspielBlatt extends StatelessWidget {
  const NachspielBlatt({super.key, required this.akte, required this.nachspiel, this.figur});

  /// Kennung der Akte; zu ihr gehört die Aufnahme.
  final String akte;

  final Nachspiel nachspiel;

  /// Wer überführt wurde.
  final KartenFigur? figur;

  static const _zeichen = {
    'brief': Icons.mail_outline_rounded,
    'postkarte': Icons.local_post_office_outlined,
    'zeitung': Icons.newspaper_rounded,
    'aushang': Icons.push_pin_outlined,
    'rezept': Icons.restaurant_rounded,
    'rechnung': Icons.receipt_long_outlined,
    'sendung': Icons.live_tv_rounded,
    'protokoll': Icons.gavel_rounded,
    'meldung': Icons.campaign_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final n = nachspiel;
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    final farbe = figur?.farbe ?? f.akzent;
    return LayoutBuilder(
      builder: (context, box) {
        final breit = box.maxWidth >= 600 * MediaQuery.textScalerOf(context).scale(1);
        final bild = figur == null ? 0.0 : (breit ? (box.maxWidth * 0.42).clamp(240.0, 380.0) : (box.maxWidth * 0.72).clamp(180.0, 300.0));
        final worte = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(_zeichen[n.art] ?? Icons.description_outlined, size: 20, color: f.akzentHell),
                const SizedBox(width: MMass.s8),
                Expanded(child: Text(n.datum, style: t.marke)),
              ],
            ),
            const SizedBox(height: MMass.s4),
            Semantics(header: true, child: MGanzeWorte(n.titel, stil: t.titel.copyWith(fontSize: breit ? 46 : 36, height: 1.02), minimum: 18)),
            for (final z in n.zeilen) ...[const SizedBox(height: MMass.s12), Text(z, style: t.text.copyWith(fontSize: 18, height: 1.5))],
            const SizedBox(height: MMass.s16),
            DecoratedBox(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: f.signal, width: 4))),
              child: Padding(
                padding: const EdgeInsets.only(left: MMass.s16),
                child: Text(n.satz, style: t.kursiv.copyWith(fontSize: 22, height: 1.3, color: f.akzentHell)),
              ),
            ),
            BlattStimme.nachspiel(akte: akte, pfad: n.pfad, titel: n.titel, zeilen: n.zeilen, satz: n.satz),
          ],
        );
        final person = figur == null ? null : ExcludeSemantics(child: Portrait(look: figur!.look ?? const LookDef(), size: bild, background: false, accent: farbe));
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: breit ? const Alignment(0.75, -0.1) : const Alignment(0.3, -0.8),
              radius: breit ? 0.9 : 1.1,
              colors: [farbe.withValues(alpha: 0.42), f.grund.withValues(alpha: 0.72)],
            ),
          ),
          child: breit
              ? Stack(
                  children: [
                    if (person != null) Positioned(right: 0, top: MMass.s16, child: _Auslauf(person)),
                    Padding(padding: EdgeInsets.fromLTRB(MMass.s24, MMass.s24, bild == 0 ? MMass.s24 : bild * 0.86, MMass.s24), child: worte),
                  ],
                )
              : Stack(
                  children: [
                    if (person != null) Positioned(right: -8, top: 0, child: _Auslauf(person)),
                    Padding(padding: EdgeInsets.fromLTRB(MMass.s16, bild * 0.8, MMass.s16, MMass.s20), child: worte),
                  ],
                ),
        );
      },
    );
  }
}

/// Unten läuft die Figur in die Nacht aus, damit die Schrift davor steht.
class _Auslauf extends StatelessWidget {
  const _Auslauf(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
          stops: [0, 0.62, 1],
        ).createShader(r),
        child: child,
      );
}

/// „Vier Wahrheiten“ auf der Seite einer Akte: ein Ende je möglichem Täter. Gelöste zeigen die
/// Person, und ein Tipp öffnet das Nachspiel; die übrigen bleiben dunkel und verraten nicht, wer
/// noch in Frage kommt.
class WahrheitenBlatt extends StatefulWidget {
  const WahrheitenBlatt({super.key, required this.akte});

  final String akte;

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
        final t = MSchrift.von(context);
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
            const SizedBox(height: 44),
            const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
            const SizedBox(height: MMass.s8),
            Semantics(header: true, child: MGanzeWorte(n == 1 ? l.wahrheit_titel_eine : l.wahrheit_titel('$n'), stil: t.ueberschrift.copyWith(fontSize: 32), minimum: 18)),
            const SizedBox(height: MMass.s4),
            if (n > 1 && geloest.isNotEmpty) Text(l.wahrheit_stand(geloest.length, n), style: t.marke.copyWith(color: MFarben.von(context).akzentHell)),
            Text(hinweis, style: t.text),
            const SizedBox(height: MMass.s16),
            LayoutBuilder(
              builder: (context, box) {
                const abstand = MMass.s12;
                final spalten = box.maxWidth >= 560 * MediaQuery.textScalerOf(context).scale(1) ? 4 : 2;
                final breite = math.min(260.0, (box.maxWidth - abstand * (spalten - 1)) / spalten);
                return Wrap(
                  spacing: abstand,
                  runSpacing: abstand,
                  children: [
                    for (final p in geloest) _ende(p, akte.figuren[p], breite, gewaehlt: p == _offen),
                    for (var i = geloest.length; i < n; i++)
                      _Versiegelt(breite: breite, text: i - geloest.length < entwischt ? l.wahrheit_entwischt : l.wahrheit_versiegelt, entwischt: i - geloest.length < entwischt),
                  ],
                );
              },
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
                      child: NachspielBlatt(key: ValueKey('nachspiel-${offen.pfad}'), akte: widget.akte, nachspiel: offen, figur: akte.figuren[offen.pfad]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _ende(String pfad, KartenFigur? figur, double breite, {required bool gewaehlt}) {
    final l = L.of(context);
    final name = figur?.name ?? '';
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: l.wahrheit_umschlag_offen(name),
      onTap: () => _tippen(pfad),
      excludeSemantics: true,
      child: PersonenKachel(
        key: ValueKey('wahrheit-$pfad'),
        look: figur?.look ?? const LookDef(),
        name: name,
        dazu: gewaehlt ? l.wahrheit_weglegen : l.wahrheit_lesen,
        farbe: figur?.farbe,
        breite: breite,
        gewaehlt: gewaehlt,
        onTap: () => _tippen(pfad),
      ),
    );
  }
}

/// Ein Ende, das noch niemand kennt: eine dunkle Kachel mit Fragezeichen; [text] steht darunter.
class _Versiegelt extends StatelessWidget {
  const _Versiegelt({required this.breite, required this.text, this.entwischt = false});

  final double breite;
  final String text;
  final bool entwischt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
    return Container(
      width: breite,
      height: breite * 1.24 + 70 * (skala - 1),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        border: Border.all(color: entwischt ? f.signal.withValues(alpha: 0.7) : f.linie, width: entwischt ? 2 : 1),
        gradient: RadialGradient(center: const Alignment(0, -0.25), radius: 0.95, colors: [f.flaecheHoch, f.flaeche, f.grund]),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: Align(
              alignment: const Alignment(0, -0.55),
              child: MediaQuery.withNoTextScaling(
                child: Text('?', style: MRohSchrift.knopf.copyWith(fontSize: breite * 0.78, height: 1, color: (entwischt ? f.signal : f.papier).withValues(alpha: entwischt ? 0.55 : 0.16))),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 8, 9, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(entwischt ? Icons.directions_run_rounded : Icons.lock_outline_rounded, size: 18, color: f.papierLeise),
                  const SizedBox(width: 6),
                  Expanded(child: MGanzeWorte(text, stil: MPapierSchrift.leise.copyWith(fontSize: 15, height: 1.25, color: f.papier))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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
  late final Future<_Akte> _akte = _lade(widget.ergebnis.akte);

  @override
  Widget build(BuildContext context) {
    final stand = context.watch<MetaStore>().akten[widget.ergebnis.akte] ?? const AkteStand();
    return FutureBuilder<_Akte>(
      future: _akte,
      builder: (context, snap) {
        final blaetter = snap.data?.blaetter;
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
                NachspielBlatt(akte: widget.ergebnis.akte, nachspiel: blatt, figur: snap.data!.figuren[blatt.pfad])
              else
                Align(alignment: Alignment.centerLeft, child: _Versiegelt(breite: 220, text: l.nachspiel_zu, entwischt: true)),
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
