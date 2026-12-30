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
import 'abendfrieden_02.dart';
import 'abendfrieden_03.dart';
import 'abendfrieden_04.dart';
import 'abendfrieden_05.dart';
import 'abendfrieden_06.dart';
import 'abendfrieden_07.dart';
import 'abendfrieden_08.dart';
import 'abendfrieden_09.dart';
import 'blue_palm.dart';
import 'blue_palm_02.dart';
import 'blue_palm_03.dart';
import 'blue_palm_04.dart';
import 'blue_palm_05.dart';
import 'blue_palm_06.dart';
import 'blue_palm_07.dart';
import 'blue_palm_08.dart';
import 'blue_palm_09.dart';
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
import 'gewoelbe_02.dart';
import 'gewoelbe_03.dart';
import 'gewoelbe_04.dart';
import 'gewoelbe_05.dart';
import 'gewoelbe_06.dart';
import 'gewoelbe_07.dart';
import 'gewoelbe_08.dart';
import 'gewoelbe_09.dart';
import 'nachtexpress.dart';
import 'nachtexpress_02.dart';
import 'nachtexpress_03.dart';
import 'nachtexpress_04.dart';
import 'nachtexpress_05.dart';
import 'nachtexpress_06.dart';
import 'nachtexpress_07.dart';
import 'nachtexpress_08.dart';
import 'nachtexpress_09.dart';
import 'ravensmoor.dart';
import 'ravensmoor_02.dart';
import 'ravensmoor_03.dart';
import 'ravensmoor_04.dart';
import 'ravensmoor_05.dart';
import 'ravensmoor_06.dart';
import 'ravensmoor_07.dart';
import 'ravensmoor_08.dart';
import 'ravensmoor_09.dart';
import 'schlosskeller.dart';
import 'schlosskeller_02.dart';
import 'schlosskeller_03.dart';
import 'schlosskeller_04.dart';
import 'schlosskeller_05.dart';
import 'schlosskeller_06.dart';
import 'schlosskeller_07.dart';
import 'schlosskeller_08.dart';
import 'schlosskeller_09.dart';
import 'sendeschluss.dart';
import 'sendeschluss_02.dart';
import 'sendeschluss_03.dart';
import 'sendeschluss_04.dart';
import 'sendeschluss_05.dart';
import 'sendeschluss_06.dart';
import 'sendeschluss_07.dart';
import 'sendeschluss_08.dart';
import 'sendeschluss_09.dart';
import 'siegel.dart';
import 'siegel_02.dart';
import 'siegel_03.dart';
import 'siegel_04.dart';
import 'siegel_05.dart';
import 'siegel_06.dart';
import 'siegel_07.dart';
import 'siegel_08.dart';
import 'siegel_09.dart';
import 'stand.dart';
import 'zartbitter.dart';
import 'zartbitter_02.dart';
import 'zartbitter_03.dart';
import 'zartbitter_04.dart';
import 'zartbitter_05.dart';
import 'zartbitter_06.dart';
import 'zartbitter_07.dart';
import 'zartbitter_08.dart';
import 'zartbitter_09.dart';

/// Die Ankunft in einem Fall, zum Selberspielen: Sie erzählt genau den Vorspann des ersten Kapitels, mit denselben Sätzen
/// und derselben Stimme, aber man ist dabei. Danach beginnt das Kapitel ohne ihn.
///
/// Wie im Auftakt der großen Geschichte bleibt nichts stehen: Wer nur zusieht, wird trotzdem weitergeführt.
class Ankunft extends StatefulWidget {
  const Ankunft({super.key, required this.kapitel, required this.bild, required this.onFertig, required this.onRaus, this.name});

  final Kapitel kapitel;

  /// Wie heißt, wer da spricht.
  final String? Function(String wer)? name;
  final Ankunftsbild bild;
  final VoidCallback onFertig, onRaus;

  /// Schaltet sie ein (`main`). In Tests beginnt das Kapitel gleich.
  static bool an = false;

