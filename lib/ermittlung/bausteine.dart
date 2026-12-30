import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show GestureMultiDragStartCallback, ImmediateMultiDragGestureRecognizer, MultiDragGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:mordakte_core/mordakte_core.dart' hide Fakt;

import '../app/theme.dart' show hexColor;
import '../geschichte/schattenriss.dart';
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart' show Klang;
import '../l10n/lookup.dart';
import '../party/daten.dart';
import '../party/gespraechsbuehne.dart' show Bauchbinde, stimmungZu;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'funde.dart';
import 'kapitel.dart';

/// Wer im Kapitel spricht: Name, Rolle und Bild.
typedef Sprecher = ({String name, String rolle, LookDef look});

Sprecher sprecherAus(NeuePerson n) => (name: n.name, rolle: n.titel, look: LookDef.fromJson(n.look));

/// Wer im Kapitel [k] unter der Kennung [wer] auftritt.
Sprecher? sprecherIn(Kapitel k, PartyDaten daten, String wer) {
  if (k.neue.where((n) => n.id == wer).firstOrNull case final n?) return sprecherAus(n);
  final s = daten.szenario.suspectById[daten.npcKennung[wer] ?? wer];
  return s == null ? null : (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look);
}

/// Die Farbe, an der man eine Person wiedererkennt: die ihres Mantels, hell genug für den dunklen Grund.
Color sprecherFarbe(LookDef look) {
  final h = HSLColor.fromColor(hexColor(look.coat));
  return h.withLightness(h.lightness.clamp(0.46, 0.74)).toColor();
}

/// Ein Fenster über der Spielwelt. Die Welt bleibt im Dunkeln stehen; mit [look] steht die Person
/// groß davor, am PC links neben dem Inhalt, auf dem Handy darüber. Titel und Knöpfe stehen fest,
/// der Inhalt dazwischen rollt.
class ErmittlungsFenster extends StatelessWidget {
  const ErmittlungsFenster({
    super.key,
    required this.titel,
    this.unter,
    this.look,
    this.stimmung = PortraitStimmung.ruhig,
    this.spricht = false,
    this.zucken = 0,
    this.breite = 620,
    this.oben,
    this.meldung,
    this.unten,
    required this.kinder,
    this.knoepfe = const [],
    this.onZu,
  });

  final String titel;
  final String? unter;

  /// Mit wem man es zu tun hat.
  final LookDef? look;
  final PortraitStimmung stimmung;
  final bool spricht;

  /// Siehe [LebendesPortrait.zucken].
  final int zucken;

  /// So breit wird der Inhalt am PC.
  final double breite;

  /// Steht fest zwischen Titel und Inhalt; bei wenig Höhe rollt es mit.
  final Widget? oben;

  /// Bleibt immer im Blick: ein Satz zu dem, was man gerade versucht hat.
  final Widget? meldung;

  /// Steht fest zwischen Inhalt und Knöpfen.
  final Widget? unten;
  final List<Widget> kinder;
  final List<Widget> knoepfe;
  final VoidCallback? onZu;

