import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../ersthinweis.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../tischumschlaege.dart';

/// Gruppenwahl reihum und verdeckt (F4-BAUMEISTER-04, Master 7.8, E-025).
/// Jede besetzte Rolle wählt geheim zwischen zwei Handlungen; das
/// Geburtstagskind wählt nicht mit. Keine Ansicht zeigt eine Stimmenzahl oder
/// was jemand gewählt hat.
///
/// Offen steht groß da, wer dran ist, darunter die Runde mit einem Haken für
/// alle, die gewählt haben. Verdeckt stehen die zwei Handlungen nebeneinander.
/// Sie sehen für jede Rolle gleich aus; nur der Wortlaut der Wahl B ist bei der
/// Täterrolle die Sabotage (E-041). Am Ende liegen alle Umschläge versiegelt da.
class GruppenwahlBildschirm extends StatefulWidget {
  const GruppenwahlBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<GruppenwahlBildschirm> createState() => _GruppenwahlBildschirmState();
}

class _GruppenwahlBildschirmState extends State<GruppenwahlBildschirm> {
  /// Gewählte Handlung der verdeckten Ansicht: `true` ist A (kooperativ), `false` ist B.
  bool? _kooperativ;

  /// Der Bildschirm ist gerade zugedeckt worden; der Hinweis bleibt bis zur nächsten Person.
  bool _zugedecktEben = false;

