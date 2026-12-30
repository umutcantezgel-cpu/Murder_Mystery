import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/online_bausteine.dart' show MOnlineSilhouette;
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import '../einstimmungsbilder.dart';
import '../erzaehler_ausgabe.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../umhoeren/begruessung.dart';
import '../umhoeren/seite.dart';

/// Wie die übrigen Partybildschirme deutsch, auch ohne Lokalisierung im Baum.
L get _de => oberflaeche;

/// Einstimmung (Finale Schlosskeller, A-063, [PartySitzung.einstimmung]):
/// Vorgeschichte und Vorstellung zu Beginn der Einleitung, vor Vorspiel und
/// Diashow. Je Schritt genau ein Baustein.
///
/// - Oben Kapitelzähler („Vorgeschichte · 3 von 7“) und Kapiteltitel
///   ([EinstimmungSchritt.titel], nicht vorgelesen).
/// - Bei einer Figur die [VorstellungsKarte] für alle: Porträt, Name,
///   Rollentitel, Steckbrief-Satz und wer sie spielt. Das steht nie im
///   Vorlesetext.
/// - Darunter das [ErzaehlerFeld] mit genau der Kennung des Schritts: Die
///   Stimme liest wortgleich, am Tisch liegt der Text zugedeckt im Pult, am
///   Erzähler-Handy liest der Erzähler.
/// - Dahinter füllt zu jedem Baustein ein Bild aus der Spielwelt die Seite
///   ([einstimmungsbild]), der Text läuft als Untertitel.
/// - Allein geht man zu den Gästen hin und sagt Hallo ([Begruessung]), statt sie Seite für Seite zu lesen.
/// - „Weiter“ und „… überspringen“ drückt, wer leitet ([PartySitzung.einstimmungSteuerbar]).
class EinstimmungBildschirm extends StatefulWidget {
  const EinstimmungBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<EinstimmungBildschirm> createState() => _EinstimmungBildschirmState();
}

class _EinstimmungBildschirmState extends State<EinstimmungBildschirm> {
  PartySitzung get sitzung => widget.sitzung;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: sitzung, builder: (context, _) => _inhalt(context));

  Widget _inhalt(BuildContext context) {
    final s = sitzung;
    final schritt = s.einstimmung;
    if (schritt == null) return const SizedBox.shrink();
    final selbst = Begruessung.moeglich(context, s);
    if (selbst && !Umhoeren.lieberLesen) return Begruessung(key: const ValueKey('begruessung'), sitzung: s, onNacheinander: () => setState(() => Umhoeren.lieberLesen = true));
    final letzter = s.einstimmungNr >= s.einstimmungAnzahl - 1;
    final steuerbar = s.einstimmungSteuerbar;
    final wer = s.vorleserName.trim().isEmpty ? _de.vorleser_erzaehler : s.vorleserName.trim();
    final figur = schritt.figur;
    final bild = einstimmungsbild(s.daten, schritt.kennung, detektiv: s.einstellungen.detektiv, beschriftung: s.ui(schritt.titel));
    return PartyFussHinweis(
      text: steuerbar ? null : _de.einstimmung_fuehrt(wer),
      child: PartySzene(
        bild: bild,
        kulisse: 1 + s.einstimmungNr % 4,
        marke: einstimmungZaehler(schritt),
        titel: figur == null ? s.ui(schritt.titel) : null,
        figuren: figur == null ? null : VorstellungsKarte.fuer(s, figur, key: ValueKey('vorstellung-$figur')),
        onTippen: steuerbar && !letzter ? s.einstimmungWeiter : null,
        aktionen: [
          if (selbst)
            PartyKnopf(
              key: const ValueKey('einstimmung-selbst'),
              text: _de.begruessen_selbst,
              haupt: false,
              icon: Icons.directions_walk_rounded,
              onPressed: () => setState(() => Umhoeren.lieberLesen = false),
            ),
          if (!letzter)
            PartyKnopf(
              key: const ValueKey('einstimmung-ueberspringen'),
              text: einstimmungUeberspringenText(schritt.teil),
              haupt: false,
              icon: Icons.fast_forward_rounded,
              onPressed: steuerbar ? s.einstimmungUeberspringen : null,
            ),
          PartyKnopf(
            key: const ValueKey('einstimmung-weiter'),
            text: letzter ? (s.vorspielMorgen != null ? _de.einstimmung_zum_vorspiel : _de.rundgang_zur_einleitung) : _de.einstimmung_weiter,
            icon: Icons.arrow_forward_rounded,
            onPressed: steuerbar ? s.einstimmungWeiter : null,
          ),
        ],
        text: ErzaehlerFeld(sitzung: s, kennungen: [schritt.kennung], film: true),
      ),
    );
  }
}

