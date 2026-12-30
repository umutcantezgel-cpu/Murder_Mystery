import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../geraet/wach_bleiben.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stammrunde/melden.dart' show meldeHeutige;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'fahrt.dart';
import 'gesicht.dart';
import 'lauf.dart';
import 'stand.dart';
import 'tischrunde.dart';
import 'vorrat.dart';
import 'zugbild.dart';

/// „Der Augenzeuge“ (Route `/augenzeuge`): Ein Zug fährt vorbei, danach erinnert man sich an die Gesichter darin.
/// Allein mit drei Zügen und dem Zug des Tages, an einem Gerät reihum oder jeder am eigenen (`gemeinsam/`).
class AugenzeugeSeite extends StatefulWidget {
  const AugenzeugeSeite({super.key, required this.zurueck, this.heute = false, this.saat, this.vorrat});
  final String zurueck;

  /// Gleich zum Zug des Tages.
  final bool heute;

  /// Nur für Tests und Bilder.
  final int? saat;
  final Zeugenvorrat? vorrat;

  @override
  State<AugenzeugeSeite> createState() => AugenzeugeSeiteState();
}

class AugenzeugeSeiteState extends State<AugenzeugeSeite> with Inhaltholer<AugenzeugeSeite>, WachBleiben {
  Zeugenvorrat? _vorrat;
  Fahrt? fahrt;

  /// Der Tag, wenn gerade der Zug des Tages fährt.
  String? _tag;

  /// Zählt mit, damit jede Fahrt und jede Tischrunde von vorn anfängt.
  int _lauf = 0;
  bool _amTisch = false, _stelltAuf = false;
  int _runden = 5, _sekunden = 90;

