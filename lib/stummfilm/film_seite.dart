import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../l10n/lookup.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../stil/stil.dart';
import 'dreh.dart';
import 'film.dart';
import 'filmbild.dart';
import 'kurbelrad.dart';
import 'leinwand.dart';
import 'noten.dart';
import 'saal.dart';
import 'vorstellung.dart';
import 'walze.dart';

/// Meldet nur, dass ein neues Bild fällig ist.
class _Uhr extends ChangeNotifier {
  void tick() => notifyListeners();
}

/// Tasten für jede Bahn. Das Steuerkreuz des Controllers kommt als Pfeile, A als Eingabe,
/// X als L.
int? kinoTaste(LogicalKeyboardKey k, int bahnen) {
  final v = switch (k) {
    LogicalKeyboardKey.keyD || LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.digit1 || LogicalKeyboardKey.numpad1 => 0,
    LogicalKeyboardKey.keyF || LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.digit2 || LogicalKeyboardKey.numpad2 => 1,
    LogicalKeyboardKey.keyJ || LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyL || LogicalKeyboardKey.digit3 || LogicalKeyboardKey.numpad3 => 2,
    LogicalKeyboardKey.keyK || LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter || LogicalKeyboardKey.digit4 || LogicalKeyboardKey.numpad4 => 3,
    _ => null,
  };
  if (v == null || bahnen == 4) return v;
  if (k == LogicalKeyboardKey.digit2 || k == LogicalKeyboardKey.numpad2) return 1;
  return v < 2 ? 0 : 1;
}

/// Zu zweit gehören die Pfeile der Kurbel: 0 oben, 1 rechts, 2 unten, 3 links.
int? kurbelTaste(LogicalKeyboardKey k) => switch (k) {
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => 0,
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => 2,
      LogicalKeyboardKey.arrowLeft => 3,
      _ => null,
    };

/// Ein Abend am Klavier: links die Leinwand, rechts die Walze, bis der Film zu Ende ist.
class FilmSeite extends StatefulWidget {
  const FilmSeite({super.key, required this.v, required this.worte, required this.titel, this.schluss, this.frage, this.dreh, required this.onZu, required this.ende});
  final Vorstellung v;
  final Kinoworte worte;

  /// Name der Folge, steht über dem ersten Zwischentitel.
  final String titel;

  /// Der letzte Zwischentitel, sonst „Fortsetzung folgt“.
  final Satz? schluss;

  /// Was über den Blättern steht, sonst „Welches Blatt passt?“.
  final String? frage;

  /// Beim Dreh für Vilmas Film.
  final Drehregie? dreh;
  final VoidCallback onZu;

  /// Was nach dem letzten Bild statt der Tasten kommt.
  final Widget Function(BuildContext context, Vorstellung v) ende;

  @override
  State<FilmSeite> createState() => _FilmSeiteState();
}

class _FilmSeiteState extends State<FilmSeite> with SingleTickerProviderStateMixin {
  final _hand = _Uhr(), _film = _Uhr();
  final _fokus = FocusNode(debugLabel: 'Kinoklavier', skipTraversal: true);
  late final Ticker _ticker;
  late final AppLifecycleListener _ruht;
  Duration _zuletzt = Duration.zero;
  double _seitBild = 1, _lief = -1;
  Filmbild? _bild;
  Szene? _bildSzene;
  Akt? _zuletztAkt;

