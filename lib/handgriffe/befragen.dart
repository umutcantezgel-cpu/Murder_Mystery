import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../ermittlung/bausteine.dart' show Sprecher, sprecherFarbe;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/daten.dart';
import '../party/gespraechsbuehne.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../party/party_stil.dart';
import '../ui/pfade.dart';
import '../ui/widgets/portrait.dart' show LebendesPortrait, PortraitStimmung;
import 'befragen_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart' show handgriffDruck;
import 'vorleser.dart';

/// Selbst fragen: Die Person steht groß im Bild. Man trifft den Ton, der sie
/// öffnet, sieht, bei welchem Satz das Gesicht nicht passt, und hält das
/// Schweigen aus, bis sie von selbst weiterredet. Was sie dann zu erzählen
/// hat, steht nicht hier, sondern auf der Fundkarte.
class Befragen extends StatefulWidget {
  const Befragen({super.key, required this.szene, this.daten, this.wer, required this.onFertig, required this.onZurueck, this.ueberKarte = false, this.umkehrbar = false, this.gewinn}) : assert(daten != null || wer != null);

  final Map<String, Object?> szene;
  final PartyDaten? daten;

  /// Wer da spricht, wenn es nicht aus dem Kanon kommt: die Leute der langen Kapitel.
  final Sprecher? wer;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Über der Karte bleibt der Ort zu sehen, und wer nicht mag, überspringt das Gespräch.
  final bool ueberKarte;

  /// Über der Karte, aber wer geht, lässt nichts aus: Es wartet noch der Wurf.
  final bool umkehrbar;

  /// So viele Nachtminuten spart es, wenn jeder Ton sitzt.
  final int? gewinn;

  @override
  State<Befragen> createState() => BefragenState();
}

@visibleForTesting
class BefragenState extends State<Befragen> with SingleTickerProviderStateMixin {
  late final spiel = Befragung(widget.szene);
  late final _figur = widget.daten?.kanon.figur(spiel.person) ?? const <String, Object?>{};
  late final _name = widget.wer?.name ?? _figur['name'] as String? ?? '';
  late final _rolle = widget.wer?.rolle ?? _figur['roleTitle'] as String?;
  late final _look = widget.wer?.look ?? LookDef.fromJson(renderLook(_figur));
  late final _farbe = widget.wer == null ? Color(int.parse((_figur['colorCode'] as String? ?? '#8A6A3A').substring(1), radix: 16) | 0xFF000000) : sprecherFarbe(_look);
  final _fokus = FocusNode(debugLabel: 'befragen');