  static String get _heute => Nachtkalender.schreibe(Nachtkalender.heute);
  Augenzeugenstand get _stand => context.read<MetaStore>().augenzeuge;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _setzeAn(v);
    } else {
      hole(() async {
        final v = await Zeugenvorrat.laden(sprache.value);
        if (mounted) setState(() => _setzeAn(v));
      });
    }
  }

  void _setzeAn(Zeugenvorrat v) {
    _vorrat = v;
    if (widget.heute && _stand.tag(_heute) == null) _fahr(Zugart.eil, tag: _heute);
  }

  void _fahr(Zugart zug, {String? tag}) {
    _tag = tag;
    fahrt = Fahrt(zug, tag != null ? Fahrt.saatVon(tag) : widget.saat ?? math.Random().nextInt(1 << 30));
    _lauf++;
  }

  void _los(Zugart zug, {String? tag}) {
    Klang.instanz.spiele('eigen_pfiff', laut: 0.6);
    setState(() => _fahr(zug, tag: tag));
  }

  void _raeumeAb() => setState(() {
    fahrt = null;
    _tag = null;
    _amTisch = _stelltAuf = false;
  });

  bool _fertig = false;

  Future<void> _zurueck() async {
    if (fahrt == null && !_amTisch) return _stelltAuf ? setState(() => _stelltAuf = false) : context.go(widget.zurueck);
    final f = fahrt;
    // Vor der ersten Antwort geht nichts verloren, dann fragt auch niemand nach.
    if (f != null ? !f.fertig && f.punkte.isNotEmpty : !_fertig) {
      final l = L.of(context);
      final ja = await frageKarteikarte(
        context,
        titel: f != null ? l.zeuge_weg : l.alibi_abbruch,
        text: f != null ? l.zeuge_weg_text : l.alibi_abbruch_text,
        ja: f != null ? l.zeuge_weg_ja : l.alibi_abbruch_ja,
        nein: f != null ? l.zeuge_weg_nein : l.alibi_abbruch_nein,
        gefaehrlich: true,
      );
      if (!ja || !mounted) return;
    }
    _raeumeAb();
  }

  void _gefahren() {
    final f = fahrt!, tag = _tag;
    tag == null ? _stand.merkeFahrt(f.zug, f.summe) : _stand.merkeTag(tag, f.summe);
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => unawaited(_zurueck()),
    child: AkteThema(akte: 'augenzeuge', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final v = _vorrat, l = L.of(context);
    if (v == null) return wartebild(() => unawaited(_zurueck()));
    if (fahrt case final f?) {
      return Lauf(
        key: ValueKey(_lauf),
        fahrt: f,
        vorrat: v,
        name: _tag != null ? l.zeuge_tag : zugname(l, f.zug),
        onZu: () => unawaited(_zurueck()),
        onFertig: _gefahren,
        schlussknoepfe: (context) => [
          if (_tag == null)
            MKnopf(key: const ValueKey('zeuge-nochmal'), text: l.zeuge_nochmal, icon: Icons.replay_rounded, onPressed: () => _los(f.zug))
          else
            Builder(builder: (knopf) => MKnopf(key: const ValueKey('zeuge-teilen'), text: l.zeuge_teilen, icon: Icons.ios_share_rounded, onPressed: () => unawaited(gibWeiter(knopf, '${teiltext(l, f)}\n${spielAdresse('/augenzeuge?tag=heute')}')))),
          MKnopf(key: const ValueKey('zeuge-fahrplan'), text: l.zeuge_fahrplan, art: MKnopfArt.zweit, icon: Icons.departure_board_rounded, onPressed: _raeumeAb),
        ],
      );
    }
    if (_amTisch) {
      return Tischrunde(
        key: ValueKey(_lauf),
        vorrat: v,
        runden: _runden,
        sekunden: _sekunden,
        saat: widget.saat,
        gehabt: _stand.gehabt,
        onGehabt: (g) => _stand.merkeGehabt(g),
        onFertig: (sterne) {
          _fertig = true;
          meldeHeutige(context.read<MetaStore>(), spiel: 'augenzeuge', geschafft: sterne > 0);
          Klang.instanz.spiele('erfolg', laut: 0.8);
          _stand.merkeSpiel();
        },
        onZu: () => unawaited(_zurueck()),
        onNochmal: _setztEuch,
      );
    }
    return _stelltAuf ? _aufstellung(context) : _fahrplan(context, v);
  }

  void _setztEuch() => setState(() {
    _amTisch = true;
    _fertig = false;
    _lauf++;
  });

  Widget _fahrplan(BuildContext context, Zeugenvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().augenzeuge, heute = stand.tag(_heute), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    return Tischseite(
      key: const ValueKey('zeuge-fahrplan-seite'),
      titel: l.zeuge_titel,
      text: l.zeuge_unter,
      onZu: () => unawaited(_zurueck()),
      knoepfe: [
        heute == null
            ? MKnopf(key: const ValueKey('zeuge-tag'), text: l.zeuge_tag, icon: Icons.today_rounded, gross: true, onPressed: () => _los(Zugart.eil, tag: _heute))
            : MKnopf(key: const ValueKey('zeuge-gleich'), text: l.zeuge_nochmal, icon: Icons.train_rounded, gross: true, onPressed: () => _los(Zugart.eil)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: breit ? 250 : 176, child: const Abteile()),
          const SizedBox(height: MMass.s20),
          Text(l.zeuge_allein, style: ueber),
          const SizedBox(height: MMass.s8),
          Fahrplanzeile(
            key: const ValueKey('zeuge-zeile-tag'),
            zeichen: Icons.today_rounded,
            titel: l.zeuge_tag,
            text: heute == null ? l.zeuge_tag_text : l.zeuge_tag_punkte(heute, Fahrt.hoechstens),
            sterne: heute == null ? 0 : Fahrt.sterneFuer(heute),
            onTap: heute == null ? () => _los(Zugart.eil, tag: _heute) : null,
          ),
          for (final z in Zugart.values)
            Fahrplanzeile(
              key: ValueKey('zeuge-zeile-${z.name}'),
              zeichen: switch (z) { Zugart.bummel => Icons.tram_rounded, Zugart.eil => Icons.train_rounded, Zugart.nacht => Icons.bolt_rounded },
              titel: zugname(l, z),
              text: switch (stand.beste(z)) { final n? => l.zeuge_beste(n, Fahrt.hoechstens), _ => switch (z) { Zugart.bummel => l.zeuge_bummel_text, Zugart.eil => l.zeuge_eil_text, Zugart.nacht => l.zeuge_nacht_text } },
              sterne: Fahrt.sterneFuer(stand.beste(z) ?? 0),
              onTap: () => _los(z),
            ),
          const SizedBox(height: MMass.s20),
          Text(l.zeuge_zusammen, style: ueber),
          const SizedBox(height: MMass.s8),
          Fahrplanzeile(key: const ValueKey('zeuge-zeile-tisch'), zeichen: Icons.groups_rounded, titel: l.zeuge_tisch, text: l.zeuge_tisch_text, onTap: () => setState(() => _stelltAuf = true)),
          Fahrplanzeile(key: const ValueKey('zeuge-zeile-jeder'), zeichen: Icons.phonelink_ring_rounded, titel: l.alibi_jeder, text: l.zeuge_jeder_text, onTap: () => context.go(Routes.zeugenrundeTreffen)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Tischseite(
      key: const ValueKey('zeuge-aufstellung'),
      marke: l.zeuge_titel,
      titel: l.zeuge_tisch,
      text: l.zeuge_reihum,
      onZu: () => unawaited(_zurueck()),
      knoepfe: [MKnopf(key: const ValueKey('zeuge-tisch-los'), text: l.zeuge_t_los, icon: Icons.train_rounded, gross: true, onPressed: _setztEuch)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Schritte([l.zeuge_wie_1, l.zeuge_wie_2, l.zeuge_wie_3]),
          const SizedBox(height: MMass.s16),
          Zeugenwahl(runden: _runden, sekunden: _sekunden, ueber: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), onRunden: (n) => setState(() => _runden = n), onSekunden: (n) => setState(() => _sekunden = n)),
        ],
      ),
    );
  }
}

/// Was jemand verschickt: Punkte und je Vorbeifahrt ein Feld, aber kein Wort über die Gesichter.
String teiltext(L l, Fahrt f) => l.zeuge_teilen_text(f.summe, Fahrt.hoechstens, [
  for (final (i, p) in f.punkte.indexed) p == f.fahrten[i].hoechstens ? '🟩' : (p * 2 >= f.fahrten[i].hoechstens ? '🟨' : '⬛'),
].join());

/// Wie viele Runden und wie lange gebaut wird.
class Zeugenwahl extends StatelessWidget {
  const Zeugenwahl({super.key, required this.runden, required this.sekunden, required this.ueber, required this.onRunden, required this.onSekunden, this.rundenzahlen = zeugenRunden, this.titel, this.rundenname});
  final int runden, sekunden;
  final TextStyle ueber;
  final List<int> rundenzahlen;

  /// Über den Rundenzahlen, sonst „Runden“, und wie jede heißt, sonst nur die Zahl.
  final String? titel;
  final String Function(int)? rundenname;
  final ValueChanged<int> onRunden, onSekunden;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget reihe(String art, List<int> werte, int wert, String Function(int) name, ValueChanged<int> onWert) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final n in werte)
          Semantics(selected: n == wert, child: MKnopf(key: ValueKey('zeuge-$art-$n'), text: name(n), art: n == wert ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => onWert(n))),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titel ?? l.kab_turnier_runden, style: ueber),
        const SizedBox(height: MMass.s8),
        reihe('runden', rundenzahlen, runden, rundenname ?? (n) => '$n', onRunden),
        const SizedBox(height: MMass.s20),
        Text(l.zeuge_zeit, style: ueber),
        const SizedBox(height: MMass.s8),
        reihe('zeit', zeugenZeiten, sekunden, l.zeuge_sekunden, onSekunden),
        const SizedBox(height: MMass.s24),
      ],
    );
  }
}

