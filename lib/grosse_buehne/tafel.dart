import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'leinwand.dart';

/// Eine Zeile auf der großen Tafel; [dazu] kam gerade dazu.
typedef Tafelzeile = ({Platz platz, Color farbe, int punkte, int dazu, String? zusatz});

/// Der Punktestand für alle: Erst steht da, wie es vorher war. Dann wachsen die Balken, und wer jemanden überholt,
/// rutscht an ihm vorbei nach oben.
class Rangtafel extends StatefulWidget {
  const Rangtafel(this.zeilen, {super.key, required this.hoechstens, this.warte = const Duration(milliseconds: 700)});

  /// Wie es jetzt steht, die Besten zuerst.
  final List<Tafelzeile> zeilen;
  final int hoechstens;
  final Duration warte;

  @override
  State<Rangtafel> createState() => _RangtafelState();
}

class _RangtafelState extends State<Rangtafel> with SingleTickerProviderStateMixin {
  late final _zeit = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600) + widget.warte);
  late final List<int> _vorher = () {
    final z = widget.zeilen, reihe = [for (var i = 0; i < z.length; i++) i]..sort((a, b) => switch ((z[b].punkte - z[b].dazu) - (z[a].punkte - z[a].dazu)) { 0 => a - b, final d => d });
    return [for (var i = 0; i < z.length; i++) reihe.indexOf(i)];
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_zeit.isAnimating || _zeit.isCompleted) return;
    MediaQuery.disableAnimationsOf(context) ? _zeit.value = 1 : _zeit.forward();
  }

  @override
  void dispose() {
    _zeit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = Saalschrift.von(context), ms = _zeit.duration!.inMilliseconds, an = widget.warte.inMilliseconds / ms;
    final waechst = CurvedAnimation(parent: _zeit, curve: Interval(an, an + 1200 / ms, curve: Curves.easeInOutCubic)), rutscht = CurvedAnimation(parent: _zeit, curve: Interval(an + 1400 / ms, 1, curve: Curves.easeInOutBack));
    return LayoutBuilder(
      builder: (context, box) {
        final n = widget.zeilen.length, h = math.min(104.0, box.maxHeight / math.max(1, n)), kopf = h * 0.78, b = box.maxWidth, oben = math.max(0.0, (box.maxHeight - n * h) / 2);
        // Name links, Balken in der Mitte, Punkte rechts.
        final von = 74 + kopf + 18 + math.min(300.0, b * 0.24), bis = b - 190;
        return AnimatedBuilder(
          animation: _zeit,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, z) in widget.zeilen.indexed.toList().reversed)
                Positioned(
                  left: 0,
                  right: 0,
                  top: oben + h * (_vorher[i] + (i - _vorher[i]) * rutscht.value),
                  height: h,
                  child: Semantics(
                    label: '${i + 1}. ${z.platz.name}. ${l.kab_turnier_punkte(z.punkte)}, +${z.dazu}',
                    excludeSemantics: true,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(color: (i == 0 && rutscht.value > 0.6 ? f.flaecheHoch : f.flaeche).withValues(alpha: 0.88), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: i == 0 && rutscht.value > 0.6 ? f.akzent : f.linie, width: 2)),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Positioned(left: 0, width: 74, child: Text('${(rutscht.value > 0.5 ? i : _vorher[i]) + 1}', textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: h * 0.5, color: f.papierLeise))),
                          Positioned(left: 74, child: Kopf(z.platz, z.farbe, groesse: kopf, name: false)),
                          Positioned(
                            left: 74 + kopf + 18,
                            width: von - 74 - kopf - 30,
                            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(z.platz.name, maxLines: 1, style: s.ueber.copyWith(fontSize: math.min(38, h * 0.42)))),
                          ),
                          Positioned(
                            left: von,
                            width: math.max(6, (bis - von) * ((z.punkte - z.dazu) + z.dazu * waechst.value) / math.max(1, widget.hoechstens)),
                            height: h * 0.34,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(h),
                                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(z.farbe, Colors.white, 0.35)!, z.farbe, Color.lerp(z.farbe, Colors.black, 0.35)!]),
                                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 3))],
                              ),
                            ),
                          ),
                          if (z.zusatz case final x?) Positioned(right: 196, child: Text(x, style: s.text.copyWith(fontSize: 25))),
                          Positioned(right: 96, child: Opacity(opacity: waechst.value.clamp(0, 1), child: Text('+${z.dazu}', style: s.fett.copyWith(color: f.akzentHell)))),
                          Positioned(right: 18, width: 74, child: Text('${(z.punkte - z.dazu * (1 - waechst.value)).round()}', textAlign: TextAlign.end, style: s.titel.copyWith(fontSize: h * 0.52))),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Ergebnisse, die nacheinander aufgedeckt werden, von hinten nach vorn: Wer am besten war, kommt zuletzt.
class Aufdeckung extends StatelessWidget {
  const Aufdeckung(this.zeilen, {super.key, this.warte = Duration.zero});

  /// Die Besten zuerst; [vorn] bekommt den goldenen Rand.
  final List<({Platz platz, Color farbe, String wert, int dazu, bool vorn})> zeilen;
  final Duration warte;

  static const _je = 520;

  /// So lange dauert es, bis alle zu sehen sind.
  static Duration dauer(int leute) => Duration(milliseconds: _je * leute + 300);

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = Saalschrift.von(context), ruhig = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final n = zeilen.length, h = math.min(92.0, box.maxHeight / math.max(1, n));
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, z) in zeilen.indexed)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: ruhig ? 1 : 0, end: 1),
                duration: warte + Duration(milliseconds: _je * (n - i) + 380),
                curve: Interval((warte.inMilliseconds + _je * (n - i)) / (warte.inMilliseconds + _je * (n - i) + 380), 1, curve: Curves.easeOutBack),
                builder: (_, t, kind) => Opacity(opacity: t.clamp(0, 1), child: Transform.translate(offset: Offset(70 * (1 - t), 0), child: kind)),
                child: Container(
                  height: h - 8,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.fromLTRB(10, 0, 22, 0),
                  decoration: BoxDecoration(color: z.vorn ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: z.vorn ? f.akzent : f.linie, width: z.vorn ? 3 : 1.5)),
                  child: Row(
                    children: [
                      Kopf(z.platz, z.farbe, groesse: h * 0.74, name: false),
                      const SizedBox(width: 18),
                      Expanded(child: Text(z.platz.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.fett.copyWith(fontSize: math.min(32, h * 0.38)))),
                      Text(z.wert, style: s.text.copyWith(fontSize: math.min(30, h * 0.36))),
                      SizedBox(width: 84, child: Text('+${z.dazu}', textAlign: TextAlign.end, style: s.titel.copyWith(fontSize: h * 0.46, color: z.dazu > 0 ? f.akzent : f.papierLeise))),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
