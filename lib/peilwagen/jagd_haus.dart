import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'buehne.dart';
import 'funk.dart';
import 'jagd.dart';
import 'jagd_leitung.dart';
import 'jagd_seite.dart';
import 'leute.dart';
import 'nacht.dart';
import 'szene.dart';
import 'zuruf.dart';

/// Was jemand allein oder zu mehreren vor einem Gerät spielt.
sealed class Spielart {
  const Spielart();
}

/// Einer der zehn Füchse.
class Fallart extends Spielart {
  const Fallart(this.fall);
  final Jagdfall fall;
}

/// Man ist selbst der Fuchs. [stufe]: 0 bis 2.
class Fluchtart extends Spielart {
  const Fluchtart(this.stufe);
  final int stufe;
}

/// „Die Fuchsjagd“ (Route `/peilwagen/jagd`): die zehn Füchse, selbst der Fuchs sein, und der Weg zu mehreren.
class JagdHaus extends StatefulWidget {
  const JagdHaus({super.key, this.los = false, required this.zurueck, this.zufall});

  /// Gleich zum nächsten Fuchs.
  final bool los;
  final String zurueck;

  /// Für Proben.
  final math.Random? zufall;

  static String kennung(int nr) => 'jagd.${Peilbuch.datei(nr)}';

  @override
  State<JagdHaus> createState() => _JagdHausState();
}

enum _Teil { vor, spiel, nach, ende }

class _JagdHausState extends State<JagdHaus> with Inhaltholer<JagdHaus> {
  Peilbuch? _buch;
  Kapitelstimme _stimme = Kapitelstimme.stumm('peilwagen');
  Spielart? _art;
  _Teil _teil = _Teil.vor;
  Jagdleitung? _tisch;
  late List<Satz> _nachricht;
  late Sender _sender;
  int _spiele = 0;
  final FocusNode _haupt = FocusNode(debugLabel: 'haupt');

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  @override
  void dispose() {
    _tisch?.dispose();
    _stimme.dispose();
    _haupt.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    final (b, s, _) = await (Peilbuch.laden(), Kapitelstimme.laden('peilwagen'), Funkzeiten.laden()).wait;
    if (!mounted) return s.dispose();
    setState(() {
      _buch = b;
      _stimme = s;
    });
    if (widget.los) _oeffne(Fallart(_naechster(context.read<MetaStore>().peilungen) ?? b.jagden.first));
  }

  Jagdfall? _naechster(Map<String, int> da) => _buch!.jagden.where((j) => !da.containsKey(JagdHaus.kennung(j.nr))).firstOrNull;

  void _heim() {
    _merke();
    setState(() {
      _art = null;
      _tisch?.dispose();
      _tisch = null;
    });
  }

  int _fallNr = 1, _gemerkt = 0;

  /// Eine Jagd dauert eine Viertelstunde: Wer mittendrin geht, jagt beim nächsten Mal an derselben Stelle weiter.
  void _merke() {
    final t = _tisch, a = _art;
    if (t == null || a == null || _teil != _Teil.spiel || t.jagd.vorbei || t.jagd.runde < 2) return;
    context.read<MetaStore>().merkeJagd({'fall': _fallNr, if (a is Fluchtart) 'stufe': a.stufe, ...t.stand()});
  }

  /// Nach jeder Runde, falls jemand die App einfach zumacht.
  void _rundeUm() {
    final j = _tisch?.jagd;
    if (j == null || j.runde == _gemerkt) return;
    _gemerkt = j.runde;
    _merke();
  }

  void _weiter(Map<String, Object?> stand) => _oeffne(switch (stand['stufe']) { final int s => Fluchtart(s), _ => Fallart(_buch!.jagden[(stand['fall'] as int) - 1]) }, stand);

