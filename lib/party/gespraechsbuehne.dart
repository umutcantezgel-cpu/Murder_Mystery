import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../handgriffe/vorleser.dart';
import '../klang/kapitelstimme.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'aussage_stimme.dart';
import 'party_stil.dart';
import 'sitzung.dart';

/// Was zwischen den Anführungszeichen steht: gesprochen wird es, gezeigt wird das Drumherum.
final _gesprochen = RegExp('„[^“]*“|“[^”]*”');

/// Mienen, die im Drumherum stehen („Sie lächelt.“), der Reihe nach geprüft.
final _regie = [
  (RegExp(r'ohne (zu |ein |jedes )?lächeln|lächelt nicht|lächeln (verschwindet|geht aus)|without (a )?smil'), PortraitStimmung.ruhig),
  (RegExp(r'lächel|\blach(t|en|end)\b|grins|strahlt|zwinker|kichert|schmunzel|freut sich|smil|laugh|\bgrin|beam|wink(s|ing)?\b|chuckl|giggl'), PortraitStimmung.freundlich),
  (RegExp(r'zuckt zusammen|\berschr|erstarrt|\bblass\b|schluckt|reißt die augen|fährt herum|flinch|startl|freez|turns pale|gulp|swallow'), PortraitStimmung.erschrocken),
  (RegExp(r'seufz|\bträne|lässt die schultern|schultern sinken|\btraurig|stimme bricht|sigh|\btear(s|ful)?\b|shoulders (drop|sink|sag)'), PortraitStimmung.traurig),
  (RegExp(r'schnaubt|knurrt|funkelt|verschränkt die arme|faucht|presst die lippen|haut auf|snort|growl|glare|(folds|crosses) (his|her|their) arms|snap(s|ped) '), PortraitStimmung.aergerlich),
  (RegExp(r'mustert|zieht eine augenbraue|kneift|runzelt|verengt|sizes you up|raises an eyebrow|narrow|frown|squint'), PortraitStimmung.misstrauisch),
];

/// Wie jemand aussieht, der [text] sagt. Liest nur, was alle hören; verrät nie mehr als der Satz.
/// Steht die Miene schon im Satz, gilt sie vor allem, was gesprochen wird.
PortraitStimmung stimmungZu(String text) {
  final t = text.toLowerCase();
  if (_gesprochen.hasMatch(t)) {
    final drumherum = t.replaceAll(_gesprochen, ' ');
    for (final (worte, miene) in _regie) {
      if (worte.hasMatch(drumherum)) return miene;
    }
  }
  if (RegExp(r'\bangst|\berschr|\bschrei(e|t|en|st)?\b|geschrien|plötzlich|scared|afraid|scream|suddenly').hasMatch(t)) return PortraitStimmung.erschrocken;
  if (RegExp('leider|traurig|vermiss|schade|tut mir leid|sadly|sorry|miss him').hasMatch(t)) return PortraitStimmung.traurig;
  // Steht der Satz in Anführungszeichen, zählt sein letztes Zeichen davor.
  final ende = t.trimRight().replaceFirst(RegExp('[“”"]+\$'), '');
  if (ende.endsWith('!') || RegExp(r'unverschämt|frechheit|wütend|\bstreit|\bangry|nonsense|how dare').hasMatch(t)) return PortraitStimmung.aergerlich;
  if (ende.endsWith('?')) return PortraitStimmung.misstrauisch;
  if (RegExp(r'\bgern|natürlich|\blach(e|t|en)?\b|freu|\bdanke|of course|\bglad|\blaugh|\bthank').hasMatch(t)) return PortraitStimmung.freundlich;
  return PortraitStimmung.ruhig;
}

