import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../handgriffe/rahmen.dart' show FundBild;
import '../../karten/widgets/karten_ansicht.dart';
import '../../karten/widgets/karten_hand.dart';
import '../../klang/klang.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../../stil/stil.dart';
import '../aufloesungsblatt.dart' show Urteilsbalken;
import '../ersthinweis.dart';
import '../karten_figur.dart';
import '../karten_teile.dart' show KartenStand;
import '../ohne_warten.dart';
import '../party_stil.dart';
import '../runden_texte.dart';
import '../sitzung.dart';
import 'moment.dart' show momentTexte;
import 'selbst_suchen.dart';

/// Öffentliche Würfelbühne über der Karte: zwei große Würfel, die man anfasst, schüttelt und wirft
/// (oder antippt), darunter die Chancen als Balken. Weder Bild noch Animation ermitteln das
/// Ergebnis; allein der Zugkern würfelt.
class WuerfelTafel extends StatefulWidget {
  const WuerfelTafel({super.key, required this.sitzung, this.onFragen});
  final PartySitzung sitzung;

  /// Steht hier eine Person, fragt man sie gleich an Ort und Stelle über der Karte.
  final VoidCallback? onFragen;

  @override
  State<WuerfelTafel> createState() => _WuerfelTafelState();
}

class _WuerfelTafelState extends State<WuerfelTafel> {
  bool _marke = false;

  /// Eingesetzte Werkzeug-Karte (+1 auf diesen Wurf), sonst null.
  String? _karte;
  PartySitzung get s => widget.sitzung;

  /// Eine Werkzeugkarte wirkt nur unter dem Deckel +2; liegt der Wurf auch ohne sie
  /// schon dort (z. B. mit „gründlich“), wird sie nicht angeboten und nicht verbraucht.
  bool get _werkzeugWirkt => s.wuerfelVorschau().mod < WuerfelRegel.modMax;

  void _tippe(KartenDef k) {
    if (k.art != KartenArt.werkzeug || !s.vorrat.verfuegbar(k.id) || !_werkzeugWirkt) return;
    setState(() => _karte = _karte == k.id ? null : k.id);
  }