  static final _bilder = <String, Ankunftsbild Function(LookDef look)>{
    'ravensmoor_01': AnkunftRavensmoor.new,
    'ravensmoor_02': AnkunftZehnNachElf.new,
    'ravensmoor_03': AnkunftEinLied.new,
    'ravensmoor_04': AnkunftDieDiele.new,
    'ravensmoor_05': AnkunftDieFlasche.new,
    'ravensmoor_06': AnkunftVierKerben.new,
    'ravensmoor_07': AnkunftJedeTasse.new,
    'ravensmoor_08': AnkunftDerRand.new,
    'ravensmoor_09': AnkunftFuerAmbrose.new,
    'nachtexpress_01': AnkunftNachtexpress.new,
    'nachtexpress_02': AnkunftTagessuppe.new,
    'nachtexpress_03': AnkunftDasKissen.new,
    'nachtexpress_04': AnkunftEsTickt.new,
    'nachtexpress_05': AnkunftDasTaschentuch.new,
    'nachtexpress_06': AnkunftSchlafanzuege.new,
    'nachtexpress_07': AnkunftDieSchlange.new,
    'nachtexpress_08': AnkunftErFaehrt.new,
    'nachtexpress_09': AnkunftDreissigSchritte.new,
    'siegel_01': AnkunftSiegel.new,
    'siegel_02': AnkunftZwanzigMinutenWind.new,
    'siegel_03': AnkunftVanille.new,
    'siegel_04': AnkunftKnoepfeAllerArt.new,
    'siegel_05': AnkunftDerFluch.new,
    'siegel_06': AnkunftEinmalInDerMinute.new,
    'siegel_07': AnkunftNordfluegel.new,
    'siegel_08': AnkunftDieNetteDame.new,
    'siegel_09': AnkunftUndZwarMeinen.new,
    'blue_palm_01': AnkunftBluePalm.new,
    'blue_palm_02': AnkunftZimmerSieben.new,
    'blue_palm_03': AnkunftEineStrophe.new,
    'blue_palm_04': AnkunftSchwaene.new,
    'blue_palm_05': AnkunftPfefferminz.new,
    'blue_palm_06': AnkunftDasAuge.new,
    'blue_palm_07': AnkunftBeifahrer.new,
    'blue_palm_08': AnkunftKleinesE.new,
    'blue_palm_09': AnkunftBisNeun.new,
    'schlosskeller_01': AnkunftSchlosskeller.new,
    'schlosskeller_02': AnkunftZweiMinuten.new,
    'schlosskeller_03': AnkunftSchlechtesLaecheln.new,
    'schlosskeller_04': AnkunftLinsensuppe.new,
    'schlosskeller_05': AnkunftDerFalsche.new,
    'schlosskeller_06': AnkunftZwoelftesBrot.new,
    'schlosskeller_07': AnkunftZehnSchritte.new,
    'schlosskeller_08': AnkunftEtwasFehlt.new,
    'schlosskeller_09': AnkunftZuckerguss.new,
    'gewoelbe_02': AnkunftGleichSpukts.new,
    'gewoelbe_03': AnkunftGeisterstunde.new,
    'gewoelbe_04': AnkunftWelcheMiete.new,
    'gewoelbe_05': AnkunftEtwasGruenes.new,
    'gewoelbe_06': AnkunftZweiVorZwoelf.new,
    'gewoelbe_07': AnkunftLinkerStiefel.new,
    'gewoelbe_08': AnkunftZweiterZettel.new,
    'gewoelbe_09': AnkunftInOrdnung.new,
    'gewoelbe_01': AnkunftGewoelbe.new,
    'sendeschluss_01': AnkunftSendeschluss.new,
    'sendeschluss_02': AnkunftBitteLeise.new,
    'sendeschluss_03': AnkunftSechsStriche.new,
    'sendeschluss_04': AnkunftSiebenBuegel.new,
    'sendeschluss_05': AnkunftDiePost.new,
    'sendeschluss_06': AnkunftZwoelfMeter.new,
    'sendeschluss_07': AnkunftZweiTassen.new,
    'sendeschluss_08': AnkunftZuFrueh.new,
    'sendeschluss_09': AnkunftBrueckenstrasse.new,
    'abendfrieden_01': AnkunftAbendfrieden.new,
    'abendfrieden_02': AnkunftKeineGlocke.new,
    'abendfrieden_03': AnkunftGemueseUndUnkraut.new,
    'abendfrieden_04': AnkunftUnterDerPlane.new,
    'abendfrieden_05': AnkunftDreizehnterZwerg.new,
    'abendfrieden_06': AnkunftZweiToene.new,
    'abendfrieden_07': AnkunftGiessenNichtVergessen.new,
    'abendfrieden_08': AnkunftDieBlattlaus.new,
    'abendfrieden_09': AnkunftBelegVierhundertzwoelf.new,
    'zartbitter_01': AnkunftMandelbruck.new,
    'zartbitter_02': AnkunftWeiss.new,
    'zartbitter_03': AnkunftQuitte.new,
    'zartbitter_04': AnkunftPolitur.new,
    'zartbitter_05': AnkunftHerrSchmidt.new,
    'zartbitter_06': AnkunftWannIstMorgen.new,
    'zartbitter_07': AnkunftKnopfMitFlamme.new,
    'zartbitter_08': AnkunftWieSchmecktSie.new,
    'zartbitter_09': AnkunftFuerEineStunde.new,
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
      final Zeile(:wer, :text) = widget.kapitel.vorspann[z];
      final s = _stimme!;
      _zeile = z;
      _rest = s.dauer(wer, text).inMilliseconds / 1000 + 0.35;
      unawaited(s.sprich(wer, text));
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
        case Griff.ziehen:
          laeuft = _geht || _taste || selbst;
          if (_taste) _ruhe = 0;
        case Griff.treffen:
          stand.pendel = -math.cos((stand.her(stand.i) - tat.ab) / tat.takt * math.pi);
          if (selbst && stand.pendel.abs() < 0.12) {
            _tu();
            _ruhe = 6;
          }
      }
      stand.vor(s, laeuft: laeuft);
      if (tat.griff == Griff.halten || tat.griff == Griff.ziehen && laeuft) stand.getan = math.min(1, stand.getan + s / tat.dauer * stand.tempo);
      final gezaehlt = tat.griff == Griff.tippen || tat.griff == Griff.treffen;
      if (!gezaehlt) {
        final z = (stand.getan * 20).floor();
        // Beim Ziehen geht es auch zurück, dann klingt nichts.
        if (z > _zehntel) tat.klang?.call(_zehntel = z);
      }
      if (stand.getan >= 1 && (!gezaehlt || stand.seit > tat.pause)) {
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
      case Griff.halten || Griff.ziehen:
        setState(() => _geht = true);
      case Griff.wischen:
        _zug = 0.7;
      case Griff.treffen:
        if (stand.seit < tat.pause || stand.mal >= tat.mal) return;
        if (stand.pendel.abs() > Tat.nah && stand.daneben < 3) {
          stand
            ..daneben += 1
            ..danebenSeit = 0;
          return;
        }
        stand
          ..mal += 1
          ..seit = 0
          ..daneben = 0
          ..getan = stand.mal / tat.mal;
        tat.klang?.call(stand.mal);
        setState(() {});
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
    if (!_offen || !_bereit) return KeyEventResult.ignored;
    final tat = _jetzt.tat!, hin = switch (tat.griff) {
      Griff.halten => AxisDirection.right,
      Griff.ziehen => tat.richtung,
      _ => null,
    };
    if (hin == null || !_pfeile[hin]!.contains(e.logicalKey)) return KeyEventResult.ignored;
    if (e is KeyDownEvent) setState(() => _taste = true);
    if (e is KeyUpEvent) setState(() => _taste = false);
    return KeyEventResult.handled;
  }

