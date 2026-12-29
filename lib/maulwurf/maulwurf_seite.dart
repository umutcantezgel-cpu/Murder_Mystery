import 'dart:async';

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
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'nachtbild.dart';
import 'seite.dart';
import 'teile.dart';
import 'tisch.dart';
import 'vorrat.dart';

/// „Maulwurf im Haus“ (Route `/maulwurf`): alle an einem Gerät, oder von hier dorthin, wo man sich mit eigenen Geräten trifft.
class MaulwurfSeite extends StatefulWidget {
  const MaulwurfSeite({super.key, required this.zurueck, this.heute, this.leute, this.vorrat, this.saat});
  final String zurueck;

  /// So viele sind es heute (`?leute=9`, von der Abendkasse).
  final int? heute;

  /// Nur für Tests und Bilder.
  final Alibivorrat? leute;
  final Maulwurfvorrat? vorrat;
  final int? saat;

  @override
  State<MaulwurfSeite> createState() => MaulwurfSeiteState();
}

class MaulwurfSeiteState extends State<MaulwurfSeite> with Inhaltholer<MaulwurfSeite> {
  /// Immer derselbe Lauf: So geht eine unterbrochene Nacht dort weiter, wo sie war.
  static const _spiel = RundenKapitel(id: RundenKapitel.maulwurf, lauf: 'reihum', mitgenommen: {}, merker: {});

  Grossetafel? _tafel;
  Maulwurfvorrat? _v;
  List<Stuhl> _stuehle = [];
  bool _weiter = false;
  Reihumrunde? runde;
  late final MetaStore _meta = context.read<MetaStore>();
  late int _stufe;

  @override
  void initState() {
    super.initState();
    _stufe = _meta.maulwurf.stufe;
    if ((widget.leute, widget.vorrat) case (final a?, final v?)) {
      _setzeAn(a, v);
    } else {
      hole(() async {
        final (a, v) = await (Alibivorrat.laden(sprache.value), Maulwurfvorrat.laden(sprache.value)).wait;
        if (mounted) setState(() => _setzeAn(a, v));
      });
    }
  }

  void _setzeAn(Alibivorrat a, Maulwurfvorrat v) {
    _v = v;
    final t = _tafel = Grossetafel(a, v);
    _stuehle = Stuhlreihe.zuletzt(t, _meta.alibi.leute, mindestens: Maulwurftisch.mindestens, hoechstens: Maulwurftisch.hoechstens, heute: widget.heute);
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
    final alibi = _meta.alibi, leute = weiter ? alibi.tischVon(_spiel.id) : Stuhlreihe.leute(_tafel!, _stuehle);
    if (!weiter) {
      alibi.merkeTisch(leute, alibi.runden, alibi.arten, spiel: _spiel.id);
      _meta.merkeErmittlung(rundenPlatz(_spiel.id), null);
    }
    _weiter = weiter;
    Klang.instanz.spiele('blatt', laut: 0.7);
    // Zweistellig, damit die Reihe am Tisch auch bei zwölf Leuten stimmt.
    setState(() => runde = Reihumrunde([for (final (i, (gast, name)) in leute.indexed) (id: 'platz${'$i'.padLeft(2, '0')}', name: name, look: _tafel!.leute[gast]!.look)], spiel: _spiel));
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'maulwurf', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    if (runde case final r?) {
      return MaulwurfTisch(key: ObjectKey(r), runde: r, vorrat: v, start: _weiter ? null : _stufe, saat: widget.saat, onRaus: () => setState(_raeume));
    }
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context), ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    void zurueck() => context.go(widget.zurueck);
    return MZurueck(
      onZurueck: zurueck,
      child: Tischseite(
        key: const ValueKey('maul-start'),
        titel: l.maul_titel,
        text: l.maul_unter,
        onZu: zurueck,
        knoepfe: [
          if (_unterbrochen) MKnopf(key: const ValueKey('reihum-weiterspielen'), text: l.reihum_weiter, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: () => _los(weiter: true)),
          MKnopf(key: const ValueKey('maul-los'), text: l.maul_hin, icon: Icons.flashlight_on_rounded, gross: true, onPressed: _los),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Parkettbild(),
            const SizedBox(height: MMass.s20),
            Schritte([l.maul_1, l.maul_2, l.maul_3]),
            const SizedBox(height: MMass.s16),
            MKnopf(key: const ValueKey('maul-jeder'), text: l.alibi_jeder, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: () => context.go(Routes.maulwurfTreffen)),
            const SizedBox(height: MMass.s20),
            Text(l.reihum_titel, style: ueber),
            const SizedBox(height: MMass.s4),
            Text(l.maul_ein_text, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3)),
            const SizedBox(height: MMass.s12),
            Stuhlreihe(stuehle: _stuehle, vorrat: _tafel!, mindestens: Maulwurftisch.mindestens, hoechstens: Maulwurftisch.hoechstens, onNeu: () => setState(() {})),
            const SizedBox(height: MMass.s24),
            Stufenwahl(leute: _stuehle.length, stufe: _stufe, onStufe: (n) => setState(() => _stufe = n)),
            const SizedBox(height: MMass.s16),
            Rollenliste(leute: _stuehle.length, stufe: _stufe),
            const SizedBox(height: MMass.s24),
          ],
        ),
      ),
    );
  }
}

/// Der Kopf der Startseite: das Büro bei Nacht, eine Laterne und Hügel im Parkett.
class Parkettbild extends StatelessWidget {
  const Parkettbild({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ExcludeSemantics(
      child: AlsBild(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: CustomPaint(size: Size(box.maxWidth, box.maxWidth * (box.maxWidth > 560 ? 0.4 : 0.56)), painter: const Parkettmaler()))),
    ),
  );
}