  @override
  Widget build(BuildContext context) => MFokusFang(
        onZurueck: onZu,
        child: LayoutBuilder(
          builder: (context, box) {
            final breit = MRahmen.doppelseite(context);
            return Stack(
              fit: StackFit.expand,
              children: [
                ...(breit ? _nebeneinander(context, box) : _uebereinander(context, box)),
                if (onZu != null)
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + (breit ? MMass.s20 : MMass.s8),
                    right: breit ? MMass.s20 : MMass.s8,
                    child: ZuKnopf(onZu: onZu!),
                  ),
              ],
            );
          },
        ),
      );

  Widget _figur(double groesse) => ExcludeSemantics(
        child: LebendesPortrait(look: look!, size: groesse, stimmung: stimmung, spricht: spricht, zucken: zucken, kante: sprecherFarbe(look!), accent: sprecherFarbe(look!)),
      );

  /// PC: links die Person vor der Welt, rechts der Inhalt auf dunklem Verlauf.
  List<Widget> _nebeneinander(BuildContext context, BoxConstraints box) {
    final h = box.maxHeight, w = box.maxWidth;
    final g = MFarben.von(context).grund;
    final spalte = math.min(breite + 80, w * (look == null ? 0.78 : 0.6));
    final links = 1 - spalte / w;
    final figur = math.min(h * 0.96, (w - spalte) * 1.12);
    return [
      IgnorePointer(child: ColoredBox(color: g.withValues(alpha: 0.42))),
      if (look != null) Positioned(left: math.max(0, (w - spalte - figur) / 2), bottom: 0, child: _figur(figur)),
      IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [g.withValues(alpha: 0), g.withValues(alpha: 0), g.withValues(alpha: 0.93), g.withValues(alpha: 0.97)], stops: [0, math.max(0, links - 0.14), math.min(1, links + 0.05), 1]),
          ),
        ),
      ),
      Positioned(
        right: 0,
        bottom: 0,
        top: 0,
        width: spalte,
        child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(MMass.s24, MMass.s32, 56, MMass.s32), child: _inhalt(context, true))),
      ),
    ];
  }

  /// Handy: unten der Inhalt, darüber die Person, so groß der Platz es hergibt.
  List<Widget> _uebereinander(BuildContext context, BoxConstraints box) {
    final h = box.maxHeight, w = box.maxWidth;
    final g = MFarben.von(context).grund;
    // Bei wenig Höhe oder sehr großer Schrift hat der Inhalt Vorrang.
    final mitFigur = look != null && h >= 600 && MediaQuery.textScalerOf(context).scale(10) <= 14;
    const saum = 84.0;
    return [
      IgnorePointer(child: ColoredBox(color: g.withValues(alpha: mitFigur ? 0.3 : 0.5))),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: !mitFigur
                ? const SizedBox.expand()
                : LayoutBuilder(
                    builder: (context, frei) {
                      final figur = math.min(frei.maxHeight + saum - MediaQuery.paddingOf(context).top - MMass.s8, w * 1.04);
                      return OverflowBox(
                        alignment: Alignment.topCenter,
                        minWidth: 0,
                        maxWidth: double.infinity,
                        minHeight: frei.maxHeight + saum,
                        maxHeight: frei.maxHeight + saum,
                        child: Align(alignment: Alignment.bottomCenter, child: _figur(figur)),
                      );
                    },
                  ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: h * (mitFigur ? 0.68 : 0.96)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: const Alignment(0, -0.35), colors: [g.withValues(alpha: 0), g.withValues(alpha: 0.94)]),
              ),
              child: SafeArea(
                top: !mitFigur,
                child: Padding(padding: EdgeInsets.fromLTRB(MMass.s20, mitFigur ? saum - MMass.s24 : (_flach(context) ? MMass.s12 : MMass.s32), MMass.s20, MMass.s16), child: _inhalt(context, false)),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  /// Das quer gehaltene Handy, oder sehr große Schrift: Bliebe alles Feste stehen, wäre von der Liste nichts mehr zu sehen.
  static bool _flach(BuildContext context) => MediaQuery.sizeOf(context).height / math.max(1, MediaQuery.textScalerOf(context).scale(1)) < 480;

  Widget _inhalt(BuildContext context, bool breit) {
    final s = MSchrift.von(context);
    final lang = titel.length > 44;
    final flach = _flach(context);
    final zuerst = [
      if (unter case final u?) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(u, style: s.leise.copyWith(fontSize: breit ? 18 : 16))),
      ?oben,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!flach) ...const [
          Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
          SizedBox(height: 10),
        ],
        Padding(
          padding: EdgeInsets.only(right: onZu != null && (breit || look == null) ? 44 : 0),
          child: Semantics(
            header: true,
            child: MGanzeWorte(titel, stil: s.titel.copyWith(fontSize: breit ? (lang ? 34 : 48) : (lang ? 25 : (flach ? 28 : 34)), height: 1.04), minimum: 20),
          ),
        ),
        if (!flach) ...zuerst,
        const SizedBox(height: MMass.s8),
        Flexible(
          child: RollFlaeche(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [if (flach) ...[...zuerst, const SizedBox(height: MMass.s8)], ...kinder]),
          ),
        ),
        ?meldung,
        ?unten,
        if (knoepfe.isNotEmpty) MFussleiste(children: knoepfe),
      ],
    );
  }
}