/// Zwei Leute im Gespräch, groß im Bild: links, wer spricht, rechts im Halbdunkel, wer zuhört.
/// Gehört hinter den Text einer [PartySzene].
class Gespraechsbuehne extends StatelessWidget {
  const Gespraechsbuehne({super.key, required this.sprecher, this.farbe, this.partner, this.partnerFarbe, this.stimmung = PortraitStimmung.ruhig, this.spricht = false, this.stempel});

  final LookDef sprecher;
  final Color? farbe;
  final LookDef? partner;
  final Color? partnerFarbe;
  final PortraitStimmung stimmung;
  final bool spricht;

  /// Schlägt quer über der Person auf, die gerade spricht.
  final String? stempel;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final breit = MRahmen.doppelseite(context);
        final gross = breit ? (box.maxHeight * 0.95).clamp(80.0, 620.0) : (box.maxHeight * 0.98).clamp(60.0, box.maxWidth * 1.02);
        final klein = gross * 0.8;
        final akzent = context.farben.akzent;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (partner case final p?)
              Positioned(
                right: breit ? 0 : -klein * 0.3,
                bottom: 0,
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(Color.lerp(context.farben.grund, Colors.white, 0.42)!, BlendMode.modulate),
                  child: Transform.flip(
                    flipX: true,
                    child: LebendesPortrait(key: ValueKey('hoert-${p.hashCode}'), look: p, size: klein, kante: partnerFarbe, accent: partnerFarbe ?? akzent),
                  ),
                ),
              ),
            Positioned(
              left: partner == null && !breit ? (box.maxWidth - gross) / 2 : (breit ? box.maxWidth * 0.03 : -gross * 0.1),
              bottom: 0,
              child: AnimatedSwitcher(
                layoutBuilder: mBlendstapel,
                duration: MBewegung.schnell(context),
                child: LebendesPortrait(
                  key: ValueKey('spricht-${sprecher.hashCode}'),
                  look: sprecher,
                  size: gross,
                  stimmung: stimmung,
                  spricht: spricht,
                  kante: farbe,
                  accent: farbe ?? akzent,
                ),
              ),
            ),
            if (stempel case final wort?)
              Positioned(
                // Neben dem Kopf; schmal quer über der Brust, dort ist sonst kein Platz.
                left: breit ? box.maxWidth * 0.03 + gross * 0.62 : gross * 0.14,
                bottom: breit ? gross * 0.5 : gross * 0.1,
                child: MStempel(key: ValueKey('stempel-${sprecher.hashCode}'), text: wort.toUpperCase(), etikett: true, groesse: (gross * 0.075).clamp(14.0, 34.0), aufschlagen: true),
              ),
          ],
        );
      },
    ),
  );
}

/// Mehrere Leute nebeneinander, groß im Bild. Wer nicht [hell] ist, steht im Dunkeln.
class Personenreihe extends StatelessWidget {
  const Personenreihe({super.key, required this.leute});

  final List<({LookDef look, Color? farbe, bool hell})> leute;