  @override
  Widget build(BuildContext context) {
    final z = s.zug!;
    final werkzeug = _karte != null;
    final v = s.wuerfelVorschau(marke: _marke, werkzeug: werkzeug);
    // Auch ein Abstecher kennt keine Marke; dort wirkt sie nie.
    final markeMoeglich = !z.istAbstecher && s.wuerfelVorschau(marke: true, werkzeug: werkzeug).markeWirkt;
    // Online würfelt nur das Gerät der Würfelpatin oder des Würfelpaten; sonst
    // steht hier, wer würfelt (die Chancen sind für alle am Tisch öffentlich).
    final darf = s.darfWuerfeln;
    final werkzeugKarten = _werkzeugWirkt ? kartenDerArt(s.vorrat, const {KartenArt.werkzeug}) : const <String>{};
    final t = context.schrift;
    void wirf() {
      Klang.instanz.spiele('wuerfel');
      s.wuerfeln(marke: _marke && markeMoeglich, karte: _karte);
    }

    final handarbeit = darf && s.handszenen.isNotEmpty;
    final breit = MRahmen.doppelseite(context);
    final hand = !darf || z.istAuftakt || !s.hatKarten
        ? null
        : KartenHand(
            vorrat: s.vorrat,
            aktiv: werkzeugKarten,
            gewaehlt: {?_karte},
            hinweis: werkzeugKarten.isEmpty ? null : KartenTexte.handWuerfel,
            figurVon: s.kartenFigur,
            onTipp: _tippe,
          );
    return MFilmszene(
      durchsichtig: true,
      ueberKnoepfen: breit ? hand : null,
      figurenTippbar: darf,
      marke: s.ui('ui.zug.chancen', {'mod': v.mod < 0 ? '−${-v.mod}' : '+${v.mod}'}),
      titel: s.ui('ui.zug.wuerfel'),
      figuren: Wuerfelbuehne(onWurf: darf ? wirf : null),
      aktionen: [
        if (darf) ...[
          // Gibt es hier etwas zum Anfassen, geht es auch ganz ohne Würfel.
          if (handarbeit)
            MKnopf(key: const Key('selbst-suchen'), text: s.selbstFragen ? oberflaeche.befragen_knopf : oberflaeche.selbst_knopf, icon: s.selbstFragen ? Icons.forum_rounded : Icons.search_rounded, gross: true, onPressed: s.selbstFragen && widget.onFragen != null ? widget.onFragen : () => selbstSuchen(context, s)),
          MKnopf(text: s.ui('ui.zug.werfen'), gross: !handarbeit, art: handarbeit ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: wirf),
        ] else ...[
          Text(oberflaeche.online_wuerfelt(s.wuerfelPate), key: const ValueKey('wuerfelt-gerade'), style: t.ueberschrift),
          if (s.langeGewartetAuf.isNotEmpty) OhneWartenKnopf(sitzung: s, wurf: true),
        ],
      ],
      text: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErstHinweis(
            Ersthinweis.wuerfel,
            solo: s.solo,
            rand: const EdgeInsets.only(bottom: MMass.s16),
          ),
          // Allein und online geht das Gerät nicht herum.
          if (!s.solo && !s.online) ...[
            Text(s.ui('ui.zug.pate', {'name': s.wuerfelPate}), style: t.text),
            const SizedBox(height: MMass.s12),
          ],
          Chancenbalken(prozent: v.prozent),
          // „Dein Moment“ (Finale §3.4): Zeile „Tisch“ mit dem Tischwert und dem Bonus nach einem Umweg.
          if (s.tischVorschau case final tisch? when tisch.tisch != 0 || tisch.umweg != 0)
            Padding(
              key: const ValueKey('chance-tisch'),
              padding: const EdgeInsets.only(top: MMass.s8),
              child: Text(
                [
                  // Echtes Minuszeichen (U+2212): Alle Schriften der App führen es (Änderungen 11).
                  if (tisch.tisch != 0) '${momentTexte(context).einfluss_tisch} ${tisch.tisch > 0 ? '+' : '\u2212'}${tisch.tisch.abs()}',
                  if (tisch.umweg != 0) '${momentTexte(context).einfluss_umweg} +${tisch.umweg}',
                ].join(' · '),
                style: t.maschine.copyWith(fontWeight: FontWeight.bold, color: context.farben.akzentHell),
              ),
            ),
          if (v.garantie) ...[const SizedBox(height: MMass.s8), Text(s.ui('ui.zug.garantie'), style: t.text)],
          if (hand != null && !breit) ...[const SizedBox(height: MMass.s12), hand],
          if (darf && !z.istAuftakt && !z.istAbstecher && s.marken > 0) ...[
            const SizedBox(height: MMass.s4),
            MHaken(
              wert: _marke && markeMoeglich,
              onChanged: markeMoeglich ? (wert) => setState(() => _marke = wert) : null,
              text: s.ui(markeMoeglich ? 'ui.zug.marke_einsetzen' : 'ui.zug.marke_deckel'),
            ),
          ],
          const SizedBox(height: MMass.s8),
          Text(z.istAbstecher ? KartenTexte.erkundenWuerfel : s.ui(z.istAuftakt ? 'ui.zug.auftakt_folge' : 'ui.zug.pech_folge'), style: t.leise),
          if (handarbeit)
            Padding(
              padding: const EdgeInsets.only(top: MMass.s4),
              child: Text(
                s.selbstFragen
                    ? '${oberflaeche.befragen_knopf}: ${s.gruendlich ? oberflaeche.befragen_folge_gruendlich : oberflaeche.befragen_folge}'
                    : '${oberflaeche.selbst_knopf}: ${s.gruendlich ? oberflaeche.selbst_folge_gruendlich : oberflaeche.selbst_folge}',
                style: t.leise,
              ),
            ),
        ],
      ),
    );
  }
}

/// Fläche und Schrift einer Stufe: Grün, das Licht der Akte, Signalrot.
(Color, Color) stufenFarben(BuildContext context, Stufe stufe) {
  final f = context.farben;
  return switch (stufe) {
    Stufe.erfolg => (Urteilsbalken.gruen, Colors.white),
    Stufe.teilerfolg => (f.akzent, f.grund),
    Stufe.pech => (f.signal, f.signalAuf),
  };
}

