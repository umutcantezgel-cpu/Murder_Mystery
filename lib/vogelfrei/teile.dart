import 'package:flutter/material.dart';

import '../elstern/beute.dart' show Beutebild;
import '../elstern/netz.dart' show Richtung;
import '../elstern/teile.dart' show Bahn;
import '../klang/durchsage.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'brett.dart';
import 'flucht.dart';
import 'vorrat.dart';

// Was am Spieltisch und auf den Seiten drum herum gleich aussieht.

IconData wettericon(Wetter w) => switch (w) {
  Wetter.klar => Icons.nights_stay_rounded,
  Wetter.sturm => Icons.tsunami_rounded,
  Wetter.schnee => Icons.ac_unit_rounded,
  Wetter.nebel => Icons.foggy,
  Wetter.vollmond => Icons.brightness_1_rounded,
};

String wettername(L l, Wetter w) => switch (w) { Wetter.klar => l.vog_w_klar, Wetter.sturm => l.vog_w_sturm, Wetter.schnee => l.vog_w_schnee, Wetter.nebel => l.vog_w_nebel, Wetter.vollmond => l.vog_w_mond };
String wettertext(L l, Wetter w) => switch (w) { Wetter.klar => l.vog_w_klar_text, Wetter.sturm => l.vog_w_sturm_text, Wetter.schnee => l.vog_w_schnee_text, Wetter.nebel => l.vog_w_nebel_text, Wetter.vollmond => l.vog_w_mond_text };

IconData kunstgriff(Kniff k) => switch (k) {
  Kniff.maske => Icons.theater_comedy_rounded,
  Kniff.untertauchen => Icons.bedtime_rounded,
  Kniff.taube => Icons.flight_takeoff_rounded,
  Kniff.feder => Icons.edit_location_alt_rounded,
  Kniff.fahrkarte => Icons.confirmation_number_rounded,
  Kniff.zeitung => Icons.newspaper_rounded,
};

String kniffname(L l, Kniff k) => switch (k) { Kniff.maske => l.vog_k_maske, Kniff.untertauchen => l.vog_k_tauch, Kniff.taube => l.vog_k_taube, Kniff.feder => l.vog_k_feder, Kniff.fahrkarte => l.vog_k_karte, Kniff.zeitung => l.vog_k_zeitung };
String knifftext(L l, Kniff k) => switch (k) { Kniff.maske => l.vog_k_maske_text, Kniff.untertauchen => l.vog_k_tauch_text, Kniff.taube => l.vog_k_taube_text, Kniff.feder => l.vog_k_feder_text, Kniff.fahrkarte => l.vog_k_karte_text, Kniff.zeitung => l.vog_k_zeitung_text };

String richtungsname(L l, Richtung r) => [l.els_nord, l.els_nordost, l.els_ost, l.els_suedost, l.els_sued, l.els_suedwest, l.els_west, l.els_nordwest][r.index];

/// Was jemand herausbekommen hat, als Satz.
String auskunft(L l, Fluchtvorrat v, Flucht t, Auskunft a, int n) {
  final s = v.stadt(a.stadt), wann = switch (a.vor) { null => '', 1 => l.vog_gestern, final x => l.vog_vor(x) };
  return switch (a.art) {
    Fragart.umhoeren => a.vor == null ? v.satz('umhoeren nie', n, stadt: s) : v.satz(a.vor == 1 ? 'umhoeren gestern' : 'umhoeren frueher', n, stadt: s, wann: wann),
    Fragart.telegramm => a.vor == null ? v.satz('telegramm nie', n, stadt: s) : v.satz(a.vor == 0 ? 'telegramm da' : 'telegramm frueher', n, stadt: s, wann: wann),
    Fragart.dackel => a.wohin == null ? v.satz('dackel verlegen', n) : v.satz('dackel wohin', n, wohin: v.stadt(a.wohin!)),
    Fragart.fernrohr => v.satz(a.ja! ? 'fernrohr ja' : 'fernrohr nein', n, stadt: s),
    Fragart.blatt => v.satz(a.ja! ? 'blatt nord' : 'blatt sued', n, stadt: s),
  };
}

/// Womit sie gefahren ist, wie es der Schalter gesehen hat.
String gesehen(L l, Morgen m) => switch (m.gesehen) {
  null => l.vog_s_nebel,
  Fahrart.bahn => l.vog_s_bahn,
  Fahrart.schiff => l.vog_s_schiff,
  Fahrart.nachtzug => l.vog_s_nachtzug,
  Fahrart.nirgends => l.vog_s_nirgends,
  Fahrart.sprung => l.vog_s_sprung,
};