  Vorstellung get v => widget.v;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _ruht = AppLifecycleListener(onHide: () => _halte(true));
    v.addListener(_neu);
    // Hier macht nur eine Person Musik.
    Musikregie.instanz.spielteil(this, klangStill);
    _lade();
  }

  Future<void> _lade() async {
    if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
  }

  @override
  void dispose() {
    Musikregie.instanz.spielteil(this, null);
    v.removeListener(_neu);
    _ruht.dispose();
    _ticker.dispose();
    _hand.dispose();
    _film.dispose();
    _fokus.dispose();
    _bild?.dispose();
    Klang.instanz.dauertoene(const {});
    super.dispose();
  }

  /// Läuft etwas auf der Leinwand oder im Saal?
  bool get _bewegt => !v.pause && (v.akt == Akt.spielt || v.akt == Akt.klingtAus || v.zeit - v.regungSeit < 2.7);

  void _neu() {
    if (!mounted) return;
    if (v.akt != Akt.blaettern && v.akt != Akt.vorbei && !identical(_bildSzene, v.szene)) {
      _bild?.dispose();
      _bild = Filmbild(v.szene, schaerfe: MediaQuery.devicePixelRatioOf(context) * 1.6);
      _bildSzene = v.szene;
    }
    if (v.akt != _zuletztAkt && v.akt == Akt.klappe) widget.dreh?.fertig(v.nr, v.zeugnis.last.$1);
    _zuletztAkt = v.akt;
    if (_bewegt && !_ticker.isActive) {
      _zuletzt = Duration.zero;
      _ticker.start();
    }
    setState(() {});
  }

  void _tick(Duration t) {
    final dt = _zuletzt == Duration.zero ? 0.0 : math.min(0.1, (t - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = t;
    v.ticke(dt);
    _hand.tick();
    _seitBild += dt;
    // Der Projektor zeigt sechzehn Bilder in der Sekunde, mehr hat der Film nicht.
    if (_seitBild >= 1 / 16) {
      _seitBild = math.min(_seitBild - 1 / 16, 1 / 16);
      _film.tick();
      _projektor();
    }
    if (!_bewegt && _ticker.isActive) {
      _ticker.stop();
      _projektor();
    }
  }

  /// Das Surren hängt an der Kurbel.
  void _projektor() {
    final w = v.werk, geht = v.akt == Akt.spielt && !v.pause && w != null && !w.steht && w.brand == 0;
    final tempo = !geht ? 0.0 : (w.fahrt.clamp(0.55, 1.6) * 12).round() / 12;
    if (tempo == _lief) return;
    _lief = tempo;
    Klang.instanz.dauertoene(tempo == 0 ? const {} : {'quelle_projektor': (laut: 0.16, tonhoehe: tempo)});
  }

  void _halte(bool an) {
    if (v.pause == an || an && v.akt != Akt.spielt) return;
    setState(() => v.pause = an);
    if (an) {
      for (final b in [...v.gedrueckt]) {
        v.lasse(b);
      }
      _projektor();
    } else {
      _fokus.requestFocus();
      _neu();
    }
  }

  void _waehle(int i) {
    _fokus.requestFocus();
    v.waehle(i);
  }

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return KeyEventResult.ignored;
    if (v.pause) return KeyEventResult.ignored;
    if (v.akt == Akt.blaettern) {
      final i = switch (e.logicalKey) { LogicalKeyboardKey.digit1 || LogicalKeyboardKey.numpad1 => 0, LogicalKeyboardKey.digit2 || LogicalKeyboardKey.numpad2 => 1, LogicalKeyboardKey.digit3 || LogicalKeyboardKey.numpad3 => 2, _ => -1 };
      if (e is! KeyDownEvent || i < 0) return KeyEventResult.ignored;
      _waehle(i);
      return KeyEventResult.handled;
    }
    if (v.akt != Akt.spielt) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.escape && e is KeyDownEvent) {
      _halte(true);
      return KeyEventResult.handled;
    }
    if (v.kurbel != null) {
      if (kurbelTaste(e.logicalKey) case final wohin?) {
        if (e is KeyDownEvent) v.richtung(wohin);
        return KeyEventResult.handled;
      }
    }
    // Am Controller bleiben für das Klavier X und A.
    final b = v.kurbel != null && v.stufe.bahnen == 2 && e.logicalKey == LogicalKeyboardKey.keyL ? 0 : kinoTaste(e.logicalKey, v.stufe.bahnen);
    if (b == null) return KeyEventResult.ignored;
    if (e is KeyDownEvent) v.druecke(b);
    if (e is KeyUpEvent) v.lasse(b);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final rand = MediaQuery.paddingOf(context);
    return PopScope(
      canPop: v.akt != Akt.spielt || v.pause,
      onPopInvokedWithResult: (weg, _) {
        if (!weg) _halte(true);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF120605),
        body: Focus(
          focusNode: _fokus,
          autofocus: true,
          onKeyEvent: _taste,
          child: CustomPaint(
            painter: const Saalwand(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(rand.left, rand.top, rand.right, rand.bottom),
              child: LayoutBuilder(
                builder: (context, box) {
                  final quer = box.maxWidth > box.maxHeight * 1.1;
                  if (quer) {
                    final rechts = (box.maxWidth * 0.36).clamp(270.0, 470.0);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [if (v.kurbel != null && v.akt != Akt.vorbei) SizedBox(width: (box.maxWidth * 0.22).clamp(150.0, 320.0), child: _rad()), Expanded(child: _saal(context, box.maxHeight > 560)), SizedBox(width: rechts, child: _pult(context, box.maxHeight > 560))],
                    );
                  }
                  return Column(children: [SizedBox(height: math.min(box.maxWidth * 0.75 + 34, box.maxHeight * 0.44), child: _saal(context, false)), Expanded(child: _pult(context, box.maxWidth > 560, hoch: true))]);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rad() => Kurbelrad(v: v, uhr: _hand, tasten: Eingabe.tastatur || Eingabe.pad.value);

  /// Die Walze. Klemmt der Film, steht darüber, was das Klavier jetzt tun kann.
  Widget _klavier(BuildContext context) {
    final walze = ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(10)), child: _walze(L.of(context)));
    if (v.kurbel == null) return walze;
    return Stack(
      children: [
        Positioned.fill(child: walze),
        Positioned(
          left: 10,
          right: 10,
          top: 14,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: _film,
              builder: (context, _) => v.werk?.klemme == null || v.selbst
                  ? const SizedBox.shrink()
                  : DecoratedBox(
                      decoration: BoxDecoration(color: const Color(0xFFB4281C), borderRadius: BorderRadius.circular(6)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Text(L.of(context).kino_bruecke, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: const Color(0xFFFFF6E2))),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _walze(L l) {
    final tasten = !Eingabe.tastatur ? const <String>[] : v.stufe.bahnen == 4 ? const ['D', 'F', 'J', 'K'] : const ['F', 'J'];
    return Walze(v: v, uhr: _hand, beschriftung: tasten, name: l.kino_klavier, hinweis: !v.erstes || v.selbst || v.nr > 0 ? null : (b) => tasten.isEmpty ? l.kino_hinweis_tipp : l.kino_hinweis_taste(tasten[b]));
  }

  Widget _saal(BuildContext context, bool weit) => LayoutBuilder(
        builder: (context, box) {
          // Die Leinwand sitzt im Vorhang, davor die Köpfe.
          final p = weit ? box.maxWidth * 0.055 : 6.0, kopf = (box.maxWidth * 0.11).clamp(30.0, 110.0);
          final b = math.min(box.maxWidth - 2 * p, (box.maxHeight - p - kopf * 0.5) * 4 / 3), h = math.min(b * 0.75, box.maxHeight - p - kopf * 0.4);
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: Vorhang(Rect.fromLTWH((box.maxWidth - b) / 2, p, b, h)))),
              Positioned(
                left: (box.maxWidth - b) / 2,
                top: p,
                width: b,
                height: h,
                child: switch (v.akt) {
                  Akt.blaettern when v.dreht => Semantics(liveRegion: true, child: Drehbuchblatt(nr: v.nr + 1, auftrag: v.szenen[v.nr].auftrag, titel: v.nr == 0 ? widget.titel : null)),
                  Akt.klappe => Klappentafel(szene: v.nr + 1, wievielte: v.gespielt.where((g) => g.$1 == v.nr).length, klappe: v.klappe),
                  Akt.blaettern => Semantics(liveRegion: true, child: Zwischentitel(text: v.szene.karte, oben: v.nr == 0 ? widget.titel : null)),
                  Akt.vorbei => Zwischentitel(text: widget.schluss ?? widget.worte.ende),
                  _ => Semantics(label: v.szene.karte.text, child: Leinwand(v: v, bild: _bild, uhr: _film)),
                },
              ),
              Positioned(left: 0, right: 0, bottom: 0, height: kopf, child: Saalreihe(v: v, uhr: _film, leer: widget.dreh != null && v.dreht && v.szenen.length < 4)),
            ],
          );
        },
      );

  Widget _pult(BuildContext context, bool weit, {bool hoch = false}) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    if (v.akt == Akt.vorbei) return Stack(children: [Positioned.fill(child: widget.ende(context, v)), Positioned(top: 4, right: 4, child: ZuKnopf(onZu: widget.onZu))]);
    final klein = s.leise.copyWith(fontSize: 13, height: 1, color: const Color(0xFFDCC9A6));
    final kopf = Padding(
      padding: EdgeInsets.fromLTRB(10, weit ? 10 : 2, 4, 4),
      child: Row(
        children: [
          Semantics(
            label: l.kino_kurbel,
            excludeSemantics: true,
            child: Column(mainAxisSize: MainAxisSize.min, children: [CustomPaint(size: Size(weit ? 92 : 66, weit ? 48 : 34), painter: Kurbeluhr(v, _film, hell: const Color(0xFFF7E9CF), gruen: const Color(0xFF7FB07A), rot: const Color(0xFFE0533F))), Text(l.kino_kurbel, style: klein)]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              label: l.kino_saal,
              excludeSemantics: true,
              child: Column(mainAxisSize: MainAxisSize.min, children: [CustomPaint(size: Size(double.infinity, weit ? 48 : 34), painter: Saallampen(v, _film, an: f.akzentHell, aus: const Color(0xFF3A1E16))), Text(l.kino_saal, style: klein)]),
            ),
          ),
          if (v.akt == Akt.spielt && !v.pause)
            IconButton(key: const ValueKey('kino-pause'), focusNode: FocusNode(skipTraversal: true, canRequestFocus: false), onPressed: () => _halte(true), icon: const Icon(Icons.pause_rounded, size: 28), tooltip: l.kino_pause, style: IconButton.styleFrom(foregroundColor: f.papier, minimumSize: const Size.square(MMass.tippflaeche)))
          else
            ZuKnopf(onZu: widget.onZu),
        ],
      ),
    );
    return Column(
      children: [
        kopf,
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(weit ? 10 : 4, 0, weit ? 10 : 4, weit ? 10 : 0),
            child: switch (v.akt) {
              Akt.klappe => Klappenpult(key: ObjectKey(v.klappe), v: v, klappe: v.klappe, regie: widget.dreh!, weit: weit),
              Akt.blaettern => _Pult(v: v, worte: widget.worte, frage: v.dreht ? l.kino_dreh_frage : widget.frage, onWahl: _waehle, weit: weit),
              _ when v.pause => _Pause(onWeiter: () => _halte(false), onZu: widget.onZu),
              _ when hoch && v.kurbel != null => Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(flex: 43, child: _rad()), const SizedBox(width: 4), Expanded(flex: 57, child: _klavier(context))]),
              _ => _klavier(context),
            },
          ),
        ),
      ],
    );
  }
}