  void _oeffne(Spielart a, [Map<String, Object?>? stand]) {
    final b = _buch!, z = widget.zufall ?? math.Random(), l = L.of(context);
    final (fall, wagen) = switch (a) {
      Fallart(:final fall) => (fall, fall.wagen),
      Fluchtart(:final stufe) => (b.jagden[stand == null ? z.nextInt(b.jagden.length - 1) : (stand['fall'] as int) - 1], stufe == 2 ? 3 : 2),
    };
    final teile = Jagdfall.teile(wagen), flucht = a is Fluchtart;
    final jagd = stand != null ? Jagd.aus(b.stadt, (stand['jagd'] as Map).cast()) : Jagd.neu(b.stadt, wagen, z, teile: teile, vorrat: flucht ? null : {for (final k in Kniff.values) k: fall.kniffe[k.index]});
    final alt = _tisch;
    _fallNr = fall.nr;
    _gemerkt = jagd.runde;
    setState(() {
      _art = a;
      _spiele++;
      _nachricht = Jagdfall.stuecke(fall.nachricht, teile);
      _sender = fall.sender;
      _tisch = Jagdleitung(
        jagd,
        fahrer: [for (var i = 0; i < wagen; i++) (id: flucht ? null : 'ich', name: l.jagd_wagen(i + 1))],
        fuchs: (id: flucht ? 'ich' : null, name: flucht ? l.jagd_fuchs : b.stimmen[fall.wer]!.name.text),
        ich: const {'ich'},
        kopf: Fuchskopf(mut: fall.mut, schlau: fall.schlau),
        fehler: switch (a) { Fluchtart(stufe: 0) => 0.5, Fluchtart(stufe: 1) => 0.12, _ => 0.05 },
        zufall: z,
        ahnung: (stand?['wo'] as Map?)?.map((e, v) => MapEntry(e as String, (v as num).toDouble())),
      )..addListener(_rundeUm);
      _teil = stand != null || flucht || context.read<MetaStore>().peilungen.containsKey(JagdHaus.kennung(fall.nr)) ? _Teil.spiel : _Teil.vor;
    });
    // Erst wenn die Seite den neuen Tisch hat, geht der alte.
    WidgetsBinding.instance.addPostFrameCallback((_) => alt?.dispose());
  }

  /// Drei Sterne, wenn man ihn früh hat; einer, wenn er entwischt, damit es weitergeht.
  static int sterne(Jagd j) => j.ausgang == Ausgang.entwischt ? 1 : (j.gesendet * 2 <= j.teile ? 3 : 2);

  void _vorbei() {
    final j = _tisch!.jagd, meta = context.read<MetaStore>()..merkeJagd(null);
    switch (_art!) {
      case Fallart(:final fall):
        meta.merkePeilung(JagdHaus.kennung(fall.nr), sterne(j), null);
        setState(() => _teil = _Teil.nach);
      case Fluchtart():
        if (j.ausgang == Ausgang.entwischt) meta.zaehleFlucht();
        setState(() => _teil = _Teil.ende);
        _haupttaste();
    }
  }