/// Kapitelzähler eines Schritts: „Vorgeschichte · 3 von 7“.
String einstimmungZaehler(EinstimmungSchritt s) => _de.einstimmung_zaehler(
      s.teil == EinstimmungTeil.vorgeschichte ? _de.einstimmung_vorgeschichte : _de.einstimmung_vorstellung,
      '${s.nr}',
      '${s.von}',
    );

/// „Vorgeschichte überspringen“ bzw. „Vorstellung überspringen“.
String einstimmungUeberspringenText(EinstimmungTeil teil) =>
    teil == EinstimmungTeil.vorgeschichte ? _de.einstimmung_ueberspringen_vorgeschichte : _de.einstimmung_ueberspringen_vorstellung;

/// Die Karte einer vorgestellten Figur (oder des Detektivs): Porträt, Name,
/// Rollentitel, typischer Satz aus dem Steckbrief und darunter, wer sie am Tisch
/// spielt ([spieler]: „gespielt von …“, im Solo „Die App spielt …“). Nur
/// Öffentliches; gleich am Tisch und auf der Gastseite. Der Vorlesetext steht
/// nie darin.
class VorstellungsKarte extends StatelessWidget {
  const VorstellungsKarte({super.key, required this.look, required this.name, this.rolle, this.satz, this.spieler, this.akzent, this.marke});

  /// Die Karte der Figur [figur] an diesem Abend. Steht man selbst vor ihr, bleibt weg, wer sie spielt ([mitSpieler]).
  factory VorstellungsKarte.fuer(PartySitzung s, String figur, {Key? key, bool mitSpieler = true}) {
    final detektiv = figur == Besetzung.detektiv;
    LookDef? look;
    try {
      look = s.figurAussehen(figur);
    } catch (_) {
      look = null;
    }
    return VorstellungsKarte(
      key: key,
      look: look,
      name: detektiv ? s.ui('ui.einrichtung.detektiv_${s.einstellungen.detektiv}') : s.figurName(figur),
      rolle: detektiv ? null : s.figurTitel(figur),
      satz: s.daten.steckbriefe?.je[figur]?.satz,
      spieler: mitSpieler ? vorstellungSpieler(s, figur) : null,
      akzent: detektiv ? null : s.figurFarbe(figur),
    );
  }

  final LookDef? look;
  final String name;
  final String? rolle, satz;

  /// Wer die Figur spielt, fertig gesetzt; `null`: keine Zeile.
  final String? spieler;
  final Color? akzent;

