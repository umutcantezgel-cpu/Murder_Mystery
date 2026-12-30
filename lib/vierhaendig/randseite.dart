import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'vorrat.dart';

/// Eine Seite aus dem Dienstbuch: oben ein paar getippte Zeilen, die niemand mehr entziffern muss, darunter und daneben,
/// was sich zwei Leute an den Rand geschrieben haben.
class Randblatt extends StatelessWidget {
  const Randblatt({super.key, required this.stelle, required this.titel, required this.gestanden, this.antwort, this.gross = false, this.schreibt = false});
  final Handstelle stelle;
  final String titel;

  /// Ob Marlies schon alles gesagt hat: Dann hat sie auch auf den ältesten Seiten geantwortet.
  final bool gestanden;

  /// Was darunter steht, wenn schon geantwortet ist.
  final int? antwort;
  final bool gross;

  /// Die Zeilen kommen nacheinander, so wie man sie liest.
  final bool schreibt;

  static const bleistift = Color(0xFF55504A), himmelblau = Color(0xFF1F6FAE);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), hand = MDruckSchrift.hand.copyWith(fontSize: gross ? 27 : 22, height: 1.16);
    final eigene = switch (antwort) { final int a when a < stelle.antworten.length => stelle.antworten[a], _ => null };
    final rand = stelle.rand(gestanden: gestanden);
    final zeilen = <(Randhand?, String)>[for (final z in rand) (z.hand, z.text), if (eigene != null) ...[(null, eigene.text), (Randhand.marlies, eigene.dann)]];
    // Mit dem Lineal gezogen, aber nicht von einer Maschine geschrieben.
    final wackel = math.Random(stelle.kapitel.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0xFFFFFF));
    return CustomPaint(
      painter: _Papier(wackel.nextInt(1 << 20), gross),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gross ? 62 : 46, gross ? 26 : 18, gross ? 30 : 18, gross ? 30 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titel, style: MDruckSchrift.maschine.copyWith(fontSize: gross ? 21 : 17, height: 1.2, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ExcludeSemantics(child: SizedBox(height: gross ? 58 : 42, child: CustomPaint(painter: _Getippt(wackel.nextInt(1 << 20))))),
            SizedBox(height: gross ? 18 : 12),
            for (final (i, (wer, text)) in zeilen.indexed)
              _Kommt(
                nach: schreibt ? i : 0,
                sofort: !schreibt || i < rand.length && antwort != null,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(wer == Randhand.lenz ? 0 : (gross ? 44 : 22), 0, wer == Randhand.lenz ? (gross ? 44 : 22) : 0, gross ? 14 : 10),
                  child: Align(
                    alignment: wer == Randhand.lenz ? Alignment.centerLeft : Alignment.centerRight,
                    child: Transform.rotate(
                      angle: (wackel.nextDouble() - 0.5) * 0.022,
                      child: Semantics(
                        label: switch (wer) { Randhand.lenz => 'Lenz', Randhand.marlies => 'Marlies', null => l.haende_deine },
                        child: Text(
                          text,
                          style: hand.copyWith(
                            color: switch (wer) { Randhand.lenz => bleistift, Randhand.marlies => himmelblau, null => MDruck.tinte },
                            fontWeight: wer == Randhand.lenz ? FontWeight.w500 : FontWeight.w600,
                            fontStyle: wer == Randhand.lenz && !MKlareSchrift.an ? FontStyle.italic : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Eine Zeile taucht auf, wenn sie an der Reihe ist.
class _Kommt extends StatelessWidget {
  const _Kommt({required this.nach, required this.sofort, required this.child});
  final int nach;
  final bool sofort;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (sofort || MBewegung.ruhig(context)) return child;
    final dauer = 900 * (nach + 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: dauer),
      curve: Interval(nach / (nach + 1), 1, curve: Curves.easeOut),
      builder: (context, t, kind) => Opacity(opacity: t, child: kind),
      child: child,
    );
  }
}

/// Dienstbuchpapier: Linien, ein roter Rand, zwei Löcher und eine Ecke, die oft umgeblättert wurde.
class _Papier extends CustomPainter {
  _Papier(this.saat, this.gross);
  final int saat;
  final bool gross;

  @override
  void paint(Canvas c, Size s) {
    final ecke = gross ? 26.0 : 18.0, rand = gross ? 46.0 : 33.0;
    final blatt = Path()..addPolygon([Offset.zero, Offset(s.width, 0), Offset(s.width, s.height - ecke), Offset(s.width - ecke, s.height), Offset(0, s.height)], true);
    c.drawPath(blatt.shift(const Offset(2, 5)), Paint()..color = const Color(0x55000000));
    c.drawPath(blatt, Paint()..color = MDruck.blatt);
    c.save();
    c.clipPath(blatt);
    final linie = Paint()
      ..color = MDruck.linieBlau
      ..strokeWidth = 1;
    for (var y = gross ? 118.0 : 88.0; y < s.height; y += gross ? 31 : 25.5) {
      c.drawLine(Offset(0, y), Offset(s.width, y), linie);
    }
    c.drawLine(Offset(rand, 0), Offset(rand, s.height), Paint()
      ..color = MDruck.linieRot
      ..strokeWidth = 1.4);
    final z = math.Random(saat);
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(z.nextDouble() * s.width, z.nextDouble() * s.height), 1 + z.nextDouble() * 1.6, Paint()..color = const Color(0x22704A20));
    }
    c.restore();
    c.drawPath(
      Path()..addPolygon([Offset(s.width, s.height - ecke), Offset(s.width - ecke, s.height), Offset(s.width - ecke * 0.86, s.height - ecke * 0.92)], true),
      Paint()..color = MDruck.blattSchatten,
    );
    for (final y in [s.height * 0.22, s.height * 0.78]) {
      c.drawCircle(Offset(rand * 0.42, y), gross ? 6.5 : 5, Paint()..color = const Color(0xFF2B2219));
    }
  }

  @override
  bool shouldRepaint(_Papier alt) => alt.saat != saat || alt.gross != gross;
}

/// Getippte Zeilen, zu blass zum Lesen.
class _Getippt extends CustomPainter {
  _Getippt(this.saat);
  final int saat;

  @override
  void paint(Canvas c, Size s) {
    final z = math.Random(saat), p = Paint()
      ..color = const Color(0x552A211B)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s.height / 13;
    for (var zeile = 0; zeile < 3; zeile++) {
      final y = s.height * (zeile + 0.5) / 3, ende = s.width * (zeile == 2 ? 0.4 + z.nextDouble() * 0.3 : 0.92 + z.nextDouble() * 0.08);
      var x = 2.0;
      while (x < ende) {
        final wort = math.min(ende - x, 12 + z.nextDouble() * 46);
        if (wort < 6) break;
        c.drawLine(Offset(x, y), Offset(x + wort, y), p);
        x += wort + 9;
      }
    }
  }

  @override
  bool shouldRepaint(_Getippt alt) => alt.saat != saat;
}
