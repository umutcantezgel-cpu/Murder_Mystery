import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf;
import '../elstern/beute.dart' show Beutebild;
import '../elstern/teile.dart' show Bahn;
import '../grosse_buehne/leinwand.dart';
import '../grosse_buehne/saalseiten.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'brett.dart';
import 'flucht.dart';
import 'rueckblick.dart';
import 'runde_seite.dart' show VogeltischState;
import 'teile.dart';
import 'vorrat.dart';

/// „Vogelfrei“ auf dem großen Bildschirm: ganz Europa mit allen Figuren der Bahnpolizei, die Zeitung am Morgen und jede
/// Antwort. Wo die Elster ist, steht nur auf ihrem Handy, bis alles vorbei ist.
class Vogelsaal extends StatefulWidget {
  const Vogelsaal(this.a, {super.key});
  final VogeltischState a;

  @override
  State<Vogelsaal> createState() => _VogelsaalState();
}

/// Was sich gerade groß über die Karte legt.
enum _Schlagzeile { zeitung, fast }

class _VogelsaalState extends State<Vogelsaal> {
  VogeltischState get a => widget.a;
  Flucht get t => a.tisch;
  late int _tage = t.tage.length;
  late String? _fast = _fastHeute;
  _Schlagzeile? _oben;
  Timer? _weg;

  String? get _fastHeute => t.tage.isEmpty ? null : t.tage.last.fast;

  @override
  void dispose() {
    _weg?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(Vogelsaal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tage != t.tage.length) {
      _tage = t.tage.length;
      _fast = null;
      if (t.phase == Fluchtphase.polizei) _lege(_Schlagzeile.zeitung, Duration(milliseconds: t.tage.last.diebstahl.isEmpty ? 6000 : 7800));
    } else if (_fastHeute != _fast) {
      _fast = _fastHeute;
      if (_fast != null) _lege(_Schlagzeile.fast, const Duration(milliseconds: 5200));
    }
    if (t.phase != Fluchtphase.polizei && _oben == _Schlagzeile.zeitung) _oben = null;
  }

