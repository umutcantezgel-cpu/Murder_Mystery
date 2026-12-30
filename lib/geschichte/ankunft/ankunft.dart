import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ermittlung/kapitel.dart';
import '../../handgriffe/rahmen.dart' show handgriffDruck;
import '../../klang/kapitelstimme.dart';
import '../../klang/regie.dart' hide Augenblick;
import '../../klang/spielmusik.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import 'abendfrieden.dart';
import 'blue_palm.dart';
import 'geschichte_02.dart';
import 'geschichte_03.dart';
import 'geschichte_04.dart';
import 'geschichte_05.dart';
import 'geschichte_06.dart';
import 'geschichte_07.dart';
import 'geschichte_08.dart';
import 'geschichte_09.dart';
import 'geschichte_10.dart';
import 'geschichte_11.dart';
import 'geschichte_12.dart';
import 'geschichte_13.dart';
import 'geschichte_14.dart';
import 'geschichte_15.dart';
import 'geschichte_16.dart';
import 'geschichte_17.dart';
import 'geschichte_18.dart';
import 'geschichte_19.dart';
import 'geschichte_20.dart';
import 'geschichte_21.dart';
import 'geschichte_22.dart';
import 'geschichte_23.dart';
import 'geschichte_24.dart';
import 'gewoelbe.dart';
import 'nachtexpress.dart';
import 'ravensmoor.dart';
import 'schlosskeller.dart';
import 'sendeschluss.dart';
import 'siegel.dart';
import 'stand.dart';
import 'zartbitter.dart';

/// Die Ankunft in einem Fall, zum Selberspielen: Sie erzählt genau den Vorspann des ersten Kapitels, mit denselben Sätzen
/// und derselben Stimme, aber man ist dabei. Danach beginnt das Kapitel ohne ihn.
///
/// Wie im Auftakt der großen Geschichte bleibt nichts stehen: Wer nur zusieht, wird trotzdem weitergeführt.
class Ankunft extends StatefulWidget {
  const Ankunft({super.key, required this.kapitel, required this.bild, required this.onFertig, required this.onRaus});

  final Kapitel kapitel;
  final Ankunftsbild bild;
  final VoidCallback onFertig, onRaus;

  /// Schaltet sie ein (`main`). In Tests beginnt das Kapitel gleich.
  static bool an = false;

  static final _bilder = <String, Ankunftsbild Function(LookDef look)>{
    'ravensmoor_01': AnkunftRavensmoor.new,
    'nachtexpress_01': AnkunftNachtexpress.new,
    'siegel_01': AnkunftSiegel.new,
    'blue_palm_01': AnkunftBluePalm.new,
    'schlosskeller_01': AnkunftSchlosskeller.new,
    'gewoelbe_01': AnkunftGewoelbe.new,
    'sendeschluss_01': AnkunftSendeschluss.new,
    'abendfrieden_01': AnkunftAbendfrieden.new,
    'zartbitter_01': AnkunftMandelbruck.new,
    'geschichte_02': AnkunftVorzimmer.new,
    'geschichte_03': AnkunftDreiSchloesser.new,
    'geschichte_04': AnkunftKeinerGefragt.new,
    'geschichte_05': AnkunftDonnerstag.new,
    'geschichte_06': AnkunftKeineSpur.new,
    'geschichte_07': AnkunftZwanzigMinuten.new,
    'geschichte_08': AnkunftEinTeller.new,
    'geschichte_09': AnkunftMittwochs.new,
    'geschichte_10': AnkunftZeugen.new,
    'geschichte_11': AnkunftAufSendung.new,
    'geschichte_12': AnkunftAndereHaelfte.new,
    'geschichte_13': AnkunftVonWem.new,
    'geschichte_14': AnkunftMaske.new,
    'geschichte_15': AnkunftTauwetter.new,
    'geschichte_16': AnkunftFruehzug.new,
    'geschichte_17': AnkunftArbeitseinsatz.new,
    'geschichte_18': AnkunftBurgfest.new,
    'geschichte_19': AnkunftFreibad.new,
    'geschichte_20': AnkunftGeduld.new,
    'geschichte_21': AnkunftLindenwall.new,
    'geschichte_22': AnkunftOktober.new,
    'geschichte_23': AnkunftMartinsabend.new,
    'geschichte_24': AnkunftEinWort.new,
  };

