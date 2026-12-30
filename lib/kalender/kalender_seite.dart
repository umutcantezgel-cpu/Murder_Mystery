import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../altstadt/stadt.dart';
import '../app/router.dart';
import '../app/wartebild.dart';
import '../detektei/schreibtisch.dart' show GanzeWorte;
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../handgriffe/rahmen.dart' show FundBild;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'blatt.dart';
import 'stand.dart';
import 'tagewerk.dart';
import 'vorrat.dart';

enum _Ansicht { aufgaben, rueckseite, buch }

/// „Der Abreißkalender“ (Route `/heute`): jeden Tag drei Aufgaben aus dem ganzen Spiel. Ist eine erledigt, darf das Blatt
/// ab, und auf der Rückseite hat Bruno Kolb vom Fundbüro etwas liegen, das jemandem gehört.
class KalenderSeite extends StatefulWidget {
  const KalenderSeite({super.key, required this.zurueck});
  final String zurueck;

  @override
  State<KalenderSeite> createState() => _KalenderSeiteState();
}

class _KalenderSeiteState extends State<KalenderSeite> {
  late Future<(Kalenderblaetter, Stadt)> _alles = _hole();
  Future<(Kalenderblaetter, Stadt)> _hole() async => (await Kalenderblaetter.laden(), await Stadt.laden());

  /// Wo der Kalender beim letzten Besuch stand. Danach gilt heute.
  late final DateTime? _von = switch (context.read<MetaStore>().kalender.gesehen) { final t? => DateTime.tryParse(t), _ => null };

  _Ansicht? _ansicht;

