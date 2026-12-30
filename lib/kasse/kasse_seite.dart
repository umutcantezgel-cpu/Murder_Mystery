import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/wartebild.dart';
import '../app/router.dart';
import '../bunterabend/ansagerin.dart';
import '../bunterabend/vorhang/staffel.dart' show lookAusDemTheater;
import '../detektei/filmplakat.dart' show Filmtitel;
import '../detektei/programm.dart';
import '../detektei/schreibtisch.dart' show GanzeWorte;
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../geraet/fernseher.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/pfade.dart';
import '../ui/widgets/portrait.dart';
import 'angebot.dart';
import 'dose.dart';
import 'karte.dart';
import 'zeichnung.dart';

/// „Die Abendkasse“ (Route `/kasse`): Wer nicht weiß, was heute gespielt wird, sagt Kassandra Knips, wie viele da sind, wie
/// lange es dauern darf und wonach allen ist. Sie legt drei Karten hin, und eine davon reißt man ab.
class KasseSeite extends StatefulWidget {
  const KasseSeite({super.key, required this.zurueck, this.saat});
  final String zurueck;

  /// Nur für Tests und Bilder.
  final int? saat;

  @override
  State<KasseSeite> createState() => KasseSeiteState();
}

class KasseSeiteState extends State<KasseSeite> {
  late Future<Programm> _programm = Programm.laden();
  late Wunsch wunsch = Wunsch.ausText(context.read<MetaStore>().kasse);
  late int _saat = widget.saat ?? math.Random().nextInt(1 << 30);
  final _gesehen = <String>{};
  int _wurf = 0;
  String? _reisst;

  /// Worüber Kassandra Knips gerade etwas sagt.
  String Function(L)? _spruch;

  /// Ihre Stimme kommt aus demselben Band wie der bunte Abend.
  final _stimme = Ansagerin();

  void _sage(String Function(L) spruch) {
    _spruch = spruch;
    _stimme.sprecht([(wer: 'kassandra', text: spruch(L.of(context)))], warte: const Duration(milliseconds: 250));
  }

  /// Wer schon einmal hier war, wird wiedererkannt.
  late final _bekannt = context.read<MetaStore>().abrisse.isNotEmpty;

  @override
  void dispose() {
    _stimme.dispose();
    super.dispose();
  }

  void _will(Wunsch neu, String Function(L) spruch) {
    if (neu == wunsch) return;
    Klang.instanz.spiele('knopf', laut: 0.6);
    Klang.instanz.spiele('blatt', laut: 0.5, nach: const Duration(milliseconds: 90));
    context.read<MetaStore>().merkeKasse(neu.alsText);
    setState(() {
      wunsch = neu;
      _sage(spruch);
      _gesehen.clear();
      _wurf++;
    });
  }

  void _leute(int n) => _will(
    wunsch.mit(leute: n),
    (l) => switch (n) {
      1 => l.kasse_spruch_allein,
      2 => l.kasse_spruch_zwei,
      3 => l.kasse_spruch_drei,
      4 || 5 => l.kasse_spruch_vier,
      6 || 7 => l.kasse_spruch_sechs,
      8 => l.kasse_spruch_acht,
      _ => l.kasse_spruch_viele,
    },
  );

  void _zeit(Zeit z) => _will(wunsch.mit(zeit: z), (l) => switch (z) { Zeit.kurz => l.kasse_spruch_kurz, Zeit.stunde => l.kasse_spruch_stunde, Zeit.abend => l.kasse_spruch_abend });

  void _lust(Lust x) => _will(
    wunsch.mit(lust: x),
    (l) => switch (x) {
      Lust.egal => l.kasse_spruch_egal,
      Lust.knobeln => l.kasse_spruch_knobeln,
      Lust.erzaehlen => l.kasse_spruch_erzaehlen,
      Lust.lachen => l.kasse_spruch_lachen,
      Lust.schleichen => l.kasse_spruch_schleichen,
      Lust.lauschen => l.kasse_spruch_lauschen,
    },
  );

  void _jeder(bool an) => _will(wunsch.mit(jeder: an), (l) => an ? l.kasse_spruch_jeder : l.kasse_spruch_eins);

