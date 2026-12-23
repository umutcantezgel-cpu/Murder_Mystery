import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../abend_karte.dart';
import '../daten.dart';
import '../erzaehler_ausgabe.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../rundgang_karte.dart';
import '../sitzung.dart';
import 'erzaehlerpult.dart';

/// Wie die übrigen Partybildschirme deutsch, auch ohne Lokalisierung im Baum.
L get _de => oberflaeche;

/// Vorspiel (18:00, vor der Diashow der Einleitung) und Morgen (07:00, nach
/// der Auflösung) im langen Abend (M7b, [PartySitzung.rundgang]): ein Rundgang
/// über die Welt-Ebenen.
///
/// - Die Szene ([RundgangKarte]) füllt die Seite: Der Detektiv geht zu jeder
///   Station, Figuren der Station stehen dort; Tore und Licht folgen der
///   Uhrzeit (am Morgen draußen Tageslicht).
/// - Darüber Titel und Vorlesetext wie Untertitel ([RundgangVorlesen]). Wer
///   nicht vorliest, sieht stattdessen höchstens drei Stichpunkte (R17).
/// - „Nächste Station“ und „Rundgang überspringen“ drückt, wer leitet
///   ([PartySitzung.rundgangSteuerbar]); nach der letzten Station geht es zur
///   Diashow bzw. zum Schlussbild.
///
/// Ohne Ebenen (Laden gescheitert) bleiben Karte und Text: Der Abend hängt nie
/// an der Grafik.
class RundgangBildschirm extends StatefulWidget {
  const RundgangBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  /// Lädt Ebenen und Szenarien der Akte; Tests setzen eine Quelle aus den Repo-Dateien.
  @visibleForTesting
  static Future<(WeltEbenen, Map<String, ScenarioDef>)> Function(PartyDaten daten) weltLaden = (d) => AbendKarte.ladeWelt(rootBundle, d);

  /// Die Karte des laufenden Rundgangs, sonst `null`. Nur zum Lesen: Das
  /// Entwickler-Skript wartet daran, bis der Detektiv angekommen ist; Tests
  /// prüfen Lage, Licht und Figuren.
  static final ValueNotifier<RundgangKarte?> letzteKarte = ValueNotifier(null);

  @override
  State<RundgangBildschirm> createState() => _RundgangBildschirmState();
}

class _RundgangBildschirmState extends State<RundgangBildschirm> {
  PartySitzung get s => widget.sitzung;

  RundgangKarte? _karte;
  RundgangTeil? _teil;
  int _gezeigt = -1;
  bool _ladeFehler = false;
  bool _entsorgt = false;

  @override
  void initState() {
    super.initState();
    s.addListener(_geaendert);
    unawaited(_laden());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte?.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    _entsorgt = true;
    s.removeListener(_geaendert);
    final k = _karte;
    if (RundgangBildschirm.letzteKarte.value == k) RundgangBildschirm.letzteKarte.value = null;
    if (k != null) unawaited(k.dispose());
    super.dispose();
  }

  Future<void> _laden() async {
    final teil = s.rundgang;
    final v = s.vorspielMorgen;
    if (teil == null || v == null) return;
    try {
      final (welt, szenarien) = await RundgangBildschirm.weltLaden(s.daten);
      if (_entsorgt || !mounted) return;
      final k = RundgangKarte(s.daten, welt, szenarien, v.rundgang(teil), station: s.rundgangStation, detektivName: s.personAmTisch(Besetzung.detektiv))
        ..bewegungReduziert = MBewegung.ruhig(context);
      setState(() {
        _karte = k;
        _teil = teil;
      });
      RundgangBildschirm.letzteKarte.value = k;
      _geaendert();
    } catch (e) {
      debugPrint('PARTY rundgang ohne Karte: $e');
      if (!_entsorgt && mounted) setState(() => _ladeFehler = true);
    }
  }

  /// Neue Station: Der Detektiv geht hin. Wechselt der Rundgang selbst (nach
  /// dem Fortsetzen), zeigt der Bildschirm dessen Karte erst beim Neuaufbau.
  void _geaendert() {
    final k = _karte;
    if (k == null || _entsorgt || s.rundgang != _teil) return;
    final nr = s.rundgangStation;
    if (nr == _gezeigt) return;
    _gezeigt = nr;
    unawaited(k.geheZu(nr));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: s, builder: (context, _) => _inhalt(context));