  static const _pfeile = <AxisDirection, List<LogicalKeyboardKey>>{
    AxisDirection.right: [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.keyD],
    AxisDirection.left: [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.keyA],
    AxisDirection.down: [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.keyS],
    AxisDirection.up: [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.keyW],
  };

  void _runter(PointerDownEvent e, Size g) {
    _fingerBei = e.localPosition;
    if (!_offen || !_bereit) return;
    switch (_jetzt.tat!.griff) {
      case Griff.tippen || Griff.treffen:
        _tu();
      case Griff.halten:
        setState(() => _finger = true);
      case Griff.wischen:
        _bewegt(e.localPosition, g);
      case Griff.ziehen:
        // Wer selbst zieht, hat es in der Hand.
        if (_geht) setState(() => _geht = false);
    }
  }

  void _bewegt(Offset wo, Size g) {
    final alt = _fingerBei;
    _fingerBei = wo;
    if (alt == null || !_offen || !_bereit) return;
    final tat = _jetzt.tat!;
    if (tat.griff == Griff.ziehen) {
      final d = wo - alt, um = switch (tat.richtung) {
        AxisDirection.right => d.dx,
        AxisDirection.left => -d.dx,
        AxisDirection.down => d.dy,
        AxisDirection.up => -d.dy,
      };
      final neu = (stand.getan + um / (tat.weg * g.shortestSide)).clamp(0.0, 1.0);
      _ruhe = 0;
      // Fast ist auch ganz: Der letzte Finger breit soll niemanden aufhalten.
      stand.getan = neu > 0.96 ? 1 : neu;
      return;
    }
    if (tat.griff != Griff.wischen) return;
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

  static String _pfeil(Tat tat) => switch (tat.richtung) {
    AxisDirection.right => '→',
    AxisDirection.left => '←',
    AxisDirection.down => '↓',
    AxisDirection.up => '↑',
  };

  Widget _text(BuildContext context, bool breit, Tat? tat) {
    final l = L.of(context), s = MSchrift.von(context);
    final text = _zeile < 0 ? '' : widget.kapitel.vorspann[_zeile].text;
    final hinweis = switch (tat?.griff) {
      Griff.halten when Eingabe.pad.value => l.halten_pad('→'),
      Griff.wischen when Eingabe.pad.value => l.wischen_pad(Eingabe.fernbedienung.value ? 'OK' : 'A'),
      Griff.ziehen when Eingabe.pad.value => l.halten_pad(_pfeil(tat!)),
      Griff.treffen when Eingabe.pad.value => l.treffen_pad(Eingabe.fernbedienung.value ? 'OK' : 'A'),
      Griff.halten => breit ? l.ankunft_halten_taste : l.ankunft_halten_finger,
      Griff.wischen => breit ? l.ankunft_wischen_maus : l.ankunft_wischen_finger,
      Griff.ziehen => breit ? l.ankunft_ziehen_maus(_pfeil(tat!)) : l.ankunft_ziehen_finger(_pfeil(tat!)),
      Griff.treffen => breit ? l.ankunft_treffen_taste : l.ankunft_treffen_finger,
      Griff.tippen || null => null,
    };
    final wer = _zeile < 0 ? null : widget.kapitel.vorspann[_zeile].wer, name = wer == null ? null : widget.name?.call(wer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          layoutBuilder: (jetzt, frueher) => Stack(alignment: Alignment.bottomLeft, children: [...mVorher(jetzt, frueher), ?jetzt]),
          child: Column(
            key: ValueKey(text),
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (name != null) Text(name, style: s.leise.copyWith(color: MFarben.von(context).akzentHell, fontWeight: FontWeight.w700, shadows: const [Shadow(blurRadius: 6)])),
              Text(text, style: s.erzaehler.copyWith(fontSize: breit ? 25 : 20, height: 1.4, color: Colors.white, shadows: const [Shadow(blurRadius: 8)])),
            ],
          ),
        ),
        if (tat?.griff == Griff.treffen)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s8),
            child: RepaintBoundary(child: CustomPaint(size: Size(breit ? 260 : 220, 18), painter: _Pendelbahn(stand, MFarben.von(context).akzentHell))),
          ),
        if (hinweis != null) ...[
          const SizedBox(height: MMass.s8),
          Text(hinweis, style: s.leise.copyWith(color: MFarben.von(context).akzentHell, shadows: const [Shadow(blurRadius: 6)])),
        ],
      ],
    );
  }
}