  PartySitzung get s => widget.sitzung;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final v = s.verdeckt;
          if (v != null) return _verdeckt(v);
          final offen = s.offeneWaehler;
          return offen.isEmpty ? _alleGewaehlt() : _dran(offen);
        },
      );

  String get _runde => s.ui('ui.allgemein.runde', {'nr': '${s.runde}'});

  /// Wer ist als Nächstes dran: Gerät weitergeben, dann ansehen.
  Widget _dran(List<String> offen) {
    final r = offen.first;
    final breit = MRahmen.doppelseite(context);
    return PartySzene(
      kulisse: 3,
      offen: 0.8,
      marke: _runde,
      titel: s.ui('ui.gruppenwahl.titel'),
      figuren: Gespraechsbuehne(sprecher: s.figurAussehen(r), farbe: s.figurFarbe(r)),
      aktionen: [PartyKnopf(text: s.ui('ui.verdeckt.frage', {'name': s.spielerName(r)}), icon: Icons.visibility_rounded, onPressed: () => _aufdecken(r))],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ErstHinweis(Ersthinweis.wahl, solo: s.solo, rand: const EdgeInsets.only(bottom: MMass.s16)),
          if (_zugedecktEben)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: Row(
                children: [
                  Icon(Icons.visibility_off_rounded, size: 20, color: context.farben.akzent),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.ui('ui.verdeckt.neutral'), style: context.schrift.text.copyWith(color: context.farben.akzentHell))),
                ],
              ),
            ),
          MGanzeWorte(s.ui('ui.verdeckt.weitergeben', {'name': s.spielerName(r)}), stil: context.schrift.titel.copyWith(fontSize: breit ? 50 : 30, height: 1.02)),
          const SizedBox(height: MMass.s8),
          Text(s.ui(s.solo ? 'ui.solo.gruppenwahl' : 'ui.gruppenwahl.erklaerung'), style: context.schrift.text),
          const SizedBox(height: MMass.s16),
          _verzeichnis(offen),
        ],
      ),
    );
  }

  /// Alle haben gewählt: Die Umschläge sind zu und versiegelt.
  Widget _alleGewaehlt() => PartySzene(
        kulisse: 3,
        offen: 0.8,
        marke: _runde,
        titel: s.ui('ui.gruppenwahl.titel'),
        figuren: Padding(
          padding: const EdgeInsets.only(top: MMass.s24, bottom: MFilmszene.ueberlappung - 20),
          child: LayoutBuilder(
            builder: (context, box) => Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: box.maxWidth.clamp(0.0, 980.0),
                  child: Tischumschlaege(
                    siegel: AkteStil.fuer(s.daten.fall).sigel,
                    umschlaege: [
                      for (final r in s.besetzt)
                        Tischumschlag(rolle: r, name: s.spielerName(r), look: s.figurAussehen(r), farbe: s.figurFarbe(r), zu: true, zustand: s.ui('ui.gruppenwahl.hat_gewaehlt')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        aktionen: [PartyKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)],
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MGanzeWorte(s.ui('ui.gruppenwahl.alle'), stil: MRohSchrift.erzaehler.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 21)),
            const SizedBox(height: MMass.s8),
            Text(s.ui(s.solo ? 'ui.solo.gruppenwahl' : 'ui.gruppenwahl.erklaerung'), style: context.schrift.leise),
          ],
        ),
      );

  /// Die Runde am Tisch: wer schon gewählt hat und wer noch offen ist, nie was.
  Widget _verzeichnis(List<String> offen) => Wrap(
        spacing: MMass.s16,
        runSpacing: MMass.s8,
        children: [for (final r in s.besetzt) _Waehler(key: ValueKey(r), sitzung: s, rolle: r, gewaehlt: !offen.contains(r), dran: offen.first == r)],
      );

  /// Verdeckte Ansicht der Person [v]: zwei Handlungen, A zuerst.
  Widget _verdeckt(String v) {
    final w = s.wahl(v);
    final felder = [
      (marke: s.ui('ui.rollen.wahl_a'), text: w.a, wert: true),
      (marke: s.ui('ui.rollen.wahl_b'), text: w.b, wert: false),
    ];
    return PartySzene(
      kulisse: 3,
      offen: 0.6,
      marke: s.rundenName,
      titel: s.spielerName(v),
      textBreite: 1080,
      figuren: Gespraechsbuehne(sprecher: s.figurAussehen(v), farbe: s.figurFarbe(v)),
      aktionen: [
        PartyKnopf(text: s.ui('ui.verdeckt.schliessen'), haupt: false, onPressed: _schliessen),
        PartyKnopf(text: s.ui('ui.gruppenwahl.bestaetigen'), onPressed: _kooperativ == null ? null : () => _bestaetigen(v)),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzeWorte(s.ui('ui.gruppenwahl.frage'), stil: context.schrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 44 : 28, height: 1.02)),
          const SizedBox(height: 4),
          Text(s.ui('ui.gruppenwahl.tippen'), style: context.schrift.leise),
          const SizedBox(height: MMass.s12),
          LayoutBuilder(
            builder: (context, box) {
              final nebeneinander = box.maxWidth >= 640 && MediaQuery.textScalerOf(context).scale(1) < 1.5;
              final breite = nebeneinander ? (box.maxWidth - MMass.s16) / 2 : box.maxWidth;
              // Beide Handlungen in derselben Schrift: Reicht die Breite für ein langes Wort nicht,
              // werden beide gleich kleiner (gleiche Gestalt, E-041).
              final stil = MRohSchrift.erzaehler.copyWith(fontSize: nebeneinander ? 21 : 18, height: 1.3);
              final groesse = [for (final f in felder) ganzeWorteGroesse(context, f.text, stil, breite - _Handlung.rand)].reduce((a, b) => a < b ? a : b);
              final karten = [
                for (final f in felder)
                  _Handlung(
                    marke: f.marke,
                    text: f.text,
                    stil: stil.copyWith(fontSize: groesse),
                    gewaehlt: _kooperativ == f.wert,
                    onTippen: () => setState(() => _kooperativ = f.wert),
                  ),
              ];
              return nebeneinander
                  ? IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: karten[0]), const SizedBox(width: MMass.s16), Expanded(child: karten[1])]))
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [karten[0], const SizedBox(height: MMass.s12), karten[1]]);
            },
          ),
        ],
      ),
    );
  }

  /// Die gewählte Handlung geht als Stimme ein; danach ist der Bildschirm zugedeckt.
  void _bestaetigen(String v) {
    final k = _kooperativ;
    if (k == null) return;
    setState(() {
      _kooperativ = null;
      _zugedecktEben = true;
    });
    s.stimme(v, kooperativ: k);
  }

  /// Zudecken ohne Wahl: Die Person bleibt offen.
  void _schliessen() {
    setState(() {
      _kooperativ = null;
      _zugedecktEben = true;
    });
    s.verdecken();
  }

  /// Die verdeckte Ansicht einer Person öffnen; eine Wahl von vorher ist vergessen.
  void _aufdecken(String r) {
    setState(() {
      _kooperativ = null;
      _zugedecktEben = false;
    });
    s.zeigeVerdeckt(r);
  }
}