  /// Das Fundstück, das gerade offen liegt; ohne Angabe das neueste.
  int? _fund;
  bool _gezerrt = false, _frisch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaStore>().kalender.merkeGesehen(Nachtkalender.schreibe(Nachtkalender.heute));
    });
  }

  void _zeige(_Ansicht a, {int? fund}) {
    Klang.instanz.spiele('blatt', laut: 0.5);
    setState(() {
      _ansicht = a;
      _fund = fund;
      _frisch = false;
    });
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => context.go(widget.zurueck),
    child: AkteThema(
      akte: 'altstadt',
      child: Sprechbaender(
        namen: const ['kalender'],
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: FutureBuilder<(Kalenderblaetter, Stadt)>(
              future: _alles,
              builder: (context, snap) => snap.hasData
                  ? _seite(context, snap.data!.$1, snap.data!.$2)
                  : Wartebild(
                      onZurueck: () => context.go(widget.zurueck),
                      nochmal: snap.hasError && snap.connectionState == ConnectionState.done ? () => setState(() => _alles = _hole()) : null,
                    ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _seite(BuildContext context, Kalenderblaetter blaetter, Stadt stadt) {
    final l = L.of(context), m = context.watch<MetaStore>(), k = m.kalender, heute = Nachtkalender.heute, tag = Nachtkalender.schreibe(heute);
    final werk = Tagewerk.zettel(l, m), fertig = werk.where((t) => t.fertig).length, ab = k.zuletzt == tag, neuestes = k.fund(blaetter.funde.length);
    final offen = ab && neuestes != null && k.antwort(neuestes) == null;
    final ansicht = _ansicht ?? (offen ? _Ansicht.rueckseite : _Ansicht.aufgaben);
    final g = MediaQuery.sizeOf(context), breit = g.width >= 1000 && g.height >= 560;

    void reisse() {
      context.read<MetaStore>().kalender.merkeAbgerissen(tag);
      setState(() {
        _ansicht = _Ansicht.rueckseite;
        _fund = null;
        _frisch = true;
      });
    }

    Widget kalender(double breite) => Abreisskalender(
      key: ValueKey(tag),
      tag: heute,
      ab: ab,
      darf: fertig > 0,
      breite: breite,
      spruch: blaetter.spruch,
      von: _von,
      gold: fertig == werk.length,
      onAb: reisse,
      onVerfrueht: () {
        Klang.instanz.spiele('ruettel', laut: 0.4);
        setState(() => _gezerrt = true);
      },
    );

    final f = MFarben.von(context), stil = MRohSchrift.titel.copyWith(fontSize: breit ? 54 : 38, height: 0.98, color: f.papier);
    final fund = blaetter.funde[(_fund ?? neuestes ?? 0) % blaetter.funde.length];
    final inhalt = switch (ansicht) {
      _Ansicht.aufgaben => _Aufgaben(
        key: const ValueKey('aufgaben'),
        werk: werk,
        satz: ab
            ? (fertig == werk.length ? l.kal_feierabend : l.kal_ab_mehr)
            : fertig > 0
            ? l.kal_reif
            : _gezerrt
            ? l.kal_noch_nicht
            : l.kal_auftrag,
        knoepfe: [
          if (!ab && fertig > 0) MKnopf(key: const ValueKey('kal-abreissen'), text: l.kal_abreissen, icon: Icons.south_rounded, onPressed: reisse),
          if (ab) MKnopf(key: const ValueKey('kal-rueckseite'), text: l.kal_rueckseite, art: MKnopfArt.zweit, onPressed: () => _zeige(_Ansicht.rueckseite)),
          if (k.blaetter > 0) MKnopf(key: const ValueKey('kal-buch'), text: l.kal_buch_knopf(k.gesammelt(blaetter.funde.length)), art: MKnopfArt.leise, icon: Icons.inventory_2_rounded, onPressed: () => _zeige(_Ansicht.buch)),
          MKnopf(key: const ValueKey('kal-mehr'), text: l.kal_mehr, art: MKnopfArt.leise, icon: Icons.newspaper_rounded, onPressed: () => context.go('${Routes.zeitung}?aus=heute')),
        ],
      ),
      _Ansicht.rueckseite => _Rueckseite(
        key: ValueKey('fund-${fund.nr}'),
        fund: fund,
        stadt: stadt,
        stand: k,
        frisch: _frisch,
        onAntwort: (i) {
          final stimmt = i == fund.richtig;
          Klang.instanz.spiele('stempel', laut: 0.8);
          Klang.instanz.spiele(stimmt ? 'erfolg' : 'pech', laut: 0.6, nach: const Duration(milliseconds: 260));
          k.merkeAntwort(fund.nr, i, stimmt: stimmt);
        },
        knoepfe: [
          MKnopf(key: const ValueKey('kal-aufgaben'), text: l.kal_aufgaben, art: MKnopfArt.zweit, icon: Icons.checklist_rounded, onPressed: () => _zeige(_Ansicht.aufgaben)),
          MKnopf(key: const ValueKey('kal-buch'), text: l.kal_buch_knopf(k.gesammelt(blaetter.funde.length)), art: MKnopfArt.leise, icon: Icons.inventory_2_rounded, onPressed: () => _zeige(_Ansicht.buch)),
        ],
      ),
      _Ansicht.buch => _Fundbuch(
        key: const ValueKey('buch'),
        blaetter: blaetter,
        stadt: stadt,
        stand: k,
        onFund: (nr) => _zeige(_Ansicht.rueckseite, fund: nr),
        onZu: () => _zeige(_Ansicht.aufgaben),
      ),
    };
    final kopf = Padding(
      padding: const EdgeInsets.only(right: 56),
      child: Semantics(header: true, child: Text(switch (ansicht) { _Ansicht.aufgaben => l.kal_titel, _Ansicht.rueckseite => l.kal_rueck_titel, _ => l.kal_buch }, style: stil)),
    );
    final zu = Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: () => context.go(widget.zurueck)));
    const wand = Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Wand())));

    if (!breit) {
      final breite = math.min(math.min(g.width * 0.72, 330.0), g.height * 0.36);
      return Stack(
        fit: StackFit.expand,
        children: [
          wand,
          SafeArea(
            child: RollFlaeche(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      kopf,
                      const SizedBox(height: 14),
                      if (ansicht == _Ansicht.aufgaben) ...[Center(child: kalender(breite)), const SizedBox(height: 20)],
                      inhalt,
                    ],
                  ),
                ),
              ),
            ),
          ),
          zu,
        ],
      );
    }
    final rand = (g.width * 0.045).clamp(28.0, 90.0), breite = math.min(g.width * 0.3, (g.height - 60) / 1.52);
    return Stack(
      fit: StackFit.expand,
      children: [
        wand,
        Positioned(left: rand, top: 0, bottom: 0, width: breite, child: Center(child: kalender(breite))),
        Positioned.fill(
          left: rand + breite + rand,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => RollFlaeche(
                padding: EdgeInsets.fromLTRB(0, 22, rand, 22),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 980, minHeight: math.max(0, box.maxHeight - 44)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [kopf, const SizedBox(height: 16), inhalt],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        zu,
      ],
    );
  }
}

/// Die drei Zettel des Tages.
class _Aufgaben extends StatelessWidget {
  const _Aufgaben({super.key, required this.werk, required this.satz, required this.knoepfe});
  final List<Tagewerk> werk;
  final String satz;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(liveRegion: true, child: Text(satz, style: MRohSchrift.erzaehler)),
      const SizedBox(height: 16),
      for (final (i, t) in werk.indexed) Padding(padding: const EdgeInsets.only(bottom: 14), child: _Zettel(t, schief: const [-0.006, 0.005, -0.004][i % 3])),
      const SizedBox(height: 6),
      Wrap(spacing: 10, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: MHaupttaste.fuer(knoepfe)),
    ],
  );
}

