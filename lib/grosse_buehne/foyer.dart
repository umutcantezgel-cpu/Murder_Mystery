import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_netz/mordakte_netz.dart' show GruppenPlatz;

import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../ermittlung/gemeinsam/partyspiel.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart' show RundenBild;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'aufstellung.dart';
import 'leinwand.dart';

/// Vor und zwischen den Spielen: der Code zum Dazukommen, alle, die schon da sind, und die Plakate. Wer am Handy auf eines
/// tippt, dessen Gesicht hängt hier daran.
class Foyer extends StatefulWidget {
  const Foyer({super.key, required this.runde, required this.onZu});
  final Ermittlungsrunde runde;
  final VoidCallback onZu;

  @override
  State<Foyer> createState() => _FoyerState();
}

class _FoyerState extends State<Foyer> {
  Ermittlungsrunde get r => widget.runde;
  late int _da = r.anwesend.length;

  /// Wer von Hand aus einem laufenden Spiel hierher kommt, soll nicht gleich wieder darin stehen.
  late bool _spielten = r.imKapitel.isNotEmpty;

  @override
  void initState() {
    super.initState();
    r.addListener(_neu);
  }

  @override
  void dispose() {
    r.removeListener(_neu);
    super.dispose();
  }

  void _neu() {
    if (!mounted) return;
    final n = r.anwesend.length, spielen = r.imKapitel.isNotEmpty;
    if (n > _da) Klang.instanz.spiele('glocke', laut: 0.5);
    _da = n;
    // Am Handy ist jemand in ein Spiel zurückgegangen: Der Vorhang geht wieder auf.
    if (spielen && !_spielten && _aufBuehne) context.go(Routes.rundeIn(r.kapitel!.id));
    _spielten = spielen;
  }

  bool get _aufBuehne => Partyspiel.von(r.kapitel?.id)?.aufBuehne ?? false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), leute = r.anwesend, wer = r.gastgeberName;
    return Leinwand(
      onZu: widget.onZu,
      child: Builder(
        builder: (context) => Saalaufstellung(
          key: const ValueKey('foyer'),
          runde: r,
          titel: l.saal_titel,
          unter: l.saal_unter,
          leute: [for (final (i, m) in leute.indexed) ((look: m.look, name: m.name), stiftfarben[i % stiftfarben.length])],
          hinweis: r.imKapitel.isNotEmpty && !_aufBuehne
              ? l.saal_nur_handys
              : leute.isEmpty
              ? l.saal_niemand
              : r.gastgeber
              ? l.saal_wuensche
              : l.saal_sucht(wer),
          bild: Plakatwand(runde: r, onWahl: r.gastgeber && leute.isNotEmpty ? (p) => r.beginne(RundenKapitel.spiel(p.id)) : null),
        ),
      ),
    );
  }
}

/// Alle Spiele, die auf die Bühne passen, als Plakate. Darauf stehen, die es sich wünschen.
class Plakatwand extends StatelessWidget {
  const Plakatwand({super.key, required this.runde, this.onWahl});
  final Ermittlungsrunde runde;

  /// Auch an der Bühne selbst darf man antippen, etwa mit der Maus am PC.
  final ValueChanged<Partyspiel>? onWahl;

  static final spiele = [for (final p in Partyspiel.values) if (p.aufBuehne) p];

  @override
  Widget build(BuildContext context) {
    final wuensche = runde.wunschliste, da = runde.anwesend.length, vor = runde.gastgeber ? null : runde.vorhaben;
    return LayoutBuilder(
      builder: (context, box) {
        const luecke = 14.0;
        double breite(int s) => (box.maxWidth - 1 - (s - 1) * luecke) / s;
        double hoehe(int s) => math.min(breite(s) * 0.86, (box.maxHeight - ((spiele.length / s).ceil() - 1) * luecke) / (spiele.length / s).ceil());
        // So viele nebeneinander, dass die Plakate am größten werden, ohne zu Streifen zu werden.
        double mass(int s) => math.min(breite(s), hoehe(s) * 1.35);
        final spalten = const [4, 5, 6].reduce((a, b) => mass(b) > mass(a) + 1 ? b : a), b = breite(spalten), h = hoehe(spalten);
        return Wrap(
          spacing: luecke,
          runSpacing: luecke,
          alignment: WrapAlignment.center,
          children: [
            for (final p in spiele)
              SizedBox(width: b, height: h, child: AkteThema(akte: p.akte, child: Builder(builder: (context) => _plakat(context, p, wuensche[p.id] ?? const [], da, hell: vor == p.id, breite: b)))),
          ],
        );
      },
    );
  }