  Widget _inhalt(BuildContext context) {
    final teil = s.rundgang;
    final station = s.rundgangAktuell;
    final text = s.rundgangText;
    if (teil == null || station == null || text == null) return const SizedBox.shrink();
    final n = s.rundgangStationen.length;
    final nr = s.rundgangStation.clamp(0, n - 1);
    final letzte = nr >= n - 1;
    final steuerbar = s.rundgangSteuerbar;
    final teilName = teil == RundgangTeil.vorspiel ? _de.rundgang_vorspiel : _de.rundgang_morgen;
    final wer = s.vorleserName.trim().isEmpty ? _de.vorleser_erzaehler : s.vorleserName.trim();
    final offen = s.istVorleser && (!s.erzaehlerAmPult || s.pultOffen);
    return PartyFussHinweis(
      text: steuerbar ? null : _de.rundgang_fuehrt(wer),
      child: PartySzene(
        bild: _kartenBild(context),
        marke: '${_de.rundgang_marke(teilName, '${station.zeit}')} · ${_de.rundgang_station('${nr + 1}', '$n')}',
        titel: text.titel,
        onTippen: steuerbar && !letzte ? s.rundgangWeiter : null,
        text: MAbschnittswechsel(
          child: Column(
            key: ValueKey('rundgang-${teil.name}-$nr'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!offen) ...[RundgangPunkte(key: ValueKey('rundgang-karte-${teil.name}-$nr'), punkte: text.punkte), const SizedBox(height: MMass.s16)],
              RundgangVorlesen(
                key: ValueKey('rundgang-vorlesen-${teil.name}-$nr'),
                sitzung: s,
                text: text.vorlesen,
                kennung: 'rundgang.${station.texte.firstWhere((t) => identical(t.$2, text)).$1.replaceAll('/', '.')}',
              ),
            ],
          ),
        ),
        aktionen: [
          PartyKnopf(
            key: const ValueKey('rundgang-weiter'),
            text: letzte ? (teil == RundgangTeil.vorspiel ? _de.rundgang_zur_einleitung : _de.rundgang_zum_schluss) : _de.rundgang_weiter,
            icon: Icons.arrow_forward_rounded,
            onPressed: steuerbar ? s.rundgangWeiter : null,
          ),
          if (!letzte)
            PartyKnopf(
              key: const ValueKey('rundgang-ueberspringen'),
              text: _de.rundgang_ueberspringen,
              haupt: false,
              icon: Icons.fast_forward_rounded,
              onPressed: steuerbar ? s.rundgangUeberspringen : null,
            ),
        ],
      ),
    );
  }

  /// Die Szene füllt die Seite; solange sie lädt (oder ohne Ebenen) eine ruhige Fläche.
  Widget _kartenBild(BuildContext context) {
    final f = MFarben.von(context);
    final k = _karte;
    return Semantics(
      label: _de.rundgang_karte_semantik,
      container: true,
      child: ColoredBox(
        color: f.nachtOben,
        child: k == null
            ? Center(
                child: _ladeFehler
                    ? Icon(Icons.map_outlined, color: f.linieStark, size: 40)
                    : const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(color: Keller.kerze, strokeWidth: 3)),
              )
            : LayoutBuilder(
                builder: (context, box) => GameView(
                  key: const ValueKey('rundgang-szene'),
                  session: k,
                  steuerung: false,
                  kameraPassend: true,
                  // Unten liest jemand vor.
                  sichtRand: SzenenRand(oben: MRahmen.doppelseite(context) ? 90 : 80, unten: box.maxHeight * 0.42),
                  umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                ),
              ),
      ),
    );
  }
}

/// Die Stichpunkte einer Station (R17: höchstens drei, nie der Vorlesetext) für alle, die
/// nicht vorlesen. Gleich am Tisch und auf der Gastseite.
class RundgangPunkte extends StatelessWidget {
  const RundgangPunkte({super.key, required this.punkte});

  final List<String> punkte;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [for (final p in punkte) Strichpunkt(p, stil: context.schrift.text.copyWith(fontSize: 18, height: 1.35))],
  );
}

/// Der Vorlesetext einer Station, nur für den Vorleser-Sitz (wie
/// [ErzaehlerFeld]): Wer nicht vorliest, sieht, wer liest; sitzt reihum ein
/// Erzähler am Tisch, liegt der Text zugedeckt im Pult. Im Solo und ohne
/// Erzähler steht er offen unter der Karte; ab dem Finale lesen alle.
class RundgangVorlesen extends StatelessWidget {
  const RundgangVorlesen({super.key, required this.sitzung, required this.text, required this.kennung});

  final PartySitzung sitzung;
  final String text;

  /// Kennung der Aufnahme dazu.
  final String kennung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    if (!s.istVorleser) {
      final wer = s.vorleserName.trim().isEmpty ? _de.vorleser_erzaehler : s.vorleserName.trim();
      final amHandy = s.begleitung?.liest ?? false;
      return VorleserKarte(
        name: s.vorleserName,
        texte: 1,
        hinweis: s.uebernahmeFrist
            ? _de.vorleser_frist(wer)
            : amHandy
            ? _de.begleiter_handy_hinweis(wer)
            : null,
      );
    }
    if (s.erzaehlerAmPult && !s.pultOffen) return ErzaehlerpultZu(sitzung: s, texte: 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Gesprochenes(key: const ValueKey('rundgang-vorlesetext'), sitzung: s, kennung: kennung, text: text),
        if (s.erzaehlerAmPult && erzaehltextOffen(s)) ...[const SizedBox(height: MMass.s12), ErzaehlerpultZudecken(sitzung: s)],
      ],
    );
  }
}