/// Drei Abteile des Zuges als Schmuck über dem Fahrplan. Die Leute darin kommen in keinem Spiel vor.
class Abteile extends StatelessWidget {
  const Abteile({super.key});

  static const _leute = [
    Gesicht(weiblich: false, haut: 1, teile: [0, 1, 1, 1, 1, 6, 2, 0]),
    Gesicht(weiblich: true, haut: 3, teile: [2, 0, 6, 0, 2, 3, 0, 0]),
    Gesicht(weiblich: false, haut: 4, teile: [0, 0, 8, 0, 2, 5, 3, 4]),
    Gesicht(weiblich: true, haut: 0, teile: [4, 2, 5, 1, 0, 2, 6, 2]),
    Gesicht(weiblich: false, haut: 2, teile: [3, 3, 4, 0, 0, 1, 7, 0]),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final h = box.maxHeight, w = h * 0.8, n = math.min(_leute.length, (box.maxWidth / w).ceil());
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AlsBild(
            child: ColoredBox(
              color: const Color(0xFF0B1024),
              child: OverflowBox(
                maxWidth: double.infinity,
                child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < n; i++) SizedBox(width: w, height: h, child: Zugfenster(_leute[i], nummer: i + 1))]),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Eine Zeile auf der Abfahrtstafel.
class Fahrplanzeile extends StatelessWidget {
  const Fahrplanzeile({super.key, required this.zeichen, required this.titel, required this.text, this.sterne = 0, required this.onTap});
  final IconData zeichen;
  final String titel, text;
  final int sterne;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), stil = MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.25);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: onTap != null,
        label: '$titel. $text',
        excludeSemantics: true,
        onTap: onTap,
        child: MTipp(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
            child: Row(
              children: [
                Icon(zeichen, size: 32, color: f.akzent),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(titel, style: stil.copyWith(fontWeight: FontWeight.w700, fontSize: stil.fontSize! + 2)), Text(text, style: stil)],
                  ),
                ),
                const SizedBox(width: 10),
                if (sterne > 0) Sterne(sterne, groesse: breit ? 26 : 20) else if (onTap != null) Icon(Icons.chevron_right_rounded, size: 28, color: f.akzentHell),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