class _Zettel extends StatelessWidget {
  const _Zettel(this.werk, {required this.schief});
  final Tagewerk werk;
  final double schief;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = werk, breit = MediaQuery.sizeOf(context).width >= 600;
    return Semantics(
      container: true,
      button: true,
      label: '${t.titel}. ${t.fertig ? l.kal_erledigt : t.text} ${t.fertig ? '' : l.kal_minuten(t.minuten)}',
      onTap: () => context.go(t.zielAus('heute')),
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey('werk-${t.id}'),
        onTap: () => context.go(t.zielAus('heute')),
        child: AlsBild(
          rand: 8,
          child: Transform.rotate(
            angle: schief,
            child: CustomPaint(
              painter: Zettelrand(fertig: t.fertig),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 16 : 11, 13, breit ? 18 : 12, 13),
                child: Row(
                  children: [
                    SizedBox(
                      width: breit ? 92 : 66,
                      height: breit ? 92 : 66,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: ColoredBox(color: const Color(0xFF241C16), child: FundBild(t.bild, t.id.hashCode % 97)),
                      ),
                    ),
                    SizedBox(width: breit ? 18 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.titel, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 27 : 21, height: 1.05)),
                          const SizedBox(height: 4),
                          Text(t.text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 17 : 15.5, height: 1.3)),
                          if (!t.fertig) Text(l.kal_minuten(t.minuten), style: MDruckSchrift.leise.copyWith(color: MDruck.tinteLeiseKlar)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (t.fertig) MStempel(text: l.kal_erledigt, farbe: const Color(0xFF2F6B3C), groesse: breit ? 19 : 13) else Icon(Icons.arrow_forward_rounded, size: 30, color: MDruck.tinte),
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

/// Was hinten auf dem Blatt steht: Kolbs Fundstück, drei Leute, die so etwas vermissen, und die Frage, wem es gehört.
class _Rueckseite extends StatelessWidget {
  const _Rueckseite({super.key, required this.fund, required this.stadt, required this.stand, required this.onAntwort, required this.knoepfe, this.frisch = false});
  final Kalenderfund fund;
  final Stadt stadt;
  final Kalenderstand stand;
  final void Function(int) onAntwort;
  final List<Widget> knoepfe;
  final bool frisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), wahl = stand.antwort(fund.nr), kolb = stadt.leute['kolb'];
    return _Vorlesung(
      fund: fund,
      gewusst: wahl != null,
      child: LayoutBuilder(
        builder: (context, box) {
          final breit = box.maxWidth >= 700, bild = breit ? 170.0 : math.min(150.0, box.maxWidth * 0.4);
          final notiz = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.kal_fund_nr(fund.nr + 1), style: MDruckSchrift.leise.copyWith(color: MDruck.tinteLeiseKlar, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(fund.titel, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 34 : 25, height: 1.02)),
              const SizedBox(height: 8),
              Text(fund.text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 17, height: 1.4)),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (kolb != null) ...[MPortrait(look: kolb.look, groesse: 40, kreis: true, rahmen: false), const SizedBox(width: 8)],
                  Expanded(child: Text(l.kal_kolb, style: MDruckSchrift.hand.copyWith(fontSize: 21))),
                ],
              ),
            ],
          );
          final leute = [
            for (var i = 0; i < fund.leute.length; i++) _Person(key: ValueKey('kal-wer-$i'), mensch: stadt.leute[fund.leute[i].wer], text: fund.leute[i].text, breit: breit, wahl: wahl, ich: i, richtig: fund.richtig, onTap: wahl == null ? () => onAntwort(i) : null),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder(
                tween: Tween(begin: frisch && !MBewegung.ruhig(context) ? 1.0 : 0.0, end: 0.0),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (_, t, kind) => t == 0
                    ? kind!
                    : Opacity(
                        opacity: 1 - t,
                        child: Transform(alignment: Alignment.center, transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(t * 1.3), child: kind),
                      ),
                child: CustomPaint(
                  painter: const Zettelrand(),
                  child: Padding(
                    padding: EdgeInsets.all(breit ? 22 : 15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (breit) ...[
                          SizedBox.square(dimension: bild, child: _Fach(fund: fund)),
                          const SizedBox(width: 24),
                          Expanded(child: notiz),
                        ] else
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [Center(child: SizedBox.square(dimension: bild, child: _Fach(fund: fund))), const SizedBox(height: 12), notiz],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(wahl == null ? l.kal_wem : (wahl == fund.richtig ? l.kal_richtig : l.kal_falsch), style: MRohSchrift.ueberschrift.copyWith(color: MFarben.von(context).papier)),
              const SizedBox(height: 12),
              if (breit)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final (i, p) in leute.indexed) ...[if (i > 0) const SizedBox(width: 14), Expanded(child: p)]],
                  ),
                )
              else
                for (final p in leute) Padding(padding: const EdgeInsets.only(bottom: 12), child: p),
              if (wahl != null) ...[
                SizedBox(height: breit ? 16 : 4),
                Semantics(liveRegion: true, child: Text(fund.warum, key: const ValueKey('kal-warum'), style: MRohSchrift.erzaehler)),
              ],
              const SizedBox(height: 16),
              Wrap(spacing: 10, runSpacing: 6, children: MHaupttaste.fuer(knoepfe)),
            ],
          );
        },
      ),
    );
  }
}