/// Drei Blätter auf dem Pult. Welches passt zu dem, was gleich kommt?
class _Pult extends StatelessWidget {
  const _Pult({required this.v, required this.worte, this.frage, required this.onWahl, required this.weit});
  final Vorstellung v;
  final Kinoworte worte;
  final String? frage;
  final void Function(int) onWahl;
  final bool weit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), blaetter = v.pult;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(padding: EdgeInsets.only(bottom: weit ? 12 : 5), child: Text(frage ?? l.kino_waehle, textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: weit ? 26 : 19, color: const Color(0xFFF7E9CF)))),
              for (final (i, b) in blaetter.indexed)
                Padding(
                  padding: EdgeInsets.only(bottom: weit ? 12 : 7),
                  child: _Blattkarte(key: ValueKey('kino-blatt-$i'), blatt: b, nr: Eingabe.tastatur ? i + 1 : null, worte: worte, weit: weit, vorn: i == 0, onTap: () => onWahl(i), onHoeren: () => v.spieleAn(i)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Blattkarte extends StatelessWidget {
  const _Blattkarte({super.key, required this.blatt, required this.nr, required this.worte, required this.weit, required this.vorn, required this.onTap, required this.onHoeren});
  final Blatt blatt;
  final int? nr;
  final Kinoworte worte;
  final bool weit, vorn;
  final VoidCallback onTap, onHoeren;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    const tinte = Color(0xFF2A1B12), leise = Color(0xFF6A5238);
    return Material(
      color: const Color(0xFFF1E5C8),
      borderRadius: BorderRadius.circular(5),
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        autofocus: vorn,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(weit ? 14 : 10, weit ? 11 : 6, 2, weit ? 11 : 6),
          child: Row(
            children: [
              if (nr case final n?) Padding(padding: const EdgeInsets.only(right: 12), child: Text('$n', style: s.titel.copyWith(fontSize: 30, height: 1, color: const Color(0xFFB4281C)))),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(blatt.titel.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: weit ? 20 : 17, height: 1.1, color: tinte)),
                    const SizedBox(height: 2),
                    Text(blatt.passt.map(worte.stimmung).join(', '), style: s.text.copyWith(fontSize: weit ? 16 : 14.5, height: 1.2, color: leise)),
                    if (weit) Padding(padding: const EdgeInsets.only(top: 6), child: ExcludeSemantics(child: CustomPaint(size: const Size(double.infinity, 34), painter: Notenbild(blatt, tinte)))),
                  ],
                ),
              ),
              IconButton(onPressed: onHoeren, tooltip: l.kino_anspielen, icon: const Icon(Icons.music_note_rounded, size: 26), style: IconButton.styleFrom(foregroundColor: const Color(0xFFB4281C), minimumSize: const Size.square(MMass.tippflaeche))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pause extends StatelessWidget {
  const _Pause({required this.onWeiter, required this.onZu});
  final VoidCallback onWeiter, onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.kino_pause, style: s.titel.copyWith(fontSize: 40, color: const Color(0xFFF7E9CF))),
            const SizedBox(height: 18),
            MKnopf(key: const ValueKey('kino-weiter'), text: l.kino_weiterspielen, icon: Icons.play_arrow_rounded, onPressed: onWeiter),
            const SizedBox(height: 10),
            MKnopf(text: l.kino_gehen, art: MKnopfArt.zweit, onPressed: onZu),
          ],
        ),
      ),
    );
  }
}
