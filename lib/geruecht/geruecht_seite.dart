import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/stuhlreihe.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'seite.dart';
import 'teile.dart';
import 'tisch.dart';
import 'titelseite.dart';
import 'vorrat.dart';

/// „Das Gerücht“ (Route `/geruecht`): alle an einem Gerät, oder von hier dorthin, wo man sich mit eigenen Geräten trifft.
class GeruechtSeite extends StatefulWidget {
  const GeruechtSeite({super.key, required this.zurueck, this.leute, this.heute, this.vorrat});
  final String zurueck;

  /// So viele sind es heute (`?leute=5`, von der Abendkasse).
  final int? heute;

  /// Nur für Tests und Bilder.
  final Alibivorrat? leute;
  final Geruechtvorrat? vorrat;

  @override
  State<GeruechtSeite> createState() => GeruechtSeiteState();
}

class GeruechtSeiteState extends State<GeruechtSeite> with Inhaltholer<GeruechtSeite> {
  /// Immer derselbe Lauf: So geht ein unterbrochenes Gerücht dort weiter, wo es war.
  static const _spiel = RundenKapitel(id: RundenKapitel.geruecht, lauf: 'reihum', mitgenommen: {}, merker: {});

  Alibivorrat? _leute;
  Geruechtvorrat? _v;
  List<Stuhl> _stuehle = [];
  List<Titelblatt> _mappe = const [];
  int _runden = 1, _sekunden = 60;
  bool _weiter = false;
  Reihumrunde? runde;
  late final MetaStore _meta = context.read<MetaStore>();

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  Future<void> _lade() async {
    if ((widget.leute, widget.vorrat) case (final a?, final v?)) {
      _setzeAn(a, v);
    } else {
      final (a, v) = await (Alibivorrat.laden(sprache.value), Geruechtvorrat.laden(sprache.value)).wait;
      if (!mounted) return;
      setState(() => _setzeAn(a, v));
    }
    await _blaettere();
  }

  void _setzeAn(Alibivorrat a, Geruechtvorrat v) {
    _leute = a;
    _v = v;
    _stuehle = Stuhlreihe.zuletzt(a, _meta.alibi.leute, mindestens: Geruechttisch.mindestensReihum, hoechstens: Geruechttisch.hoechstens, heute: widget.heute);
  }

  Future<void> _blaettere() async {
    final m = await Titelmappe.lies();
    if (mounted) setState(() => _mappe = m);
  }

  @override
  void dispose() {
    for (final p in _stuehle) {
      p.name.dispose();
    }
    _raeume();
    super.dispose();
  }

  void _raeume() {
    if (runde case final r?) unawaited(r.verlassen());
    runde = null;
  }

  bool get _unterbrochen => (_meta.ermittlungsStand(rundenPlatz(_spiel.id))?['runde'] as Map?)?['lauf'] == _spiel.lauf;

  void _los({bool weiter = false}) {
    MFokus.loslassen();
    final alibi = _meta.alibi, leute = weiter ? alibi.tischVon(_spiel.id) : Stuhlreihe.leute(_leute!, _stuehle);
    if (!weiter) {
      alibi.merkeTisch(leute, alibi.runden, alibi.arten, spiel: _spiel.id);
      _meta.merkeErmittlung(rundenPlatz(_spiel.id), null);
    }
    _weiter = weiter;
    Klang.instanz.spiele('blatt', laut: 0.7);
    setState(() => runde = Reihumrunde([for (final (i, (gast, name)) in leute.indexed) (id: 'platz$i', name: name, look: _leute!.leute[gast]!.look)], spiel: _spiel));
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'geruecht', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    if (runde case final r?) {
      return GeruechtrundeTisch(
        key: ObjectKey(r),
        runde: r,
        vorrat: v,
        start: _weiter ? null : (_runden, _sekunden),
        onRaus: () {
          setState(_raeume);
          unawaited(_blaettere());
        },
      );
    }
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context), ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    void zurueck() => context.go(widget.zurueck);
    return MZurueck(
      onZurueck: zurueck,
      child: Tischseite(
        key: const ValueKey('geruecht-start'),
        titel: l.geruecht_titel,
        text: l.geruecht_unter,
        onZu: zurueck,
        knoepfe: [
          if (_unterbrochen) MKnopf(key: const ValueKey('reihum-weiterspielen'), text: l.reihum_weiter, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: () => _los(weiter: true)),
          MKnopf(key: const ValueKey('geruecht-los'), text: l.geruecht_hin, icon: Icons.campaign_rounded, gross: true, onPressed: _los),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final n = box.maxWidth > 620 ? 4 : 3, b = box.maxWidth / n;
                return Geruechtekueche(
                  breite: box.maxWidth,
                  koepfe: [for (final p in _leute!.leute.values.skip(4).take(n)) Brustbild(p.look, breite: math.min(b * 0.74, 132), hoehe: math.min(b * 0.66, 118))],
                );
              },
            ),
            const SizedBox(height: MMass.s20),
            Schritte([l.geruecht_1, l.geruecht_2, l.geruecht_3]),
            const SizedBox(height: MMass.s16),
            MKnopf(key: const ValueKey('geruecht-jeder'), text: l.alibi_jeder, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: () => context.go(Routes.geruechtTreffen)),
            const SizedBox(height: MMass.s20),
            Text(l.reihum_titel, style: ueber),
            const SizedBox(height: MMass.s4),
            Text(l.geruecht_ein_text, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3)),
            const SizedBox(height: MMass.s12),
            Stuhlreihe(stuehle: _stuehle, vorrat: _leute!, mindestens: Geruechttisch.mindestensReihum, hoechstens: Geruechttisch.hoechstens, onNeu: () => setState(() {})),
            const SizedBox(height: MMass.s24),
            Geruechtwahl(runden: _runden, sekunden: _sekunden, onRunden: (n) => setState(() => _runden = n), onSekunden: (n) => setState(() => _sekunden = n)),
            if (_mappe.isNotEmpty) ...[
              const SizedBox(height: MMass.s8),
              Text(l.geruecht_mappe, style: ueber),
              const SizedBox(height: MMass.s12),
              LayoutBuilder(
                builder: (context, box) {
                  final n = box.maxWidth > 700 ? 4 : (box.maxWidth > 460 ? 3 : 2), b = (box.maxWidth - (n - 1) * 16) / n;
                  return Wrap(spacing: 16, runSpacing: 18, children: [for (final (i, t) in _mappe.indexed) Titelbild(t, breite: b, dreh: i.isEven ? -0.012 : 0.014)]);
                },
              ),
            ],
            const SizedBox(height: MMass.s24),
          ],
        ),
      ),
    );
  }
}