/// Kolb liest seine Notiz vor, dann reden die drei, so wie sie dastehen. Wem es gehört, sagt er erst nach der Antwort.
class _Vorlesung extends StatefulWidget {
  const _Vorlesung({required this.fund, required this.gewusst, required this.child});
  final Kalenderfund fund;
  final bool gewusst;
  final Widget child;

  @override
  State<_Vorlesung> createState() => _VorlesungState();
}

class _VorlesungState extends State<_Vorlesung> {
  /// War das Rätsel schon gelöst, als man das Blatt aufgeschlagen hat?
  late final bool _alt = widget.gewusst;

  @override
  Widget build(BuildContext context) {
    final f = widget.fund, alt = _alt;
    return Durchsage(
      zeilen: [
        if (!widget.gewusst || alt) ('kolb', f.text),
        if (!widget.gewusst) for (final p in f.leute) (p.wer, p.text),
        if (widget.gewusst) ('kolb', f.warum),
      ],
      nach: Duration(milliseconds: widget.gewusst && !alt ? 1100 : 600),
      child: widget.child,
    );
  }
}

/// Das Fundstück in seinem Regalfach.
class _Fach extends StatelessWidget {
  const _Fach({required this.fund});
  final Kalenderfund fund;

  @override
  Widget build(BuildContext context) => AlsBild(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: ColoredBox(color: const Color(0xFF241C16), child: FundBild(fund.bild, fund.nr + 3)),
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({super.key, required this.mensch, required this.text, required this.breit, required this.wahl, required this.ich, required this.richtig, required this.onTap});
  final Stadtmensch? mensch;
  final String text;
  final bool breit;
  final int? wahl;
  final int ich, richtig;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), m = mensch, sein = wahl != null && ich == richtig, falsch = wahl == ich && ich != richtig;
    if (m == null) return const SizedBox.shrink();
    final stempel = sein
        ? MStempel(text: l.kal_abgeholt, farbe: const Color(0xFF2F6B3C), groesse: 17, aufschlagen: true)
        : falsch
        ? MStempel(text: l.kal_nicht_meins, groesse: 15)
        : null;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(m.name, style: MDruckSchrift.titel.copyWith(fontSize: 21, height: 1.05)),
        const SizedBox(height: 2),
        Text(m.beruf, style: MDruckSchrift.leise.copyWith(height: 1.2, color: MDruck.tinteLeiseKlar)),
      ],
    );
    final spruch = Text(l.kal_sagt(text), style: MDruckSchrift.text.copyWith(fontSize: 16.5, height: 1.35));
    final bild = MPortrait(look: m.look, groesse: breit ? 84 : 74, stimmung: sein ? PortraitStimmung.freundlich : PortraitStimmung.ruhig);
    final karte = CustomPaint(
      painter: const Zettelrand(),
      child: Container(
        width: double.infinity,
        height: breit ? double.infinity : null,
        padding: const EdgeInsets.all(12),
        decoration: sein ? BoxDecoration(border: Border.all(color: const Color(0xFF2F6B3C), width: 4), borderRadius: BorderRadius.circular(5)) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (breit) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [bild, const SizedBox(width: 12), Expanded(child: name)]),
              const SizedBox(height: 10),
              spruch,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bild,
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, const SizedBox(height: 6), spruch])),
                ],
              ),
            if (stempel != null) Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.only(top: 6, right: 4, bottom: 2), child: stempel)),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: '${m.name}, ${m.beruf}. $text ${sein ? l.kal_abgeholt : ''}',
      onTap: onTap,
      excludeSemantics: true,
      child: MTipp(
        onTap: onTap,
        // Wer es nicht war, tritt zurück.
        child: Opacity(opacity: wahl == null || sein ? 1 : 0.8, child: karte),
      ),
    );
  }
}