IconData fahrticon(Morgen m) => switch (m.gesehen) {
  null => Icons.foggy,
  Fahrart.bahn => Icons.train_rounded,
  Fahrart.schiff => Icons.directions_boat_filled_rounded,
  Fahrart.nachtzug => Icons.nightlight_round,
  Fahrart.nirgends => Icons.hotel_rounded,
  Fahrart.sprung => Icons.roofing_rounded,
};

/// Eine kleine Marke mit Zeichen und Zahl für die Leiste oben.
class Marke extends StatelessWidget {
  const Marke({super.key, required this.icon, required this.text, required this.sagt, this.farbe});
  final IconData icon;
  final String text, sagt;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Tooltip(
      message: sagt,
      child: Semantics(
        label: sagt,
        excludeSemantics: true,
        child: Container(
          height: breit ? 40 : 34,
          padding: EdgeInsets.symmetric(horizontal: breit ? 12 : 9),
          decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.88), borderRadius: BorderRadius.circular(20), border: Border.all(color: (farbe ?? f.akzent).withValues(alpha: 0.75), width: 1.5)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: breit ? 21 : 18, color: farbe ?? f.akzent),
              if (text.isNotEmpty) ...[const SizedBox(width: 6), Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16, height: 1, fontWeight: FontWeight.w700))],
            ],
          ),
        ),
      ),
    );
  }
}

/// Die Leiste über dem Brett: Nacht, Wetter, Beute und wie oft die Elster noch davonkommt.
class Kopfleiste extends StatelessWidget {
  const Kopfleiste(this.t, {super.key, required this.elstersicht});
  final Flucht t;

  /// Nur sie weiß von einem Stück, das noch nicht in der Zeitung steht.
  final bool elstersicht;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = elstersicht ? t.beute : t.gemeldeteBeute;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        Marke(key: const ValueKey('vogel-nacht'), icon: t.phase == Fluchtphase.polizei ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded, text: '${t.nacht} / ${t.plan.naechte}', sagt: l.vog_nacht_von(t.nacht, t.plan.naechte)),
        Marke(icon: Icons.diamond_rounded, text: '$n / ${t.plan.beute}', sagt: l.vog_beute_von(n, t.plan.beute), farbe: Bahn.rot),
        if (t.wetter != Wetter.klar) Marke(icon: wettericon(t.wetter), text: wettername(l, t.wetter), sagt: wettertext(l, t.wetter), farbe: const Color(0xFFBFD6F2)),
        if (t.entwischt > 0) Marke(icon: Icons.roofing_rounded, text: '${t.entwischt}', sagt: l.vog_entwischt_noch(t.entwischt)),
      ],
    );
  }
}

/// Ein Satz mit dem Gesicht daneben, das ihn sagt.
class Meldung extends StatelessWidget {
  const Meldung({super.key, required this.wer, required this.text});
  final Eisenbahner wer;
  final String text;

  @override
  Widget build(BuildContext context) {
    final g = MRahmen.doppelseite(context) ? 54.0 : 42.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlsBild(child: Portrait(look: wer.look, size: g, circle: true, stimmung: PortraitStimmung.freundlich)),
        const SizedBox(width: 8),
        Expanded(child: Blatt(rand: figurfarben[wer.art.index], innen: const EdgeInsets.fromLTRB(12, 7, 10, 8), child: Text(text, style: papierschrift(context, plus: -1)))),
      ],
    );
  }
}

/// Die Zeitung am Morgen: was fehlt, womit sie fuhr und wie die nächste Nacht wird.
class Fruehpost extends StatelessWidget {
  const Fruehpost({super.key, required this.t, required this.vorrat, this.still = false});
  final Flucht t;
  final Fluchtvorrat vorrat;

  String _fehlt(L l, String stadt) => l.vog_fehlt(vorrat.stadt(stadt), vorrat.europa.staedte[stadt]!.beute.name);

  /// Liegt dieselbe Zeitung zweimal da, liest nur eine vor.
  final bool still;