  /// Etikett über dem Namen (Gast: „Du bist dran“), sonst nichts.
  final String? marke;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        key: const ValueKey('vorstellungskarte'),
        builder: (context, box) {
          // Zwischen anderem Inhalt (Gastseite): Kopf und Angaben nebeneinander.
          if (!box.hasBoundedHeight) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _bueste(context, 116),
                const SizedBox(width: MMass.s16),
                Expanded(child: _angaben(context, 30)),
              ],
            );
          }
          if (MRahmen.doppelseite(context)) {
            final groesse = (box.maxHeight * 1.02).clamp(120.0, 620.0);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: CustomPaint(
                    painter: _Schattenfeld(context.farben.grund),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: MFilmszene.ueberlappung - 12),
                      child: SingleChildScrollView(reverse: true, child: _angaben(context, 84)),
                    ),
                  ),
                ),
                const SizedBox(width: MMass.s32),
                SizedBox(width: groesse, child: OverflowBox(minHeight: 0, maxHeight: groesse, alignment: Alignment.bottomCenter, child: _bueste(context, groesse))),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: MMass.s12),
              Flexible(flex: 0, child: ConstrainedBox(constraints: BoxConstraints(maxHeight: box.maxHeight * 0.62), child: SingleChildScrollView(child: _angaben(context, 44)))),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, rest) {
                    final groesse = (rest.maxHeight * 0.97).clamp(60.0, 420.0);
                    return OverflowBox(minWidth: 0, minHeight: 0, maxHeight: groesse, maxWidth: groesse, alignment: Alignment.bottomCenter, child: _bueste(context, groesse));
                  },
                ),
              ),
            ],
          );
        },
      );

  Widget _bueste(BuildContext context, double groesse) => ExcludeSemantics(
        child: look == null
            ? MOnlineSilhouette(groesse: groesse, samen: 17)
            : LebendesPortrait(look: look!, size: groesse, stimmung: PortraitStimmung.freundlich, kante: akzent, accent: akzent ?? context.farben.akzent),
      );

  /// Name, Rolle, typischer Satz und wer sie spielt, gesetzt wie ein Vorspann.
  Widget _angaben(BuildContext context, double groesse) {
    final rolle = this.rolle, satz = this.satz, spieler = this.spieler, marke = this.marke;
    final gross = groesse > 60;
    const schatten = [Shadow(color: Color(0xCC000000), blurRadius: 14)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (marke != null) ...[
          Align(alignment: Alignment.centerLeft, child: MChip(marke, key: const ValueKey('vorstellung-marke'), icon: Icons.star_rounded, gefuellt: true)),
          const SizedBox(height: MMass.s8),
        ],
        if (rolle != null && rolle.isNotEmpty) Text(rolle.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: gross ? 24 : 17, letterSpacing: 1.4, color: context.farben.akzent, shadows: schatten)),
        MGanzeWorte(name, stil: context.schrift.titel.copyWith(fontSize: groesse, height: 0.98, shadows: schatten), minimum: 20),
        if (satz != null && satz.isNotEmpty) ...[
          SizedBox(height: gross ? MMass.s16 : MMass.s8),
          Text(
            oberflaeche.common_zitat(satz),
            key: const ValueKey('vorstellung-satz'),
            style: MRohSchrift.erzaehler.copyWith(fontSize: gross ? 25 : 18, height: 1.3, fontStyle: MKlareSchrift.kursive, shadows: schatten),
          ),
        ],
        if (spieler != null) ...[
          SizedBox(height: gross ? MMass.s12 : MMass.s8),
          Text(spieler, key: const ValueKey('vorstellung-spieler'), style: context.schrift.leise.copyWith(fontSize: gross ? 19 : 16, shadows: schatten)),
        ],
      ],
    );
  }
}

/// Wer [figur] an diesem Abend spielt, als Zeile der Vorstellungskarte:
/// „gespielt von …“ mit dem Namen am Tisch; spielt die App sie (Solo, online
/// ohne Gerät), „Die App spielt …“. Den Detektiv nennt die Zeile nur mit Namen.
/// Reihum ohne eingetragenen Namen gibt es keine Zeile (`null`).
String? vorstellungSpieler(PartySitzung s, String figur) {
  if (figur == Besetzung.detektiv) {
    final n = s.detektivName.trim();
    return n.isEmpty ? null : _de.einstimmung_gespielt_von(n);
  }
  final n = s.solo ? '' : (s.namen[figur] ?? '').trim();
  if (n.isNotEmpty) return _de.einstimmung_gespielt_von(n);
  return s.solo || s.online ? _de.einstimmung_app_spielt(s.figurName(figur)) : null;
}

/// Ein weicher Schatten links unten: Name und Satz stehen auch vor einem hellen Boden gut lesbar da.
class _Schattenfeld extends CustomPainter {
  const _Schattenfeld(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas c, Size size) {
    final feld = Rect.fromCenter(center: Offset(size.width * 0.16, size.height * 0.72), width: size.width * 2.1, height: size.height * 1.7);
    c.drawOval(
      feld,
      Paint()
        ..shader = RadialGradient(
          colors: [farbe.withValues(alpha: 0.8), farbe.withValues(alpha: 0.62), farbe.withValues(alpha: 0)],
          stops: const [0, 0.45, 1],
          transform: _Oval(feld),
        ).createShader(Rect.fromCircle(center: feld.center, radius: feld.width / 2)),
    );
  }

  @override
  bool shouldRepaint(_Schattenfeld alt) => alt.farbe != farbe;
}

/// Drückt einen runden Verlauf auf die Höhe von [feld].
class _Oval extends GradientTransform {
  const _Oval(this.feld);

  final Rect feld;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) => Matrix4.identity()
    ..translateByDouble(0, feld.center.dy, 0, 1)
    ..scaleByDouble(1, feld.height / feld.width, 1, 1)
    ..translateByDouble(0, -feld.center.dy, 0, 1);
}
