import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ermittlung/kapitel.dart';
import '../../handgriffe/rahmen.dart' show handgriffDruck;
import '../../klang/kapitelstimme.dart';
import '../../klang/klang.dart';
import '../../klang/regie.dart';
import '../../klang/spielmusik.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../geschichte.dart';
import '../haelfte_bild.dart';
import 'brief.dart';
import 'fussgaenger.dart';
import 'strasse.dart';
import 'tuer.dart';

/// Der Auftakt der großen Geschichte, zum Selberspielen: durch den Regen gehen, den Brief öffnen, zweimal läuten. Er
/// erzählt genau den Vorspann des ersten Kapitels, mit denselben Sätzen und derselben Stimme; danach beginnt es ohne ihn.
///
/// Nichts bleibt hier stehen: Wer nur zusieht, wird nach ein paar Sekunden trotzdem weitergeführt.
class Auftakt extends StatefulWidget {
  const Auftakt({super.key, required this.kapitel, required this.look, required this.onFertig, required this.onRaus});

  final Kapitel kapitel;
  final LookDef look;
  final VoidCallback onFertig, onRaus;

  /// Schaltet ihn ein (`main`). In Tests beginnt das Kapitel gleich.
  static bool an = false;

  /// Zu diesem Kapitel gehört er. Ohne Bewegung oder mit Bildschirmleser liest man den Vorspann wie sonst.
  static bool passt(BuildContext context, Kapitel k) =>
      an && k.id == 'geschichte_01' && k.vorspann.length == 4 && !MBewegung.ruhig(context) && !MediaQuery.accessibleNavigationOf(context);

  @override
  State<Auftakt> createState() => AuftaktState();
}

enum _Teil { strasse, brief, tuer, titel }