  void _lege(_Schlagzeile was, Duration dauer) {
    _oben = was;
    _weg?.cancel();
    _weg = Timer(dauer, () => mounted ? setState(() => _oben = null) : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.vog_titel, unter: l.vog_unter, mindestens: Flucht.mindestens, schritte: [l.vog_1, l.vog_2, l.vog_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.vog_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.vog_ruht_text);
    if (t.phase == Fluchtphase.ende && a.film) return Leinwand(onZu: a.raus, vorhang: false, child: _Kino(a));
    return Leinwand(
      onZu: a.raus,
      vorhang: false,
      child: LayoutBuilder(
        builder: (context, box) {
          final weit = box.maxWidth >= 1400, karte = math.min(Leinwand.hoehe / 0.88, box.maxWidth - 540);
          final brett = Stack(children: [Positioned.fill(child: _brett()), if (_oben case final o?) Positioned.fill(child: _schlagzeile(context, o)), if (t.phase == Fluchtphase.ende) Positioned.fill(child: _ausgang(context)), Positioned(left: 26, right: 26, bottom: 24, child: Align(alignment: Alignment.bottomLeft, child: _ruf(context)))]);
          return Row(
            children: [
              SizedBox(
                width: karte,
                child: weit
                    ? brett
                    : Column(
                        children: [
                          Padding(padding: const EdgeInsets.fromLTRB(30, 26, 20, 18), child: Nachtstand(t)),
                          Expanded(child: brett),
                        ],
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 26, 34, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (weit) ...[Nachtstand(t), const SizedBox(height: 18)] else const SizedBox(height: 34),
                      _titel(context),
                      const SizedBox(height: 16),
                      Expanded(child: _tafel(context)),
                      const SizedBox(height: 14),
                      _runde(context),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _brett() => Brett(
    vorrat: a.vorrat,
    t: t,
    still: true,
    lage: Brettlage(nacht: t.phase == Fluchtphase.elster, elster: t.phase == Fluchtphase.ende ? t.ort : null, plaene: a.plaene),
  );

  Widget _titel(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), name = t.leute[t.elster].$2;
    final (titel, text) = switch (t.phase) {
      Fluchtphase.elster => (l.vog_elster_zieht(name), l.saal_vog_nacht(name)),
      Fluchtphase.polizei => (l.vog_polizei_zieht, l.saal_vog_tag),
      Fluchtphase.ende => (ausgangstitel(l, t), ausgangssatz(l, t, a.vorrat)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(titel, key: const ValueKey('saal-vogel-titel'), maxLines: 2, overflow: TextOverflow.ellipsis, style: s.ueber), if (t.nacht < 2 || t.phase != Fluchtphase.polizei) ...[const SizedBox(height: 6), Text(text, maxLines: 3, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 25))]],
    );
  }

  /// Rechts neben der Karte: nachts das Wetter, tags die Zeitung und was die Polizei schon gehört hat.
  Widget _tafel(BuildContext context) {
    final l = L.of(context), m = t.tage.lastOrNull, tag = t.phase == Fluchtphase.polizei;
    if (m == null || !tag) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _wetter(context),
          const SizedBox(height: 20),
          if (m != null) Expanded(child: Passlupe(faktor: 1, child: Fahrtenbuch(t: t, vorrat: a.vorrat))),
        ],
      );
    }
    final davor = t.tage.fold(0, (n, x) => n + x.auskuenfte.length) - m.auskuenfte.length;
    return Passlupe(
      faktor: 1.35,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(4, 2, 4, 16), child: Fruehpost(t: t, vorrat: a.vorrat)),
          for (final (i, x) in m.auskuenfte.indexed.toList().reversed.take(4))
            Padding(key: ValueKey('saal-antwort-${m.nacht}-$i'), padding: const EdgeInsets.only(bottom: 8), child: Meldung(wer: a.vorrat.figuren[t.plan.figuren[x.figur]], text: auskunft(l, a.vorrat, t, x, t.saat + davor + i))),
        ],
      ),
    );
  }

  Widget _wetter(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 24, 18),
      decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 2)),
      child: Row(
        children: [
          Icon(wettericon(t.wetter), size: 74, color: const Color(0xFFBFD6F2)),
          const SizedBox(width: 20),
          Expanded(child: Text(wettertext(l, t.wetter), style: s.text)),
        ],
      ),
    );
  }

  /// Wer mitspielt, und welche Figuren wer führt.
  Widget _runde(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        for (var i = 0; i < t.leute.length; i++) SizedBox(width: t.leute.length > 4 ? (box.maxWidth - 24.1) / 3 : (box.maxWidth - 12) / 2, height: 88, child: _platz(context, i)),
      ],
    ),
  );

  Widget _platz(BuildContext context, int i) {
    final (id, name) = t.leute[i];
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), elster = i == t.elster;
    final dran = t.phase == Fluchtphase.elster ? elster : t.phase == Fluchtphase.polizei && !elster && !t.gemeldet.contains(i);
    return Opacity(
      opacity: t.sitzt(id) ? 1 : 0.4,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: dran ? f.akzent : Colors.transparent, width: 4)),
            child: Kopf((look: a.lookVon(id), name: name), a.stiftVon(id), groesse: 70, name: false),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: Text(name, maxLines: 1, style: s.fett.copyWith(fontSize: 26, height: 1.1))),
                const SizedBox(height: 4),
                if (elster)
                  FittedBox(fit: BoxFit.scaleDown, child: Text(l.vog_elster, maxLines: 1, style: s.marke.copyWith(fontSize: 21)))
                else
                  Row(children: [for (final x in t.figurenVon(i)) Padding(padding: const EdgeInsets.only(right: 8), child: Figurkopf(a.vorrat.figuren[t.plan.figuren[x]], groesse: 40, spitze: false, fertig: t.phase == Fluchtphase.polizei && t.gefahren.contains(x)))]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Ein Zuruf von einem Handy.
  Widget _ruf(BuildContext context) {
    final r = a.ruf;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: r == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(r),
              padding: const EdgeInsets.fromLTRB(10, 6, 20, 6),
              decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(32)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Kopf((look: a.lookVon(r.von), name: ''), a.stiftVon(r.von), groesse: 48, name: false),
                  const SizedBox(width: 12),
                  Flexible(child: Text(r.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: MDruckSchrift.text.copyWith(fontSize: 28, height: 1.1, fontWeight: FontWeight.w700))),
                ],
              ),
            ),
    );
  }

  // --- Groß über der Karte ---------------------------------------------------------

  Widget _schlagzeile(BuildContext context, _Schlagzeile was) => _Aufschlag(
    key: ValueKey('saal-${was.name}-${t.tage.length}'),
    dreht: was == _Schlagzeile.zeitung,
    child: was == _Schlagzeile.zeitung ? SizedBox(width: 560, child: Fruehpost(t: t, vorrat: a.vorrat, still: true)) : _entwischt(context),
  );

  /// Jemand stand schon vor ihr, und sie ist über die Dächer davon.
  Widget _entwischt(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), stadt = _fast ?? '';
    return SizedBox(
      width: 620,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Elsterfigur(groesse: 230),
          const SizedBox(height: 10),
          Text(l.saal_vog_fast(a.vorrat.stadt(stadt)), textAlign: TextAlign.center, style: s.titel.copyWith(color: const Color(0xFFFFF3C9))),
          const SizedBox(height: 12),
          Text(a.vorrat.satz('fast', t.saat + t.tage.last.nacht), textAlign: TextAlign.center, style: s.text.copyWith(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _ausgang(BuildContext context) => _Aufschlag(
    key: const ValueKey('saal-ausgang'),
    child: SizedBox(
      width: 640,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Elsterfigur(groesse: 220),
          Text(ausgangstitel(L.of(context), t), textAlign: TextAlign.center, style: Saalschrift.von(context).titel.copyWith(fontSize: 88, color: const Color(0xFFFFF3C9))),
        ],
      ),
    ),
  );
}

