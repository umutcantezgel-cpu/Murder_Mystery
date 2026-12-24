import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'bildschirme/erzaehlerpult.dart';
import 'party_stil.dart';
import 'sitzung.dart';
import 'stimme.dart';

/// Wie die übrigen Partybildschirme deutsch, auch ohne Lokalisierung im Baum.
L get _de => oberflaeche;

/// Wortgleich-Prüfung (Master 7.12): Ein Vorlesetext gilt nur, wenn er dem
/// Baustein [kennung] entspricht. Unbekannte Kennungen sind nie wortgleich.
bool wortgleich(PartySitzung s, String kennung, String text) => s.hatText(kennung) && text == s.text(kennung);

/// Steht der Erzähltext dieses Schritts auf diesem Gerät offen? Nur auf dem
/// Vorleser-Sitz ([PartySitzung.istVorleser]) und, sitzt an einem Gerät ein
/// Erzähler mit am Tisch, nur bei offenem Pult ([PartySitzung.pultOffen]).
/// Bildschirme, die Erzähltext selbst setzen (Resümee), fragen hier.
bool erzaehltextOffen(PartySitzung s) => s.istVorleser && (!s.erzaehlerAmPult || s.pultOffen);

/// Erzählerfeld (F4-BAUMEISTER-05, Master 7.12): zeigt die Bausteine [kennungen]
/// wortgleich als Text. Ist die Erzählerstimme an, liest es sie nacheinander vor,
/// aber nur, wenn der Wortlaut stimmt.
///
/// Vorleser-Sitz (Langer Abend M3): Den Text sieht nur, wer vorliest
/// ([erzaehltextOffen]). Ein Gerät, das nicht vorliest, zeigt die
/// [VorleserKarte]; mit Erzähler am Tisch liegt der Text zugedeckt im
/// Erzählerpult ([ErzaehlerpultZu]), bis der Erzähler hinschaut. Ohne Erzähler
/// und im Solo bleibt der Text immer sichtbar.
///
/// Diashow (M4): Mit [nur] steht nur ein Baustein da, der zum laufenden Bild;
/// die Stimme liest ab ihm weiter und meldet jeden Baustein über
/// [onBaustein], damit Bild und Text zusammen weiterschalten.
class ErzaehlerFeld extends StatefulWidget {
  const ErzaehlerFeld({super.key, required this.sitzung, required this.kennungen, this.verborgen = const {}, this.zudecken = true, this.nur, this.onBaustein, this.vorher, this.kopfImBlatt, this.film = false, this.spalte = false, this.nebeneinander = false, this.absaetze, this.absatz});

  final PartySitzung sitzung;

  /// Baustein-Kennungen in Lesereihenfolge.
  final List<String> kennungen;

  /// Kennungen, die der Bildschirm selbst zeigt (z. B. die Rückblende als
  /// Erinnerung): sie bekommen hier keine Tafel, werden aber vorgelesen.
  final Set<String> verborgen;

  /// Am offenen Pult „Gelesen, zudecken“ unter den Tafeln zeigen. `false`, wenn
  /// der Bildschirm den Text selbst unter das Feld setzt (Resümee) und den
  /// Knopf ([ErzaehlerpultZudecken]) danach stellt.
  final bool zudecken;

  /// Der Text steht groß als Untertitel einer Filmszene ([PartySzene]).
  final bool film;

  /// Am PC steht der Text der Filmszene in einer Spalte neben dem Bild ([PartySzene.bildDaneben]).
  final bool spalte;

  /// Auf dem PC liegen ab drei Tafeln alle nach der ersten in zwei oder drei Spalten. Für Runden mit
  /// mehreren kurzen Berichten: So stehen die Fragen und Gespräche darunter gleich mit im Bild.
  final bool nebeneinander;

  /// Der gezeigte Text in Absätzen, einer je Bild. Der Absatz [absatz] steht hell, die anderen treten
  /// zurück; er rollt von selbst ins Bild.
  final List<String>? absaetze;
  final ValueListenable<int>? absatz;

  /// Nur dieser Baustein (Index in [kennungen]) bekommt eine Tafel; vorgelesen
  /// wird ab ihm. `null`: alle.
  final int? nur;

  /// Die Stimme beginnt den Baustein mit diesem Index in [kennungen].
  final ValueChanged<int>? onBaustein;