class AuftaktState extends State<Auftakt> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_takt);
  /// Verschwindet der Hauptknopf nach einem Druck, kommt die Tastatur hierher zurück und nicht zum Überspringen.
  final _hier = FocusNode(debugLabel: 'Auftakt');
  final _strasse = Strassenstand(), _tuer = Tuerstand(), _brief = GlobalKey<AuftaktBriefState>();
  late final _figur = Fussgaenger(widget.look);
  late final List<String> _schild = widget.kapitel.faktVon['f_schild']?.zeilen ?? const [];
  Kapitelstimme? _stimme;
  String _titel = '';
  Duration _zuletzt = Duration.zero;
  _Teil _teil = _Teil.strasse;

  /// Gehen: von selbst bis zum nächsten Halt, oder solange Taste oder Finger unten ist.
  bool _geht = false, _taste = false, _finger = false, _gelesen = false, _briefFertig = false;
  DateTime _fingerSeit = DateTime(0);
  double _ruhe = 0, _titelZeit = 0, _wartet = 0;
  int _tritte = 0;

  /// Welche Zeile dasteht, wie lange sie noch braucht und was danach kommt.
  int _zeile = -1;
  double _rest = 0;
  final _danach = <int>[];

  /// Übergang: erst schließt sich der Kreis um dich, dann öffnet er sich über dem nächsten Bild.
  double _blende = 1;
  _Teil? _hin;

  @override
  void initState() {
    super.initState();
    _uhr.start();
    unawaited(Kapitelstimme.laden(widget.kapitel.id).timeout(const Duration(seconds: 2), onTimeout: () => Kapitelstimme.stumm(widget.kapitel.id)).then((s) {
      if (!mounted) return s.dispose();
      _stimme = s;
      _sag(0);
    }));
    unawaited(Geschichte.laden().then((g) {
      if (mounted) _titel = g.titel;
    }).catchError((Object _) {}));
  }

  @override
  void dispose() {
    _uhr.dispose();
    _stimme?.dispose();
    _strasse.dispose();
    _tuer.dispose();
    _hier.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ Erzählen

  String _satz(int i) => widget.kapitel.vorspann[i].text;

  void _sag(int i) {
    if (_rest > 0) return _danach.add(i);
    final s = _stimme, text = _satz(i);
    setState(() => _zeile = i);
    _rest = (s?.dauer(null, text) ?? Kapitelstimme.lesezeit(text)).inMilliseconds / 1000 + 0.35;
    if (s != null) unawaited(s.sprich(null, text));
  }

  bool get _still => _rest <= 0 && _danach.isEmpty;

  // ------------------------------------------------------------------ Takt

  double get _halt => _gelesen ? Strassenplan.anDerTuer : Strassenplan.amBrief;
  bool get _amHalt => _strasse.x >= _halt - 0.6;

  void _takt(Duration jetzt) {
    final s = math.min(0.05, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    if (s <= 0) return;
    if (_rest > 0) {
      _rest -= s;
      if (_rest <= 0 && _danach.isNotEmpty) _sag(_danach.removeAt(0));
    }
    if (_hin != null) {
      setState(() => _blende = math.max(0, _blende - s / 0.55));
      if (_blende == 0) _wechsle();
    } else if (_blende < 1) {
      setState(() => _blende = math.min(1, _blende + s / 0.6));
    }
    switch (_teil) {
      case _Teil.strasse:
        _gehe(s);
      case _Teil.brief:
        _strasse.vor(s, geht: false, bis: _halt);
        if (_briefFertig && _still && (_wartet += s) > 6) _steckEin();
      case _Teil.tuer:
        _tuer.vor(s);
        if (_tuer.gelaeutet == 2 && _still && _zeile == 3 && !_tuer.geht) _tritt();
        // Wer nicht läutet: Nach einer Weile drückt die Detektei von selbst.
        if (_tuer.gelaeutet < 2 && _blende == 1 && (_wartet += s) > 12) _laeute();
        if (_tuer.offen == 1) _ab(_Teil.titel);
      case _Teil.titel:
        final vorher = _titelZeit;
        _titelZeit += s;
        if (_titelZeit < 3.2 || vorher < 3.2) setState(() {});
        if (_titelZeit > 5.2) _fertig();
    }
  }

  void _gehe(double s) {
    final am = _amHalt, will = _geht || _taste || _finger && DateTime.now().difference(_fingerSeit).inMilliseconds > 180, vorher = _strasse.x;
    _strasse.vor(s, geht: will && !am, bis: _halt);
    final x = _strasse.x;
    // Ein Schritt klingt bei jedem halben Durchlauf der Beine.
    final tritte = (x / Fussgaenger.schritt * 2 + 0.2).floor();
    if (tritte != _tritte) {
      _tritte = tritte;
      final nass = Strassenplan.pfuetzen.any((p) => x > p.$1 && x < p.$1 + p.$2);
      Klang.instanz.spiele('schritt_nass', laut: 0.42, streuung: 0.08, spuerbar: false);
      if (nass) Klang.instanz.spiele('hand_platsch', laut: 0.2, streuung: 0.08, spuerbar: false);
    }
    for (final (i, (lx, _)) in Strassenplan.laternen.indexed) {
      if (vorher >= lx - 30 || x < lx - 30) continue;
      Klang.instanz.spiele('laterne_an', laut: 0.5, lage: 0.35, spuerbar: false);
      // Mit jeder Laterne kommt eine Stimme dazu.
      _musik(i + 1);
    }
    if (vorher < Strassenplan.garten - 46 && x >= Strassenplan.garten - 46) _sag(1);
    if (_amHalt && !am) {
      setState(() => _geht = false);
      _ruhe = 0;
      if (_gelesen) _ab(_Teil.tuer);
    }
    if (will) {
      if (_ruhe > 0) setState(() => _ruhe = 0);
    } else if (_hin == null) {
      _ruhe += s;
      // Wer zusieht, statt zu gehen, wird mitgenommen, sobald der Satz zu Ende ist.
      if (_ruhe > 6 && _still && _zeile >= 0) am ? _oeffne() : _los();
    }
  }

  /// So viele der fünf Schichten über dem Klavier klingen gerade.
  void _musik(int schichten) => Musikregie.instanz.spieldruck(schichten / Strassenplan.laternen.length);

  void _los() {
    _hier.requestFocus();
    setState(() {
      _geht = true;
      _ruhe = 0;
    });
  }

  void _ab(_Teil hin) => _hin ??= hin;

  void _wechsle() {
    final hin = _hin!;
    setState(() {
      _hin = null;
      _teil = hin;
      if (hin == _Teil.tuer) _zeile = -1;
    });
    if (hin == _Teil.tuer) {
      Klang.instanz
        ..spiele('tuer', laut: 0.6)
        ..stichBereit('stich_titelbild');
      // Vor der Tür bleiben Klavier und Bass allein.
      _musik(1);
    }
    if (hin == _Teil.titel) Klang.instanz.stich('stich_titelbild', weichen: 0);
  }

  // ------------------------------------------------------------------ Handlungen

  void _oeffne() {
    if (_teil != _Teil.strasse || !_amHalt || _gelesen) return;
    _hier.requestFocus();
    setState(() => _teil = _Teil.brief);
  }

  void _steckEin() {
    if (_brief.currentState case final b? when !_briefFertig) return b.sofort();
    _hier.requestFocus();
    setState(() {
      _teil = _Teil.strasse;
      _gelesen = true;
      _ruhe = _wartet = 0;
      _geht = true;
    });
    Klang.instanz.spiele('zettel', laut: 0.5);
  }

  void _laeute() {
    if (_tuer.gelaeutet >= 2 || _teil != _Teil.tuer) return;
    // Zwischen beiden Malen muss man es hören können.
    if (_tuer.zeit - _tuer.zuletzt < 0.35) return;
    _hier.requestFocus();
    _tuer.laeute();
    Klang.instanz.einmal('klingel_alt${_tuer.gelaeutet}', laut: 0.9);
    setState(() => _wartet = 0);
    if (_tuer.gelaeutet == 2) {
      Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _tuer.kommt = true;
        Klang.instanz.spiele('schritte_innen', laut: 0.9, streuung: 0, spuerbar: false);
        _musik(3);
        _sag(3);
      });
    }
  }

  void _tritt() {
    if (_tuer.geht || _tuer.gelaeutet < 2) return;
    _hier.requestFocus();
    setState(() => _tuer.geht = true);
    _musik(5);
    Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.45);
  }

  bool _aus = false;
  void _fertig() {
    if (_aus) return;
    _aus = true;
    _uhr.stop();
    widget.onFertig();
  }

  KeyEventResult _tasten(FocusNode _, KeyEvent e) {
    // Solange kein Knopf gewählt ist, gilt der Druck dem Hauptknopf, und ist gerade keiner da, gilt er nichts.
    if (_hier.hasPrimaryFocus && handgriffDruck.contains(e.logicalKey)) {
      if (e is KeyDownEvent) _druck();
      return KeyEventResult.handled;
    }
    if (_teil != _Teil.strasse || e.logicalKey != LogicalKeyboardKey.arrowRight && e.logicalKey != LogicalKeyboardKey.keyD) return KeyEventResult.ignored;
    if (e is KeyDownEvent) setState(() => _taste = true);
    if (e is KeyUpEvent) setState(() => _taste = false);
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------------ Bild

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context);
    return SpielMusik(
      ort: auftaktImRegen,
      child: MZurueck(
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
                  clipper: _blende < 1 ? _Kreis(_blende, _teil == _Teil.strasse) : null,
                  child: switch (_teil) {
                    _Teil.strasse || _Teil.brief => Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (_) {
                        _finger = true;
                        _fingerSeit = DateTime.now();
                      },
                      onPointerUp: (_) => _losgelassen(),
                      onPointerCancel: (_) => _finger = false,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: RepaintBoundary(child: CustomPaint(size: Size.infinite, isComplex: true, willChange: true, painter: Strassenmaler(_strasse, figur: _figur, faden: HaelfteMaler.rot, boden: breit ? 0.68 : 0.58))),
                      ),
                    ),
                    _Teil.tuer => LayoutBuilder(
                      builder: (context, box) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) {
                          if (Tuermaler.knopf(box.biggest).inflate(16).contains(d.localPosition)) _laeute();
                        },
                        child: RepaintBoundary(child: CustomPaint(size: Size.infinite, willChange: true, painter: Tuermaler(_tuer, schild: _schild, faden: HaelfteMaler.rot))),
                      ),
                    ),
                    _Teil.titel => _titelbild(context),
                  },
                ),
                if (_teil == _Teil.brief)
                  AuftaktBrief(
                    key: _brief,
                    text: _satz(2),
                    siegel: HaelfteMaler.rot,
                    schreibzeit: _stimme?.dauer(null, _satz(2)) ?? Kapitelstimme.lesezeit(_satz(2)),
                    onSchreibt: () => _sag(2),
                    onFertig: () => setState(() => _briefFertig = true),
                  ),
                if (_teil != _Teil.titel)
                  MFilmszene(
                    durchsichtig: true,
                    text: _text(context, breit),
                    aktionen: [?_hauptknopf(l)],
                  ),
                // Oben in der Ecke, damit ein zweiter Druck auf den Hauptknopf nie aus Versehen alles überspringt.
                if (_teil != _Teil.titel)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: SafeArea(
                      minimum: EdgeInsets.all(breit ? MMass.s24 : MMass.s8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: const Color(0x8A0C0B0D), borderRadius: BorderRadius.circular(3)),
                        child: MKnopf(key: const ValueKey('auftakt-ueberspringen'), text: l.auftakt_ueberspringen, art: MKnopfArt.leise, onPressed: _fertig),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _losgelassen() {
    final kurz = DateTime.now().difference(_fingerSeit).inMilliseconds < 260;
    setState(() {
      _finger = false;
      // Kurz antippen: weitergehen bis zum nächsten Halt, oder stehen bleiben.
      if (kurz) _geht = !_geht && !_amHalt;
      if (!kurz) _geht = false;
    });
    if (kurz && _amHalt && !_gelesen) _oeffne();
  }

  void _druck() {
    // Wer im Takt weiterdrückt, soll den Titel wenigstens gelesen haben.
    if (_teil == _Teil.titel) return _titelZeit > 1.6 ? _fertig() : null;
    if (_hauptknopf(L.of(context)) case MKnopf(:final onPressed?)) onPressed();
  }

  MKnopf? _hauptknopf(L l) => switch (_teil) {
    _Teil.strasse when _hin != null => null,
    _Teil.strasse when _amHalt && !_gelesen => MKnopf(key: const ValueKey('auftakt-brief'), text: l.auftakt_brief_auf, taste: 'E', icon: Icons.mail_outline_rounded, onPressed: _oeffne),
    _Teil.strasse when !_geht && !_taste => MKnopf(key: const ValueKey('auftakt-los'), text: l.auftakt_losgehen, taste: 'E', icon: Icons.directions_walk_rounded, onPressed: _los),
    _Teil.brief => MKnopf(key: const ValueKey('auftakt-ein'), text: l.auftakt_brief_weg, taste: 'E', icon: Icons.chevron_right_rounded, onPressed: _steckEin),
    _Teil.tuer when _tuer.gelaeutet < 2 => MKnopf(key: const ValueKey('auftakt-laeuten'), text: _tuer.gelaeutet == 0 ? l.auftakt_laeuten : l.auftakt_nochmal, taste: 'E', icon: Icons.notifications_active_outlined, onPressed: _laeute),
    _Teil.tuer when !_tuer.geht => MKnopf(key: const ValueKey('auftakt-ein'), text: l.auftakt_eintreten, taste: 'E', icon: Icons.door_front_door_outlined, onPressed: _tritt),
    _ => null,
  };

  Widget _text(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    final hinweis = _teil == _Teil.strasse && _strasse.x < Strassenplan.start + 24 && _zeile >= 0;
    // Der Brief steht schon groß im Bild, seine Zeile nicht noch einmal darunter.
    final text = _zeile < 0 || _teil == _Teil.brief && _zeile == 2 ? '' : _satz(_zeile);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          layoutBuilder: (jetzt, frueher) => Stack(alignment: Alignment.bottomLeft, children: [...mVorher(jetzt, frueher), ?jetzt]),
          child: Text(text, key: ValueKey(text), style: s.erzaehler.copyWith(fontSize: breit ? 25 : 20, height: 1.4, color: Colors.white, shadows: const [Shadow(blurRadius: 8)])),
        ),
        if (hinweis) ...[
          const SizedBox(height: MMass.s8),
          Text(Eingabe.pad.value ? l.halten_pad('→') : (breit ? l.auftakt_hinweis_taste : l.auftakt_hinweis_finger), style: s.leise.copyWith(color: MFarben.von(context).akzentHell)),
        ],
      ],
    );
  }

  Widget _titelbild(BuildContext context) {
    final g = MediaQuery.sizeOf(context), breit = g.width > g.height;
    final zug = Curves.easeInOutCubic.transform((_titelZeit / 2.4).clamp(0.0, 1.0)), da = ((_titelZeit - 0.5) / 0.9).clamp(0.0, 1.0);
    final titel = Opacity(
      opacity: da,
      child: Text(_titel.toUpperCase(), textAlign: breit ? TextAlign.left : TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: math.min(g.width * (breit ? 0.085 : 0.15), g.height * 0.17), height: 0.98, color: Colors.white)),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _fertig,
      child: ColoredBox(
        color: const Color(0xFF0C0B0D),
        child: breit
            ? Row(
                children: [
                  Expanded(flex: 46, child: Padding(padding: EdgeInsets.only(left: g.width * 0.06), child: Align(alignment: Alignment.centerLeft, child: titel))),
                  Expanded(flex: 54, child: HaelfteBild(gezogen: zug)),
                ],
              )
            : Column(
                children: [
                  Expanded(flex: 62, child: HaelfteBild(gezogen: zug)),
                  Expanded(flex: 38, child: ColoredBox(color: const Color(0xFF0C0B0D), child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: titel)))),
                ],
              ),
      ),
    );
  }
}

/// Der Kreis, in dem ein Bild verschwindet und das nächste aufgeht.
class _Kreis extends CustomClipper<Path> {
  const _Kreis(this.weit, this.strasse);
  final double weit;
  final bool strasse;

  @override
  Path getClip(Size s) => Path()..addOval(Rect.fromCircle(center: Offset(s.width * 0.5, s.height * (strasse ? 0.52 : 0.4)), radius: s.longestSide * 0.72 * Curves.easeIn.transform(weit)));

  @override
  bool shouldReclip(_Kreis alt) => alt.weit != weit || alt.strasse != strasse;
}