/// Schließt ein Fenster. Eine Nebensache: Mit Tasten beginnt man bei der ersten Zeile, nicht hier.
class ZuKnopf extends StatelessWidget implements RahmenNebensache {
  const ZuKnopf({super.key, required this.onZu, this.text});
  final VoidCallback onZu;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return IconButton(
      onPressed: onZu,
      icon: const Icon(Icons.close_rounded, size: 28),
      tooltip: text ?? L.of(context).ermittlung_schliessen,
      style: IconButton.styleFrom(foregroundColor: f.papier, backgroundColor: f.grund.withValues(alpha: 0.6), minimumSize: const Size.square(MMass.tippflaeche)),
    );
  }
}

/// Eine antippbare Zeile: Frage, Handgriff, Fakt, Ort. Ein schräger Balken, der sich unter dem
/// Zeiger und im Fokus in die Signalfarbe legt.
class WahlZeile extends StatefulWidget {
  const WahlZeile(this.text, {super.key, required this.onTap, this.icon, this.vorn, this.hinten, this.unter, this.erledigt = false, this.gewaehlt = false, this.neu = false, this.stil});

  final String text;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Bild an Stelle des Zeichens.
  final Widget? vorn;
  final Widget? hinten;
  final String? unter;

  /// Schon getan: bleibt antippbar, tritt aber zurück.
  final bool erledigt;
  final bool gewaehlt;
  final bool neu;
  final TextStyle? stil;

  @override
  State<WahlZeile> createState() => _WahlZeileState();
}