  /// So lange dauert das Schweigen; gehalten läuft sie vor, losgelassen zurück.
  late final _halten = AnimationController(vsync: this)
    ..addListener(_beimHalten)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _ausgehalten();
    });

  Timer? _uhr, _rutsch;
  PortraitStimmung _miene = PortraitStimmung.ruhig;
  int _zucken = 0;
  bool _spricht = true;

  /// Die Antwort auf das, was man getan hat; danach geht es weiter.
  String? _antwort;

  /// Was man selbst gesagt hat.
  String? _ich;

  // Gesicht lesen: welcher Satz gerade läuft, und welche schon falsch getippt wurden.
  int _satz = -1;
  bool _wahl = false;
  final _ausgeschlossen = <int>{};
  String? _bemerkung;

  // Schweigen: gehalten wird mit dem Finger, einer Taste oder, nach kurzem Antippen einer Taste, von allein.
  bool _haelt = false, _von = false;
  DateTime? _tasteUnten;
  int _koeder = -1;

  /// Wie oft es schon misslungen ist. Beim dritten Mal wartet das Spiel von allein zu Ende, damit niemand hier hängen bleibt.
  int _versuche = 0;

  bool _los = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted && _vorn && !_fokus.hasFocus ? _fokus.requestFocus() : null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Die Stimme der Person hängt am Baum, vorher kann niemand anfangen zu reden.
    if (_los) return;
    _los = true;
    _beginne();
  }

  /// Die Person sagt [text], oder es wird erzählt, was sie tut.
  void _laut(String text) => Vorleser.lies(context, text, wer: spiel.person);

  @override
  void dispose() {
    _uhr?.cancel();
    _rutsch?.cancel();
    _halten.dispose();
    _fokus.dispose();
    super.dispose();
  }

  // --- Ablauf --------------------------------------------------------------------

  void _beginne() {
    _uhr?.cancel();
    _rutsch?.cancel();
    _antwort = _ich = _bemerkung = null;
    _satz = _koeder = -1;
    _wahl = _haelt = _von = false;
    _versuche = 0;
    _ausgeschlossen.clear();
    _halten.value = 0;
    switch (spiel.jetzt) {
      case Tontreffen(:final miene, :final text) || Schweigen(:final miene, :final text):
        _miene = miene;
        _spricht = true;
        _laut(text);
      case Gesichtlesen():
        _spiele(0);
      case null:
        _miene = spiel.schlussmiene;
        _spricht = true;
        _laut(spiel.schluss);
    }
  }

  void _weiter() {
    if (spiel.fertig) return widget.onFertig(spiel.ergebnis);
    Vorleser.still(context);
    setState(() {
      spiel.weiter();
      _beginne();
    });
    _fuehre();
  }

  /// Die Person redet weiter, auch wenn gerade die Pause oder das Notizbuch offen ist. Dann bleibt die Wahl dort.
  bool get _vorn => ModalRoute.of(context)?.isCurrent ?? true;

  /// Am Controller steht die Wahl nach jeder Antwort auf „Weiter“, nicht auf „Überspringen“ daneben. Neue Antworten
  /// sind noch nicht gewählt, sonst nähme ein zweiter Druck die erste ungelesen; das Kreuz führt hinein ([hinein]).
  void _fuehre({bool hinein = false}) {
    if (!_vorn) return;
    if (!FokusRahmen.sichtbar) return _fokus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_vorn) return;
      FokusRahmen.waehle(hinein || _antwort != null || spiel.fertig ? MFokus.hauptknopf(_fokus, szene: false) : _fokus);
    });
  }

  void _sage(Tonwahl w) {
    // Wer noch einmal drückt, während die eigene Stimme spricht, hört gleich die Antwort.
    if (_ich != null) return _erwidert?.call();
    Klang.instanz.spiele('blatt', laut: 0.6);
    setState(() {
      spiel.waehle(w);
      _ich = w.text;
    });
    final eigene = Vorleser.lies(context, w.text, wer: 'ich');
    if (eigene == null) return _erwidere(w);
    _erwidert = () => _erwidere(w);
    _uhr = Timer(eigene + const Duration(milliseconds: 120), _erwidert!);
  }

  /// Was die Person darauf sagt, sobald man selbst ausgeredet hat.
  VoidCallback? _erwidert;

  void _erwidere(Tonwahl w) {
    _uhr?.cancel();
    _erwidert = null;
    setState(() {
      _antwort = w.antwort;
      _miene = w.miene;
      _spricht = true;
      if (w.gut == 0) _zucken++;
    });
    _fuehre();
    _laut(w.antwort);
  }

  /// Ein Satz nach dem anderen, jeder so lange, wie man zum Lesen oder Zuhören braucht.
  void _spiele(int i) {
    final s = (spiel.jetzt! as Gesichtlesen).saetze;
    if (i >= s.length) {
      setState(() {
        _satz = -1;
        _wahl = true;
        _spricht = false;
        _miene = PortraitStimmung.ruhig;
      });
      return _fuehre();
    }
    _satz = i;
    _miene = s[i].miene;
    _spricht = true;
    final gesprochen = Vorleser.lies(context, s[i].text, wer: spiel.person);
    final dauer = gesprochen == null ? (1100 + s[i].text.length * 48).clamp(2000, 5200) : gesprochen.inMilliseconds + 500;
    if (s[i].falsch) {
      _rutsch = Timer(Duration(milliseconds: (dauer * 0.42).round()), () {
        setState(() {
          _miene = s[i].verrat;
          _zucken++;
        });
        _rutsch = Timer(Duration(milliseconds: (dauer * 0.36).round()), () => setState(() => _miene = s[i].miene));
      });
    }
    _uhr = Timer(Duration(milliseconds: dauer), () => setState(() => _spiele(i + 1)));
  }

  void _nochmal() {
    setState(() {
      _wahl = false;
      _bemerkung = null;
      _spiele(0);
    });
    _fuehre();
  }

  void _ertappe(int i) {
    final g = spiel.jetzt! as Gesichtlesen;
    if (!_wahl || _ausgeschlossen.contains(i)) return;
    if (g.saetze[i].falsch) {
      Klang.instanz.spiele('erfolg', laut: 0.5);
      setState(() {
        _antwort = g.antwort;
        _miene = g.saetze[i].verrat;
        _spricht = true;
        _zucken++;
      });
      _fuehre();
      return _laut(g.antwort);
    }
    Klang.instanz.spiele('pech', laut: 0.4);
    setState(() {
      spiel.daneben();
      _ausgeschlossen.add(i);
      _bemerkung = L.of(context).befragen_daneben;
      _miene = PortraitStimmung.misstrauisch;
    });
    _fuehre(hinein: true);
  }

  // --- Schweigen -----------------------------------------------------------------

  void _druecke({bool von = false}) {
    if (_haelt || _antwort != null || spiel.jetzt is! Schweigen) return;
    final s = spiel.jetzt! as Schweigen;
    // Was sie dazwischenwirft, soll sie zu Ende sagen können.
    final laengster = [for (final k in s.koeder) Vorleser.dauer(context, k, wer: spiel.person)?.inMilliseconds ?? 0].fold(0, math.max);
    _halten.duration = Duration(milliseconds: math.max((s.sekunden * 1000).round(), laengster == 0 ? 0 : (laengster + 350) * (s.koeder.length + 1)));
    Vorleser.still(context);
    setState(() {
      _haelt = true;
      _von = von;
      _bemerkung = null;
      _spricht = false;
      _koeder = -1;
    });
    _halten.forward(from: 0);
  }

  void _lasse() {
    if (!_haelt) return;
    if (_versuche >= 2) {
      if (!_von) setState(() => _von = true);
      return;
    }
    _versuche++;
    final s = spiel.jetzt! as Schweigen;
    _halten.stop();
    // Ein kurzer Tipp ist noch kein gebrochenes Schweigen.
    final kurz = _halten.value * _halten.duration!.inMilliseconds < 350;
    _halten.value = 0;
    setState(() {
      _haelt = _von = false;
      _koeder = -1;
      _miene = kurz ? s.miene : PortraitStimmung.ruhig;
      // Nach dem Satz der Person steht wieder da, was zu tun ist.
      _bemerkung = kurz ? L.of(context).befragen_halten : '${s.bruch}\n${L.of(context).befragen_schweigen}';
      if (!kurz) spiel.daneben();
    });
    if (kurz) return Vorleser.still(context);
    Klang.instanz.spiele('pech', laut: 0.4);
    _laut(s.bruch);
  }

  void _beimHalten() {
    if (!_haelt) return;
    final s = spiel.jetzt! as Schweigen;
    final n = s.koeder.length, i = n == 0 ? -1 : (_halten.value * (n + 1)).floor() - 1;
    if (i == _koeder || i >= n) return;
    setState(() {
      _koeder = i;
      _zucken++;
      _spricht = true;
      _miene = i.isEven ? PortraitStimmung.misstrauisch : PortraitStimmung.traurig;
    });
    if (i >= 0) _laut(s.koeder[i]);
  }

  void _ausgehalten() {
    final s = spiel.jetzt! as Schweigen;
    Klang.instanz.spiele('erfolg', laut: 0.5);
    setState(() {
      _haelt = _von = false;
      _koeder = -1;
      _bemerkung = null;
      _antwort = s.dann;
      _miene = PortraitStimmung.traurig;
      _spricht = true;
    });
    _laut(s.dann);
  }

  // --- Tasten --------------------------------------------------------------------

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      if (e is KeyDownEvent) widget.onZurueck();
      return KeyEventResult.handled;
    }
    // Steht die Wahl auf einem Knopf („Überspringen“), gilt der Druck ihm.
    if (spiel.jetzt is Schweigen && _antwort == null && (_fokus.hasPrimaryFocus || _haelt) && handgriffDruck.contains(e.logicalKey)) {
      if (e is KeyDownEvent) {
        if (_von) {
          _lasse();
        } else {
          _tasteUnten = DateTime.now();
          _druecke();
        }
      } else if (e is KeyUpEvent && _haelt && !_von) {
        // Wer nur kurz tippt (oder nicht halten kann), schweigt trotzdem weiter.
        final kurz = DateTime.now().difference(_tasteUnten ?? DateTime(0)) < const Duration(milliseconds: 260);
        kurz ? setState(() => _von = true) : _lasse();
      }
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    // Steht kein Knopf im Fokus, geht es mit der Eingabetaste einfach weiter.
    if (_fokus.hasPrimaryFocus && (_antwort != null || spiel.fertig) && handgriffDruck.contains(e.logicalKey)) {
      _weiter();
      return KeyEventResult.handled;
    }
    if (_fokus.hasPrimaryFocus && (_wahl || spiel.jetzt is Tontreffen) && handgriffDruck.contains(e.logicalKey)) {
      FokusRahmen.zeigen();
      _fuehre(hinein: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // --- Bild ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final breit = MRahmen.doppelseite(context);
    final schritt = spiel.jetzt;
    final fertig = spiel.fertig, geantwortet = _antwort != null;
    // Weg von hier geht es immer; am quer gehaltenen Handy steht das oben, damit unten Platz ist.
    final weg = [
      if (!widget.ueberKarte || widget.umkehrbar)
        MKnopf(text: l.common_back, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck)
      else if (!fertig)
        MKnopf(key: const Key('befragen-ueberspringen'), text: l.befragen_ueberspringen, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: widget.onZurueck),
    ];
    final aktionen = [
      if (!_flach) ...weg,
      if (fertig)
        MKnopf(key: const Key('befragen-zuhoeren'), text: l.befragen_zuhoeren, icon: Icons.hearing_rounded, onPressed: _weiter)
      else if (geantwortet || _ich != null)
        MKnopf(key: const Key('befragen-weiter'), text: l.befragen_weiter, icon: Icons.arrow_forward_rounded, onPressed: geantwortet ? _weiter : () => _erwidert?.call())
      else if (_wahl)
        MKnopf(text: l.befragen_nochmal, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: _nochmal),
    ];
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Bauchbinde(name: _name, farbe: _farbe, dazu: _rolle),
        const SizedBox(height: MMass.s12),
        if (_ich case final satz?) ...[Text('${l.gespraech_ich}: $satz', style: context.schrift.text.copyWith(color: context.farben.akzentHell)), const SizedBox(height: MMass.s8)],
        if (geantwortet)
          _rede(_antwort!)
        else if (_ich == null)
          ...switch (schritt) {
            Tontreffen() => _ton(schritt),
            Gesichtlesen() => _gesicht(l, schritt),
            Schweigen() => _schweigen(l, schritt),
            null => [
              _rede(spiel.schluss),
              if (widget.gewinn case final min? when spiel.ergebnis.guete == 3) ...[
                const SizedBox(height: MMass.s12),
                Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, size: 20, color: context.farben.akzent),
                    const SizedBox(width: MMass.s8),
                    Expanded(
                      child: Text(l.befragen_gewinn(min), style: context.schrift.text.copyWith(color: context.farben.akzentHell)),
                    ),
                  ],
                ),
              ],
            ],
          },
      ],
    );
    final marke = widget.szene.text('titel'), oben = _Vertrauen(spiel.vertrauen);
    return Focus(
      focusNode: _fokus,
      autofocus: true,
      onKeyEvent: _taste,
      child: _flach
          ? _querformat(marke, Row(children: [...weg, const Spacer(), oben]), text, aktionen)
          : MFilmszene(durchsichtig: widget.ueberKarte, marke: marke, oben: oben, textBreite: 940, figuren: _bueste(breit), aktionen: aktionen, text: text),
    );
  }

  /// Ein quer gehaltenes Handy: unter der Person ist kein Platz mehr für Text.
  bool get _flach {
    final g = MediaQuery.sizeOf(context);
    return !MRahmen.doppelseite(context) && g.height < 560 && g.width > g.height * 1.2;
  }

  /// Die Person links, was gesagt wird rechts.
  Widget _querformat(String? marke, Widget oben, Widget text, List<Widget> aktionen) {
    final inhalt = SafeArea(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 35,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (marke != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s16, 0, 0),
                    child: Text(marke, style: context.schrift.marke),
                  ),
                Expanded(child: ClipRect(child: _bueste(false))),
              ],
            ),
          ),
          Expanded(
            flex: 65,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, MMass.s4, MMass.s20, 0),
                  child: oben,
                ),
                Expanded(
                  child: RollFlaeche(padding: const EdgeInsets.fromLTRB(MMass.s8, MMass.s4, MMass.s20, MMass.s8), child: text),
                ),
                if (aktionen.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(MMass.s8, 0, MMass.s20, MMass.s12),
                    child: MFussleiste(children: aktionen),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!widget.ueberKarte) return MHintergrund(szene: true, child: inhalt);
    final g = context.farben.grund;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [g.withValues(alpha: 0.2), g.withValues(alpha: 0.86)], stops: const [0.1, 0.45]),
      ),
      child: inhalt,
    );
  }

  Widget _bueste(bool breit) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final gross = breit ? (box.maxHeight * 0.95).clamp(80.0, 640.0) : (box.maxHeight * 0.98).clamp(60.0, box.maxWidth * 1.02);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: breit ? box.maxWidth * 0.03 : (box.maxWidth - gross) / 2,
              bottom: 0,
              // Beim Schweigen rückt man unmerklich näher.
              child: AnimatedBuilder(
                animation: _halten,
                builder: (context, kind) => Transform.scale(scale: 1 + 0.07 * Curves.easeInOut.transform(_halten.value), alignment: Alignment.bottomCenter, child: kind),
                child: LebendesPortrait(look: _look, size: gross, stimmung: _miene, spricht: _spricht, zucken: _zucken, kante: _farbe, accent: _farbe),
              ),
            ),
          ],
        );
      },
    ),
  );

  TextStyle get _erzaehler => MRohSchrift.erzaehler.copyWith(
    fontSize: MRahmen.doppelseite(context) ? 25 : 19,
    height: 1.36,
    fontStyle: MKlareSchrift.kursive,
    shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
  );

  Widget _rede(String text) => MSchreibmaschine(
    text,
    key: ValueKey(text),
    still: true,
    zeichenProSekunde: 75,
    stil: _erzaehler,
    onFertig: () {
      if (mounted && _spricht && _satz < 0) setState(() => _spricht = false);
    },
  );

  List<Widget> _ton(Tontreffen t) => [
    _rede(t.text),
    const SizedBox(height: MMass.s16),
    for (final (i, w) in t.antworten.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: MMass.s8),
        child: Antwortbalken(text: w.text, nummer: i + 1, onTap: () => _sage(w)),
      ),
  ];

  /// Erst redet sie, ein Satz nach dem anderen, damit der Blick beim Gesicht bleibt. Dann stehen alle da.
  List<Widget> _gesicht(L l, Gesichtlesen g) {
    Widget zeile(int i, {VoidCallback? onTap}) => Antwortbalken(text: g.saetze[i].text, nummer: onTap == null ? null : i + 1, icon: Icons.format_quote_rounded, onTap: onTap ?? () {});
    return [
      Text(_bemerkung ?? (_wahl ? l.befragen_gesicht_wahl : l.befragen_gesicht), style: context.schrift.text.copyWith(color: context.farben.akzentHell)),
      const SizedBox(height: MMass.s12),
      if (!_wahl)
        Stack(
          children: [
            // Der längste Satz hält den Platz frei, damit die Person beim Reden nicht springt.
            for (final (i, s) in g.saetze.indexed)
              if (i == _satz || s.text.length == g.saetze.map((s) => s.text.length).reduce(math.max))
                ExcludeSemantics(
                  excluding: i != _satz,
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: AnimatedOpacity(key: ValueKey(i), duration: MBewegung.schnell(context), opacity: i == _satz ? 1 : 0, child: zeile(i)),
                    ),
                  ),
                ),
          ],
        )
      else
        for (final i in Iterable<int>.generate(g.saetze.length))
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: AnimatedOpacity(
              duration: MBewegung.schnell(context),
              opacity: _ausgeschlossen.contains(i) ? 0.35 : 1,
              child: IgnorePointer(
                ignoring: _ausgeschlossen.contains(i),
                child: ExcludeFocus(
                  excluding: _ausgeschlossen.contains(i),
                  child: zeile(i, onTap: () => _ertappe(i)),
                ),
              ),
            ),
          ),
    ];
  }

  List<Widget> _schweigen(L l, Schweigen s) {
    final daneben = _flach || MRahmen.doppelseite(context);
    final hinweis = AnimatedSwitcher(
      duration: MBewegung.schnell(context),
      layoutBuilder: mBlendstapel,
      child: Text(
        _von ? l.befragen_wartet : (_haelt ? l.befragen_haelt : (_bemerkung ?? l.befragen_schweigen)),
        key: ValueKey((_haelt, _von, _bemerkung)),
        textAlign: daneben ? TextAlign.start : TextAlign.center,
        style: context.schrift.text.copyWith(color: context.farben.akzentHell),
      ),
    );
    final knopf = Semantics(
      button: true,
      label: l.befragen_halten,
      excludeSemantics: true,
      // Mit dem Bildschirmleser reicht ein Doppeltipp.
      onTap: () => _druecke(von: true),
      child: Listener(
        key: const Key('befragen-halten'),
        onPointerDown: (_) => _druecke(),
        onPointerUp: (_) => _lasse(),
        onPointerCancel: (_) => _lasse(),
        child: AnimatedBuilder(
          animation: _halten,
          builder: (context, _) => CustomPaint(size: const Size.square(112), painter: _Haltering(_halten.value, _haelt, context.farben)),
        ),
      ),
    );
    // Der Platz für den längsten Satz bleibt frei, damit der Knopf nicht unter dem Finger wegrutscht.
    final laengster = [s.text, ...s.koeder].reduce((a, b) => b.length > a.length ? b : a);
    return [
      Stack(
        children: [
          ExcludeSemantics(
            child: Opacity(opacity: 0, child: Text(laengster, style: _erzaehler)),
          ),
          _rede(_koeder >= 0 ? s.koeder[_koeder] : s.text),
        ],
      ),
      const SizedBox(height: MMass.s12),
      if (daneben)
        Row(
          children: [
            knopf,
            const SizedBox(width: MMass.s20),
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: hinweis),
            ),
          ],
        )
      else ...[
        hinweis,
        const SizedBox(height: MMass.s12),
        Center(child: knopf),
      ],
      const SizedBox(height: MMass.s8),
    ];
  }
}