  /// Die Schultern verlieren sich nach unten, statt mit einer Kante zu enden, und [licht] färbt die Person.
  /// Beides in einem Zug: Jede weitere Ebene kostet im Browser Zeit.
  static Widget _imLicht(Widget kind, Color licht) => ClipRect(
    // Ein Haar kürzer: Auf halben Bildpunkten bliebe von der untersten Zeile sonst ein Strich stehen.
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 0.98,
      child: ShaderMask(
        blendMode: BlendMode.modulate,
        shaderCallback: (r) =>
            LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [licht, licht, licht.withValues(alpha: 0)], stops: const [0, 0.7, 0.98]).createShader(r),
        child: kind,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final n = leute.length;
        if (n == 0) return const SizedBox.shrink();
        // Wo es hoch und schmal ist, stehen sie in zwei Reihen, die hintere höher.
        final zwei = n > 3 && box.maxHeight > box.maxWidth * 0.8;
        final hinten = zwei ? (n / 2).ceil() : 0;
        final gross = <double>[];
        final stellen = <Offset>[];
        void reihe(int zahl, double hoehe, double unten) {
          // Die Schultern überlappen sich um ein gutes Drittel.
          final g = hoehe.clamp(40.0, box.maxWidth / (0.62 * (zahl - 1) + 1) * (zahl > 5 ? 1.25 : 1.08));
          final schritt = zahl == 1 ? 0.0 : ((box.maxWidth - g) / (zahl - 1)).clamp(0.0, g * 0.74);
          final links = (box.maxWidth - g - schritt * (zahl - 1)) / 2;
          for (var i = 0; i < zahl; i++) {
            gross.add(g);
            stellen.add(Offset(links + schritt * i, unten + (i.isEven ? 0 : g * 0.05)));
          }
        }

        if (zwei) {
          reihe(hinten, box.maxHeight * 0.52, 0);
          // Die vordere Reihe steht so tief, dass die Gesichter dahinter frei bleiben.
          final g = gross.first;
          for (var i = 0; i < hinten; i++) {
            stellen[i] += Offset(0, g * 0.78);
          }
          reihe(n - hinten, box.maxHeight * 0.54, 0);
        } else {
          reihe(n, box.maxHeight * 0.92, 0);
        }
        // Erst die hintere Reihe, dann von außen nach innen: Die Mitte steht vorn.
        double abstand(int i) => zwei ? (i < hinten ? (i - (hinten - 1) / 2).abs() + 100 : (i - hinten - (n - hinten - 1) / 2).abs()) : (i - (n - 1) / 2).abs();
        final folge = [for (var i = 0; i < n; i++) i]..sort((a, b) => abstand(b).compareTo(abstand(a)));
        final dunkel = Color.lerp(context.farben.grund, Colors.white, 0.2)!;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final i in folge)
              Positioned(
                left: stellen[i].dx,
                bottom: stellen[i].dy,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: leute[i].hell ? 1 : 0),
                  duration: MBewegung.normal(context),
                  builder: (context, t, kind) => _imLicht(kind!, Color.lerp(dunkel, Colors.white, t)!),
                  child: LebendesPortrait(look: leute[i].look, size: gross[i], kante: leute[i].farbe, accent: leute[i].farbe ?? context.farben.akzent),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// Der Name wie eine Bauchbinde: schräger Balken mit der Farbe der Figur, daneben leise [dazu].
class Bauchbinde extends StatelessWidget {
  const Bauchbinde({super.key, required this.name, this.farbe, this.dazu});

  final String name;
  final Color? farbe;
  final String? dazu;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final breit = MRahmen.doppelseite(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: MMass.s12,
      runSpacing: 2,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(color: f.papier, shape: const MSchraege(schraege: 12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (farbe case final g?)
                ColoredBox(
                  color: g,
                  child: SizedBox(width: 10, height: breit ? 40 : 32),
                ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 3, breit ? 28 : 22, 4),
                  child: Text(
                    name,
                    style: MRohSchrift.knopf.copyWith(fontSize: breit ? 27 : 21, color: f.grund),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (dazu case final d?)
          Text(
            d,
            style: context.schrift.leise.copyWith(
              fontSize: breit ? 18 : 15,
              shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
            ),
          ),
      ],
    );
  }
}

/// Eine gesprochene Aussage: Sie erscheint im Sprechtempo, ein Tipp zeigt sofort alles. Meldet
/// über [onSpricht], ob gerade jemand redet (Aufnahme oder laufender Text). Rechts der Hörknopf.
class Gesprochenes extends StatefulWidget {
  const Gesprochenes({super.key, required this.sitzung, required this.kennung, required this.text, this.onSpricht, this.hoerbar = true, this.groesse, this.wer});

  final PartySitzung sitzung;
  final String kennung;
  final String text;

  /// Wer das einfach so dahinsagt: Die Zeile kommt dann gleich aus den Abendstimmen der Akte.
  final String? wer;
  final ValueChanged<bool>? onSpricht;