class _WahlZeileState extends State<WahlZeile> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final nah = _nah && widget.onTap != null;
    final zu = widget.onTap == null && !widget.gewaehlt;
    final auf = nah ? f.signalAuf : (widget.erledigt || zu ? f.papierLeise : f.papier);
    final leise = nah ? f.signalAuf.withValues(alpha: 0.85) : f.papierLeise;
    final zeichen = nah ? f.signalAuf : (widget.erledigt || zu ? f.papierLeise : f.akzent);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: Semantics(
        button: widget.onTap != null,
        selected: widget.gewaehlt,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (an) => setState(() => _nah = an),
            onFocusChange: (an) => setState(() => _nah = an),
            splashFactory: NoSplash.splashFactory,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: MBewegung.schnell(context),
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
              decoration: ShapeDecoration(
                color: nah ? f.signal : (widget.gewaehlt ? Color.alphaBlend(f.akzentSchwach, f.flaecheHoch) : f.flaeche.withValues(alpha: widget.erledigt ? 0.35 : 0.88)),
                shape: MSchraege(
                  schraege: 14,
                  side: BorderSide(color: nah ? f.signal : (widget.gewaehlt ? f.akzent : Colors.white.withValues(alpha: widget.erledigt ? 0.1 : 0.22)), width: widget.gewaehlt ? 2 : 1),
                ),
              ),
              padding: EdgeInsets.fromLTRB(widget.vorn == null ? 16 : 8, 8, 28, 9),
              child: Row(
                children: [
                  if (widget.vorn case final v?) ...[v, const SizedBox(width: MMass.s12)] else if (widget.icon != null || widget.erledigt) ...[
                    Icon(widget.erledigt ? Icons.check_rounded : widget.icon, size: 21, color: zeichen),
                    const SizedBox(width: MMass.s12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.text, style: (widget.stil ?? s.text).copyWith(fontSize: breit ? 19 : 17, height: 1.25, color: auf)),
                        if (widget.unter case final u?) Text(u, style: s.leise.copyWith(fontSize: 15, color: leise)),
                      ],
                    ),
                  ),
                  if (widget.neu) DecoratedBox(decoration: ShapeDecoration(color: nah ? f.signalAuf : f.signal, shape: const MSchraege(schraege: 4)), child: const SizedBox(width: 14, height: 10)),
                  ?widget.hinten,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Erzählung und Gespräch als Filmszene über der Karte: Wer spricht, steht groß im Licht, wer
/// zuhört, im Halbdunkel daneben; die Plätze bleiben das ganze Gespräch über gleich. Unten steht
/// der Satz. Am Ende zeigt die Szene, was neu im Notizbuch steht.
class Lesung extends StatefulWidget {
  const Lesung({super.key, this.titel, this.marke, this.bild, required this.zeilen, this.neu = const [], this.davor, this.stimme, this.kopf, this.quelle, this.onZeile, this.schlaeft, required this.sprecher, required this.ich, required this.onFertig});

  final String? titel;

  /// Kleine Zeile über dem Titel.
  final String? marke;

  /// Füllt die Seite an Stelle der Karte.
  final Widget? bild;

  /// Liest die Zeilen vor, soweit es Aufnahmen gibt.
  final Kapitelstimme? stimme;

  /// Steht über dem Text, etwa der Stand der Stimmen.
  final Widget? kopf;
  final List<Zeile> zeilen;
  final List<Fakt> neu;

  /// Wer etwas gesagt hat oder wo es lag.
  final FundQuelle Function(Fakt f)? quelle;

  /// Was man selbst gerade gesagt hat und worauf die erste Zeile antwortet.
  final Zeile? davor;
  final Sprecher? Function(String wer) sprecher;
  final Sprecher ich;

  /// Murmelt jemand nur im Schlaf, bleiben die Augen zu.
  final bool Function(String wer)? schlaeft;

  /// Eine neue Zeile ist dran, `null` bei den Funden danach.
  final ValueChanged<Zeile?>? onZeile;
  final VoidCallback onFertig;

  @override
  State<Lesung> createState() => _LesungState();
}

class _LesungState extends State<Lesung> {
  int _da = 1;
  final _jetztKey = GlobalKey();

  /// Hat die eigene Figur eine Stimme, stellt sie ihre Frage erst selbst. Dann kommt die Antwort von allein.
  bool _fragt = false;

  /// Ohne Aufnahme bewegt sich der Mund so lange, wie der Satz ungefähr dauert.
  Timer? _mund;
  bool _redet = false;

  /// Alle bisherigen Zeilen zeigen statt nur der letzten.
  bool _alles = false;

  bool get _ende => _da >= widget.zeilen.length + (widget.neu.isEmpty || widget.zeilen.isEmpty ? 0 : 1);
  bool get _funde => !_fragt && widget.neu.isNotEmpty && (widget.zeilen.isEmpty || _da > widget.zeilen.length);

  @override
  void initState() {
    super.initState();
    if (widget.davor case Zeile(:final wer?, :final text)) _fragt = Klang.instanz.an.value && (widget.stimme?.hat(wer, text) ?? false);
    _klinge();
  }

  /// Spricht die neueste Zeile; kommen Funde dazu, klingen sie an.
  void _klinge() {
    _mund?.cancel();
    _redet = false;
    if (_fragt) {
      final z = widget.davor!;
      if (widget.onZeile case final melde?) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? melde(z) : null);
      unawaited(widget.stimme!.sprich(z.wer, z.text).then((_) => mounted && _fragt ? _antwort() : null));
      return;
    }
    if (widget.onZeile case final melde?) {
      final z = widget.zeilen.elementAtOrNull(_da - 1);
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? melde(z) : null);
    }
    if (_da <= widget.zeilen.length) {
      final z = widget.zeilen[_da - 1];
      widget.stimme?.sprich(z.wer, z.text);
      if (z.wer != null && !(widget.stimme?.hat(z.wer, z.text) ?? false)) {
        _redet = true;
        _mund = Timer(Duration(milliseconds: (z.text.length * 48).clamp(700, 4200)), () => setState(() => _redet = false));
      }
      return;
    }
    widget.stimme?.stopp();
    if (widget.neu.isEmpty) return;
    if (widget.neu.any((f) => f.id.startsWith('blatt_') && f.id.endsWith('_ganz'))) return Kapitelton.haelfte();
    widget.neu.any((f) => rissZu(f.id) != null) ? Kapitelton.riss() : Kapitelton.fund();
  }

  /// Die Frage ist gestellt.
  void _antwort() {
    setState(() => _fragt = false);
    _klinge();
  }

  void _weiter() {
    if (_fragt) return _antwort();
    if (_ende) {
      widget.stimme?.stopp();
      return widget.onFertig();
    }
    setState(() => _da++);
    _klinge();
    _zumSatz();
  }

  void _zumSatz() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final c = _jetztKey.currentContext;
        if (c != null) Scrollable.ensureVisible(c, alignment: _funde ? 0 : 1, duration: MBewegung.normal(context), curve: Curves.easeOut);
      });

  @override
  void dispose() {
    _mund?.cancel();
    super.dispose();
  }

  Sprecher? _wer(String? wer) => switch (wer) { null => null, 'ich' => widget.ich, final w => widget.sprecher(w) };

  /// Alle, die in dieser Szene ein Gesicht zeigen.
  late final _leute = [
    for (final w in {widget.davor?.wer, for (final z in widget.zeilen) z.wer})
      if (w != 'nachtradio')
        if (_wer(w)?.look case final look?) (look, sprecherFarbe(look)),
  ];

  /// Was schon gesagt ist, in ganzer Länge oder wieder nur die letzte Zeile.
  void _aufschlagen() {
    setState(() => _alles = !_alles);
    _zumSatz();
  }

  /// Wer bis zur aktuellen Zeile links und rechts Platz genommen hat. Der Spieler sitzt links, alle
  /// anderen wechseln sich rechts ab; ohne ihn sprechen zwei von beiden Seiten.
  (String?, String?) _plaetze() {
    String? links = widget.davor?.wer == 'ich' || widget.zeilen.any((z) => z.wer == 'ich') ? 'ich' : null, rechts, letzter;
    for (final z in widget.zeilen.take(_da)) {
      final w = z.wer;
      if (w == null || _wer(w) == null) continue;
      if (w != 'ich' && w != links && w != rechts) {
        if (rechts == null || links == 'ich' || letzter == links) {
          rechts = w;
        } else {
          links = w;
        }
      }
      letzter = w;
    }
    return (letzter == null && !_fragt ? null : links, rechts);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final gezeigt = widget.zeilen.take(_fragt ? 0 : _da).toList();
    final jetzt = _fragt ? widget.davor : gezeigt.isEmpty || _funde ? null : gezeigt.last;
    final wer = _wer(jetzt?.wer);
    final (links, rechts) = _plaetze();
    final vorher = _fragt ? const <Zeile>[] : [?widget.davor, ...gezeigt.take(gezeigt.length - (jetzt == null ? 0 : 1))];
    final alt = _funde ? const <Zeile>[] : (_alles ? vorher : vorher.skip(math.max(0, vorher.length - 1)).toList());

    Widget szene(bool klingt) => MFilmszene(
          bild: widget.bild,
          durchsichtig: widget.bild == null,
          marke: widget.marke,
          titel: widget.titel,
          onTippen: _weiter,
          textBreite: 940,
          figuren: links == null && rechts == null
              ? null
              : _Buehne(
                  links: links == null ? null : (wer: links, look: _wer(links)?.look),
                  rechts: rechts == null ? null : (wer: rechts, look: _wer(rechts)?.look),
                  aktiv: jetzt?.wer,
                  stimmung: switch (jetzt?.wer) {
                    null => PortraitStimmung.ruhig,
                    final w when widget.schlaeft?.call(w) ?? false => PortraitStimmung.schlafend,
                    _ => stimmungZu(jetzt!.text),
                  },
                  spricht: klingt || _redet,
                ),
          aktionen: [MKnopf(text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, taste: 'E', onPressed: _weiter)],
          text: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ?widget.kopf,
              for (final z in alt)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _aufschlagen,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: MMass.s8),
                    child: Text.rich(
                      TextSpan(children: [
                        if (_wer(z.wer) case final w?) TextSpan(text: '${w.name}: ', style: s.leise.copyWith(color: f.akzent)),
                        TextSpan(text: z.text),
                      ]),
                      maxLines: _alles ? null : 1,
                      overflow: _alles ? null : TextOverflow.ellipsis,
                      style: s.leise.copyWith(fontSize: breit ? 18 : 16),
                    ),
                  ),
                ),
              if (jetzt != null)
                Column(
                  key: _jetztKey,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (wer != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: MMass.s12),
                        child: Bauchbinde(name: wer.name, dazu: wer.rolle.isEmpty ? null : wer.rolle, farbe: jetzt.wer == 'nachtradio' ? null : sprecherFarbe(wer.look)),
                      ),
                    _Satz(
                      jetzt.text,
                      key: ValueKey(_fragt ? 0 : _da),
                      stil: (wer == null ? s.erzaehler : s.text).copyWith(
                        fontSize: _groesse(jetzt.text, breit),
                        height: 1.36,
                        color: f.papier,
                        shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
                      ),
                    ),
                  ],
                ),
              if (_funde)
                Column(
                  key: _jetztKey,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.ermittlung_neu_notiert, style: s.marke),
                    for (final (i, x) in widget.neu.indexed) FaktKarte(x, platz: i),
                  ],
                ),
            ],
          ),
        );

    final st = widget.stimme;
    final fenster = MediaQuery.sizeOf(context);
    final bild = Stack(
      fit: StackFit.expand,
      children: [
        Positioned(left: 0, top: 0, child: PortraitVorrat(_leute, size: math.min(fenster.height * 0.6, fenster.width * 0.9))),
        if (widget.bild == null) IgnorePointer(child: ColoredBox(color: f.grund.withValues(alpha: links == null && rechts == null ? 0.18 : 0.4))),
        if (_funde && FundeTisch.passt(context))
          FundeTisch(neu: widget.neu, quelle: widget.quelle ?? (_) => (wer: null, wo: null), onFertig: _weiter)
        else
          // Auch ohne Stimme derselbe Aufbau: Kommt sie mitten in der Szene an, bleibt das Bild stehen.
          ListenableBuilder(listenable: Listenable.merge([st]), builder: (_, _) => szene(jetzt?.wer != null && (st?.klingt(jetzt!.wer, jetzt.text) ?? false))),
      ],
    );
    return MFokusFang(
      onZurueck: _weiter,
      child: CallbackShortcuts(
        // Pfeil hoch schlägt auf, was schon gesagt ist, wie ein Tipp auf die Zeile von vorhin. Danach rollt er.
        bindings: {if (alt.isNotEmpty && !_alles) const SingleActivator(LogicalKeyboardKey.arrowUp): _aufschlagen},
        child: bild,
      ),
    );
  }

  /// Kurze Sätze stehen groß im Bild, lange bleiben lesbar.
  static double _groesse(String text, bool breit) => switch (text.length) {
        < 110 => breit ? 30 : 23,
        < 260 => breit ? 26 : 20,
        _ => breit ? 23 : 18,
      };
}

