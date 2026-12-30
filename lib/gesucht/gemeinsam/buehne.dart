import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../klang/klang.dart';
import '../../klang/regie.dart';
import '../../klang/spielmusik.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/haptics.dart';
import '../../ermittlung/bausteine.dart' show ZuKnopf;
import '../runde.dart' show Rundenuhr;
import '../spiel.dart' show Treffer;
import '../teile.dart';
import '../vorrat.dart';

/// Wie weit das Raten ist: die Uhr, der Einzähler (null, sobald es läuft) und das Wort, das eben fertig wurde.
typedef Ratestand = ({ValueNotifier<double> rest, int? zaehlt, bool aus, Treffer? blitz});

/// Solange die Uhr läuft: Wer rät, sieht nur Uhr und Treffer, alle anderen sehen das Wort und ihre Vorschrift.
///
/// Jedes Gerät zählt selbst. Wer rät, meldet das Ende; die anderen springen erst ein, wenn das ausbleibt.
class Ratebuehne extends StatefulWidget {
  const Ratebuehne({super.key, required this.marke, required this.fach, required this.begriff, required this.treffer, required this.raet, required this.wer, this.vorschrift, required this.sekunden, this.gesperrt = false, this.leise = false, this.saal, required this.onWort, required this.onUm, required this.onRaus});
  final String marke;
  final Fach fach;

  /// Nummer des Worts, das jetzt oben liegt.
  final int? begriff;
  final List<Treffer> treffer;

  /// Rät dieses Gerät?
  final bool raet;

  /// Name der Person, die rät.
  final String wer;
  final String? vorschrift;
  final int sekunden;

  /// Wer nur zusieht, sieht das Wort, hat aber keine Knöpfe.
  final bool gesperrt;
  final void Function(int stelle, bool richtig) onWort;
  final VoidCallback onUm, onRaus;
  final bool leise;

  /// Für die große Bühne: Dort steht das Wort nie, sonst könnte man es ablesen.
  final Widget Function(BuildContext context, Ratestand stand)? saal;

  @override
  State<Ratebuehne> createState() => RatebuehneState();
}

class RatebuehneState extends State<Ratebuehne> {
  static const _takt = Duration(milliseconds: 200), _einspringen = Duration(milliseconds: 2600), _blitzdauer = Duration(milliseconds: 620);

  late final ValueNotifier<double> _rest = ValueNotifier(widget.sekunden.toDouble());
  Timer? _zaehler, _uhr, _um, _blitzt;
  int _bis = 3;
  bool _laeuft = false, _aus = false;

  /// Das letzte Wort, solange es groß aufleuchtet.
  Treffer? _blitz;