/// Die Chancen eines Wurfs: ein Balken, dessen Stücke so breit sind wie ihre Aussicht, darunter
/// je Stufe Symbol, Wort und Prozentzahl.
class Chancenbalken extends StatelessWidget {
  const Chancenbalken({super.key, required this.prozent});

  final Map<Stufe, int> prozent;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final zahl = MRohSchrift.knopf.copyWith(fontSize: breit ? 38 : 28, height: 1.05, color: context.farben.papier);
    final wort = context.schrift.maschine.copyWith(fontSize: breit ? 18 : 15);
    // Bei großer Schrift stehen die Stufen untereinander.
    final eng = MediaQuery.textScalerOf(context).scale(10) > 13;
    Widget eintrag(Stufe stufe) {
      final teile = [
        Text('${prozent[stufe]} %', style: zahl),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StufenSymbol(stufe, groesse: breit ? 24 : 20),
            const SizedBox(width: 5),
            Flexible(child: Text(rundenTexte['ui.zug.${stufe.name}']!, style: wort)),
          ],
        ),
      ];
      return breit || eng
          ? Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: MMass.s12, children: teile)
          : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: teile);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) => ExcludeSemantics(
            child: Row(
              children: [
                for (final stufe in Stufe.values)
                  AnimatedContainer(
                    duration: MBewegung.schnell(context) * 2,
                    curve: Curves.easeOutCubic,
                    width: box.maxWidth * (prozent[stufe] ?? 0) / 100,
                    height: breit ? 20 : 16,
                    padding: const EdgeInsets.only(right: 3),
                    child: (prozent[stufe] ?? 0) == 0
                        ? null
                        : DecoratedBox(
                            decoration: ShapeDecoration(color: stufenFarben(context, stufe).$1, shape: const MSchraege(schraege: 9, links: true)),
                          ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: MMass.s8),
        if (eng)
          for (final stufe in Stufe.values) eintrag(stufe)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final stufe in Stufe.values) Expanded(child: eintrag(stufe))],
          ),
      ],
    );
  }
}

/// Würfe, deren Ergebnis schon geklungen hat (nach Identität des Wurfs).
final _geklungen = Expando<bool>('geklungen');

/// So lange fliegen die Würfel.
const _flug = Duration(milliseconds: 1150);

/// Zwei Würfel im Raum. Ohne [wurf] liegen sie in der Hand: Ziehen dreht sie mit, Loslassen oder
/// Antippen wirft ([onWurf]). Mit [wurf] fallen sie, springen auf und zeigen, was der Zugkern
/// gewürfelt hat. [klein] rückt sie nach rechts oben, neben eine Büste.
class Wuerfelbuehne extends StatefulWidget {
  const Wuerfelbuehne({super.key, this.wurf, this.fund, this.onWurf, this.klein = false});

  final Wurf? wurf;

  /// Was in der Hand liegt, wenn jemand selbst gesucht statt gewürfelt hat ([Wurf.vonHand]).
  final ({String was, Color? farbe})? fund;
  final VoidCallback? onWurf;
  final bool klein;

  @override
  State<Wuerfelbuehne> createState() => _WuerfelbuehneState();
}

class _WuerfelbuehneState extends State<Wuerfelbuehne> {
  Offset _zug = Offset.zero;
  bool _greift = false;

