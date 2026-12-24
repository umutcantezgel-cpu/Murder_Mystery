import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import 'kreuzwort.dart';
import 'papier.dart';

/// Das Kreuzworträtsel zum Ausfüllen: Bleistift, bis ein Wort stimmt, dann Tinte.
///
/// Am Handy liegt unter dem Gitter der Hinweis und darunter eine eigene Tastatur, am PC stehen alle Hinweise
/// daneben, und man schreibt einfach los. Am Controller führt A vom Gitter zu gezeichneten Buchstaben, B wieder zurück.
class KreuzwortSpiel extends StatefulWidget {
  const KreuzwortSpiel({super.key, required this.raetsel, required this.titel, this.buchstaben = '', this.hilfen = 0, required this.onStand, required this.onFertig, required this.onZu});

  final Kreuzwort raetsel;
  final String titel;

  /// Was schon dasteht: ein Zeichen je Kästchen, ein Punkt für leer.
  final String buchstaben;

  /// So oft wurde schon geholfen.
  final int hilfen;

  /// Nach jeder Änderung, damit man später weiterschreiben kann.
  final void Function(String buchstaben, int hilfen) onStand;
  final void Function(int hilfen) onFertig;
  final VoidCallback onZu;

  @override
  State<KreuzwortSpiel> createState() => KreuzwortSpielState();
}