  /// Neue Karten zum selben Wunsch. Sind alle durch, fängt es von vorn an.
  void _andere(List<Angebot> liegen) {
    Klang.instanz.spiele('tisch_glocke', laut: 0.5, varianten: 2);
    Klang.instanz.spiele('blatt', laut: 0.6, nach: const Duration(milliseconds: 160));
    setState(() {
      _gesehen.addAll([for (final a in liegen) a.id]);
      _saat++;
      _wurf++;
      final gerade = _wurf.isEven;
      _sage((l) => gerade ? l.kasse_spruch_neu1 : l.kasse_spruch_neu2);
    });
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => context.go(widget.zurueck),
    child: AkteThema(
      akte: 'bunterabend',
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: MFarben.von(context).grund,
          body: FutureBuilder<Programm>(
            initialData: Programm.da,
            future: _programm,
            builder: (context, snap) => snap.hasData
                ? _seite(context, snap.data!)
                : Wartebild(
                    onZurueck: () => context.go(widget.zurueck),
                    nochmal: snap.hasError && snap.connectionState == ConnectionState.done
                        ? () => setState(() {
                            _programm = Programm.laden();
                          })
                        : null,
                  ),
          ),
        ),
      ),
    ),
  );

  List<Angebot> _lege(Programm p, MetaStore meta) {
    final akten = {for (final a in p.akten) a.id: a.maxRollen ?? 8}, alle = Kassenbuch.alle(akten);
    bool neu(String film) => switch (film) { 'haelfte' => false, _ when akten.containsKey(film) => (meta.akten[film]?.gespielt ?? 0) == 0, _ => film != meta.zuletztGespielt };
    List<Angebot> karten() => Kassenbuch.lege(wunsch, alle, saat: _saat + wunsch.hashCode, gesehen: _gesehen, neu: neu, akten: akten.keys.toSet());
    final jetzt = karten();
    if (jetzt.length >= 3 || _gesehen.isEmpty) return jetzt;
    _gesehen.clear();
    return karten();
  }

  Widget _seite(BuildContext context, Programm p) {
    final l = L.of(context), meta = context.read<MetaStore>(), g = MediaQuery.sizeOf(context);
    final filme = {for (final (_, reihe) in p.gruppen(context, l, meta)) for (final f in reihe) f.id: f};
    final karten = [for (final a in _lege(p, meta)) if (filme.containsKey(a.film)) a];
    final breit = g.width >= 1000 && g.height >= 560;
    final spruch = _spruch?.call(l) ?? (_bekannt ? l.kasse_spruch_wieder : l.kasse_spruch_hallo);
    final zu = Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: () => context.go(widget.zurueck)));

    Kartendruck druck(Angebot a, {int? leute}) => kartendruck(l, a, filme[a.film]!, wunsch, leute: leute);

    void hinein(Angebot a, int leute) {
      final f = filme[a.film]!;
      meta
        ..merkeGespielt(a.film)
        ..merkeAbriss(Abriss(karte: a.id, leute: leute, tag: DateTime.now()).alsText, hoechstens: Abriss.hoechstens);
      a.weg == null ? f.spielen() : context.go(a.zu(leute)!);
    }

    Widget karte(int i, double hoehe) {
      final a = karten[i];
      return _AusDemSchlitz(
        key: ValueKey('wurf-$_wurf-$i-${a.id}'),
        nach: i,
        child: Einlasskarte(
          key: ValueKey('karte-$i'),
          hoehe: hoehe,
          druck: druck(a),
          gesperrt: _reisst != null && _reisst != a.id,
          onEinlass: () {
            _reisst = a.id;
            hinein(a, wunsch.leute);
          },
        ),
      );
    }

    final handel = {for (final a in Kassenbuch.alle({for (final a in p.akten) a.id: a.maxRollen ?? 8})) if (filme.containsKey(a.film)) a.id: a};
    final dose = <Dosenkarte>[
      for (final text in meta.abrisse)
        if (Abriss.ausText(text) case final abriss?)
          if (handel[abriss.karte] case final a?) (abriss: abriss, druck: druck(a, leute: abriss.leute), nochmal: () => hinein(a, abriss.leute)),
    ];
    final andere = Wrap(
      spacing: 10,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        if (dose.isNotEmpty) MKnopf(key: const ValueKey('kasse-dose'), text: l.kasse_dose, art: MKnopfArt.leise, icon: Icons.cookie_rounded, onPressed: () => unawaited(zeigeKeksdose(context, dose))),
        MKnopf(key: const ValueKey('kasse-andere'), text: l.kasse_andere, art: MKnopfArt.leise, icon: Icons.refresh_rounded, onPressed: () => _andere(karten)),
      ],
    );
    final fragen = _Fragen(wunsch: wunsch, breit: breit, onLeute: _leute, onZeit: _zeit, onLust: _lust, onJeder: _jeder);
    final titel = Text(l.kasse_titel, style: MRohSchrift.titel.copyWith(fontSize: breit ? 64 : 42, height: 0.95, color: MFarben.von(context).papier));

    if (!breit) {
      return MHintergrund(
        child: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(padding: const EdgeInsets.only(right: 52), child: titel),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Kassenhaus(breite: 132, hoehe: 186, stimme: _stimme),
                            const SizedBox(width: 12),
                            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 74), child: _Blase(spruch))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        fragen,
                        const SizedBox(height: 18),
                        for (var i = 0; i < karten.length; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: karte(i, 166)),
                        Center(child: andere),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            zu,
          ],
        ),
      );
    }

    final rand = (g.width * 0.03).clamp(24.0, 64.0), haus = math.min(g.width * 0.29, g.height * 0.62);
    return MHintergrund(
      child: Stack(
        children: [
          Positioned(left: rand, top: MediaQuery.paddingOf(context).top + 18, width: haus, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: titel)),
          Positioned(left: rand, bottom: 0, width: haus, height: math.min(g.height - 104, haus * 1.5), child: LayoutBuilder(builder: (_, box) => Kassenhaus(breite: box.maxWidth, hoehe: box.maxHeight, stimme: _stimme))),
          Positioned.fill(
            left: rand * 1.7 + haus,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(0, 18, rand, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight - 38, maxWidth: 1240),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(padding: const EdgeInsets.only(right: 60), child: _Blase(spruch)),
                        const SizedBox(height: 14),
                        fragen,
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              if (i > 0) const SizedBox(width: 16),
                              Expanded(child: i < karten.length ? karte(i, math.max(190, g.height * 0.3)) : const SizedBox.shrink()),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Align(alignment: Alignment.centerRight, child: andere),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          zu,
        ],
      ),
    );
  }
}

