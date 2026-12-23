import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../l10n/sprache.dart';
import '../detektei/akte_bausteine.dart' show AkteTatortfoto;
import '../detektei/akten.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'sitzung.dart';

/// Beilage der linken Spalte am breiten Bildschirm: das Tatortfoto der Akte und
/// ein Notizzettel mit dem Verlauf der Nacht. Erledigte Stationen sind
/// durchgestrichen, die aktuelle ist rot eingekreist.
///
/// Zeigt nur, was am Tisch ohnehin alle wissen: nie Funde, Rollen oder den Täter.
class FallBeilage extends StatefulWidget {
  const FallBeilage({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<FallBeilage> createState() => _FallBeilageState();
}

class _FallBeilageState extends State<FallBeilage> {
  /// Schon gelesene Akten je Sprache: Beim Wechsel des Abschnitts steht das Foto sofort da.
  static final Map<(String, String), AkteInfo> _gelesen = {};

  late final Future<AkteInfo?> _akte = AktenKatalog.laden().then<AkteInfo?>((akten) {
    for (final a in akten) {
      _gelesen[(sprache.value, a.id)] = a;
    }
    return _gelesen[(sprache.value, widget.sitzung.daten.fall)];
  }).catchError((Object _) => null);

  /// Was Rand, Schrift und Abstand des Fotos zusätzlich zum Bild an Höhe brauchen.
  static const _fotoRest = 74.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final zeilen = MediaQuery.textScalerOf(context).scale(22) * 1.25 + 2;
          final verlauf = 7 * zeilen + 56;
          // Bei wenig Höhe wird erst das Foto kleiner, dann fällt es weg.
          final bild = min((box.maxWidth - MMass.s12 - MMass.s24 - 16) / 1.6, box.maxHeight - verlauf - _fotoRest);
          return ListenableBuilder(
            listenable: widget.sitzung,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bild >= 84)
                  FutureBuilder<AkteInfo?>(
                    future: _akte,
                    initialData: _gelesen[(sprache.value, widget.sitzung.daten.fall)],
                    builder: (context, snap) => switch (snap.data) {
                      null => const SizedBox.shrink(),
                      final akte => Padding(
                          padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s12, MMass.s24, MMass.s8 + MMass.s16),
                          child: AkteTatortfoto(
                            akte: akte,
                            seitenverhaeltnis: (box.maxWidth - MMass.s12 - MMass.s24 - 16) / bild,
                            neigung: -0.022,
                            klammer: true,
                            beschriftung: akte.titel,
                          ),
                        ),
                    },
                  ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(width: box.maxWidth, child: _Verlauf(phase: widget.sitzung.phase, runde: widget.sitzung.runde)),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _Verlauf extends StatelessWidget {
  const _Verlauf({required this.phase, required this.runde});

  final PartyPhase phase;
  final int runde;

  /// Platz der aktuellen Station in der Liste.
  int get _jetzt => switch (phase) {
        PartyPhase.titel || PartyPhase.einrichtung || PartyPhase.rollen => 0,
        PartyPhase.intro => 1,
        PartyPhase.gespraeche || PartyPhase.entscheidungen || PartyPhase.gruppenwahl || PartyPhase.bonus || PartyPhase.resuemee => 1 + runde.clamp(1, 3),
        PartyPhase.anklage || PartyPhase.finale => 5,
        PartyPhase.aufloesung => 6,
        // Alles durchgestrichen.
        PartyPhase.ende => 7,
      };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final stationen = [l.verlauf_rollen, l.verlauf_auftakt, for (var r = 1; r <= 3; r++) l.verlauf_runde(r), l.verlauf_anklage, l.verlauf_aufloesung];
    final jetzt = _jetzt;
    return ExcludeFocus(
      child: MBlatt(
        art: PapierArt.notiz,
        linien: false,
        neigung: 0.012,
        samen: 211,
        padding: const EdgeInsets.fromLTRB(40, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.verlauf_titel, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.stempelRot, letterSpacing: 1)),
            const SizedBox(height: MMass.s4),
            for (final (i, name) in stationen.indexed)
              CustomPaint(
                painter: _StationMaler(erledigt: i < jetzt, aktuell: i == jetzt, samen: i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
                  child: Text(
                    name,
                    style: MPapierSchrift.hand.copyWith(
                      fontSize: 22,
                      height: 1.25,
                      color: i > jetzt ? MRoh.tinteLeise.withValues(alpha: 0.75) : (i == jetzt ? MRoh.tinte : MRoh.tinteBlau),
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

/// Durchgestrichen (erledigt) oder mit rotem Stift eingekreist (aktuell).
class _StationMaler extends CustomPainter {
  const _StationMaler({required this.erledigt, required this.aktuell, required this.samen});

  final bool erledigt;
  final bool aktuell;
  final int samen;

  @override
  void paint(Canvas canvas, Size size) {
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (erledigt) {
      final y = size.height * 0.55, d = samen.isEven ? 1.6 : -1.4;
      canvas.drawPath(
        Path()
          ..moveTo(8, y + d)
          ..quadraticBezierTo(size.width * 0.5, y - d * 1.6, size.width - 8, y - d),
        stift
          ..strokeWidth = 1.6
          ..color = MRoh.tinteBlau.withValues(alpha: 0.7),
      );
    } else if (aktuell) {
      final r = Rect.fromLTRB(1, 0, size.width - 1, size.height);
      canvas.drawPath(
        Path()
          ..moveTo(r.left + r.width * 0.2, r.top + 2)
          ..cubicTo(r.right * 0.7, r.top - 5, r.right + 6, r.top + 4, r.right, r.center.dy)
          ..cubicTo(r.right - 4, r.bottom + 5, r.left + 10, r.bottom + 6, r.left, r.center.dy + 2)
          ..cubicTo(r.left - 3, r.top + 6, r.left + r.width * 0.2, r.top - 3, r.left + r.width * 0.42, r.top),
        stift
          ..strokeWidth = 2
          ..color = MRoh.stempelRot,
      );
    }
  }

  @override
  bool shouldRepaint(_StationMaler alt) => alt.erledigt != erledigt || alt.aktuell != aktuell;
}