  /// Gibt es zu dieser Aussage eine Aufnahme?
  final bool hoerbar;
  final double? groesse;

  @override
  State<Gesprochenes> createState() => _GesprochenesState();
}

class _GesprochenesState extends State<Gesprochenes> {
  bool _laeuft = true, _ton = false;
  Kapitelstimme? _band;
  Timer? _zuEnde;

  void _melde() => widget.onSpricht?.call(_laeuft || _ton);

  void _sagt(String wer) {
    final dauer = Vorleser.lies(context, widget.text, wer: wer);
    if (dauer == null) return;
    _band = Vorleser.von(context);
    _ton = true;
    _zuEnde = Timer(dauer, () {
      _ton = false;
      _melde();
    });
  }

  @override
  void dispose() {
    if (_zuEnde?.isActive ?? false) _band?.stopp();
    _zuEnde?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MBewegung.ruhig(context)) _laeuft = false;
      if (widget.wer case final wer?) _sagt(wer);
      _melde();
    });
  }

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MSchreibmaschine(
            widget.text,
            still: true,
            zeichenProSekunde: 75,
            stil: MRohSchrift.erzaehler.copyWith(
              fontSize: widget.groesse ?? (breit ? 28 : 21),
              height: 1.36,
              fontStyle: MKlareSchrift.kursive,
              shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
            ),
            onFertig: () {
              _laeuft = false;
              _melde();
            },
          ),
        ),
        if (widget.hoerbar)
          AussageStimme(
            sitzung: widget.sitzung,
            kennung: widget.kennung,
            text: widget.text,
            vonSelbst: 0,
            onSpricht: (an) {
              _ton = an;
              _melde();
            },
          ),
      ],
    );
  }
}

/// Was von einer Aussage im Notizbuch landet: Stift und Satz.
class Merksatz extends StatelessWidget {
  const Merksatz(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: MMass.s8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3, right: 10),
          child: Icon(Icons.edit_rounded, size: 17, color: context.farben.akzent),
        ),
        Expanded(
          child: Text(text, style: context.schrift.text.copyWith(color: context.farben.akzentHell)),
        ),
      ],
    ),
  );
}

/// Eine Person zum Antippen: Porträt, Name und eine Zeile dazu.
class PersonenZeile extends StatelessWidget {
  const PersonenZeile({super.key, required this.look, this.farbe, required this.name, this.dazu, this.erledigt = false, this.onTap, this.symbol = Icons.chevron_right_rounded});

  final LookDef look;
  final Color? farbe;
  final String name;
  final String? dazu;
  final bool erledigt;
  final VoidCallback? onTap;
  final IconData symbol;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    child: MBlatt(
      randFarbe: farbe,
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      onTap: onTap,
      child: Row(
        children: [
          ExcludeSemantics(
            child: MPortrait(look: look, groesse: 62, akzent: farbe),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                MGanzeWorte(name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 19)),
                if (dazu case final d? when d.isNotEmpty) MGanzeWorte(d, stil: MPapierSchrift.leise.copyWith(fontSize: 16)),
              ],
            ),
          ),
          if (onTap != null || erledigt) Icon(erledigt ? Icons.check_rounded : symbol, size: 24, color: erledigt ? context.farben.akzent : context.farben.papierLeise),
        ],
      ),
    ),
  );
}

/// Reihum wandert das Gerät: Die Figur steht groß da, der Satz sagt, wer es bekommt, und erst
/// der Knopf dieser Person zeigt, was nur sie sehen darf.
class GeraetAn extends StatelessWidget {
  const GeraetAn({
    super.key,
    required this.sitzung,
    required this.rolle,
    this.marke,
    required this.text,
    required this.zeigen,
    this.zeigenKey,
    required this.onZeigen,
    required this.onZurueck,
  });