/// Ein Licht, das hin und her schwingt. In der Mitte ist der gute Moment; wie viele Treffer schon da sind, steht rechts.
class _Pendelbahn extends CustomPainter {
  _Pendelbahn(this.stand, this.farbe) : super(repaint: stand);
  final Ankunftsstand stand;
  final Color farbe;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), halb = s.width / 2 - 9, wackelt = stand.danebenSeit < 0.4 ? math.sin(stand.danebenSeit * 50) * 4 * (1 - stand.danebenSeit / 0.4) : 0.0;
    final nah = stand.pendel.abs() <= Tat.nah, treffer = stoss(stand.seit, 0.5);
    c
      ..translate(wackelt, 0)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: s.width, height: 6), const Radius.circular(3)), Paint()..color = const Color(0x3DFFFFFF))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: halb * 2 * Tat.nah + 6 * treffer, height: 8 + 6 * treffer), const Radius.circular(5)), Paint()..color = farbe.withValues(alpha: nah || treffer > 0 ? 0.85 : 0.4))
      ..drawCircle(m + Offset(stand.pendel * halb, 0), 8, Paint()..color = const Color(0xFF17131A))
      ..drawCircle(m + Offset(stand.pendel * halb, 0), 6.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Pendelbahn alt) => alt.stand != stand || alt.farbe != farbe;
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