/// Ein Satz, der weich ins Bild kommt.
class _Satz extends StatelessWidget {
  const _Satz(this.text, {super.key, required this.stil});
  final String text;
  final TextStyle stil;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
        duration: MBewegung.normal(context),
        curve: Curves.easeOut,
        builder: (context, t, kind) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: kind)),
        child: Text(text, style: stil),
      );
}

typedef _Platz = ({String wer, LookDef? look});

/// Zwei feste Plätze: Wer gerade spricht, tritt ins Licht.
class _Buehne extends StatelessWidget {
  const _Buehne({this.links, this.rechts, this.aktiv, required this.stimmung, required this.spricht});
  final _Platz? links, rechts;
  final String? aktiv;
  final PortraitStimmung stimmung;
  final bool spricht;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final breit = MRahmen.doppelseite(context);
            final allein = links == null || rechts == null;
            final gross = breit ? (box.maxHeight * 0.98).clamp(80.0, 660.0) : math.min(box.maxHeight * 0.98, box.maxWidth * (allein ? 1.04 : 0.92)).clamp(60.0, 560.0);
            Widget platz(_Platz p, {required bool istLinks}) {
              final an = aktiv == p.wer;
              return AnimatedPositioned(
                key: ValueKey(istLinks),
                duration: MBewegung.normal(context),
                curve: Curves.easeOutCubic,
                bottom: 0,
                left: istLinks ? (allein ? (breit ? box.maxWidth * 0.06 : (box.maxWidth - gross) / 2) : (breit ? box.maxWidth * 0.03 : -gross * (an ? 0.12 : 0.3))) : null,
                right: istLinks ? null : (allein ? (breit ? box.maxWidth * 0.12 : (box.maxWidth - gross) / 2) : (breit ? box.maxWidth * 0.03 : -gross * (an ? 0.12 : 0.3))),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: an ? 1 : 0),
                  duration: MBewegung.normal(context),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, kind) => Transform.scale(
                    scale: 0.88 + 0.12 * t,
                    alignment: istLinks ? Alignment.bottomLeft : Alignment.bottomRight,
                    child: ColorFiltered(colorFilter: ColorFilter.mode(Color.lerp(Color.lerp(MFarben.von(context).grund, Colors.white, 0.4), Colors.white, t)!, BlendMode.modulate), child: kind),
                  ),
                  child: AnimatedSwitcher(
                    duration: MBewegung.normal(context),
                    // Wer schnell weitertippt, holt jemanden zurück, der noch ausblendet.
                    layoutBuilder: mBlendstapel,
                    child: p.look == null || p.wer == 'nachtradio'
                        // Das Nachtradio ist nur eine Stimme: Es zeigt sein Zeichen.
                        ? Padding(key: const ValueKey('nachtradio'), padding: EdgeInsets.all(gross * 0.16), child: EulenZeichen(groesse: gross * 0.68))
                        : Transform.flip(
                            key: ValueKey(p.wer),
                            flipX: !istLinks,
                            child: LebendesPortrait(look: p.look!, size: gross, stimmung: an ? stimmung : PortraitStimmung.ruhig, spricht: an && spricht, kante: sprecherFarbe(p.look!), accent: sprecherFarbe(p.look!)),
                          ),
                  ),
                ),
              );
            }

            final l = links == null ? null : platz(links!, istLinks: true);
            final r = rechts == null ? null : platz(rechts!, istLinks: false);
            // Wer spricht, steht vorn.
            final vorn = aktiv != null && aktiv == links?.wer;
            return Stack(clipBehavior: Clip.none, children: vorn ? [?r, ?l] : [?l, ?r]);
          },
        ),
      );
}