/// Was auf der Karte für [a] steht; [f] ist der Film dazu. [leute] gilt statt der Zahl im [wunsch].
Kartendruck kartendruck(L l, Angebot a, Filmtitel f, Wunsch wunsch, {int? leute}) {
  final name = a.turnier ? l.kab_turnier : a.weg == Routes.generalprobe ? l.probe_titel : a.spiel?.titel(l) ?? f.titel;
  return (
    film: a.film,
    titel: name,
    zeile: switch (a) {
      _ when a.turnier => l.kasse_turnier,
      _ when a.zusammen => l.kasse_zusammen,
      Angebot(weg: Routes.generalprobe) => l.probe_kasse,
      Angebot(film: 'bunterabend', womit: Womit.einGeraet) => l.kasse_bunt_reihum,
      Angebot(weg: Routes.grosseBuehne) => l.kasse_saal,
      Angebot(:final spiel?) when name != f.titel => spiel.unter(l),
      _ => f.zeile,
    },
    leute: leuteWort(l, leute ?? wunsch.leute),
    dauer: switch (a.dauer(wunsch)) { Zeit.kurz => l.kasse_dauer_kurz, Zeit.stunde => l.kasse_dauer_stunde, Zeit.abend => l.kasse_dauer_abend },
    womit: switch (a.womit) { Womit.allein => null, Womit.einGeraet => l.kasse_womit_eins, Womit.jeder => l.kasse_womit_jeder },
  );
}