class KreuzwortSpielState extends State<KreuzwortSpiel> with SingleTickerProviderStateMixin {
  Kreuzwort get _r => widget.raetsel;
  late final List<String> _da = widget.buchstaben.length == _r.loesung.length ? widget.buchstaben.split('') : List.filled(_r.loesung.length, '.');
  late int _hilfen = widget.hilfen;
  late var _wort = math.max(0, [for (var i = 0; i < _r.felder.length; i++) i].indexWhere((i) => !_stimmt(i)));
  late int _feld = _anfang(_wort);
  late final _tinte = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), value: 1);

  /// Die Wörter, die gerade zu Tinte werden.
  final _frisch = <int>{};

  /// Falsche Buchstaben, rot unterstrichen, bis man sie ändert.
  final _falsch = <int>{};
  final _fokus = FocusNode(debugLabel: 'kreuzwort');

  /// Die gezeichneten Buchstaben, und welcher zuletzt gedrückt wurde. Den Anfang macht die Mitte.
  final _tastenFokus = <String, FocusNode>{};
  var _zuletzt = 'G';
  final _rollen = {true: ScrollController(), false: ScrollController()};
  final _zeilen = <int, GlobalKey>{};
  bool _fertig = false;

  bool _stimmt(int wort) => _r.felder[wort].every((f) => _da[f] == _r.loesung[f]);
  bool _fest(int feld) => _r.woerterVon[feld]!.any(_stimmt);

  /// Wo das Schreiben beginnt: am ersten leeren Kästchen. Steht davor nur Tinte, dann ganz vorn, denn viele tippen das
  /// ganze Wort noch einmal mit.
  int _anfang(int wort) {
    final felder = _r.felder[wort], leer = felder.firstWhere((f) => _da[f] == '.', orElse: () => felder.first);
    return felder.takeWhile((f) => f != leer).every(_fest) ? felder.first : leer;
  }

  @override
  void initState() {
    super.initState();
    Eingabe.pad.addListener(_padGewechselt);
  }

  @override
  void dispose() {
    Eingabe.pad.removeListener(_padGewechselt);
    _tinte.dispose();
    _fokus.dispose();
    for (final k in _tastenFokus.values) {
      k.dispose();
    }
    for (final r in _rollen.values) {
      r.dispose();
    }
    super.dispose();
  }

  /// Wer wieder zu Maus oder Tastatur greift, schreibt gleich ins Gitter.
  void _padGewechselt() {
    setState(() {});
    if (!Eingabe.pad.value) _fokus.requestFocus();
  }

  void _waehle(int wort, [int? feld]) {
    setState(() {
      _wort = wort;
      _feld = feld ?? _anfang(wort);
    });
    Klang.instanz.spiele('stift', laut: 0.35);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_zeilen[_wort]?.currentContext case final c? when c.mounted) Scrollable.ensureVisible(c, alignment: 0.4, duration: const Duration(milliseconds: 200));
    });
  }

  /// Ein Kästchen antippen; noch einmal wechselt zwischen waagerecht und senkrecht.
  void _tippeFeld(int feld) {
    final woerter = _r.woerterVon[feld];
    if (woerter == null || _fertig) return;
    _fokus.requestFocus();
    final hier = woerter.contains(_wort);
    final neu = feld == _feld && woerter.length > 1 ? woerter.firstWhere((w) => w != _wort) : (hier ? _wort : woerter.firstWhere((w) => !_stimmt(w), orElse: () => woerter.first));
    _waehle(neu, feld);
  }

  void _springe(int schritt) {
    final n = _r.felder.length;
    var w = _wort;
    for (var i = 0; i < n; i++) {
      w = (w + schritt) % n;
      if (!_stimmt(w)) break;
    }
    _waehle(w);
  }

  void _schreibe(String text) {
    for (final c in Kreuzwort.gitterform(text).split('')) {
      if (_fertig || !RegExp('[A-Z]').hasMatch(c)) continue;
      final felder = _r.felder[_wort];
      var i = felder.indexOf(_feld);
      if (_fest(_feld)) {
        // Wer den Buchstaben mittippt, der schon in Tinte dasteht, rückt nur weiter. Jeder andere gehört ins nächste freie.
        if (_da[_feld] == c && i + 1 < felder.length) {
          setState(() => _feld = felder[i + 1]);
          continue;
        }
        i = felder.indexWhere((f) => !_fest(f), i);
        if (i < 0) continue;
        _feld = felder[i];
      }
      _setze(_feld, c);
      if (_fertig) return;
      if (_stimmt(_wort)) {
        _springe(1);
        return;
      }
      // Weiter zum nächsten Kästchen, das noch nicht in Tinte dasteht.
      if (felder.skip(i + 1).any((f) => !_fest(f))) setState(() => _feld = felder[i + 1]);
    }
  }

  /// Für Tests: was gerade dasteht, ein Zeichen je Kästchen.
  String get stand => _da.join();

  /// Für Tests und Bilder: wählt das Wort [wort] und schreibt [text] an die nächste freie Stelle.
  void probiere(int wort, String text) {
    if (wort != _wort) _waehle(wort);
    _schreibe(text);
  }

  void _loesche() {
    if (_fertig) return;
    final felder = _r.felder[_wort];
    if (_da[_feld] == '.' || _fest(_feld)) {
      final davor = felder.take(felder.indexOf(_feld)).where((f) => !_fest(f)).lastOrNull;
      if (davor == null) return;
      _feld = davor;
    }
    Klang.instanz.spiele('stift', laut: 0.3);
    setState(() {
      _da[_feld] = '.';
      _falsch.remove(_feld);
    });
    widget.onStand(_da.join(), _hilfen);
  }

  void _setze(int feld, String c) {
    final davor = {for (final w in _r.woerterVon[feld]!) if (_stimmt(w)) w};
    setState(() {
      _da[feld] = c;
      _falsch.remove(feld);
    });
    final neu = {for (final w in _r.woerterVon[feld]!) if (_stimmt(w)) w}.difference(davor);
    if (neu.isEmpty) {
      Klang.instanz.spiele('stift', laut: 0.6);
    } else {
      Klang.instanz.spiele('rasten', laut: 0.7);
      HapticFeedback.lightImpact();
      _frisch
        ..clear()
        ..addAll(neu);
      _tinte.forward(from: MediaQuery.disableAnimationsOf(context) ? 1 : 0);
    }
    widget.onStand(_da.join(), _hilfen);
    if ([for (var i = 0; i < _r.felder.length; i++) i].every(_stimmt)) {
      _fertig = true;
      Klang.instanz.spiele('erfolg', laut: 0.8);
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (mounted) widget.onFertig(_hilfen);
      });
    }
  }

  /// Zeigt einen Buchstaben: den angewählten oder den nächsten, der im Wort noch fehlt.
  void _hilf() {
    if (_fertig) return;
    final feld = [_feld, ..._r.felder[_wort]].where((f) => _da[f] != _r.loesung[f]).firstOrNull;
    if (feld == null) return _springe(1);
    _hilfen++;
    _feld = feld;
    _setze(feld, _r.loesung[feld]!);
    if (!_fertig && _stimmt(_wort)) _springe(1);
  }

  void _pruefe() {
    final falsch = {for (final f in _r.woerterVon.keys) if (_da[f] != '.' && _da[f] != _r.loesung[f]) f};
    setState(() {
      _falsch
        ..clear()
        ..addAll(falsch);
    });
    if (falsch.isNotEmpty) _hilfen++;
    widget.onStand(_da.join(), _hilfen);
    Klang.instanz.spiele(falsch.isEmpty ? 'erfolg' : 'pech', laut: 0.6);
    final l = L.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(falsch.isEmpty ? l.zeitung_kw_richtig : l.zeitung_kw_falsch(falsch.length)), duration: const Duration(seconds: 2)));
  }

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed || HardwareKeyboard.instance.isAltPressed) return KeyEventResult.ignored;
    final pad = Eingabe.pad.value;
    // Steht die Wahl auf einem Knopf oder einem gezeichneten Buchstaben, gehören ihm Pfeile und Eingabe.
    if (!node.hasPrimaryFocus) {
      switch (k) {
        case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowDown:
        case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter || LogicalKeyboardKey.space:
          return KeyEventResult.ignored;
        case LogicalKeyboardKey.escape:
          _fokus.requestFocus();
          return KeyEventResult.handled;
      }
    }
    void gehe(int dx, int dy) {
      var x = _feld % _r.breite + dx, y = _feld ~/ _r.breite + dy;
      while (x >= 0 && x < _r.breite && y >= 0 && y < _r.hoehe) {
        final f = y * _r.breite + x;
        if (_r.woerterVon[f] case final woerter?) {
          // Wer waagerecht läuft, schreibt danach auch waagerecht.
          final w = woerter.firstWhere((w) => _r.eintraege[w].quer == (dx != 0), orElse: () => woerter.first);
          return _waehle(w, f);
        }
        x += dx;
        y += dy;
      }
    }

    switch (k) {
      case LogicalKeyboardKey.arrowLeft:
        gehe(-1, 0);
      case LogicalKeyboardKey.arrowRight:
        gehe(1, 0);
      case LogicalKeyboardKey.arrowUp:
        gehe(0, -1);
      case LogicalKeyboardKey.arrowDown:
        gehe(0, 1);
      case LogicalKeyboardKey.backspace || LogicalKeyboardKey.delete:
        _loesche();
      case LogicalKeyboardKey.space:
        _tippeFeld(_feld);
      case LogicalKeyboardKey.enter when pad:
        if (_tastenFokus[_zuletzt] case final ziel?) FokusRahmen.waehle(ziel);
      case LogicalKeyboardKey.pageUp:
        _springe(-1);
      case LogicalKeyboardKey.pageDown:
        _springe(1);
      case LogicalKeyboardKey.keyL when pad:
        _loesche();
      case LogicalKeyboardKey.keyN when pad:
        if (e is KeyDownEvent) _hilf();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        _springe(1);
      case LogicalKeyboardKey.escape:
        widget.onZu();
      default:
        final c = e.character;
        if (c == null || !RegExp(r'^[a-zA-ZäöüÄÖÜß]$').hasMatch(c)) return KeyEventResult.ignored;
        _schreibe(c);
    }
    return KeyEventResult.handled;
  }

  /// Ohne echte Tastatur braucht es die gezeichnete, auch am Controller.
  bool get _mitTasten => Eingabe.pad.value || switch (defaultTargetPlatform) { TargetPlatform.android || TargetPlatform.iOS => true, _ => !MRahmen.doppelseite(context) || !kIsWeb && MediaQuery.sizeOf(context).height > 820 };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), geloest = [for (var i = 0; i < _r.felder.length; i++) i].where(_stimmt).length;
    final gitter = AnimatedBuilder(
      animation: _tinte,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final k = math.min(math.min(box.maxWidth / _r.breite, box.maxHeight / _r.hoehe), 62.0);
          return Center(
            child: Semantics(
              label: l.zeitung_kw_gitter(geloest, _r.felder.length),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _tippeFeld((d.localPosition.dy ~/ k) * _r.breite + d.localPosition.dx ~/ k),
                  child: CustomPaint(
                    size: Size(k * _r.breite, k * _r.hoehe),
                    painter: _GitterMaler(
                      raetsel: _r,
                      da: _da.join(),
                      wort: _fertig ? -1 : _wort,
                      feld: _feld,
                      fest: {for (final f in _r.woerterVon.keys) if (_fest(f)) f},
                      falsch: {..._falsch},
                      frisch: {for (final w in _frisch) ..._r.felder[w]},
                      tinte: _tinte.value,
                      schrift: MDruckSchrift.hand,
                      druck: MDruckSchrift.text,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    final schluss = _Schlusswort(raetsel: _r, da: _da);
    final knoepfe = [
      (Icons.lightbulb_outline_rounded, l.zeitung_kw_buchstabe, _hilf, 'kw-hilfe'),
      (Icons.spellcheck_rounded, l.zeitung_kw_pruefen, _pruefe, 'kw-pruefen'),
    ];
    final hinweis = _Hinweiszeile(
      eintrag: _r.eintraege[_wort],
      gross: breit,
      onDavor: () => _springe(-1),
      onDanach: () => _springe(1),
      onDrehen: _r.woerterVon[_feld]!.length > 1 ? () => _tippeFeld(_feld) : null,
    );
    final tasten = _mitTasten ? _Tasten(
            onBuchstabe: (c) {
              _zuletzt = c;
              _schreibe(c);
            },
            onWeg: _loesche,
            fokus: (c) => _tastenFokus.putIfAbsent(c, () => FocusNode(debugLabel: 'Buchstabe $c')),
          )
        : null;
    return Focus(
      focusNode: _fokus,
      autofocus: true,
      onKeyEvent: _taste,
      child: Zeitungsrahmen(
        titel: widget.titel,
        unter: l.zeitung_kw_stand(geloest, _r.felder.length),
        onZu: widget.onZu,
        knoepfe: knoepfe,
        pad: const {'kw-hilfe': 'Y'},
        child: breit
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 11,
                    child: Column(children: [Expanded(child: gitter), const SizedBox(height: 14), schluss]),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        hinweis,
                        const SizedBox(height: 12),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final quer in const [true, false]) ...[
                                if (!quer) const SizedBox(width: 18),
                                Expanded(child: _liste(context, quer)),
                              ],
                            ],
                          ),
                        ),
                        if (tasten != null) ...[const SizedBox(height: 10), tasten],
                      ],
                    ),
                  ),
                ],
              )
            : Column(children: [Expanded(child: gitter), const SizedBox(height: 8), schluss, const SizedBox(height: 8), hinweis, if (tasten != null) ...[const SizedBox(height: 8), tasten]]),
      ),
    );
  }

  Widget _liste(BuildContext context, bool quer) {
    final l = L.of(context), text = MDruckSchrift.text.copyWith(fontSize: 16.5, height: 1.25);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(quer ? l.zeitung_kw_quer : l.zeitung_kw_runter, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 22)),
        const Druckstrich(),
        Expanded(
          child: Scrollbar(
            controller: _rollen[quer],
            child: SingleChildScrollView(
              controller: _rollen[quer],
              padding: const EdgeInsets.only(right: 10, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, e) in _r.eintraege.indexed)
                    if (e.quer == quer)
                      Semantics(
                        key: _zeilen.putIfAbsent(i, GlobalKey.new),
                        button: true,
                        selected: i == _wort,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _fokus.requestFocus();
                              _waehle(i);
                            },
                            child: Container(
                              color: i == _wort ? textmarker : null,
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(width: 28, child: Text('${e.nummer}', style: text.copyWith(fontWeight: FontWeight.w700))),
                                  Expanded(
                                    child: Text(
                                      e.karte.hinweis,
                                      style: _stimmt(i) ? text.copyWith(color: MDruck.tinteLeise, decoration: TextDecoration.lineThrough, decorationColor: MDruck.tinteBlau) : text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Der Hinweis zum angewählten Wort, mit Pfeilen zum nächsten offenen.
class _Hinweiszeile extends StatelessWidget {
  const _Hinweiszeile({required this.eintrag, required this.gross, required this.onDavor, required this.onDanach, required this.onDrehen});
  final Eintrag eintrag;
  final bool gross;
  final VoidCallback onDavor, onDanach;
  final VoidCallback? onDrehen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget pfeil(IconData icon, String text, VoidCallback onTap, String key) => IconButton(key: ValueKey(key), onPressed: onTap, tooltip: text, icon: Icon(icon, size: 30), style: IconButton.styleFrom(foregroundColor: MDruck.tinte, minimumSize: const Size(44, 60)));
    return Container(
      constraints: BoxConstraints(minHeight: gross ? 84 : 66),
      decoration: const BoxDecoration(color: textmarker, border: Border.symmetric(horizontal: BorderSide(color: MDruck.tinte, width: 1.5))),
      child: Row(
        children: [
          pfeil(Icons.chevron_left_rounded, l.zeitung_kw_davor, onDavor, 'kw-davor'),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDrehen,
              child: Semantics(
                liveRegion: true,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${eintrag.nummer} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(eintrag.quer ? Icons.arrow_forward_rounded : Icons.arrow_downward_rounded, size: gross ? 22 : 18, color: MDruck.tinte, semanticLabel: eintrag.quer ? l.zeitung_kw_quer : l.zeitung_kw_runter),
                        ),
                      ),
                      TextSpan(text: eintrag.karte.hinweis),
                      TextSpan(text: '  ${l.zeitung_kw_laenge(eintrag.laenge)}', style: const TextStyle(color: MDruck.tinteLeiseKlar)),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: MDruckSchrift.text.copyWith(fontSize: gross ? 21 : 17, height: 1.2),
                ),
              ),
            ),
          ),
          pfeil(Icons.chevron_right_rounded, l.zeitung_kw_danach, onDanach, 'kw-danach'),
        ],
      ),
    );
  }
}