/// Zeichen einer Faktart.
IconData faktZeichen(FaktArt a) => switch (a) {
      FaktArt.ding => Icons.search_rounded,
      FaktArt.aussage => Icons.chat_bubble_outline_rounded,
      FaktArt.schrift => Icons.description_outlined,
      FaktArt.gedanke => Icons.lightbulb_outline_rounded,
    };

/// Ein Fakt mit Titel und Text; Schriftstücke liegen als Blatt daneben.
class FaktKarte extends StatelessWidget {
  const FaktKarte(this.fakt, {super.key, this.platz});
  final Fakt fakt;

  /// Mit Nummer schiebt sich die Karte herein, eine nach der anderen.
  final int? platz;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final riss = rissZu(fakt.id);
    final karte = Padding(
      padding: const EdgeInsets.only(top: MMass.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (riss != null)
            Schattenriss(wer: riss, breite: breit ? 132 : 96)
          else if (fakt.zeilen.isNotEmpty)
            SizedBox(
              width: breit ? 132 : 96,
              child: MBlatt(
                echt: true,
                neigung: -0.03,
                samen: fakt.id.length,
                padding: const EdgeInsets.all(10),
                child: Text(fakt.zeilen.take(4).join('\n'), maxLines: 5, overflow: TextOverflow.ellipsis, style: MDruckSchrift.maschine.copyWith(fontSize: 9)),
              ),
            )
          else
            DecoratedBox(
              decoration: ShapeDecoration(color: f.akzent, shape: const MSchraege(schraege: 8)),
              child: SizedBox.square(dimension: 46, child: Icon(faktZeichen(fakt.art), color: f.akzentAuf)),
            ),
          SizedBox(width: breit ? MMass.s20 : MMass.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fakt.titel, style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 20, height: 1.12)),
                if (fakt.text.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(fakt.text, style: s.text.copyWith(fontSize: breit ? 19 : 17))),
              ],
            ),
          ),
        ],
      ),
    );
    if (platz == null || MBewegung.ruhig(context)) return karte;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + 140 * math.min(platz!, 4)),
      curve: Interval(math.min(platz!, 4) * 0.12, 1, curve: Curves.easeOutCubic),
      builder: (context, t, kind) => Opacity(opacity: t, child: Transform.translate(offset: Offset(-28 * (1 - t), 0), child: kind)),
      child: karte,
    );
  }
}