  /// Steht über der Tafel eines Bausteins, etwa wen er betrifft. Bleibt sichtbar,
  /// auch wenn der Text zugedeckt ist oder jemand anderes vorliest.
  final Widget? Function(String kennung)? vorher;

  /// Ersetzt [vorher], wenn die Tafeln in Spalten liegen: derselbe Kopf, aber mit auf dem Blatt des Bausteins.
  final Widget? Function(String kennung)? kopfImBlatt;

  @override
  State<ErzaehlerFeld> createState() => _ErzaehlerFeldState();
}

class _ErzaehlerFeldState extends State<ErzaehlerFeld> with SingleTickerProviderStateMixin {
  /// Einblenden der Tafeln: 400 ms insgesamt, jede Tafel etwas später.
  late final AnimationController _einblenden = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  late final Stimme _stimme = Stimme.erzeugen();

  /// Nummer des laufenden Vorlesens; ein älterer Lauf bricht ab.
  int _lauf = 0;

  /// Läuft gerade eine Äußerung dieses Feldes?
  bool _spricht = false;

  /// Baustein (Index in den Kennungen), den die Stimme gerade liest.
  int? _liest;

  PartySitzung get s => widget.sitzung;

  /// Die Kennungen, zu denen es einen Baustein gibt. Unbekannte fallen weg,
  /// nie tritt ein Ersatztext an ihre Stelle.
  List<String> get _bekannte => [
        for (final k in widget.kennungen)
          if (s.hatText(k)) k,
      ];