  Widget _plakat(BuildContext context, Partyspiel p, List<Mitspieler> wer, int da, {required bool hell, required double breite}) {
    final l = L.of(context), f = MFarben.von(context), an = hell || wer.isNotEmpty, plaetze = RundenKapitel.plaetze(p.id), passt = da <= plaetze;
    // Viele Gesichter werden kleiner, damit man das Plakat noch erkennt.
    final gesicht = math.min(52.0, breite * (wer.length > 4 ? 0.17 : 0.22));
    final hinweis = !passt ? l.treff_bis(plaetze) : (da > 0 && da < p.ab ? l.treff_ab(p.ab) : null);
    return Semantics(
      button: onWahl != null,
      label: [p.titel(l), ?hinweis, for (final m in wer) m.name].join(', '),
      excludeSemantics: true,
      child: Material(
        color: an ? f.flaecheHoch : f.flaeche,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r6), side: BorderSide(color: an ? f.akzent : f.linie, width: an ? 4 : 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('plakat-${p.id}'),
          onTap: onWahl == null || !passt ? null : () => onWahl!(p),
          child: Opacity(
            opacity: passt ? 1 : 0.4,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 0), child: Image.asset(p.motiv, fit: BoxFit.contain, cacheHeight: 360)),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Wrap(
                            spacing: 3,
                            runSpacing: 3,
                            alignment: WrapAlignment.end,
                            children: [
                              for (final m in wer)
                                TweenAnimationBuilder<double>(
                                  key: ValueKey('wunsch-${m.id}'),
                                  tween: Tween(begin: 0, end: 1),
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeOutBack,
                                  builder: (_, t, kind) => Transform.scale(scale: t, child: kind),
                                  child: RundenBild(look: m.look, farbe: m.farbe, groesse: gesicht),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
                  child: SizedBox(height: 30, child: FittedBox(fit: BoxFit.scaleDown, child: Text(hinweis == null ? p.titel(l) : '${p.titel(l)} · $hinweis', maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: 27, height: 1.05, color: f.papier)))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Bühne ist zu Gast in einer Runde, und noch hat sie niemand hereingelassen.
class AnDerTuer extends StatelessWidget {
  const AnDerTuer({super.key, required this.platz, required this.onZu});
  final GruppenPlatz platz;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (titel, text) = switch (platz) {
      GruppenPlatz.abgelehnt => (l.saal_titel, l.gemeinsam_abgelehnt),
      GruppenPlatz.voll => (l.saal_titel, l.gemeinsam_voll),
      GruppenPlatz.wartet => (l.gemeinsam_wartet, l.gemeinsam_wartet_text),
      _ => (l.saal_klopft, l.saal_klopft_text),
    };
    return Leinwand(
      onZu: onZu,
      child: Builder(
        builder: (context) => Saalseite(
          key: const ValueKey('saal-tuer'),
          marke: l.saal_titel,
          titel: titel,
          text: text,
          child: Center(
            child: switch (platz) {
              GruppenPlatz.abgelehnt || GruppenPlatz.voll => Icon(Icons.door_front_door_rounded, size: 260, color: MFarben.von(context).akzent),
              _ => SizedBox.square(dimension: 150, child: CircularProgressIndicator(strokeWidth: 12, color: MFarben.von(context).akzent)),
            },
          ),
        ),
      ),
    );
  }
}
