import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'aufnahmen.dart';
import 'kapitelstimme.dart';

/// Die Stimme der eigenen Figur zum Aussuchen: Sie stellt sich vor ([vorstellen]) und hat ein Bild ([Stimmwelle]).
/// Gewählt wird im Profil (`MetaStore.eigeneStimme`), gesprochen wird in [Kapitelstimme].
abstract final class Eigenstimme {
  /// Was es gibt. `stumm` heißt: Man liest seine Sätze selbst.
  static const alle = ['hell', 'dunkel', 'stumm'];

  static Kapitelstimme? _probe;
  static int _lauf = 0;

  /// Lässt [stimme] den Probesatz sagen. Was eben noch zur Probe sprach, hört auf.
  static Future<void> vorstellen(String stimme, String satz) async {
    final lauf = ++_lauf;
    _probe?.dispose();
    _probe = null;
    if (stimme == 'stumm') return;
    final pfad = Kapitelstimme.eigeneDatei('probe', stimme: stimme)!;
    // Aufs Handy kommt sie erst jetzt.
    if (!(Aufnahmen.instanz.da?.call(pfad) ?? true)) await Aufnahmen.instanz.kommt?.call(pfad);
    final probe = await Kapitelstimme.eigenes('probe', stimme: stimme);
    if (lauf != _lauf) return probe.dispose();
    _probe = probe;
    await probe.sprich('ich', satz);
  }
}

/// Was die eigene Figur dazwischenruft: beim Nachhaken, beim Vorlegen, nach einem Schreck. Die Sätze stehen in den
/// ARB-Dateien (`rufe_…`), durch `|` getrennt, die Aufnahmen in `ich_<stimme>/rufe.band`. [Kapitelstimme.laden] legt sie
/// jedem Kapitel bei.
abstract final class Eigenrufe {
  static final _stapel = <String, List<String>>{};
  static final _zuletzt = <String, String>{};
  static final _wuerfel = math.Random();

  /// Der nächste Ruf. Jeder kommt einmal dran, bevor sich einer wiederholt, und nie zweimal nacheinander derselbe.
  static String zieh(String alle) {
    final rest = _stapel[alle] ??= [];
    if (rest.isEmpty) {
      rest.addAll(alle.split('|')..shuffle(_wuerfel));
      if (rest.length > 1 && rest.last == _zuletzt[alle]) rest.insert(0, rest.removeLast());
    }
    return _zuletzt[alle] = rest.removeLast();
  }

  static Kapitelstimme? _band;

  /// Sagt einen Ruf, wo sonst niemand spricht. Ohne eigene Stimme bleibt es still.
  static Future<void> sag(String alle) async {
    if (Aufnahmen.instanz.eigene == null) return;
    final band = await Kapitelstimme.eigenes('rufe');
    _band?.dispose();
    _band = band;
    await band.sprich('ich', zieh(alle));
  }
}

/// So sieht eine Stimme aus: hell in engen Wellen, dunkel in weiten, stumm als Strich.
class Stimmwelle extends StatelessWidget {
  const Stimmwelle(this.stimme, {super.key, required this.farbe});
  final String stimme;
  final Color farbe;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Welle(stimme, farbe));
}

class _Welle extends CustomPainter {
  _Welle(this.stimme, this.farbe);
  final String stimme;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final wellen = switch (stimme) { 'hell' => 9.0, 'dunkel' => 4.0, _ => 0.0 }, mitte = size.height / 2, rand = size.width * 0.14;
    final p = Path()..moveTo(rand, mitte);
    for (var x = rand; x <= size.width - rand; x++) {
      final t = (x - rand) / (size.width - 2 * rand);
      // Ein Wort schwillt an und ab, mit einer kleinen Silbe hinterher.
      final huelle = math.sin(math.pi * t) * (0.62 + 0.38 * math.cos(2 * math.pi * (t * 2 - 0.2)));
      p.lineTo(x, mitte - math.sin(2 * math.pi * wellen * t) * huelle * size.height * 0.34);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = farbe
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Welle alt) => alt.stimme != stimme || alt.farbe != farbe;
}