  @override
  void initState() {
    super.initState();
    _einblenden.forward();
    s.addListener(_offenGeaendert);
    _offen = erzaehltextOffen(s);
    // Nach dem ersten Aufbau liest das Feld, wenn die Stimme an ist.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && s.stimmeAn && _offen) unawaited(_vorlesen());
    });
  }

  /// War der Text beim letzten Blick offen (Vorleser, Pult offen)?
  bool _offen = false;

  /// Öffnet sich das Pult oder wechselt der Vorleser, liest die Stimme neu; schließt
  /// es sich, verstummt sie.
  void _offenGeaendert() {
    final jetzt = erzaehltextOffen(s);
    if (jetzt == _offen || !mounted) return;
    setState(() => _offen = jetzt);
    if (jetzt) {
      _einblenden.forward(from: 0);
      if (s.stimmeAn) unawaited(_vorlesen());
    } else {
      _lauf++;
      if (_spricht) _stimme.stopp();
      _spricht = false;
    }
  }

  @override
  void didUpdateWidget(covariant ErzaehlerFeld alt) {
    super.didUpdateWidget(alt);
    if (alt.sitzung != widget.sitzung) {
      alt.sitzung.removeListener(_offenGeaendert);
      widget.sitzung.addListener(_offenGeaendert);
      _offen = erzaehltextOffen(s);
    }
    if (!listEquals(alt.kennungen, widget.kennungen)) {
      _einblenden.forward(from: 0);
      if (s.stimmeAn && _offen) unawaited(_vorlesen());
    } else if (alt.nur != widget.nur) {
      _einblenden.forward(from: 0);
      // Weitergeschaltet von Hand: ab dem neuen Baustein lesen. Hat die Stimme selbst
      // weitergeschaltet ([onBaustein]), liest sie schon dort.
      if (s.stimmeAn && _offen && widget.nur != _liest) unawaited(_vorlesen());
    }
  }

  @override
  void dispose() {
    s.removeListener(_offenGeaendert);
    _lauf++;
    if (_spricht) _stimme.stopp();
    _spricht = false;
    _einblenden.dispose();
    super.dispose();
  }

  /// Erzählerstimme an oder aus. Aus bricht das Vorlesen sofort ab.
  void _schalte(bool an) {
    setState(() {
      s.stimmeAn = an;
    });
    if (an) {
      unawaited(_vorlesen());
    } else {
      _lauf++;
      _spricht = false;
      _stimme.stopp();
    }
  }

  /// Liest alle Bausteine nacheinander vor (mit [ErzaehlerFeld.nur] ab
  /// diesem). Jeder Text wird vorher auf Wortgleichheit geprüft; was nicht
  /// passt, bleibt beim Bildschirmtext.
  Future<void> _vorlesen() async {
    final lauf = ++_lauf;
    _stimme.stopp();
    _liest = null;
    if (!_stimme.verfuegbarFuer(s.daten.fall)) return;
    final kennungen = widget.kennungen;
    for (var i = widget.nur ?? 0; i < kennungen.length; i++) {
      final k = kennungen[i];
      if (!s.hatText(k)) continue;
      final text = s.text(k);
      if (!_gilt(lauf)) return;
      if (!wortgleich(s, k, text)) continue;
      // Ohne Aufnahme und Gerätestimme bleibt dieser Text beim Bildschirm, der nächste kommt trotzdem.
      if (widget.nur == null && !_stimme.kann(s.daten.fall, k, text)) continue;
      _spricht = true;
      _liest = i;
      // Der erste Baustein eines Laufs steht schon da; gemeldet wird erst der nächste
      // (nach dem Vorlesen, nie mitten im Aufbau).
      if (i != (widget.nur ?? 0)) widget.onBaustein?.call(i);
      final ok = await _stimme.sprichBaustein(s.daten.fall, k, text);
      if (lauf == _lauf) _spricht = false;
      if (!ok) return;
    }
  }

  /// Gilt dieser Lauf noch? Nach Abbau, Abschalten, einem neuen Lauf oder
  /// zugedecktem Text nicht mehr.
  bool _gilt(int lauf) => mounted && lauf == _lauf && s.stimmeAn && erzaehltextOffen(s);

  @override
  Widget build(BuildContext context) {
    final kennungen = _bekannte;
    final vorher = [
      for (final k in kennungen)
        ?widget.vorher?.call(k),
    ];
    if (vorher.isEmpty || (s.istVorleser && !(s.erzaehlerAmPult && !s.pultOffen))) return _feld(context, kennungen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [_feld(context, kennungen), const SizedBox(height: 12), ...vorher],
    );
  }

  Widget _feld(BuildContext context, List<String> kennungen) {
    // Vorleser-Sitz (M3): Wer nicht vorliest, sieht nur, dass vorgelesen wird.
    if (!s.istVorleser) {
      if (kennungen.isEmpty) return const SizedBox.shrink();
      final wer = s.vorleserName.trim().isEmpty ? _de.vorleser_erzaehler : s.vorleserName.trim();
      final begleitung = s.begleitung;
      final amHandy = begleitung?.liest ?? false;
      final karte = VorleserKarte(
        name: s.vorleserName,
        texte: kennungen.length,
        // Ist der Erzähler getrennt, übernimmt dieses Gerät nach einer Frist
        // (online); reihum liest er mit dem Erzähler-Begleiter am Handy.
        hinweis: s.uebernahmeFrist
            ? _de.vorleser_frist(wer)
            : amHandy
                ? _de.begleiter_handy_hinweis(wer)
                : null,
      );
      if (begleitung == null || !amHandy) return karte;
      // Reihum lässt sich das Handy jederzeit ablösen: wieder das Pult.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          karte,
          const SizedBox(height: MMass.s8),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(
              key: const ValueKey('begleiter-pult'),
              text: _de.begleiter_beenden,
              art: MKnopfArt.zweit,
              icon: Icons.menu_book_rounded,
              onPressed: begleitung.schliessen,
            ),
          ),
        ],
      );
    }
    if (s.erzaehlerAmPult && !s.pultOffen) {
      // Ohne Text in diesem Schritt (etwa in den Entscheidungen) gibt es nichts zu übergeben.
      if (kennungen.isEmpty) return const SizedBox.shrink();
      return ErzaehlerpultZu(sitzung: s, texte: kennungen.length);
    }
    final nur = widget.nur;
    final einzeln = nur != null && nur >= 0 && nur < widget.kennungen.length ? widget.kennungen[nur] : null;
    final inSpalten = widget.nebeneinander && nur == null && widget.verborgen.isEmpty && kennungen.length > 2 && MRahmen.doppelseite(context);
    // Drei oder fünf kurze Berichte füllen drei Spalten, zwei oder vier füllen zwei. Lange Texte brauchen Breite.
    final berichte = kennungen.length - 1;
    final kurz = inSpalten && kennungen.skip(1).every((k) => s.text(k).length < 320);
    final spalten = kurz && (berichte == 3 || berichte > 4) ? 3 : 2;
    if (einzeln != null && _Absaetze.untertitel(context) && widget.absaetze != null) {
      // Im Querformat zählt jede Zeile: Die Tasten der Stimme stehen neben dem Text, nicht darüber.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: _mitVorher(0, einzeln)), const SizedBox(width: MMass.s12), ..._stimmTasten()],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kopf(einzeln ?? kennungen.where((k) => !widget.verborgen.contains(k)).firstOrNull),
        SizedBox(height: widget.film ? 4 : 10),
        if (inSpalten) ...[
          _mitVorher(0, kennungen.first),
          MSpalten(
            spalten: spalten,
            ab: 0,
            abstand: MMass.s12,
            kinder: [for (var i = 1; i < kennungen.length; i++) _mitVorher(i, kennungen[i], inSpalten: true)],
          ),
        ] else
          for (var i = 0; i < kennungen.length; i++)
            if (!widget.verborgen.contains(kennungen[i]) && (nur == null || kennungen[i] == einzeln)) _mitVorher(nur == null ? i : 0, kennungen[i]),
        // Am offenen Pult: nach dem Vorlesen zudecken (die Tafeln des Bildschirms stehen darüber).
        if (s.erzaehlerAmPult && widget.zudecken) ...[
          ErzaehlerpultZudecken(sitzung: s),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _mitVorher(int i, String k, {bool inSpalten = false}) {
    final kopf = inSpalten ? widget.kopfImBlatt?.call(k) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [if (kopf == null) ?widget.vorher?.call(k), _tafel(i, k, kopf: kopf, inSpalten: inSpalten), SizedBox(height: inSpalten || widget.film ? 12 : 20)],
    );
  }

  static bool _rueckblick(String k) => k.startsWith('intro.lacher.');

  /// Kopfzeile: links, was gerade zu lesen ist, rechts die Tasten für die Stimme.
  Widget _kopf(String? erster) {
    final an = s.stimmeAn;
    final da = _stimme.verfuegbarFuer(s.daten.fall);
    final marke = widget.film && erster != null && _rueckblick(erster);
    return Row(
      children: [
        if (marke) _marke() else const MSignalstrich(breite: 30, hoehe: 5),
        const SizedBox(width: MMass.s12),
        Expanded(child: an && !da ? Text(s.ui('ui.erzaehler.keine_stimme'), style: context.schrift.leise, textAlign: TextAlign.end) : const SizedBox.shrink()),
        ..._stimmTasten(),
      ],
    );
  }

  List<Widget> _stimmTasten() {
    final an = s.stimmeAn;
    return [
      if (an && _stimme.verfuegbarFuer(s.daten.fall))
        _StimmTaste(key: const ValueKey('stimme-nochmal'), text: s.ui('ui.erzaehler.nochmal'), icon: Icons.replay_rounded, onTap: () => unawaited(_vorlesen())),
      _StimmTaste(
        key: const ValueKey('stimme-schalter'),
        text: s.ui('ui.erzaehler.stimme'),
        tipp: s.ui('ui.erzaehler.stimme_tipp'),
        icon: an ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        an: an,
        onTap: () => _schalte(!an),
      ),
    ];
  }

  Widget _marke() => Text(s.ui('ui.erzaehler.rueckblick').toUpperCase(), style: context.schrift.marke);

  /// Ein Satz steht groß da, ein langer Bericht so, dass vom Bild noch etwas bleibt.
  static double _filmGroesse(int laenge, bool breit) => laenge > 520 ? (breit ? 20 : 16) : (laenge > 300 ? (breit ? 22 : 17) : (breit ? 25 : 18));

  bool get _schmal => MediaQuery.sizeOf(context).width < 380 && MediaQuery.textScalerOf(context).scale(1) > 1.3;

  /// Ein Baustein. Der Erzähler spricht über dem Bild: Sein Text steht ohne Kasten auf der Seite.
  /// Nur Berichte in Spalten liegen auf eigenen Tafeln. Rückblicke der Lacher tragen eine Marke.
  Widget _tafel(int i, String k, {Widget? kopf, bool inSpalten = false}) {
    final breit = MRahmen.doppelseite(context);
    final stil = widget.film
        ? MRohSchrift.erzaehler.copyWith(fontSize: widget.spalte && breit ? (MediaQuery.sizeOf(context).width * 0.0135).clamp(17.0, 24.0) : _filmGroesse(s.text(k).length, breit), height: 1.42, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)])
        : inSpalten
            ? MPapierSchrift.erzaehler.copyWith(fontSize: 18)
            : MPapierSchrift.erzaehler;
    final inhalt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (kopf != null) ...[kopf, const SizedBox(height: 14)],
        if (!widget.film && _rueckblick(k)) ...[_marke(), const SizedBox(height: 4)],
        if ((widget.absaetze, widget.absatz) case (final texte?, final jetzt?))
          _Absaetze(texte: texte, jetzt: jetzt, stil: stil)
        else
          MGanzeWorte(s.text(k), stil: stil, minimum: 14),
      ],
    );
    return FadeTransition(
      // Gestaffelt: die ersten vier Bausteine starten nacheinander, alle sind nach 400 ms da.
      opacity: _einblenden.drive(CurveTween(curve: Interval((i > 4 ? 4 : i) * 0.1, 1, curve: Curves.easeOut))),
      child: inSpalten
          ? MBlatt(
              // Schmale Geräte mit großer Schrift: engere Ränder, und lange Wörter
              // brechen nie mitten durch (die Schrift wird dann etwas kleiner).
              padding: _schmal ? const EdgeInsets.fromLTRB(14, 18, 14, 18) : const EdgeInsets.fromLTRB(22, 20, 22, 22),
              child: inhalt,
            )
          : inhalt,
    );
  }
}