/// Wie offen die Person ist: ein Schloss, das aufgeht, und ein Balken.
class _Vertrauen extends StatelessWidget {
  const _Vertrauen(this.wert);

  final double wert;

  @override
  Widget build(BuildContext context) {
    final f = context.farben, l = L.of(context);
    return Semantics(
      label: '${l.befragen_vertrauen}: ${(wert * 100).round()} %',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(wert > 0.6 ? Icons.lock_open_rounded : Icons.lock_outline_rounded, size: 18, color: f.akzent),
          const SizedBox(width: MMass.s8),
          Text(l.befragen_vertrauen, style: context.schrift.marke.copyWith(color: f.papier)),
          const SizedBox(width: MMass.s12),
          SizedBox(
            width: 120,
            height: 10,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: wert),
              duration: MBewegung.langsam(context),
              curve: Curves.easeOutCubic,
              builder: (_, w, _) => Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: ShapeDecoration(color: Colors.white.withValues(alpha: 0.16), shape: const MSchraege(schraege: 6)),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: w,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(color: f.akzent, shape: const MSchraege(schraege: 6)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Der runde Knopf zum Schweigen: eine Sprechblase, in der nichts gesagt wird. Ein Ring wächst
/// darum, und ein Punkt nach dem anderen leuchtet auf.
class _Haltering extends CustomPainter {
  const _Haltering(this.wert, this.haelt, this.f);

  final double wert;
  final bool haelt;
  final MFarben f;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.shortestSide / 2 - 7;
    c.drawCircle(m, r, Paint()..color = haelt ? f.signal : f.flaeche.withValues(alpha: 0.92));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    c.drawCircle(m, r + 1, ring..color = Colors.white.withValues(alpha: 0.2));
    if (wert > 0) c.drawArc(Rect.fromCircle(center: m, radius: r + 1), -math.pi / 2, wert * 2 * math.pi, false, ring..color = f.akzent);
    final farbe = haelt ? f.signalAuf : f.papier;
    final blase = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m.translate(0, -4), width: 54, height: 36), const Radius.circular(12)))
      ..addPolygon([m + const Offset(-14, 12), m + const Offset(-16, 25), m + const Offset(0, 12)], true);
    c.drawPath(
      verschneide(PathOperation.union, blase, Path()),
      Paint()
        ..color = farbe
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < 3; i++) {
      final an = !haelt || wert * 3 > i;
      c.drawCircle(m.translate(-14.0 + 14 * i, -4), an ? 4 : 2.6, Paint()..color = farbe.withValues(alpha: an ? 1 : 0.45));
    }
  }

  @override
  bool shouldRepaint(_Haltering alt) => alt.wert != wert || alt.haelt != haelt || alt.f != f;
}
