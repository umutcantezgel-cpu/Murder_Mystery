import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/stuhlreihe.dart';
import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'buehne.dart';
import 'seite.dart';
import 'tisch.dart';
import 'vorrat.dart';

/// „Der bunte Abend“ mit einem einzigen Gerät (Route `/bunterabend/reihum`): erst eintragen, wer am Tisch sitzt, dann
/// dieselben Seiten wie sonst, nur dass das Gerät wandert.
class BunterabendReihumSeite extends StatefulWidget {
  const BunterabendReihumSeite({super.key, this.leute, this.vorrat});

  /// So viele sind es heute (`?leute=5`, von der Abendkasse).
  final int? leute;

  /// Nur für Tests und Bilder.
  final Bunterabendvorrat? vorrat;

  @override
  State<BunterabendReihumSeite> createState() => BunterabendReihumSeiteState();
}

class BunterabendReihumSeiteState extends State<BunterabendReihumSeite> with Inhaltholer<BunterabendReihumSeite> {
  /// Immer derselbe Lauf: So geht ein unterbrochener Abend dort weiter, wo er war.
  static const _spiel = RundenKapitel(id: RundenKapitel.bunterabend, lauf: 'reihum', mitgenommen: {}, merker: {});

  Bunterabendvorrat? _v;
  List<Stuhl> _stuehle = [];
  Reihumrunde? runde;
  late final MetaStore _meta = context.read<MetaStore>();

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _setzeAn(v);
    } else {
      hole(() async {
        final v = await Bunterabendvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _setzeAn(v));
      });
    }
  }

  void _setzeAn(Bunterabendvorrat v) {
    _v = v;
    _stuehle = Stuhlreihe.zuletzt(v.alibi, _meta.alibi.leute, mindestens: Buntertisch.mindestensReihum, hoechstens: Buntertisch.hoechstens, heute: widget.leute);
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

  /// Der Abend, der hier zuletzt mittendrin aufgehört hat.
  bool get _unterbrochen => (_meta.ermittlungsStand(rundenPlatz(_spiel.id))?['runde'] as Map?)?['lauf'] == _spiel.lauf;

  void _los({bool weiter = false}) {
    MFokus.loslassen();
    final alibi = _meta.alibi, leute = weiter ? alibi.tischVon(_spiel.id) : Stuhlreihe.leute(_v!.alibi, _stuehle);
    if (!weiter) {
      alibi.merkeTisch(leute, alibi.runden, alibi.arten, spiel: _spiel.id);
      _meta.merkeErmittlung(rundenPlatz(_spiel.id), null);
    }
    Klang.instanz.spiele('vorhang', laut: 0.6);
    setState(() => runde = Reihumrunde([for (final (i, (gast, name)) in leute.indexed) (id: 'platz$i', name: name, look: _v!.alibi.leute[gast]!.look)], spiel: _spiel));
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'bunterabend', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), v = _v;
    void zurueck() => context.go(Routes.bunterabendTreffen);
    if (v == null) return MZurueck(onZurueck: zurueck, child: wartebild(zurueck));
    if (runde case final r?) return BunterabendTisch(key: ObjectKey(r), runde: r, vorrat: v, onRaus: () => setState(_raeume));
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return MZurueck(
      onZurueck: zurueck,
      child: Tischseite(
        key: const ValueKey('reihum-tisch'),
        marke: l.bunt_titel,
        titel: l.reihum_titel,
        text: l.reihum_text,
        onZu: zurueck,
        knoepfe: [
          if (_unterbrochen) MKnopf(key: const ValueKey('reihum-weiterspielen'), text: l.reihum_weiter, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: () => _los(weiter: true)),
          MKnopf(key: const ValueKey('reihum-los'), text: l.bunt_hin, icon: Icons.theater_comedy_rounded, gross: true, onPressed: _los),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Buehne(hoehe: breit ? 230 : 160),
            const SizedBox(height: MMass.s20),
            Text(l.reihum_wer, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
            const SizedBox(height: MMass.s8),
            Text(l.reihum_sitzt, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3)),
            const SizedBox(height: MMass.s12),
            Stuhlreihe(stuehle: _stuehle, vorrat: v.alibi, mindestens: Buntertisch.mindestensReihum, hoechstens: Buntertisch.hoechstens, onNeu: () => setState(() {})),
            const SizedBox(height: MMass.s24),
          ],
        ),
      ),
    );
  }
}