/// Ein Text in Absätzen, von denen einer gerade dran ist.
class _Absaetze extends StatefulWidget {
  const _Absaetze({required this.texte, required this.jetzt, required this.stil});

  final List<String> texte;
  final ValueListenable<int> jetzt;
  final TextStyle stil;

  /// Auf dem quer gehaltenen Handy bliebe neben dem ganzen Text nichts vom Bild: Dort steht nur der
  /// laufende Absatz, wie ein Untertitel.
  static bool untertitel(BuildContext context) => MediaQuery.sizeOf(context).height < 500;

  @override
  State<_Absaetze> createState() => _AbsaetzeState();
}

class _AbsaetzeState extends State<_Absaetze> {
  late final _orte = [for (final _ in widget.texte) GlobalKey()];

  @override
  void initState() {
    super.initState();
    widget.jetzt.addListener(_zeigen);
  }

  @override
  void didUpdateWidget(covariant _Absaetze alt) {
    super.didUpdateWidget(alt);
    if (alt.jetzt == widget.jetzt) return;
    alt.jetzt.removeListener(_zeigen);
    widget.jetzt.addListener(_zeigen);
  }

  @override
  void dispose() {
    widget.jetzt.removeListener(_zeigen);
    super.dispose();
  }

  void _zeigen() {
    final ort = _orte.elementAtOrNull(widget.jetzt.value)?.currentContext;
    if (ort == null) return;
    // Der Absatz davor bleibt ein Stück zu sehen, damit man den Anschluss findet.
    Scrollable.ensureVisible(ort, alignment: 0.25, duration: MBewegung.langsam(context), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final untertitel = _Absaetze.untertitel(context);
    return ValueListenableBuilder(
      valueListenable: widget.jetzt,
      builder: (context, jetzt, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, text) in widget.texte.indexed)
            if (!untertitel || i == jetzt)
              Padding(
                key: _orte[i],
                padding: EdgeInsets.only(top: i == 0 || untertitel ? 0 : MMass.s8),
                child: AnimatedOpacity(
                  opacity: i == jetzt ? 1 : 0.52,
                  duration: MBewegung.langsam(context),
                  child: MGanzeWorte(text, stil: widget.stil, minimum: 14),
                ),
              ),
        ],
      ),
    );
  }
}

/// Kleine runde Taste neben dem Erzählertext: Stimme an oder aus, noch einmal vorlesen.
class _StimmTaste extends StatelessWidget implements RahmenNebensache {
  const _StimmTaste({super.key, required this.text, this.tipp, required this.icon, this.an, required this.onTap});

  final String text;
  final String? tipp;
  final IconData icon;

  /// Zustand eines Schalters; `null` bei einer einfachen Taste.
  final bool? an;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final hell = an ?? true;
    return Semantics(
      container: true,
      button: true,
      toggled: an,
      label: text,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: tipp ?? text,
        excludeFromSemantics: true,
        child: InkResponse(
          radius: 24,
          onTap: onTap,
          child: SizedBox.square(
            dimension: MMass.tippflaeche,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: f.grund.withValues(alpha: 0.55),
                  border: Border.all(color: hell ? f.akzent : Colors.white.withValues(alpha: 0.35), width: 1.5),
                ),
                child: Padding(padding: const EdgeInsets.all(7), child: Icon(icon, size: 20, color: hell ? f.akzent : f.papierLeise)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