  /// Das Bild zu diesem Kapitel, wenn es eins gibt. Ohne Bewegung oder mit Bildschirmleser liest man den Vorspann wie sonst.
  static Ankunftsbild? zu(BuildContext context, Kapitel k, LookDef look) {
    if (!an || MBewegung.ruhig(context) || MediaQuery.accessibleNavigationOf(context)) return null;
    final bild = _bilder.containsKey(k.id) ? neu(k.id, look) : null;
    return bild?.zeilen == k.vorspann.length ? bild : null;
  }

  static Ankunftsbild neu(String kapitel, LookDef look) => _bilder[kapitel]!(look);

  /// Kapitel mit einer Ankunft.
  static Iterable<String> get kapitelMit => _bilder.keys;

  @override
  State<Ankunft> createState() => AnkunftState();
}

class AnkunftState extends State<Ankunft> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_takt);
  final stand = Ankunftsstand();
  final _hier = FocusNode(debugLabel: 'Ankunft');
  late final _ablauf = widget.bild.ablauf;
  Kapitelstimme? _stimme;
  Duration _zuletzt = Duration.zero;

  bool _geht = false, _taste = false, _finger = false, _aus = false;
  Offset? _fingerBei;

  /// Seit wann niemand etwas getan hat, und seit wann Satz und Tat fertig sind.
  double _ruhe = 0, _nach = 0;

  /// Diese Sekunden wischt die Hand noch von selbst.
  double _zug = 0;
  int _zehntel = 0;

  int _zeile = -1;
  double _rest = 0, _blende = 0;
  bool _zu = false;

  Augenblick get _jetzt => _ablauf[stand.i];
  bool get _offen => _jetzt.tat != null && stand.fertigHer(stand.i) < 0;

  /// Es gibt etwas zu tun, und es ist so weit.
  bool _bereit = false;

  @override
  void initState() {
    super.initState();
    _bereit = (_jetzt.tat?.ab ?? 0) <= 0;
    _uhr.start();
    unawaited(Kapitelstimme.laden(widget.kapitel.id).timeout(const Duration(seconds: 2), onTimeout: () => Kapitelstimme.stumm(widget.kapitel.id)).then((s) {
      if (!mounted) return s.dispose();
      _stimme = s;
      _fangAn();
    }));
  }

  @override
  void dispose() {
    Musikregie.instanz.spielteil(this, null);
    _uhr.dispose();
    _stimme?.dispose();
    stand.dispose();
    _hier.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ Ablauf

  /// Das Stück des Falls, und mit jedem Augenblick wächst seine zweite Spur.
  void _musik() => Musikregie.instanz.spielteil(
    this,
    ankunftKlang(widget.kapitel.id.replaceFirst(RegExp(r'_\d+$'), ''), widget.bild.atmo[math.min(stand.i, widget.bild.atmo.length - 1)], stand.i / _ablauf.length),
  );

  void _fangAn() {
    _musik();
    _jetzt.klang?.call();
    if (_jetzt.zeile case final z?) {
      final text = widget.kapitel.vorspann[z].text, s = _stimme!;
      _zeile = z;
      _rest = s.dauer(null, text).inMilliseconds / 1000 + 0.35;
      unawaited(s.sprich(null, text));
    }
    setState(() {});
  }

  void _weiter() {
    if (_zu || _aus) return;
    _hier.requestFocus();
    if (stand.i + 1 >= _ablauf.length) return _fertig();
    if (_jetzt.schnitt) {
      setState(() => _zu = true);
    } else {
      _naechster();
    }
  }

  void _naechster() {
    stand.beginne(stand.i + 1);
    _ruhe = _nach = _zug = _rest = 0;
    _zehntel = 0;
    _geht = _zu = false;
    _bereit = (_jetzt.tat?.ab ?? 0) <= 0;
    _fangAn();
  }

  void _fertig() {
    if (_aus) return;
    _aus = true;
    _uhr.stop();
    widget.onFertig();
  }

  void _takt(Duration jetzt) {
    final s = math.min(0.05, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    if (s <= 0 || _stimme == null) return;
    if (_rest > 0) _rest -= s;
    if (_zu) {
      setState(() => _blende = math.max(0, _blende - s / 0.45));
      if (_blende == 0) _naechster();
    } else if (_blende < 1) {
      setState(() => _blende = math.min(1, _blende + s / 0.6));
    }
    var laeuft = false;
    if (_jetzt.tat case final tat? when _offen && !_bereit) {
      stand.vor(s, laeuft: false);
      if (stand.her(stand.i) >= tat.ab) setState(() => _bereit = true);
    } else if (_jetzt.tat case final tat? when _offen) {
      final selbst = _rest <= 0 && (_ruhe += s) > 6;
      switch (tat.griff) {
        case Griff.tippen:
          if (selbst) {
            _tu();
            _ruhe = 5;
          }
        case Griff.halten:
          laeuft = _geht || _taste || _finger || selbst;
          if (laeuft && !selbst) _ruhe = 0;
        case Griff.wischen:
          if (selbst && _zug <= 0) _zug = 0.7;
          if (_zug > 0) {
            _zug -= s;
            _wische(_vonSelbst(tat), s / 0.7 / tat.mal);
          }
      }
      stand.vor(s, laeuft: laeuft);
      if (tat.griff == Griff.halten) stand.getan = math.min(1, stand.getan + s / tat.dauer * stand.tempo);
      if (tat.griff != Griff.tippen) {
        final z = (stand.getan * 20).floor();
        if (z != _zehntel) tat.klang?.call(_zehntel = z);
      }
      if (stand.getan >= 1 && (tat.griff != Griff.tippen || stand.seit > tat.pause)) {
        stand.istFertig();
        setState(() => _geht = false);
      }
    } else {
      stand.vor(s, laeuft: false);
      if (_rest <= 0 && !_zu && (_nach += s) > _jetzt.nach) _weiter();
    }
  }

  // ------------------------------------------------------------------ Handlungen

  /// Der Hauptknopf: tun, was zu tun ist, sonst weiter.
  ///
  /// Danach gehört die Tastatur wieder der Szene: Verschwindet der Knopf, bliebe sonst nur „Überspringen“ übrig.
  void _tu() {
    if (_zu || _aus) return;
    _hier.requestFocus();
    if (!_offen) {
      // Wer im Takt weiterdrückt, soll noch sehen, was er gerade angerichtet hat.
      if (_jetzt.tat != null && stand.fertigHer(stand.i) < 0.6) return;
      return _weiter();
    }
    if (!_bereit) return;
    final tat = _jetzt.tat!;
    _ruhe = 0;
    switch (tat.griff) {
      case Griff.tippen:
        if (stand.seit < tat.pause || stand.mal >= tat.mal) return;
        stand
          ..mal += 1
          ..seit = 0
          ..getan = stand.mal / tat.mal;
        tat.klang?.call(stand.mal);
        setState(() {});
      case Griff.halten:
        setState(() => _geht = true);
      case Griff.wischen:
        _zug = 0.7;
    }
  }

  /// Wo die Hand ist, wenn sie von selbst wischt: in Schlangenlinien über die ganze Fläche.
  Offset _vonSelbst(Tat tat) {
    final r = tat.hin!, w = stand.getan * tat.mal;
    return Offset(r.left + r.width * (0.5 - 0.5 * math.cos(w * math.pi)), r.top + r.height * stand.getan);
  }

  void _wische(Offset wo, double um) {
    stand
      ..hand = wo
      ..getan = math.min(1, stand.getan + um);
    if (stand.spuren.isEmpty || (stand.spuren.last - wo).distance > 0.02) stand.spuren.add(wo);
  }

  KeyEventResult _tasten(FocusNode _, KeyEvent e) {
    // Solange kein Knopf gewählt ist, gilt der Druck dem Hauptknopf, und ist gerade keiner da, gilt er nichts.
    if (_hier.hasPrimaryFocus && handgriffDruck.contains(e.logicalKey)) {
      if (e is KeyDownEvent) _tu();
      return KeyEventResult.handled;
    }
    if (!_offen || !_bereit || _jetzt.tat!.griff != Griff.halten || e.logicalKey != LogicalKeyboardKey.arrowRight && e.logicalKey != LogicalKeyboardKey.keyD) return KeyEventResult.ignored;
    if (e is KeyDownEvent) setState(() => _taste = true);
    if (e is KeyUpEvent) setState(() => _taste = false);
    return KeyEventResult.handled;
  }

  void _runter(PointerDownEvent e, Size g) {
    _fingerBei = e.localPosition;
    if (!_offen || !_bereit) return;
    switch (_jetzt.tat!.griff) {
      case Griff.tippen:
        _tu();
      case Griff.halten:
        setState(() => _finger = true);
      case Griff.wischen:
        _bewegt(e.localPosition, g);
    }
  }

  void _bewegt(Offset wo, Size g) {
    final alt = _fingerBei;
    _fingerBei = wo;
    if (alt == null || !_offen || !_bereit || _jetzt.tat!.griff != Griff.wischen) return;
    _ruhe = 0;
    _zug = 0;
    // Zweieinhalbmal quer übers Bild genügt.
    _wische(Offset(wo.dx / g.width, wo.dy / g.height), (wo - alt).distance / (math.min(g.width, g.height * 1.2) * 2.5));
  }

  void _hoch() {
    _fingerBei = null;
    if (_finger) setState(() => _finger = false);
    stand.hand = null;
  }

  // ------------------------------------------------------------------ Bild

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), tat = _offen && _bereit ? _jetzt.tat : null;
    widget.bild
      ..l = l
      ..saetze = [for (final z in widget.kapitel.vorspann) z.text];
    return MZurueck(
        onZurueck: widget.onRaus,
        child: Focus(
          focusNode: _hier,
          autofocus: true,
          skipTraversal: true,
          onKeyEvent: _tasten,
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipPath(
                  clipper: _blende < 1 ? _Kreis(_blende) : null,
                  child: LayoutBuilder(
                    builder: (context, box) => Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) => _runter(e, box.biggest),
                      onPointerMove: (e) => _bewegt(e.localPosition, box.biggest),
                      onPointerUp: (_) => _hoch(),
                      onPointerCancel: (_) => _hoch(),
                      child: MouseRegion(
                        cursor: tat == null ? MouseCursor.defer : SystemMouseCursors.click,
                        child: RepaintBoundary(child: CustomPaint(size: Size.infinite, isComplex: true, willChange: true, painter: Ankunftsmaler(widget.bild, stand))),
                      ),
                    ),
                  ),
                ),
                MFilmszene(
                  durchsichtig: true,
                  text: _text(context, breit, tat),
                  aktionen: [
                    if (_zu || _blende < 0.5 || _offen && !_bereit)
                      ...const <Widget>[]
                    else if (tat == null)
                      MKnopf(key: const ValueKey('ankunft-weiter'), text: l.ankunft_weiter, taste: 'E', icon: Icons.chevron_right_rounded, onPressed: _tu)
                    else if (!(_geht || _taste || _finger))
                      MKnopf(key: const ValueKey('ankunft-tat'), text: tat.text(l), taste: 'E', icon: tat.icon, onPressed: _tu),
                  ],
                ),
                // Oben in der Ecke, damit ein zweiter Druck auf den Hauptknopf nie aus Versehen alles überspringt.
                Positioned(
                  top: 0,
                  right: 0,
                  child: SafeArea(
                    minimum: EdgeInsets.all(breit ? MMass.s24 : MMass.s8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: const Color(0x8A0C0B0D), borderRadius: BorderRadius.circular(3)),
                      child: MKnopf(key: const ValueKey('ankunft-ueberspringen'), text: l.auftakt_ueberspringen, art: MKnopfArt.leise, onPressed: _fertig),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _text(BuildContext context, bool breit, Tat? tat) {
    final l = L.of(context), s = MSchrift.von(context);
    final text = _zeile < 0 ? '' : widget.kapitel.vorspann[_zeile].text;
    final hinweis = switch (tat?.griff) {
      Griff.halten => breit ? l.ankunft_halten_taste : l.ankunft_halten_finger,
      Griff.wischen => breit ? l.ankunft_wischen_maus : l.ankunft_wischen_finger,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          layoutBuilder: (jetzt, frueher) => Stack(alignment: Alignment.bottomLeft, children: [...mVorher(jetzt, frueher), ?jetzt]),
          child: Text(text, key: ValueKey(text), style: s.erzaehler.copyWith(fontSize: breit ? 25 : 20, height: 1.4, color: Colors.white, shadows: const [Shadow(blurRadius: 8)])),
        ),
        if (hinweis != null) ...[
          const SizedBox(height: MMass.s8),
          Text(hinweis, style: s.leise.copyWith(color: MFarben.von(context).akzentHell, shadows: const [Shadow(blurRadius: 6)])),
        ],
      ],
    );
  }
}

/// Der Kreis, in dem ein Bild verschwindet und das nächste aufgeht.
class _Kreis extends CustomClipper<Path> {
  const _Kreis(this.weit);
  final double weit;

  @override
  Path getClip(Size s) => Path()..addOval(Rect.fromCircle(center: Offset(s.width * 0.5, s.height * 0.42), radius: s.longestSide * 0.72 * Curves.easeIn.transform(weit)));

  @override
  bool shouldReclip(_Kreis alt) => alt.weit != weit;
}