/// Die Kästchen für das Lösungswort. Ein Buchstabe erscheint, sobald sein Kästchen im Gitter stimmt.
class _Schlusswort extends StatelessWidget {
  const _Schlusswort({required this.raetsel, required this.da});
  final Kreuzwort raetsel;
  final List<String> da;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), felder = raetsel.schlussfelder;
    bool offen(int f) => raetsel.woerterVon[f]!.any((w) => raetsel.felder[w].every((x) => da[x] == raetsel.loesung[x]));
    return Semantics(
      label: '${l.zeitung_kw_loesung}: ${[for (final f in felder) offen(f) ? da[f] : '?'].join(' ')}',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.zeitung_kw_loesung, style: MDruckSchrift.text.copyWith(fontSize: 16, fontStyle: FontStyle.italic)),
            const SizedBox(width: 10),
            for (final (i, f) in felder.indexed)
              Container(
                width: 32,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(color: const Color(0xFFFBF6EA), border: Border.all(color: MDruck.tinte, width: 1.2)),
                child: Stack(
                  children: [
                    Positioned(right: 2, bottom: 0, child: Text('${i + 1}', style: MDruckSchrift.text.copyWith(fontSize: 9.5, height: 1.2, color: MDruck.rot))),
                    Center(child: Text(offen(f) ? da[f] : '', style: MDruckSchrift.hand.copyWith(fontSize: 25, height: 1))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Eine kleine Schreibmaschinentastatur. Umlaute schreibt man im Gitter als zwei Buchstaben, darum fehlen sie.
class _Tasten extends StatelessWidget {
  const _Tasten({required this.onBuchstabe, required this.onWeg, required this.fokus});
  final void Function(String) onBuchstabe;
  final VoidCallback onWeg;

  /// Der Fokus zu einem Buchstaben; das Löschen heißt `weg`.
  final FocusNode Function(String) fokus;

  @override
  Widget build(BuildContext context) {
    final reihen = Localizations.localeOf(context).languageCode == 'de' ? const ['QWERTZUIOP', 'ASDFGHJKL', 'YXCVBNM'] : const ['QWERTYUIOP', 'ASDFGHJKL', 'ZXCVBNM'];
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth / 10, 58.0), h = MediaQuery.sizeOf(context).height < 700 ? 42.0 : 50.0;
        Widget taste(Widget kind, String id, String text, double breite, VoidCallback onTap) => Semantics(
          button: true,
          label: text,
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            key: ValueKey('taste-$id'),
            behavior: HitTestBehavior.opaque,
            // Auf den Finger reagieren, nicht erst auf das Loslassen: Sonst verschluckt schnelles Tippen Buchstaben.
            onTapDown: (_) => onTap(),
            child: Actions(
              actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap())},
              child: Focus(
                focusNode: fokus(id),
                child: SizedBox(
                  width: breite,
                  height: h,
                  child: Padding(
                    padding: const EdgeInsets.all(2.5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBF6EA),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFB9AC92)),
                        boxShadow: const [BoxShadow(color: Color(0xFF8D7F68), offset: Offset(0, 2))],
                      ),
                      child: Center(child: kind),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return Column(
          children: [
            for (final (i, r) in reihen.indexed)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final c in r.split('')) taste(Text(c, style: MDruckSchrift.text.copyWith(fontSize: 21, height: 1, fontWeight: FontWeight.w700)), c, c, b, () => onBuchstabe(c)),
                  if (i == 2) taste(const Icon(Icons.backspace_outlined, size: 22, color: MDruck.tinte), 'weg', L.of(context).zeitung_kw_loeschen, b * 1.5, onWeg),
                ],
              ),
            if (Eingabe.pad.value)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    for (final (knopf, text) in [('A', L.of(context).zeitung_kw_schreiben), ('X', L.of(context).zeitung_kw_loeschen), ('RB', L.of(context).zeitung_kw_danach)])
                      Row(mainAxisSize: MainAxisSize.min, children: [MTaste(knopf, farbe: MDruck.tinte), const SizedBox(width: 6), Text(text, style: MDruckSchrift.text.copyWith(fontSize: 15, height: 1.2))]),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GitterMaler extends CustomPainter {
  _GitterMaler({required this.raetsel, required this.da, required this.wort, required this.feld, required this.fest, required this.falsch, required this.frisch, required this.tinte, required this.schrift, required this.druck});
  final Kreuzwort raetsel;
  final String da;
  final int wort, feld;
  final Set<int> fest, falsch, frisch;
  final double tinte;
  final TextStyle schrift, druck;

  @override
  void paint(Canvas canvas, Size size) {
    final b = raetsel.breite, k = size.width / b;
    final aktiv = wort < 0 ? const <int>{} : raetsel.felder[wort].toSet();
    final linie = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, k * 0.03)
      ..color = MDruck.tinte;
    void text(String t, TextStyle s, Offset Function(Size) wo) {
      final p = TextPainter(text: TextSpan(text: t, style: s), textDirection: TextDirection.ltr)..layout();
      p.paint(canvas, wo(p.size));
      p.dispose();
    }

    for (final f in raetsel.woerterVon.keys) {
      final r = Rect.fromLTWH((f % b) * k, (f ~/ b) * k, k, k), m = r.center;
      canvas.drawRect(r, Paint()..color = f == feld && wort >= 0 ? const Color(0xFFFFC94D) : (aktiv.contains(f) ? textmarker : const Color(0xFFFBF6EA)));
      final s = raetsel.schlussfelder.indexOf(f);
      if (s >= 0) {
        canvas.drawCircle(
          m,
          k * 0.45,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1, k * 0.025)
            ..color = MDruck.rot.withValues(alpha: 0.55),
        );
        text('${s + 1}', druck.copyWith(fontSize: k * 0.24, height: 1, color: MDruck.rot, fontWeight: FontWeight.w700), (g) => Offset(r.right - g.width - k * 0.05, r.bottom - g.height - k * 0.02));
      }
      canvas.drawRect(r, linie);
      if (raetsel.nummern[f] case final n?) text('$n', druck.copyWith(fontSize: k * 0.26, height: 1, color: MDruck.tinte), (_) => r.topLeft + Offset(k * 0.06, k * 0.04));
      final c = da[f];
      if (c == '.') continue;
      // Der Reihe nach wird aus Bleistift Tinte, jeder Buchstabe federt dabei kurz.
      final neu = frisch.contains(f) ? Curves.easeOut.transform(((tinte * 1.6) - 0.6 * (frisch.toList().indexOf(f) / frisch.length)).clamp(0, 1)) : 1.0;
      final farbe = falsch.contains(f) ? MDruck.rot : (fest.contains(f) ? Color.lerp(const Color(0xFF77706A), MDruck.tinteBlau, neu)! : const Color(0xFF77706A));
      final gross = k * (0.8 + 0.3 * math.sin(neu * math.pi) * (frisch.contains(f) ? 1 : 0));
      text(c, schrift.copyWith(fontSize: gross, height: 1, color: farbe, fontWeight: FontWeight.w700), (g) => m - Offset(g.width / 2, g.height / 2 - k * 0.02));
      if (falsch.contains(f)) {
        canvas.drawLine(
          r.bottomLeft + Offset(k * 0.15, -k * 0.1),
          r.bottomRight + Offset(-k * 0.15, -k * 0.13),
          Paint()
            ..color = MDruck.rot
            ..strokeWidth = k * 0.05
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GitterMaler alt) => alt.da != da || alt.wort != wort || alt.feld != feld || alt.tinte != tinte || alt.falsch.length != falsch.length;
}