/// „zu dritt“, „allein“, „neun und mehr“.
String leuteWort(L l, int n) => switch (n) {
  1 => l.kasse_leute_1,
  2 => l.kasse_leute_2,
  3 => l.kasse_leute_3,
  4 => l.kasse_leute_4,
  5 => l.kasse_leute_5,
  6 => l.kasse_leute_6,
  7 => l.kasse_leute_7,
  8 => l.kasse_leute_8,
  _ => l.kasse_leute_9,
};

/// Das Häuschen mit Kassandra Knips darin. Still ist es ein einziges stehendes Bild; nur solange sie redet, lebt ihr Gesicht.
class Kassenhaus extends StatelessWidget {
  const Kassenhaus({super.key, required this.breite, required this.hoehe, required this.stimme});
  final double breite, hoehe;
  final Ansagerin stimme;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: ListenableBuilder(listenable: stimme, builder: (context, _) => _haus(context, stimme.redet)));

  Widget _haus(BuildContext context, bool redet) {
    final s = Size(breite, hoehe), f = Kassenmaler.fenster(s), k = math.min(f.width * 0.9, f.height * 1.04), look = lookAusDemTheater('kassandra');
    const hinten = SizedBox.expand(child: CustomPaint(painter: Kassenmaler(vorn: false)));
    final vorn = Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: Kassenmaler(vorn: true))),
        Positioned(
          left: 0,
          right: 0,
          top: hoehe * 0.154,
          height: hoehe * 0.044,
          child: FittedBox(child: Text(L.of(context).kasse_schild, textScaler: TextScaler.noScaling, style: MRohSchrift.titel.copyWith(fontSize: 40, letterSpacing: 8, height: 1, color: const Color(0xFFFFE9B0)))),
        ),
      ],
    );
    final alles = SizedBox(
      width: breite,
      height: hoehe,
      child: Stack(
        children: [
          Positioned.fill(child: redet ? const AlsBild(child: hinten) : hinten),
          Positioned(
            left: f.center.dx - k / 2,
            top: f.bottom - k * 0.93,
            child: redet ? LebendesPortrait(look: look, size: k, spricht: true, stimmung: PortraitStimmung.freundlich) : Portrait(look: look, size: k, background: false, stimmung: PortraitStimmung.freundlich),
          ),
          Positioned.fill(child: redet ? AlsBild(child: vorn) : vorn),
        ],
      ),
    );
    return redet ? alles : AlsBild(child: alles);
  }
}

/// Was Kassandra Knips sagt.
class _Blase extends StatelessWidget {
  const _Blase(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: CustomPaint(
      painter: const _Blasenmaler(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 11, 16, 12),
        child: AnimatedSwitcher(
          duration: MBewegung.schnell(context),
          layoutBuilder: (jetzt, frueher) => Stack(alignment: Alignment.centerLeft, children: [for (final k in mVorher(jetzt, frueher)) ExcludeSemantics(child: k), ?jetzt]),
          child: SizedBox(
            key: ValueKey(text),
            width: double.infinity,
            child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 18.5, height: 1.28, color: const Color(0xFF2B1B24))),
          ),
        ),
      ),
    ),
  );
}

class _Blasenmaler extends CustomPainter {
  const _Blasenmaler();
  @override
  void paint(Canvas c, Size s) {
    final p = verschneide(
      PathOperation.union,
      Path()..addRRect(RRect.fromLTRBR(12, 0, s.width, s.height, const Radius.circular(10))),
      Path()
        ..moveTo(16, s.height * 0.38)
        ..lineTo(0, s.height * 0.62)
        ..lineTo(16, s.height * 0.72)
        ..close(),
    );
    c
      ..drawPath(p.shift(const Offset(0, 4)), Paint()..color = Colors.black.withValues(alpha: 0.3))
      ..drawPath(p, Paint()..color = const Color(0xFFF7EFDD));
  }

  @override
  bool shouldRepaint(_Blasenmaler alt) => false;
}