/// Eine der zwei Handlungen: Kennung, Wortlaut, bei der Wahl im vollen Signal der Seite.
///
/// Für den Bildschirmleser ist sie ein Knopf mit dem Wortlaut als Namen und dem
/// Zustand „angekreuzt“; die Kennung ist nur gezeichnet.
class _Handlung extends StatefulWidget {
  const _Handlung({required this.marke, required this.text, required this.stil, required this.gewaehlt, required this.onTippen});

  /// Innenabstand links und rechts zusammen.
  static const rand = 60.0;

  final String marke;
  final String text;

  /// Schrift des Wortlauts (für beide Handlungen gleich).
  final TextStyle stil;
  final bool gewaehlt;
  final VoidCallback onTippen;

  @override
  State<_Handlung> createState() => _HandlungState();
}

class _HandlungState extends State<_Handlung> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final f = context.farben, an = widget.gewaehlt;
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: an,
        inMutuallyExclusiveGroup: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTippen,
            onHover: (n) => setState(() => _nah = n),
            onFocusChange: (n) => setState(() => _nah = n),
            splashFactory: NoSplash.splashFactory,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: MBewegung.schnell(context),
              constraints: const BoxConstraints(minHeight: 84),
              decoration: ShapeDecoration(
                color: an ? f.signal : f.flaeche.withValues(alpha: 0.94),
                shape: MSchraege(schraege: 18, side: BorderSide(color: an ? f.signal : (_nah ? f.papier : Colors.white.withValues(alpha: 0.3)), width: 2)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, _Handlung.rand - 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        Expanded(child: Text(widget.marke, style: MRohSchrift.knopf.copyWith(fontSize: 17, color: an ? f.signalAuf : f.akzent))),
                        Icon(an ? Icons.check_circle_rounded : Icons.circle_outlined, size: 24, color: an ? f.signalAuf : f.papierLeise),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.text, style: widget.stil.copyWith(color: an ? f.signalAuf : f.papier)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Name am Tisch: kleine Büste und ein Haken (schon gewählt) oder ein
/// leerer Kreis (noch offen). Wer dran ist, steht hell da.
class _Waehler extends StatelessWidget {
  const _Waehler({super.key, required this.sitzung, required this.rolle, required this.gewaehlt, required this.dran});

  final PartySitzung sitzung;
  final String rolle;
  final bool gewaehlt;
  final bool dran;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return Semantics(
      container: true,
      label: '${sitzung.spielerName(rolle)}, ${sitzung.ui(gewaehlt ? 'ui.gruppenwahl.hat_gewaehlt' : 'ui.gruppenwahl.offen')}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MPortrait(look: sitzung.figurAussehen(rolle), groesse: 44, akzent: sitzung.figurFarbe(rolle)),
          const SizedBox(width: 8),
          Flexible(child: Text(sitzung.spielerName(rolle), style: context.schrift.text.copyWith(color: dran || gewaehlt ? f.papier : f.papierLeise))),
          const SizedBox(width: 6),
          Icon(gewaehlt ? Icons.check_circle_rounded : Icons.circle_outlined, size: 20, color: gewaehlt ? f.akzent : f.papierLeise),
        ],
      ),
    );
  }
}