  /// Emil Blatt ruft aus, was drinsteht, von der Schlagzeile bis zum Wetter.
  List<(String?, String)> _ruft(L l, String kopf) {
    final m = t.tage.last, morgen = t.nacht < t.plan.naechte ? t.wetterIn(t.nacht + 1) : null;
    return [
      for (final x in [
        kopf,
        for (final d in m.diebstahl) _fehlt(l, d),
        if (m.nacht > 1) gesehen(l, m),
        if (m.richtung case final r?) l.vog_s_richtung(richtungsname(l, r)),
        if (morgen != null && morgen != Wetter.klar) l.vog_vorhersage(wettertext(l, morgen)),
      ])
        ('emil', x),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), m = t.tage.last, breit = MRahmen.doppelseite(context), dieb = m.diebstahl, n = t.saat + m.nacht;
    final sprung = m.gesehen == Fahrart.sprung;
    final zeile = papierschrift(context, plus: breit ? 0 : -0.5);
    Widget reihe(IconData icon, String text, {Color farbe = Bahn.blau}) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 24, color: farbe), const SizedBox(width: 10), Expanded(child: Text(text, style: zeile))]),
    );
    final morgen = t.nacht < t.plan.naechte ? t.wetterIn(t.nacht + 1) : null;
    final kopf = vorrat.satz(sprung ? 'zeitung sprung' : dieb.isEmpty ? 'zeitung ruhig' : 'zeitung dieb', n);
    return Durchsage(
      zeilen: still ? const [] : _ruft(l, kopf),
      // Erst raschelt das Papier.
      nach: const Duration(milliseconds: 600),
      ruhe: const Duration(minutes: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(breit ? 26 : 16, breit ? 16 : 12, breit ? 26 : 16, breit ? 20 : 14),
        decoration: const BoxDecoration(color: Color(0xFFF6EFDC), boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 18, offset: Offset(0, 8))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.vog_blatt.toUpperCase(), maxLines: 1, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 21 : 17, height: 1, letterSpacing: 2, color: Bahn.tinte))),
                Text(l.vog_nach_nacht(m.nacht), style: MDruckSchrift.text.copyWith(fontSize: breit ? 16 : 14, height: 1, color: Bahn.tinte)),
              ],
            ),
            Container(margin: const EdgeInsets.symmetric(vertical: 8), height: 3, color: Bahn.tinte),
            Text(kopf, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 34 : 26, height: 1.05, color: Bahn.tinte)),
            for (final d in dieb)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Container(width: breit ? 74 : 58, height: breit ? 74 : 58, alignment: Alignment.center, color: const Color(0xFFE7DCC0), child: Beutebild(vorrat.europa.staedte[d]!.beute.was, groesse: breit ? 58 : 46)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_fehlt(l, d), style: zeile.copyWith(fontWeight: FontWeight.w700))),
                  ],
                ),
              ),
            if (m.nacht > 1) reihe(fahrticon(m), gesehen(l, m)),
            if (m.richtung case final r?) reihe(Icons.explore_rounded, l.vog_s_richtung(richtungsname(l, r))),
            if (morgen != null && morgen != Wetter.klar) reihe(wettericon(morgen), l.vog_vorhersage(wettertext(l, morgen)), farbe: Bahn.rot),
          ],
        ),
      ),
    );
  }
}

/// Etwas zum Anhaken: ein Kniff, das Notizbuch, zugreifen oder nicht.
class Tippmarke extends StatelessWidget {
  const Tippmarke({super.key, required this.text, this.icon, this.bild, this.aktiv = false, required this.onTap});
  final String text;

  /// Statt eines Zeichens ein kleines Bild.
  final Widget? bild;
  final IconData? icon;
  final bool aktiv;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), geht = onTap != null;
    final schrift = aktiv ? f.akzentAuf : (geht ? f.papier : f.papier.withValues(alpha: 0.5));
    return Semantics(
      button: true,
      selected: aktiv,
      enabled: geht,
      child: MTipp(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: BoxConstraints(minHeight: breit ? 46 : 42),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(color: aktiv ? f.akzent : f.flaeche.withValues(alpha: geht ? 1 : 0.5), borderRadius: BorderRadius.circular(6), border: Border.all(color: f.akzent.withValues(alpha: geht ? 0.85 : 0.3), width: 1.6)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bild case final b?) ...[b, const SizedBox(width: 8)] else if (icon != null) ...[Icon(icon, size: 21, color: aktiv ? f.akzentAuf : f.akzent.withValues(alpha: geht ? 1 : 0.5)), const SizedBox(width: 8)],
              Flexible(child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16, height: 1.15, fontWeight: FontWeight.w700, color: schrift))),
            ],
          ),
        ),
      ),
    );
  }
}
