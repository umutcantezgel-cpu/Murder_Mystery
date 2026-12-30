import 'dart:async';

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'brett.dart';
import 'flucht.dart';
import 'klaenge.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Nach der letzten Nacht: der ganze Weg der Elster noch einmal, Nacht für Nacht, so wie er wirklich war.
class Rueckblick extends StatefulWidget {
  const Rueckblick({super.key, required this.vorrat, required this.t, required this.titel, required this.schluss, required this.knoepfe, required this.onZu, this.sofort = false, this.saal = false});
  final Fluchtvorrat vorrat;
  final Flucht t;
  final String titel;

  /// Was unter dem Film steht, sobald er durch ist.
  final Widget schluss;
  final List<Widget> knoepfe;
  final VoidCallback onZu;

  /// Nur für Bilder: gleich am Ende anfangen.
  final bool sofort;

  /// Auf dem großen Bildschirm drückt niemand etwas: Der Film läuft einmal durch.
  final bool saal;

  @override
  State<Rueckblick> createState() => RueckblickState();
}

class RueckblickState extends State<Rueckblick> {
  late int _n = widget.sofort ? widget.t.weg.length : 1;
  late bool _laeuft = !widget.sofort, _gesehen = widget.sofort;
  Timer? _uhr;

  int get _alle => widget.t.weg.length;

  @override
  void initState() {
    super.initState();
    if (_laeuft) _starte();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _starte() {
    _uhr?.cancel();
    _uhr = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (_n >= _alle) return _halt(durch: true);
      setState(() => _n++);
      final tat = widget.t.weg[_n - 1];
      if (!klingtNachKniff(tat.kniff)) Klang.instanz.spiele(tat.beute != null ? 'karte' : 'rasten', laut: 0.4);
      if (_n >= _alle) _halt(durch: true);
    });
  }

  void _halt({bool durch = false}) {
    _uhr?.cancel();
    setState(() {
      _laeuft = false;
      if (durch) _gesehen = true;
    });
  }

  void _spiel() {
    if (_laeuft) return _halt();
    setState(() {
      if (_n >= _alle) _n = 1;
      _laeuft = true;
    });
    _starte();
  }

  void _geh(int um) {
    _uhr?.cancel();
    setState(() {
      _laeuft = false;
      _n = (_n + um).clamp(1, _alle);
      if (_n == _alle) _gesehen = true;
    });
  }

  String _satz(L l) {
    final t = widget.t, x = t.weg[_n - 1], v = widget.vorrat, s = v.stadt(x.ort);
    final weg = _n == 1
        ? l.vog_f_anfang(s)
        : x.kniff == Kniff.untertauchen
        ? l.vog_f_bleibt(s)
        : x.ueber != null
        ? l.vog_f_nachtzug(v.stadt(x.ueber!), s)
        : t.tage[_n - 1].gesehen == Fahrart.sprung
        ? l.vog_f_sprung(s)
        : t.netz.verbunden(t.weg[_n - 2].ort, x.ort) && t.netz.uebersWasser(t.weg[_n - 2].ort, x.ort)
        ? l.vog_f_schiff(s)
        : l.vog_f_bahn(s);
    final beute = x.beute == null ? null : l.vog_f_nimmt(v.europa.staedte[x.beute!]!.beute.name);
    final kniff = x.kniff == null || x.kniff == Kniff.untertauchen ? null : l.vog_f_kniff(kniffname(l, x.kniff!));
    final fast = t.tage[_n - 1].fast == null ? null : l.vog_f_fast;
    return [weg, ?beute, ?kniff, ?fast].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = widget.t, breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), s = MSchrift.von(context), f = MFarben.von(context);
    final brett = Brett(
      vorrat: widget.vorrat,
      t: t,
      film: true,
      still: widget.saal,
      blick: {for (final x in t.weg) ...[x.ort, ?x.ueber]},
      steht: t.aufstellung[_n < t.aufstellung.length ? _n : t.aufstellung.length - 1],
      lage: Brettlage(elster: t.weg[_n - 1].ort, weg: t.weg.take(_n).toList(), spuren: false),
    );
    final text = s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.3);
    Widget taste(String key, IconData icon, String sagt, VoidCallback? tut) => Semantics(
      button: true,
      label: sagt,
      child: MTipp(
        key: ValueKey(key),
        onTap: tut,
        child: Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche, border: Border.all(color: f.akzent.withValues(alpha: tut == null ? 0.3 : 1), width: 2)), child: Icon(icon, color: f.akzent.withValues(alpha: tut == null ? 0.4 : 1), size: 28)),
      ),
    );
    final tafel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MGanzeWorte(widget.titel, stil: s.titel.copyWith(fontSize: breit ? 40 : 30), minimum: 22, textAlign: TextAlign.center),
        const SizedBox(height: 10),
        if (!widget.saal) Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            taste('vogel-film-zurueck', Icons.skip_previous_rounded, l.vog_f_zurueck, _n > 1 ? () => _geh(-1) : null),
            const SizedBox(width: 12),
            taste('vogel-film-spiel', _laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded, _laeuft ? l.vog_f_halt : l.vog_f_spiel, _spiel),
            const SizedBox(width: 12),
            taste('vogel-film-vor', Icons.skip_next_rounded, l.vog_f_vor, _n < _alle ? () => _geh(1) : null),
          ],
        ),
        const SizedBox(height: 10),
        Text('${l.vog_nacht_von(_n, _alle)}. ${_satz(l)}', style: text, textAlign: TextAlign.center),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 300),
          crossFadeState: _gesehen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          // Erst wenn der Film durch ist: Sonst würde das Nachwort schon vorher vorgelesen.
          secondChild: _gesehen ? Padding(padding: const EdgeInsets.only(top: 14), child: widget.schluss) : const SizedBox(width: double.infinity),
        ),
      ],
    );
    final zu = ZuKnopf(onZu: widget.onZu);
    final knoepfe = MFussleiste(children: widget.knoepfe);
    return Scaffold(
      backgroundColor: f.grund,
      body: breit
          ? Row(
              children: [
                Expanded(child: brett),
                SizedBox(
                  width: 470,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, 12 + rand.top, 22, 16 + rand.bottom),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [if (!widget.saal) Align(alignment: Alignment.centerRight, child: zu), Expanded(child: Center(child: SingleChildScrollView(child: tafel))), const SizedBox(height: 12), if (!widget.saal) knoepfe]),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(child: Stack(children: [Positioned.fill(child: brett), if (!widget.saal) Positioned(top: rand.top + 6, right: 8, child: DecoratedBox(decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.85), shape: BoxShape.circle), child: zu))])),
                // Während der Film läuft, gehört der Platz der Karte.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.58),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 10 + rand.bottom),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [Flexible(child: SingleChildScrollView(child: tafel)), if (!widget.saal) ...[const SizedBox(height: 10), knoepfe]]),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Zahlen zum Schluss: Strecke, Beute und wie knapp es war.