  void _los(DragEndDetails d) {
    final geworfen = _zug.distance > 36 || d.velocity.pixelsPerSecond.distance > 260;
    setState(() {
      _greift = false;
      if (!geworfen) _zug = Offset.zero;
    });
    if (geworfen) widget.onWurf?.call();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final breit = MRahmen.doppelseite(context);
      // Der untere Streifen liegt hinter dem Text.
      final hoch = box.maxHeight - MFilmszene.ueberlappung * 0.8;
      final kante = widget.klein ? (breit ? 74.0 : 44.0) : math.min(hoch * 0.42, box.maxWidth * (breit ? 0.13 : 0.27)).clamp(34.0, 172.0);
      final wurf = widget.wurf;
      final paar = wurf == null ? _hand(kante) : _fall(context, wurf, kante, hoch);
      return Align(
        alignment: widget.klein ? Alignment.topRight : Alignment.topCenter,
        child: SizedBox(
          height: widget.klein ? kante * MWuerfel.platz : math.max(hoch, kante * MWuerfel.platz),
          child: FittedBox(fit: BoxFit.scaleDown, child: paar),
        ),
      );
    },
  );

  Widget _hand(double kante) {
    final paar = Transform.translate(
      offset: Offset(_zug.dx.clamp(-kante, kante) * 0.6, _zug.dy.clamp(-kante, kante) * 0.6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, augen) in const [5, 3].indexed)
            MWuerfel(
              groesse: kante,
              hoehe: _greift ? 0.32 : 0.12,
              lage: WuerfelLage.um(x: -_zug.dy / (70 + i * 14), y: _zug.dx / (60 + i * 11), z: i == 0 ? -0.12 : 0.2) * WuerfelLage.liegt(augen, drall: i == 0 ? 0.62 : 0.34),
            ),
        ],
      ),
    );
    if (widget.onWurf == null) return paar;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: _greift ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        child: GestureDetector(
          key: const ValueKey('wuerfel-anfassen'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onWurf,
          onPanStart: (_) => setState(() => _greift = true),
          onPanUpdate: (d) => setState(() => _zug += d.delta),
          onPanEnd: _los,
          onPanCancel: () => setState(() {
            _greift = false;
            _zug = Offset.zero;
          }),
          child: paar,
        ),
      ),
    );
  }

  /// Höhe über dem Tisch: erst der Wurf, dann zwei kleinere Sprünge.
  static double _sprung(double t) {
    double bogen(double von, double bis, double hoehe) {
      final x = (t - von) / (bis - von);
      return hoehe * 4 * x * (1 - x);
    }

    if (t < 0.46) return 1.5 * (1 - math.pow(t / 0.46, 2).toDouble());
    if (t < 0.78) return bogen(0.46, 0.78, 0.42);
    return t < 1 ? bogen(0.78, 1, 0.1) : 0;
  }

  Widget _fall(BuildContext context, Wurf wurf, double kante, double hoch) {
    final ruhig = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    return Semantics(
      label: rundenTexte['ui.zug.${wurf.stufe.name}'],
      image: true,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(wurf.zeile),
          tween: Tween(begin: 0, end: 1),
          duration: ruhig ? Duration.zero : _flug,
          // Liegen die Würfel, klingt das Ergebnis: hell beim Erfolg, gedämpft beim
          // Teilerfolg. Je Wurf nur einmal, auch wenn das Ergebnis erneut erscheint.
          onEnd: () {
            if (_geklungen[wurf] == true) return;
            _geklungen[wurf] = true;
            switch (wurf.stufe) {
              case Stufe.erfolg:
                Klang.instanz.spiele('erfolg', laut: 0.8);
              case Stufe.teilerfolg:
                Klang.instanz.spiele('erfolg', laut: 0.45, tonhoehe: 0.84);
              case Stufe.pech:
                Klang.instanz.spiele('pech', laut: 0.7);
            }
          },
          builder: (context, wert, _) {
            final t = ruhig || _geklungen[wurf] == true ? 1.0 : wert;
            final rest = math.pow(1 - t, 2).toDouble();
            Widget fliegt(int i, int augen, double drall) => Transform.translate(
              offset: Offset((i == 0 ? -1.5 : 1.1) * rest * kante * 1.7, rest * hoch * 0.5),
              child: MWuerfel(
                groesse: kante,
                hoehe: _sprung(t),
                lage: WuerfelLage.um(x: rest * (i == 0 ? 15 : 12), y: rest * (i == 0 ? -7 : 9), z: rest * 4) * WuerfelLage.liegt(augen, drall: drall),
              ),
            );
            if (wurf.vonHand) {
              return Opacity(
                opacity: t,
                child: Transform.scale(
                  scale: 0.86 + 0.14 * t,
                  child: SizedBox(
                    width: kante * 3,
                    height: kante * 1.9,
                    child: FundBild(widget.fund?.was ?? '', 7, farbe: widget.fund?.farbe),
                  ),
                ),
              );
            }
            return Row(mainAxisSize: MainAxisSize.min, children: [fliegt(0, wurf.a, 0.6), fliegt(1, wurf.b, 0.28)]);
          },
        ),
      ),
    );
  }
}