/// Alle Fundstücke bisher, im Regal.
class _Fundbuch extends StatelessWidget {
  const _Fundbuch({super.key, required this.blaetter, required this.stadt, required this.stand, required this.onFund, required this.onZu});
  final Kalenderblaetter blaetter;
  final Stadt stadt;
  final Kalenderstand stand;
  final void Function(int) onFund;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), da = stand.gesammelt(blaetter.funde.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.kal_buch_text(da, blaetter.funde.length, stand.richtig.length), style: MRohSchrift.erzaehler),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final n = math.max(3, (box.maxWidth / 128).floor()), w = (box.maxWidth - (n - 1) * 10) / n;
            return Wrap(
              spacing: 10,
              runSpacing: 14,
              children: [
                for (final f in blaetter.funde.take(da))
                  () {
                    final wahl = stand.antwort(f.nr), wem = stadt.leute[f.leute[f.richtig].wer];
                    return SizedBox(
                      width: w,
                      child: Semantics(
                        container: true,
                        button: true,
                        label: '${f.titel}. ${wahl == null ? l.kal_wartet : wem?.name ?? ''}',
                        onTap: () => onFund(f.nr),
                        excludeSemantics: true,
                        child: MTipp(
                          key: ValueKey('kal-fach-${f.nr}'),
                          onTap: () => onFund(f.nr),
                          child: Column(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  SizedBox(width: w, height: w * 0.86, child: _Fach(fund: f)),
                                  Positioned(
                                    right: 4,
                                    bottom: 4,
                                    child: wahl == null
                                        ? const Icon(Icons.help_rounded, size: 30, color: Color(0xFFF2C14E))
                                        : wem == null
                                        ? const SizedBox.shrink()
                                        : MPortrait(look: wem.look, groesse: w * 0.36, kreis: true),
                                  ),
                                  if (stand.richtig.contains(f.nr)) const Positioned(left: 5, top: 5, child: Icon(Icons.star_rounded, size: 22, color: Color(0xFFF2C14E))),
                                ],
                              ),
                              const SizedBox(height: 5),
                              GanzeWorte(f.titel, textAlign: TextAlign.center, maxLines: 3, style: MRohSchrift.leise.copyWith(color: MFarben.von(context).papier)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }(),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('kal-aufgaben'), text: l.kal_aufgaben, art: MKnopfArt.zweit, icon: Icons.checklist_rounded, onPressed: onZu)),
      ],
    );
  }
}

/// Die Bürowand am Morgen: gestreifte Tapete, unten Holz, Licht vom Fenster.
class _Wand extends CustomPainter {
  const _Wand();

  @override
  void paint(Canvas c, Size s) {
    final ganz = Offset.zero & s;
    c.drawRect(ganz, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2C5F6C), Color(0xFF173843), Color(0xFF0D2129)], stops: [0, 0.55, 1]).createShader(ganz));
    final streifen = Paint()..color = const Color(0x12FFFFFF);
    for (var x = 0.0; x < s.width; x += 72) {
      c
        ..drawRect(Rect.fromLTWH(x, 0, 26, s.height), streifen)
        ..drawRect(Rect.fromLTWH(x + 34, 0, 2, s.height), streifen);
    }
    // Das Fenster wirft vier schräge Felder an die Wand.
    final licht = Paint()..color = const Color(0x16FFE2A0);
    final m = Offset(s.width * 0.2, s.height * 0.4), b = math.min(s.width * 0.24, s.height * 0.4);
    for (final (x, y) in const [(-1.05, -1.05), (0.05, -1.05), (-1.05, 0.05), (0.05, 0.05)]) {
      final o = m + Offset(x * b + y * b * 0.35, y * b);
      c.drawPath(Path()..addPolygon([o, o + Offset(b, 0), o + Offset(b * 1.35, b), o + Offset(b * 0.35, b)], true), licht);
    }
    final holz = Rect.fromLTRB(0, s.height - math.min(74, s.height * 0.09), s.width, s.height);
    c
      ..drawRect(holz, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3B2A1E), Color(0xFF1D130C)]).createShader(holz))
      ..drawRect(Rect.fromLTWH(0, holz.top, s.width, 4), Paint()..color = const Color(0xFF6B4A30));
  }

  @override
  bool shouldRepaint(_Wand alt) => false;
}