class Schlusszahlen extends StatelessWidget {
  const Schlusszahlen({super.key, required this.t, required this.vorrat});
  final Flucht t;
  final Fluchtvorrat vorrat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16, height: 1.3);
    Widget z(IconData i, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(i, size: 23, color: MFarben.von(context).akzent), const SizedBox(width: 10), Expanded(child: Text(text, style: s))]),
    );
    return Column(
      children: [
        z(Icons.diamond_rounded, l.vog_beute_von(t.beute, t.plan.beute)),
        z(Icons.route_rounded, l.vog_z_km(t.kilometer)),
        if (t.knapp > 0) z(Icons.priority_high_rounded, l.vog_z_knapp(t.knapp)),
        if (t.hereingefallen case final f?) z(Icons.edit_location_alt_rounded, l.vog_z_feder(vorrat.figuren[t.plan.figuren[f]].vorname)),
      ],
    );
  }
}

/// Wie es ausging, in einem Satz für alle.
String ausgangstitel(L l, Flucht t) => switch (t.ausgang!) { Ausgang.gefasst => l.vog_a_gefasst, Ausgang.umstellt => l.vog_a_umstellt, Ausgang.entkommen => l.vog_a_entkommen, Ausgang.verstrichen => l.vog_a_verstrichen };
String ausgangssatz(L l, Flucht t, Fluchtvorrat v) => switch (t.ausgang!) {
  Ausgang.gefasst => l.vog_a_gefasst_text(v.stadt(t.ort), t.nacht),
  Ausgang.umstellt => l.vog_a_umstellt_text(v.stadt(t.ort)),
  Ausgang.entkommen => l.vog_a_entkommen_text(t.nacht),
  Ausgang.verstrichen => l.vog_a_verstrichen_text(t.plan.beute - t.beute),
};