  @override
  void initState() {
    super.initState();
    _ton('ticken', laut: 0.8);
    _zaehler = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (_bis > 1) {
        _ton('ticken', laut: 0.8);
        Haptics.selection();
        return setState(() => _bis--);
      }
      t.cancel();
      _ton('klopfen', laut: 0.8);
      Haptics.medium();
      setState(() => _laeuft = true);
      _uhr = Timer.periodic(_takt, _tick);
    });
  }

  @override
  void didUpdateWidget(Ratebuehne oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.treffer.length <= oldWidget.treffer.length) return;
    final t = widget.treffer.last;
    _ton(t.richtig ? 'gesucht_richtig' : 'gesucht_weiter');
    t.richtig ? Haptics.heavy() : Haptics.light();
    _blitz = t;
    _blitzt?.cancel();
    _blitzt = Timer(_blitzdauer, () => setState(() => _blitz = null));
  }

  @override
  void dispose() {
    for (final t in [_zaehler, _uhr, _um, _blitzt]) {
      t?.cancel();
    }
    _rest.dispose();
    super.dispose();
  }

  /// Hängt eine Bühne an der Wand, kommen Ticken und Treffer von dort.
  void _ton(String was, {double laut = 1}) {
    if (!widget.leise) Klang.instanz.spiele(was, laut: laut);
  }

  void _tick(Timer t) {
    final vorher = _rest.value.ceil();
    _rest.value = math.max(0, _rest.value - _takt.inMilliseconds / 1000);
    final jetzt = _rest.value.ceil();
    if (_rest.value < 0.001) {
      t.cancel();
      setState(() => _aus = true);
      _ton('gesucht_aus');
      Haptics.heavy();
      _um = Timer(widget.raet ? const Duration(milliseconds: 900) : _einspringen, widget.onUm);
      return;
    }
    if (jetzt < vorher) Musikregie.instanz.spieldruck(jetzt > 30 ? 0.4 : 1 - 0.02 * jetzt);
    if (jetzt < vorher && jetzt <= 10) {
      _ton('ticken', laut: jetzt <= 3 ? 1 : 0.7);
      Haptics.selection();
    }
  }

  /// Solange das letzte Wort noch aufleuchtet, meint ein Tipp vermutlich dieses und nicht das neue.
  void _wort(bool richtig) {
    if (!_laeuft || _aus || widget.gesperrt || _blitz != null || widget.begriff == null || richtig && widget.raet) return;
    widget.onWort(widget.treffer.length, richtig);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || !_laeuft) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
      _wort(true);
    } else if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      _wort(false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.saal case final s?) return SpielMusik(ort: gesuchtAnDerStirn, child: s(context, (rest: _rest, zaehlt: _laeuft ? null : _bis, aus: _aus, blitz: _blitz)));
    final farbe = fachbild(widget.fach.id).farbe, breit = MRahmen.doppelseite(context);
    return SpielMusik(
      ort: gesuchtAnDerStirn,
      child: Focus(
        skipTraversal: true,
        autofocus: true,
        onKeyEvent: _taste,
        child: Scaffold(
          backgroundColor: Color.lerp(farbe, Colors.black, 0.35),
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: 1.1, colors: [Color.lerp(farbe, Colors.white, 0.1)!, Color.lerp(farbe, Colors.black, 0.45)!]))),
              ),
              Positioned.fill(
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Padding(padding: EdgeInsets.fromLTRB(breit ? 40 : 14, 12, breit ? 40 : 14, 14), child: _spalte(context, breit)),
                    ),
                  ),
                ),
              ),
              Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: widget.onRaus)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _spalte(BuildContext context, bool breit) {
    final l = L.of(context), klein = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 16.5, height: 1.15, fontWeight: FontWeight.w700, color: const Color(0xFFFFF1D2));
    final richtige = widget.treffer.where((t) => t.richtig).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: Row(
            children: [
              Rundenuhr(rest: _rest, ganz: widget.sekunden),
              const SizedBox(width: 14),
              const Icon(Icons.check_circle_rounded, color: Color(0xFF9FE08A), size: 28),
              const SizedBox(width: 6),
              Text('$richtige', key: const ValueKey('fahnd-richtige'), style: MRohSchrift.titel.copyWith(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(child: Text('${widget.fach.name}\n${artname(l, widget.fach.art)}', maxLines: 2, overflow: TextOverflow.ellipsis, style: klein)),
              // Darunter liegt der Knopf zum Gehen.
              const SizedBox(width: 48),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (!widget.raet && widget.vorschrift != null) Vorschriftzettel(widget.vorschrift!),
        Expanded(child: _mitte(context, l, breit)),
        if (widget.raet || _blitz != null || breit) Padding(padding: const EdgeInsets.only(top: 8), child: _spur(klein)),
        const SizedBox(height: 8),
        if (!widget.gesperrt) _knoepfe(l),
      ],
    );
  }

  Widget _mitte(BuildContext context, L l, bool breit) {
    if (!_laeuft) return Center(child: SizedBox(height: 220, child: Riesenwort('$_bis')));
    if (_aus) return Column(children: [Expanded(child: Semantics(liveRegion: true, child: Riesenwort(l.gesucht_zeitum))), Text(l.gesucht_treffer(widget.treffer.where((t) => t.richtig).length), style: MRohSchrift.ueberschrift.copyWith(fontSize: breit ? 36 : 26))]);
    if (_blitz case final t?) {
      return DecoratedBox(
        decoration: BoxDecoration(color: t.richtig ? const Color(0xFF2E7D3C) : const Color(0xFFB4641A), borderRadius: BorderRadius.circular(18)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(t.richtig ? Icons.check_circle_rounded : Icons.redo_rounded, size: breit ? 88 : 64, color: const Color(0xFFFFF8E8)),
            Flexible(child: SizedBox(height: 170, child: Padding(padding: const EdgeInsets.all(12), child: Semantics(liveRegion: true, child: Riesenwort(widget.fach.begriffe[t.nr]))))),
          ],
        ),
      );
    }
    if (widget.raet) {
      // Beim Vormachen und bei den Gesichtern gibt es nichts zu hören.
      final schau = widget.fach.art == Fachart.vormachen || widget.fach.art == Fachart.mienen;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: FittedBox(child: Icon(schau ? Icons.visibility_rounded : Icons.hearing_rounded, size: breit ? 240 : 170, color: const Color(0xFFFFE0A0)))),
          const SizedBox(height: 12),
          Text(schau ? l.fahnd_augen : l.fahnd_ohren, textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: breit ? 54 : 38, height: 1.05)),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: switch (widget.begriff) {
        final nr? => Semantics(liveRegion: true, child: Riesenwort(widget.fach.begriffe[nr], key: const ValueKey('fahnd-wort'))),
        null => const SizedBox.shrink(),
      },
    );
  }

  /// Was schon geschafft ist, das Neueste vorn.
  Widget _spur(TextStyle stil) => SizedBox(
    height: 38,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final t in widget.treffer.reversed)
          if (t.richtig)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: const Color(0xFF2E7D3C), borderRadius: BorderRadius.circular(19)),
              child: Text(widget.fach.begriffe[t.nr], style: stil),
            ),
      ],
    ),
  );

  Widget _knoepfe(L l) {
    void Function()? druck(bool richtig) => _laeuft && !_aus ? () => _wort(richtig) : null;
    if (widget.raet) return MKnopf(key: const ValueKey('fahnd-weiter'), text: l.gesucht_weiter, art: MKnopfArt.zweit, icon: Icons.redo_rounded, taste: '←', breit: true, gross: true, onPressed: druck(false));
    return Row(
      children: [
        Expanded(flex: 2, child: MKnopf(key: const ValueKey('fahnd-schwer'), text: l.fahnd_schwer, art: MKnopfArt.zweit, taste: '←', breit: true, gross: true, ganzeWorte: true, onPressed: druck(false))),
        const SizedBox(width: 10),
        Expanded(flex: 3, child: MKnopf(key: const ValueKey('fahnd-richtig'), text: l.gesucht_richtig, icon: Icons.check_rounded, taste: '→', breit: true, gross: true, ganzeWorte: true, onPressed: druck(true))),
      ],
    );
  }
}

/// Die heimliche Vorschrift auf einem Klebezettel.
class Vorschriftzettel extends StatelessWidget {
  const Vorschriftzettel(this.text, {super.key, this.gross = false});
  final String text;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), g = (breit ? 1.25 : 1.0) * (gross ? 1.35 : 1.0);
    return Transform.rotate(
      angle: -0.012,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(16 * g, 10 * g, 16 * g, 12 * g),
        decoration: const BoxDecoration(
          color: Color(0xFFFFE98A),
          boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.fahnd_vorschrift.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13 * g, letterSpacing: 1.4, color: const Color(0xFFB3261E))),
            Text(text, key: const ValueKey('fahnd-vorschrift'), style: MDruckSchrift.titel.copyWith(fontSize: 22 * g, height: 1.12)),
            if (gross) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.fahnd_vorschrift_text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, height: 1.25))),
          ],
        ),
      ),
    );
  }
}