  final PartySitzung sitzung;
  final String rolle;
  final String? marke;
  final String text;
  final String zeigen;
  final Key? zeigenKey;
  final VoidCallback onZeigen;
  final VoidCallback onZurueck;

  @override
  Widget build(BuildContext context) => PartySzene(
    kulisse: 3,
    offen: 0.75,
    marke: marke,
    figuren: Gespraechsbuehne(sprecher: sitzung.figurAussehen(rolle), farbe: sitzung.figurFarbe(rolle), stimmung: PortraitStimmung.freundlich),
    aktionen: [
      PartyKnopf(text: sitzung.ui('ui.allgemein.zurueck'), haupt: false, onPressed: onZurueck),
      PartyKnopf(key: zeigenKey, text: zeigen, icon: Icons.visibility_rounded, onPressed: onZeigen),
    ],
    text: MGanzeWorte(text, stil: context.schrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 58 : 34, height: 1.02)),
  );
}

/// Was du sagen kannst: ein schräger Balken mit dem ganzen Satz, auf Wunsch mit Zeichen und
/// kleiner Zeile darüber ([haltung]).
class Antwortbalken extends StatefulWidget {
  const Antwortbalken({super.key, required this.text, this.haltung, this.icon, this.nummer, required this.onTap});

  final String text;

  /// Zifferntaste (1 bis 9), mit der sich diese Antwort auch wählen lässt. Am Rechner steht sie
  /// statt des Bildchens da.
  final int? nummer;
  final String? haltung;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  State<Antwortbalken> createState() => _AntwortbalkenState();
}

class _AntwortbalkenState extends State<Antwortbalken> {
  bool _nah = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_taste);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_taste);
    super.dispose();
  }

  /// Die Ziffer gilt, wohin auch immer der Fokus zeigt, solange kein Fenster über den Antworten liegt.
  bool _taste(KeyEvent e) {
    final n = widget.nummer;
    if (n == null || e is! KeyDownEvent || !(ModalRoute.of(context)?.isCurrent ?? true) || !TickerMode.valuesOf(context).enabled) return false;
    if (FocusManager.instance.primaryFocus?.context?.widget is EditableText) return false;
    if (e.logicalKey.keyId != LogicalKeyboardKey.digit0.keyId + n && e.logicalKey.keyId != LogicalKeyboardKey.numpad0.keyId + n) return false;
    widget.onTap();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final breit = MRahmen.doppelseite(context);
    final auf = _nah ? f.signalAuf : f.papier;
    final zeichen = _nah ? f.signalAuf : f.akzent;
    final taste = Eingabe.tastatur && !Eingabe.pad.value ? widget.nummer : null;
    return Semantics(
      container: true,
      button: true,
      label: widget.haltung == null ? widget.text : '${widget.haltung}: ${widget.text}',
      onTap: widget.onTap,
      excludeSemantics: true,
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
              color: _nah ? f.signal : f.flaeche.withValues(alpha: 0.9),
              shape: MSchraege(schraege: 16, side: BorderSide(color: _nah ? f.signal : Colors.white.withValues(alpha: 0.3))),
            ),
            padding: const EdgeInsets.fromLTRB(16, 9, 30, 10),
            child: Row(
              children: [
                if (taste != null) SizedBox(width: 24, child: MTaste('$taste', hell: true)) else Icon(widget.icon ?? Icons.chat_bubble_outline_rounded, size: 21, color: zeichen),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.haltung case final h?)
                        Row(
                          children: [
                            if (taste != null && widget.icon != null) ...[Icon(widget.icon, size: 16, color: zeichen), const SizedBox(width: 6)],
                            Flexible(child: Text(h, style: MRohSchrift.knopf.copyWith(fontSize: 14, color: zeichen))),
                          ],
                        ),
                      Text(
                        widget.text,
                        style: context.schrift.text.copyWith(fontSize: breit ? 19 : 17, height: 1.25, color: auf),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