/// Springt aus der Mitte heraus nach vorn. Die Zeitung dreht sich dabei wie im alten Film.
class _Aufschlag extends StatelessWidget {
  const _Aufschlag({super.key, this.dreht = false, required this.child});
  final bool dreht;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: Duration(milliseconds: dreht ? 1050 : 520),
    curve: Curves.easeOutCubic,
    builder: (context, x, kind) => ColoredBox(
      color: Color.fromRGBO(8, 10, 22, 0.66 * x),
      child: Padding(
        padding: const EdgeInsets.all(70),
        child: Transform.rotate(
          angle: dreht ? (1 - x) * 4 * math.pi - 0.02 : 0,
          child: Transform.scale(scale: 0.06 + 0.94 * x, child: kind),
        ),
      ),
    ),
    child: SizedBox.expand(child: FittedBox(child: AlsBild(rand: 24, feinheit: 1.8, child: child))),
  );
}

/// Die wievielte Nacht es ist, wie viel schon fehlt und wie oft sie noch davonkommt.
class Nachtstand extends StatelessWidget {
  const Nachtstand(this.t, {super.key});
  final Flucht t;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), tag = t.phase == Fluchtphase.polizei;
    return Semantics(
      label: '${l.vog_nacht_von(t.nacht, t.plan.naechte)}. ${l.vog_beute_von(t.gemeldeteBeute, t.plan.beute)}. ${t.entwischt > 0 ? l.vog_entwischt_noch(t.entwischt) : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(tag ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded, size: 40, color: f.akzent),
              const SizedBox(width: 12),
              Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l.vog_nacht_von(t.nacht, t.plan.naechte), style: s.marke.copyWith(fontSize: 30)))),
              for (var i = 0; i < t.plan.beute; i++) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(i < t.gemeldeteBeute ? Icons.diamond_rounded : Icons.diamond_outlined, size: 34, color: i < t.gemeldeteBeute ? const Color(0xFFFF7D66) : f.papierLeise)),
              if (t.entwischt > 0) const SizedBox(width: 14),
              for (var i = 0; i < t.entwischt; i++) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.roofing_rounded, size: 34, color: f.akzent)),
              // Oben rechts sitzt der Knopf zum Hinausgehen.
              const SizedBox(width: 26),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 1; i <= t.plan.naechte; i++)
                Expanded(child: Container(height: 9, margin: const EdgeInsets.symmetric(horizontal: 2.5), decoration: BoxDecoration(color: i < t.nacht || i == t.nacht ? (i == t.nacht ? f.akzent : f.akzent.withValues(alpha: 0.5)) : f.linieStark.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(5)))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Was die Bahnpolizei über jede Nacht weiß, als kleine Fahrkarten: womit sie fuhr und wo danach etwas fehlte.
class Fahrtenbuch extends StatelessWidget {
  const Fahrtenbuch({super.key, required this.t, required this.vorrat});
  final Flucht t;
  final Fluchtvorrat vorrat;

  static const _spalten = 5;

  @override
  Widget build(BuildContext context) {
    final s = Saalschrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(L.of(context).saal_vog_buch, style: s.marke.copyWith(fontSize: 25)),
        const SizedBox(height: 10),
        for (var i = 0; i < t.tage.length; i += _spalten)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                for (var k = i; k < i + _spalten; k++) Expanded(child: Padding(padding: const EdgeInsets.only(right: 9), child: k < t.tage.length ? _karte(context, t.tage[k]) : const SizedBox.shrink())),
              ],
            ),
          ),
      ],
    );
  }

  Widget _karte(BuildContext context, Morgen m) {
    final dieb = m.diebstahl.firstOrNull, stadt = m.fast ?? dieb, zeile = MDruckSchrift.text.copyWith(fontSize: 19, height: 1.1, fontWeight: FontWeight.w700, color: m.fast != null ? Bahn.blau : Bahn.rot);
    return Container(
      height: 108,
      padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
      decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(7), boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 3), blurRadius: 2)]),
      child: Column(
        children: [
          Row(
            children: [
              Container(width: 30, height: 26, alignment: Alignment.center, decoration: BoxDecoration(color: Bahn.tinte, borderRadius: BorderRadius.circular(4)), child: Text('${m.nacht}', style: MRohSchrift.titel.copyWith(fontSize: 20, height: 1, color: Bahn.papier))),
              const Spacer(),
              if (dieb != null) Beutebild(vorrat.europa.staedte[dieb]!.beute.was, groesse: 27),
            ],
          ),
          // In der ersten Nacht steigt sie irgendwo aus dem Dunkel.
          Expanded(child: Icon(m.nacht == 1 ? Icons.question_mark_rounded : fahrticon(m), size: 40, color: Bahn.blau)),
          SizedBox(height: 22, child: stadt == null ? null : FittedBox(fit: BoxFit.scaleDown, child: Text(vorrat.stadt(stadt), style: zeile))),
        ],
      ),
    );
  }
}

/// Der ganze Weg der Elster als Film, danach die Zahlen. Was am Rechner für den Schreibtisch gemacht ist, steht hier größer.
class _Kino extends StatelessWidget {
  const _Kino(this.a);
  final VogeltischState a;

  @override
  Widget build(BuildContext context) => Vomsofa(faktor: 1.4, child: Builder(builder: (context) => a.rueckblick(context, saal: true)));
}