  void _haupttaste() => WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? waehleKnopf(_haupt) : null);

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => _art == null ? context.go(widget.zurueck) : _heim(),
    child: AkteThema(akte: 'peilwagen', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final b = _buch, l = L.of(context), t = _tisch;
    if (b == null) return wartebild(() => context.go(widget.zurueck));
    final a = _art;
    if (a == null || t == null) return _uebersicht(context, b);
    final fall = a is Fallart ? a.fall : null;
    Widget szene(List<Rede> r, String? weiter, VoidCallback danach, {bool titel = false}) => Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: Stack(
        children: [
          Positioned.fill(
            child: PeilSzene(key: ValueKey(r), reden: r, stimmen: b.stimmen, stimme: _stimme, ort: Schauplatz.wagen, titel: titel ? fall!.name.text : null, unter: fall!.datum.text, weiter: weiter, onFertig: danach),
          ),
          Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 10, child: ZuKnopf(onZu: _heim)),
        ],
      ),
    );
    switch (_teil) {
      case _Teil.vor:
        return szene(fall!.szene('vor'), l.jagd_los, () => setState(() => _teil = _Teil.spiel), titel: true);
      case _Teil.nach:
        return szene(fall!.szene(t.jagd.ausgang!.name), null, () {
          setState(() => _teil = _Teil.ende);
          _haupttaste();
        });
      case _Teil.ende:
        final nochmal = MKnopf(key: const ValueKey('jagd-nochmal'), text: fall == null ? l.jagd_wieder : l.jagd_nochmal, icon: Icons.replay_rounded, art: fall == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => _oeffne(a));
        return Jagdblatt(
          jagd: t.jagd,
          titel: fall == null ? l.jagd_fliehen : l.jagd_nr(fall.nr),
          name: fall?.name.text ?? (t.jagd.ausgang == Ausgang.erwischt ? l.jagd_erwischt : l.jagd_entwischt),
          nachricht: _nachricht,
          sterne: fall == null ? null : sterne(t.jagd),
          gesicht: fall?.wer,
          knoepfe: [
            if (fall != null && fall.nr < b.jagden.length)
              Knopfplatz(_haupt, MKnopf(key: const ValueKey('jagd-naechste'), text: l.jagd_naechste, icon: Icons.chevron_right_rounded, onPressed: () => _oeffne(Fallart(b.jagden[fall.nr])))),
            if (fall != null && fall.nr < b.jagden.length) nochmal else Knopfplatz(_haupt, nochmal),
            MKnopf(key: const ValueKey('jagd-heim'), text: l.peil_heim, art: MKnopfArt.leise, onPressed: _heim),
          ],
        );
      case _Teil.spiel:
        return JagdSeite(
          key: ValueKey('jagd $_spiele'),
          buch: b,
          tisch: t,
          sender: _sender,
          nachricht: _nachricht,
          stimme: _stimme,
          titel: fall?.name.text ?? l.jagd_fliehen,
          rufe: fall?.szene('ruf') ?? const [],
          lernen: fall == null ? context.read<MetaStore>().fluchten == 0 : fall.nr == 1,
          onEnde: _vorbei,
          onZu: _heim,
        );
    }
  }

  Widget _uebersicht(BuildContext context, Peilbuch b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), meta = context.watch<MetaStore>(), da = meta.peilungen;
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), naechster = _naechster(da), offen = meta.offeneJagd, geschafft = b.jagden.where((j) => da.containsKey(JagdHaus.kennung(j.nr))).length;
    Widget karte(String titel, String text, List<Widget> unten) => MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 18 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1))),
            const SizedBox(height: 3),
            Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.28)),
            const SizedBox(height: 11),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: unten),
          ],
        ),
      ),
    );
    Widget stand(String wort) => Text(wort, style: s.marke.copyWith(fontSize: breit ? 17 : 15, color: f.akzentHell));
    final fliehen = karte(l.jagd_fliehen, l.jagd_fliehen_text, [
      for (final (i, wort) in [l.jagd_leicht, l.jagd_mittel, l.jagd_schwer].indexed) MKnopf(key: ValueKey('fliehen-$i'), text: wort, art: MKnopfArt.zweit, onPressed: () => _oeffne(Fluchtart(i))),
      if (meta.fluchten > 0) stand(l.jagd_flucht_stand(meta.fluchten)),
    ]);
    final runde = karte(l.jagd_runde, l.jagd_runde_text, [
      MKnopf(key: const ValueKey('jagd-runde'), text: l.gemeinsam_oeffnen, icon: Icons.group_add_rounded, art: MKnopfArt.zweit, onPressed: () => context.go(Routes.jagdrundeTreffen)),
    ]);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          key: const PageStorageKey('fuchsjagd'),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 8), breit ? 48 : 14, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(header: true, child: Text(l.jagd_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
                              const SizedBox(height: 4),
                              Text(l.jagd_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
                              const SizedBox(height: 10),
                              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: Text(l.jagd_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 14,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (offen != null)
                                    MKnopf(
                                      key: const ValueKey('jagd-weiter'),
                                      text: l.jagd_weiter(offen['stufe'] != null ? l.jagd_fliehen : b.jagden[(offen['fall'] as int) - 1].name.text, (offen['jagd'] as Map)['r'] as int),
                                      icon: Icons.play_arrow_rounded,
                                      onPressed: () => _weiter(offen),
                                    ),
                                  MKnopf(key: const ValueKey('jagd-beginnen'), text: l.jagd_jagen, icon: offen != null ? null : Icons.play_arrow_rounded, art: offen != null ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: () => _oeffne(Fallart(naechster ?? b.jagden.first))),
                                  if (geschafft > 0) stand(l.jagd_stand(geschafft)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (breit) ExcludeSemantics(child: Image.asset('assets/plakate/fuchsjagd.webp', height: 270, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                        ZuKnopf(onZu: () => context.go(widget.zurueck)),
                      ],
                    ),
                    SizedBox(height: breit ? 26 : 18),
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: fliehen), const SizedBox(width: 28), Expanded(child: runde)]))
                    else ...[fliehen, const SizedBox(height: 12), runde],
                    SizedBox(height: breit ? 28 : 18),
                    LayoutBuilder(
                      builder: (context, box) {
                        final spalten = box.maxWidth >= 1200 ? 3 : (box.maxWidth >= 760 ? 2 : 1), w = (box.maxWidth - (spalten - 1) * 20) / spalten;
                        return Wrap(
                          spacing: 20,
                          runSpacing: breit ? 20 : 12,
                          children: [
                            for (final j in b.jagden)
                              SizedBox(
                                width: w,
                                child: _Fuchskarte(
                                  fall: j,
                                  sterne: da[JagdHaus.kennung(j.nr)],
                                  offen: j.nr == 1 || da.containsKey(JagdHaus.kennung(j.nr - 1)) || da.containsKey(JagdHaus.kennung(j.nr)),
                                  dran: naechster == j,
                                  breit: breit,
                                  onTap: () => _oeffne(Fallart(j)),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Fuchs auf der Übersicht.
class _Fuchskarte extends StatelessWidget {
  const _Fuchskarte({required this.fall, required this.sterne, required this.offen, required this.dran, required this.breit, required this.onTap});
  final Jagdfall fall;
  final int? sterne;
  final bool offen, dran, breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    // Wer der letzte Fuchs ist, weiß vorher niemand.
    final gesicht = offen && (fall.nr < 10 || sterne != null);
    return MTafelGrund(
      gewaehlt: dran,
      child: InkWell(
        key: ValueKey('fuchs-${fall.nr}'),
        borderRadius: BorderRadius.circular(MMass.r14),
        onTap: offen ? onTap : null,
        child: Padding(
          padding: EdgeInsets.all(breit ? 16 : 11),
          child: Row(
            children: [
              ExcludeSemantics(
                child: gesicht
                    ? Portrait(look: aussehen(fall.wer), size: breit ? 84 : 64, circle: true)
                    : SizedBox.square(dimension: breit ? 84 : 64, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: f.linie), child: Icon(offen ? Icons.question_mark_rounded : Icons.lock_outline_rounded, color: f.papierLeise, size: 32))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offen ? fall.datum.text : l.jagd_nr(fall.nr), style: s.marke.copyWith(fontSize: breit ? 16 : 14, color: f.akzentHell)),
                    Text(offen ? fall.name.text : l.jagd_zu(fall.nr - 1), style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.12, color: offen ? null : f.papierLeise)),
                    if (offen) Text(fall.unter.text, style: s.text.copyWith(fontSize: breit ? 17 : 15.5, height: 1.25)),
                    if (sterne case final n?) Padding(padding: const EdgeInsets.only(top: 5), child: Sterne(math.min(3, n), groesse: breit ? 24 : 21)),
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

/// Das Blatt nach der Jagd: wie es ausging, und die ganze Nachricht.
class Jagdblatt extends StatelessWidget {
  const Jagdblatt({super.key, required this.jagd, required this.titel, required this.name, required this.nachricht, this.sterne, this.gesicht, this.dazu, required this.knoepfe});
  final Jagd jagd;
  final String titel, name;
  final List<Satz> nachricht;
  final int? sterne;
  final String? gesicht;

  /// Zu mehreren: der Punktestand.
  final Widget? dazu;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), hat = jagd.ausgang == Ausgang.erwischt;
    final farbe = hat ? const Color(0xFF2F6A4C) : const Color(0xFFA62A1E);
    var knapp = 0;
    for (final s in jagd.spur.skip(1)) {
      if (s.wagen.any((w) => jagd.schritte(w, s.fuchs) == 1)) knapp++;
    }
    final zeilen = [
      (l.jagd_e_runden, '${jagd.spur.length - 1}'),
      (l.jagd_e_gesagt, l.jagd_e_von(jagd.teile, jagd.gesendet)),
      (l.jagd_e_knapp, '$knapp'),
    ];
    final gesagt = jagd.gesendet.clamp(0, nachricht.length);
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: BuehnenMaler(Schauplatz.wagen)),
          const ColoredBox(color: Color(0xB3070C0F)),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, rand.top + 16, 16, rand.bottom + 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MBlatt(
                      echt: true,
                      klammer: true,
                      padding: EdgeInsets.all(breit ? 30 : 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(titel, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 18 : 14)),
                                    Semantics(header: true, child: Text(name, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 42 : 29, height: 1.05))),
                                    if (sterne case final n?) Padding(padding: const EdgeInsets.only(top: 8), child: Semantics(label: l.peil_sterne(n), child: Sterne(n, groesse: breit ? 46 : 38))),
                                  ],
                                ),
                              ),
                              if (gesicht case final g? when hatGesicht(g)) Container(color: const Color(0xFF8E9A92), child: Portrait(look: aussehen(g), size: breit ? 120 : 84, background: false)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(l.jagd_nachricht, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 14)),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: [for (final x in nachricht.take(gesagt)) x.text].join(' ')),
                                if (gesagt < nachricht.length) TextSpan(text: ' ${[for (final x in nachricht.skip(gesagt)) x.text].join(' ')}', style: const TextStyle(color: Color(0x80463420))),
                              ],
                            ),
                            style: MDruckSchrift.text.copyWith(fontSize: breit ? 24 : 18.5, height: 1.3),
                          ),
                          const SizedBox(height: 12),
                          for (final (a, b) in zeilen)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(children: [Expanded(child: Text(a, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17))), Text(b, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 18))]),
                            ),
                          ?dazu,
                          Align(
                            alignment: Alignment.centerRight,
                            child: Transform.rotate(
                              angle: -0.07,
                              child: Container(
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(border: Border.all(color: farbe, width: 3), borderRadius: BorderRadius.circular(5)),
                                child: Text((hat ? l.jagd_erwischt : l.jagd_entwischt).toUpperCase(), style: MDruckSchrift.titel.copyWith(color: farbe, fontSize: breit ? 28 : 21, height: 1, letterSpacing: 1.5)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.center, children: knoepfe),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