/// Ein kleines Wort zum Wählen: Kärtchen, Filter, Wörter für den Bericht. Lange Texte brechen um.
class Wortkarte extends StatelessWidget {
  const Wortkarte(this.text, {super.key, this.gewaehlt = false, this.vergeben = false, required this.onTap});
  final String text;
  final bool gewaehlt;

  /// Liegt schon woanders: tritt zurück, bleibt aber antippbar.
  final bool vergeben;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: gewaehlt,
      child: Material(
        color: gewaehlt ? f.akzent : f.flaecheHoch.withValues(alpha: vergeben ? 0.35 : 0.95),
        shape: MSchraege(schraege: 8, side: BorderSide(color: gewaehlt ? f.akzent : Colors.white.withValues(alpha: vergeben ? 0.12 : 0.28))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 20, 10),
              child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.2, color: gewaehlt ? f.akzentAuf : (vergeben ? f.papierLeise : f.papier))),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zieht [data] hinter dem Zeiger her: mit der Maus sofort, mit dem Finger nach kurzem Halten,
/// damit die Liste weiter rollt. Antippen bleibt immer der zweite Weg.
class Ziehbar extends StatelessWidget {
  const Ziehbar({super.key, required this.data, required this.schild, required this.child});
  final Object data;

  /// Steht auf dem Schild, das mitwandert.
  final String schild;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final mit = Transform.translate(
      offset: const Offset(-24, -30),
      child: Transform.rotate(
        angle: -0.03,
        child: Material(
          type: MaterialType.transparency,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: DecoratedBox(
              decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(), shadows: const [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 8))]),
              child: Padding(padding: const EdgeInsets.fromLTRB(16, 10, 30, 11), child: Text(schild, maxLines: 2, overflow: TextOverflow.ellipsis, style: s.text.copyWith(color: f.signalAuf))),
            ),
          ),
        ),
      ),
    );
    final hinten = Opacity(opacity: 0.35, child: child);
    return _MausZug(
      data: data,
      feedback: mit,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      childWhenDragging: hinten,
      child: LongPressDraggable<Object>(
        data: data,
        delay: const Duration(milliseconds: 220),
        feedback: mit,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        childWhenDragging: hinten,
        child: child,
      ),
    );
  }
}