/// Lässt [child] erst erscheinen, wenn die Würfel von [wurf] liegen. Ohne Wurf steht es sofort da.
class NachDemWurf extends StatelessWidget {
  const NachDemWurf({super.key, required this.wurf, required this.child});

  final Wurf? wurf;
  final Widget child;

  /// So lange fallen die Würfel, bis das Ergebnis dasteht.
  static Duration wann(BuildContext context, Wurf? wurf) =>
      wurf == null || _geklungen[wurf] == true || MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context) ? Duration.zero : _flug + const Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: wann(context, wurf),
      curve: const Interval(0.72, 1, curve: Curves.easeOutCubic),
      builder: (context, t, kind) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: kind),
      ),
      child: child,
    );
  }
}

/// Das Ergebnis eines Wurfs: ein schräger Balken in der Farbe der Stufe, daneben die Rechnung.
class Wurfwort extends StatelessWidget {
  const Wurfwort({super.key, required this.sitzung, required this.wurf, this.folge = true, this.gross = false});

  final PartySitzung sitzung;
  final Wurf wurf;

  /// Satz unter der Rechnung, was der Wurf bringt.
  final bool folge;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final (farbe, auf) = stufenFarben(context, wurf.stufe);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MMass.s16,
          runSpacing: MMass.s4,
          children: [
            Urteilsbalken(text: s.ui('ui.zug.${wurf.stufe.name}'), gut: wurf.stufe == Stufe.erfolg, farbe: farbe, auf: auf, groesse: gross ? (breit ? 58 : 40) : (breit ? 30 : 22)),
            Text(
              wurf.vonHand
                  ? switch ((s.selbstFragen, wurf.stufe == Stufe.erfolg)) {
                      (true, true) => oberflaeche.befragen_gut,
                      (true, false) => oberflaeche.befragen_halb,
                      (false, true) => oberflaeche.selbst_gefunden,
                      (false, false) => oberflaeche.selbst_mit_hilfe,
                    }
                  : s.ui('ui.zug.rechnung', {'a': '${wurf.a}', 'b': '${wurf.b}', 'mod': '${wurf.mod}', 'summe': '${wurf.summe}', 'anlauf': '${wurf.anlauf}'}),
              style: t.leise,
            ),
          ],
        ),
        if (wurf.garantie)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s4),
            child: Text(s.ui('ui.zug.garantie'), style: t.leise),
          ),
        if (folge) ...[
          const SizedBox(height: MMass.s8),
          Text(
            s.zug?.istAbstecher == true
                ? KartenTexte.erkundenFolge(wurf.stufe, const ZugParameter())
                : s.ui(s.zug?.istAuftakt == true ? 'ui.zug.auftakt_folge' : 'ui.zug.${wurf.stufe.name}_folge'),
            style: gross ? t.text.copyWith(fontSize: breit ? 21 : 17) : t.leise,
          ),
        ],
      ],
    );
  }
}

/// Der Probewurf des Auftakts: große Würfel, das Ergebnis und der Weg zur ersten Entscheidung.
class ProbewurfSzene extends StatelessWidget {
  const ProbewurfSzene({super.key, required this.sitzung, required this.wurf, required this.onWeiter});

  final PartySitzung sitzung;
  final Wurf wurf;
  final VoidCallback onWeiter;

  @override
  Widget build(BuildContext context) => MFilmszene(
    durchsichtig: true,
    marke: sitzung.ui('ui.zug.auftakt'),
    titel: sitzung.ui('ui.zug.wuerfel'),
    figuren: Wuerfelbuehne(wurf: wurf, fund: sitzung.handfund),
    text: NachDemWurf(
      wurf: wurf,
      child: Wurfwort(sitzung: sitzung, wurf: wurf, gross: true),
    ),
    aktionen: [MKnopf(text: sitzung.ui('ui.zug.auftakt_weiter'), onPressed: onWeiter)],
  );
}