/// Die drei Fragen: Leute, Zeit, Laune.
class _Fragen extends StatelessWidget {
  const _Fragen({required this.wunsch, required this.breit, required this.onLeute, required this.onZeit, required this.onLust, required this.onJeder});
  final Wunsch wunsch;
  final bool breit;
  final ValueChanged<int> onLeute;
  final ValueChanged<Zeit> onZeit;
  final ValueChanged<Lust> onLust;
  final ValueChanged<bool> onJeder;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    Widget frage(String wort, Widget darunter, {Widget? daneben}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [Text(wort, style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 22, height: 1.15)), ?daneben],
        ),
        const SizedBox(height: 6),
        darunter,
      ],
    );
    Widget wahl({required Key key, required bool an, required String wort, required VoidCallback onTap, required Widget bild, bool zeigt = true}) => Semantics(
      container: true,
      button: true,
      selected: an,
      label: wort,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        key: key,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MBewegung.schnell(context),
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
          decoration: BoxDecoration(color: an ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : f.linieStark.withValues(alpha: 0.4), width: an ? 2 : 1)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bild,
              if (zeigt) ...[
                const SizedBox(height: 5),
                // Immer Platz für zwei Zeilen, damit alle Kacheln gleich hoch sind.
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(15.5) * 2.3,
                  child: Center(child: GanzeWorte(wort, zeilen: 2, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 15.5, height: 1.12, fontWeight: an ? FontWeight.w700 : FontWeight.w500, color: an ? f.papier : f.papierLeise))),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final leute = LayoutBuilder(
      builder: (context, box) {
        final weite = math.min(box.maxWidth / Wunsch.viele, 92.0), hoch = breit ? 92.0 : math.min(weite * 2.1, 84.0);
        int bei(Offset o) => (o.dx / weite).floor().clamp(0, Wunsch.viele - 1) + 1;
        return GestureDetector(
          // Mit dem Finger über die Reihe streichen, und alle stellen sich an.
          onHorizontalDragUpdate: (d) => onLeute(bei(d.localPosition)),
          child: Row(
            children: [
              for (var i = 0; i < Wunsch.viele; i++)
                Semantics(
                  container: true,
                  button: true,
                  selected: i + 1 == wunsch.leute,
                  label: leuteWort(l, i + 1),
                  excludeSemantics: true,
                  onTap: () => onLeute(i + 1),
                  child: MTipp(
                    key: ValueKey('leute-${i + 1}'),
                    onTap: () => onLeute(i + 1),
                    child: SizedBox(
                      width: weite,
                      height: hoch,
                      child: AnimatedSlide(
                        offset: i < wunsch.leute ? Offset.zero : const Offset(0, 0.05),
                        duration: MBewegung.schnell(context),
                        curve: Curves.easeOutBack,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AlsBild(rand: 4, child: CustomPaint(painter: Figurmaler(nr: i, dabei: i < wunsch.leute))),
                            if (i == Wunsch.viele - 1)
                              Align(
                                alignment: const Alignment(0.95, -0.9),
                                child: Text('+', textScaler: TextScaler.noScaling, style: MRohSchrift.titel.copyWith(fontSize: 26, height: 1, color: i < wunsch.leute ? f.akzent : f.papierLeise)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    final geraete = wunsch.leute == 1 || Fernseher.ist
        ? null
        : Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (jeder, wort) in [(false, l.kasse_womit_eins), (true, l.kasse_womit_jeder)])
                Semantics(
                  container: true,
                  button: true,
                  selected: wunsch.jeder == jeder,
                  label: wort,
                  excludeSemantics: true,
                  onTap: () => onJeder(jeder),
                  child: MTipp(
                    key: ValueKey('geraet-${jeder ? 'jeder' : 'eins'}'),
                    onTap: () => onJeder(jeder),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                      decoration: BoxDecoration(color: wunsch.jeder == jeder ? f.akzent : Colors.transparent, borderRadius: BorderRadius.circular(99), border: Border.all(color: wunsch.jeder == jeder ? f.akzent : f.linieStark, width: 1.4)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(jeder ? Icons.devices_rounded : Icons.smartphone_rounded, size: 18, color: wunsch.jeder == jeder ? f.akzentAuf : f.papierLeise),
                          const SizedBox(width: 7),
                          Flexible(child: Text(wort, style: s.text.copyWith(fontSize: 16, height: 1.1, fontWeight: FontWeight.w600, color: wunsch.jeder == jeder ? f.akzentAuf : f.papierLeise))),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );

    final zeiten = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final z in Zeit.values) ...[
          if (z.index > 0) const SizedBox(width: 8),
          Expanded(
            child: wahl(
              key: ValueKey('zeit-${z.name}'),
              an: z == wunsch.zeit,
              wort: switch (z) { Zeit.kurz => l.kasse_zeit_kurz, Zeit.stunde => l.kasse_zeit_stunde, Zeit.abend => l.kasse_zeit_abend },
              onTap: () => onZeit(z),
              bild: SizedBox(height: breit ? 62 : 56, width: breit ? 62 : 56, child: AlsBild(child: CustomPaint(painter: Uhrmaler(z, an: z == wunsch.zeit)))),
            ),
          ),
        ],
      ],
    );

    Widget lust(Lust x) => wahl(
      key: ValueKey('lust-${x.name}'),
      an: x == wunsch.lust,
      wort: switch (x) { Lust.egal => l.kasse_lust_egal, Lust.knobeln => l.kasse_lust_knobeln, Lust.erzaehlen => l.kasse_lust_erzaehlen, Lust.lachen => l.kasse_lust_lachen, Lust.schleichen => l.kasse_lust_schleichen, Lust.lauschen => l.kasse_lust_lauschen },
      onTap: () => onLust(x),
      bild: SizedBox(
        height: breit ? 62 : 56,
        width: 64,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: x == wunsch.lust ? 1 : 0),
          duration: MBewegung.normal(context),
          curve: Curves.easeOutBack,
          builder: (_, lang, kind) => CustomPaint(painter: Rollenmaler(x, lang: lang), child: kind),
          child: Align(
            alignment: const Alignment(0, 0.42),
            child: Icon(switch (x) { Lust.egal => Icons.auto_awesome_rounded, Lust.knobeln => Icons.extension_rounded, Lust.erzaehlen => Icons.menu_book_rounded, Lust.lachen => Icons.theater_comedy_rounded, Lust.schleichen => Icons.directions_walk_rounded, Lust.lauschen => Icons.hearing_rounded }, size: 20, color: const Color(0xFF2B1B24)),
          ),
        ),
      ),
    );
    final launen = LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth >= 470 ? 6 : 3;
        return Column(
          children: [
            for (var i = 0; i < Lust.values.length; i += spalten)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = i; j < i + spalten; j++) ...[
                      if (j > i) const SizedBox(width: 8),
                      Expanded(child: lust(Lust.values[j])),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );

    final wer = frage(l.kasse_wer, leute, daneben: Text(leuteWort(l, wunsch.leute), key: const ValueKey('leute-wort'), style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 22, height: 1.15, color: f.akzent)));
    if (breit) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 7, child: wer),
              if (geraete != null) Expanded(flex: 4, child: Padding(padding: const EdgeInsets.only(left: 16, bottom: 8), child: geraete)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: frage(l.kasse_zeit, zeiten)),
              const SizedBox(width: 28),
              Expanded(flex: 7, child: frage(l.kasse_lust, launen)),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        wer,
        if (geraete != null) Padding(padding: const EdgeInsets.only(top: 10), child: geraete),
        const SizedBox(height: 16),
        frage(l.kasse_zeit, zeiten),
        const SizedBox(height: 16),
        frage(l.kasse_lust, launen),
      ],
    );
  }
}

/// Eine Karte kommt aus dem Schlitz geschoben, eine nach der anderen.
class _AusDemSchlitz extends StatefulWidget {
  const _AusDemSchlitz({super.key, required this.nach, required this.child});
  final int nach;
  final Widget child;

  @override
  State<_AusDemSchlitz> createState() => _AusDemSchlitzState();
}

class _AusDemSchlitzState extends State<_AusDemSchlitz> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
  Timer? _spaeter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_a.value > 0 || _spaeter != null) return;
    if (MBewegung.ruhig(context)) {
      _a.value = 1;
    } else {
      _spaeter = Timer(Duration(milliseconds: 90 * widget.nach), () => unawaited(_a.forward()));
    }
  }

  @override
  void dispose() {
    _spaeter?.cancel();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weg = CurvedAnimation(parent: _a, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: weg,
      child: SlideTransition(position: Tween(begin: const Offset(-0.16, 0.1), end: Offset.zero).animate(weg), child: widget.child),
    );
  }
}