class _MausZug extends Draggable<Object> {
  const _MausZug({required super.data, required super.feedback, required super.child, super.childWhenDragging, super.dragAnchorStrategy});

  @override
  MultiDragGestureRecognizer createRecognizer(GestureMultiDragStartCallback onStart) =>
      ImmediateMultiDragGestureRecognizer(supportedDevices: const {PointerDeviceKind.mouse, PointerDeviceKind.stylus})..onStart = onStart;
}

/// Nimmt etwas auf, das [Ziehbar] bringt, und leuchtet, solange es darüber schwebt.
class Ablage<T extends Object> extends StatelessWidget {
  const Ablage({super.key, required this.nimmt, required this.onAblegen, required this.child});
  final bool Function(T data) nimmt;
  final void Function(T data) onAblegen;
  final Widget child;

  @override
  Widget build(BuildContext context) => DragTarget<Object>(
        onWillAcceptWithDetails: (d) => switch (d.data) { final T x => nimmt(x), _ => false },
        onAcceptWithDetails: (d) => onAblegen(d.data as T),
        builder: (context, darueber, _) => AnimatedContainer(
          duration: MBewegung.schnell(context),
          foregroundDecoration: ShapeDecoration(
            shape: MSchraege(side: BorderSide(color: darueber.isEmpty ? Colors.transparent : MFarben.von(context).signal, width: 3)),
          ),
          child: child,
        ),
      );
}

/// Unterschiedlich viel Rest auf einer Leiste aus schrägen Feldern, etwa die Geduld im Verhör.
class Restleiste extends StatelessWidget {
  const Restleiste({super.key, required this.rest, required this.gesamt, required this.semantik});
  final int rest, gesamt;
  final String semantik;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      label: semantik,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < gesamt; i++)
            AnimatedContainer(
              duration: MBewegung.normal(context),
              margin: const EdgeInsets.only(right: 3),
              width: 30,
              height: 11,
              decoration: ShapeDecoration(
                color: i < rest ? (rest * 3 <= gesamt ? f.gefahr : f.akzent) : Colors.white.withValues(alpha: 0.12),
                shape: const MSchraege(schraege: 7, links: true),
              ),
            ),
        ],
      ),
    );
  }
}