/// Tischruf nach Pech: die gefallenen Würfel, darunter die Frage an den Tisch mit
/// „Nochmal“ und „Umweg“.
class TischrufTafel extends StatelessWidget {
  const TischrufTafel({super.key, required this.sitzung});
  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final wurf = s.zug!.wurf!;
    final verwischt = s.einfluss && s.zug!.verwischt;
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final rufKarten = kartenDerArt(s.vorrat, const {KartenArt.nochmal, KartenArt.umweg});
    return MFilmszene(
      durchsichtig: true,
      figuren: Wuerfelbuehne(wurf: wurf, fund: s.handfund),
      aktionen: [
        MKnopf(text: s.ui('ui.zug.nochmal'), onPressed: () => s.tischruf(Tischruf.nochmal)),
        MKnopf(text: s.ui('ui.zug.umweg_knopf'), art: MKnopfArt.zweit, onPressed: () => s.tischruf(Tischruf.umweg)),
      ],
      text: NachDemWurf(
        wurf: wurf,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // „Eine Marke dazu; danach Nochmal oder Umweg“ sagt sonst die Frage darunter noch einmal.
            Wurfwort(sitzung: s, wurf: wurf, gross: true, folge: verwischt || s.zug!.istAbstecher),
            const SizedBox(height: MMass.s16),
            MGanzwortText(s.ui(s.solo ? 'ui.solo.nach_pech' : 'ui.zug.tischruf'), style: t.ueberschrift.copyWith(fontSize: breit ? 32 : 23)),
            const SizedBox(height: MMass.s8),
            // „Dein Moment“ (Finale §3.4): Die Spur verwischt; der Tisch ruft nochmal oder einen Umweg.
            Text(s.ui(verwischt ? 'einfluss.verwischt' : 'ui.zug.pech_szene'), style: t.text),
            // Pech bringt eine Marke: Wer sie hat, soll es hier sehen, nicht erst beim nächsten Wurf.
            if (s.marken > 0) ...[
              const SizedBox(height: MMass.s8),
              KartenStand(icon: Icons.toll_rounded, text: s.ui('ui.zug.marken', {'zahl': '${s.marken}'})),
            ],
            if (s.einfluss) ...[const SizedBox(height: MMass.s8), Text(s.ui('einfluss.tischruf.nochmal'), style: t.leise), Text(s.ui('einfluss.tischruf.umweg'), style: t.leise)],
            if (s.hatKarten) ...[
              const SizedBox(height: MMass.s16),
              KartenHand(
                vorrat: s.vorrat,
                aktiv: rufKarten,
                hinweis: rufKarten.isEmpty ? null : KartenTexte.handTischruf,
                figurVon: s.kartenFigur,
                onTipp: (k) {
                  if (!s.vorrat.verfuegbar(k.id)) return;
                  if (k.art == KartenArt.nochmal) s.tischruf(Tischruf.nochmal, karte: k.id);
                  if (k.art == KartenArt.umweg) s.tischruf(Tischruf.umweg, karte: k.id);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Symbol einer Stufe. Keine Emoji-Schrift nötig: Auch das Gespenst ist auf
/// allen Plattformen gleich. Auf Papier in Tinte, auf dem Schreibtisch hell.
class StufenSymbol extends StatelessWidget {
  const StufenSymbol(this.stufe, {super.key, this.groesse = 24});
  final Stufe stufe;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return switch (stufe) {
      Stufe.erfolg => Icon(Icons.search_rounded, color: f.akzentHell, size: groesse),
      Stufe.teilerfolg => Icon(Icons.lightbulb_outline_rounded, color: f.papier, size: groesse),
      Stufe.pech => CustomPaint(
        size: Size.square(groesse),
        painter: _Gespenst(koerper: f.papier, augen: f.grund),
      ),
    };
  }
}

class _Gespenst extends CustomPainter {
  const _Gespenst({required this.koerper, required this.augen});

  final Color koerper;
  final Color augen;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final pfad = Path()
      ..moveTo(4, 21)
      ..lineTo(4, 10)
      ..cubicTo(4, -1, 20, -1, 20, 10)
      ..lineTo(20, 21)
      ..lineTo(16, 18)
      ..lineTo(12, 21)
      ..lineTo(8, 18)
      ..close();
    canvas.drawPath(pfad, Paint()..color = koerper);
    final auge = Paint()..color = augen;
    canvas.drawOval(const Rect.fromLTWH(8, 8, 2.5, 4), auge);
    canvas.drawOval(const Rect.fromLTWH(14, 8, 2.5, 4), auge);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Gespenst alt) => alt.koerper != koerper || alt.augen != augen;
}
