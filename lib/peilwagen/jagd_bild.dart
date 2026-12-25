import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'jagd.dart';
import 'karte.dart' show maleWagen;
import 'stadt.dart';

/// Jeder Wagen hat seine Farbe, und dazu eine Nummer für alle, die Farben schlecht unterscheiden.
const wagenfarben = [Color(0xFFF2B04E), Color(0xFF7CC4F2), Color(0xFF9BD67F), Color(0xFFF09AC0)];
const _fuchsrot = Color(0xFFF0793A), _dachgold = Color(0xFFFFD66B);

/// Der Fuchs auf dem Plan, in Feldern der Stadt.
void maleFuchs(Canvas c, Offset o, {double gross = 1}) {
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(gross)
    ..drawCircle(Offset.zero, 5, Paint()..shader = const RadialGradient(colors: [Color(0x88FF9A4A), Color(0x00FF9A4A)]).createShader(Rect.fromCircle(center: Offset.zero, radius: 5)));
  final kopf = Path()..addPolygon(const [Offset(0, 2.4), Offset(-2.1, 0.2), Offset(-2.3, -2.5), Offset(-0.9, -1.2), Offset(0.9, -1.2), Offset(2.3, -2.5), Offset(2.1, 0.2)], true);
  c
    ..drawPath(
      kopf,
      Paint()
        ..color = const Color(0xFF20110A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawPath(kopf, Paint()..color = _fuchsrot)
    ..drawPath(Path()..addPolygon(const [Offset(0, 2.4), Offset(-1.75, 0.55), Offset(-0.5, 0.5), Offset(0, 1.3)], true), Paint()..color = const Color(0xFFFFF0DC))
    ..drawPath(Path()..addPolygon(const [Offset(0, 2.4), Offset(1.75, 0.55), Offset(0.5, 0.5), Offset(0, 1.3)], true), Paint()..color = const Color(0xFFFFF0DC))
    ..drawCircle(const Offset(-0.85, -0.1), 0.27, Paint()..color = const Color(0xFF20110A))
    ..drawCircle(const Offset(0.85, -0.1), 0.27, Paint()..color = const Color(0xFF20110A))
    ..drawCircle(const Offset(0, 2.2), 0.34, Paint()..color = const Color(0xFF20110A))
    ..restore();
}

/// Ein Mast auf einem hohen Dach.
void _dach(Canvas c, Offset o) {
  final strich = Paint()
    ..color = _dachgold
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.42
    ..strokeCap = StrokeCap.round;
  c
    ..drawCircle(o, 4.6, Paint()..shader = const RadialGradient(colors: [Color(0x99FFCF5A), Color(0x00FFCF5A)]).createShader(Rect.fromCircle(center: o, radius: 4.6)))
    ..drawLine(o + const Offset(-1.3, 1.6), o + const Offset(0, -2.2), strich)
    ..drawLine(o + const Offset(1.3, 1.6), o + const Offset(0, -2.2), strich)
    ..drawLine(o + const Offset(-0.75, 0), o + const Offset(0.75, 0), strich);
  for (final r in const [1.2, 2.2]) {
    c
      ..drawArc(Rect.fromCircle(center: o + const Offset(0, -2.2), radius: r), -0.7, 1.4, false, strich)
      ..drawArc(Rect.fromCircle(center: o + const Offset(0, -2.2), radius: r), math.pi - 0.7, 1.4, false, strich);
  }
}

void _nummer(Canvas c, Offset o, int nr) {
  c
    ..drawCircle(o, 1.55, Paint()..color = const Color(0xFF14100A))
    ..drawCircle(o, 1.3, Paint()..color = wagenfarben[nr]);
  final t = TextPainter(text: TextSpan(text: '${nr + 1}', style: const TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 2.3, height: 1, fontWeight: FontWeight.w700, color: Color(0xFF14100A))), textDirection: TextDirection.ltr)..layout();
  t.paint(c, o - Offset(t.width / 2, t.height / 2));
}

void _gerade(Canvas c, Offset p, double w, Color farbe, double stark) {
  final r = Offset(math.sin(w * math.pi / 180), -math.cos(w * math.pi / 180)) * 160;
  c
    ..drawLine(
      p - r,
      p + r,
      Paint()
        ..color = farbe.withValues(alpha: 0.16 * stark)
        ..strokeWidth = 1.8,
    )
    ..drawLine(
      p - r,
      p + r,
      Paint()
        ..color = farbe.withValues(alpha: 0.92 * stark)
        ..strokeWidth = 0.42,
    );
}

/// Wo etwas auf dem Weg [weg] nach dem Anteil [t] ist, und wohin es schaut.
(Offset, double) aufWeg(Stadt stadt, List<String> weg, double t) {
  final o = [for (final e in weg) stadt.ecken[e]!.ort];
  if (o.length < 2) return (o.last, 0);
  var s = Curves.easeInOut.transform(t.clamp(0.0, 1.0)) * stadt.laenge(weg);
  for (var i = 1; i < o.length; i++) {
    final d = o[i] - o[i - 1];
    if (s <= d.distance || i == o.length - 1) return (o[i - 1] + d * (s / d.distance).clamp(0.0, 1.0), d.direction);
    s -= d.distance;
  }
  return (o.last, 0);
}

/// Was in einer laufenden Jagd auf dem Plan liegt. [fahrt] läuft von 0 bis 1, während alle fahren.
void maleJagd(Canvas c, Jagd j, {required double fahrt, required bool alsFuchs, Set<String> hell = const {}, int? dran, List<double> rahmen = const []}) {
  final vorher = j.spur.lastOrNull, faehrt = fahrt < 1 && vorher != null;
  for (final e in hell) {
    final o = j.ort(e);
    c
      ..drawCircle(o, 2.7, Paint()..color = const Color(0x40FFF3D6))
      ..drawCircle(
        o,
        2.7,
        Paint()
          ..color = const Color(0xCCFFF3D6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.36,
      );
  }
  for (final d in alsFuchs ? j.daecher : j.sichtbareDaecher) {
    _dach(c, j.ort(d));
  }
  if (!alsFuchs) {
    // Die Striche von eben verblassen, die von jetzt sind deutlich.
    if (vorher != null) {
      for (final (i, s) in vorher.striche.indexed) {
        if (s != null) _gerade(c, j.ort(vorher.wagen[i]), s, wagenfarben[i], faehrt ? 0.8 : 0.26);
      }
    }
    if (!faehrt) {
      for (final (i, s) in j.striche.indexed) {
        if (s != null) _gerade(c, j.ort(j.wagen[i]), s, wagenfarben[i], 1);
      }
      for (final (i, z) in j.ziele.indexed) {
        if (z == null || z == j.wagen[i] || i == dran) continue;
        final w = [for (final e in j.weg(j.wagen[i], z)) j.ort(e)];
        c
          ..drawPath(
            Path()..addPolygon(w, false),
            Paint()
              ..color = wagenfarben[i].withValues(alpha: 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8
              ..strokeJoin = StrokeJoin.round,
          )
          ..drawCircle(w.last, 1.3, Paint()..color = wagenfarben[i]);
      }
    }
  }
  for (var i = 0; i < j.wagen.length; i++) {
    final (o, blick) = faehrt ? aufWeg(j.stadt, j.weg(vorher.wagen[i], j.wagen[i]), fahrt) : (j.ort(j.wagen[i]), 0.0);
    if (i == dran) {
      c.drawCircle(
        o,
        4,
        Paint()
          ..color = wagenfarben[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5,
      );
    }
    maleWagen(c, o, blick, i < rahmen.length ? rahmen[i] : 45, rahmen: wagenfarben[i]);
    _nummer(c, o + const Offset(2.7, -2.4), i);
  }
  if (alsFuchs) {
    if (j.band case final b? when !faehrt) maleFuchs(c, j.ort(b), gross: 0.55);
    maleFuchs(c, faehrt ? aufWeg(j.stadt, j.weg(vorher.fuchs, j.fuchs), fahrt).$1 : j.ort(j.fuchs));
  }
}

/// Der Film danach: [t] zählt die Runden, der Fuchs ist jetzt zu sehen.
void maleFilm(Canvas c, Jagd j, double t) {
  final i = t.floor().clamp(0, j.spur.length - 1), jetzt = j.spur[i], dann = i + 1 < j.spur.length ? j.spur[i + 1] : jetzt;
  // In der ersten Hälfte peilen sie, in der zweiten fahren alle.
  final rest = t - i, fahrt = ((rest - 0.45) / 0.55).clamp(0.0, 1.0);
  final spur = [for (var k = 0; k < i; k++) ...j.weg(j.spur[k].fuchs, j.spur[k + 1].fuchs)];
  final pfad = [for (final e in spur) j.ort(e)], fuchs = aufWeg(j.stadt, j.weg(jetzt.fuchs, dann.fuchs), fahrt).$1;
  pfad.add(j.ort(jetzt.fuchs));
  if (fahrt > 0) pfad.add(fuchs);
  // Die Wagen ziehen eine dünne Spur in ihrer Farbe.
  for (var n = 0; n < jetzt.wagen.length; n++) {
    final weg = [for (var k = 0; k < i; k++) ...j.weg(j.spur[k].wagen[n], j.spur[k + 1].wagen[n])];
    final punkte = [for (final e in weg) j.ort(e), j.ort(jetzt.wagen[n]), if (fahrt > 0) aufWeg(j.stadt, j.weg(jetzt.wagen[n], dann.wagen[n]), fahrt).$1];
    c.drawPath(
      Path()..addPolygon([for (final p in punkte) p + Offset(0.45 * (n - 1), 0.45 * (n - 1))], false),
      Paint()
        ..color = wagenfarben[n].withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.45
        ..strokeJoin = StrokeJoin.round,
    );
  }
  if (pfad.length > 1) {
    c.drawPath(
      Path()..addPolygon(pfad, false),
      Paint()
        ..color = _fuchsrot.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }
  for (var k = 0; k <= i; k++) {
    c.drawCircle(j.ort(j.spur[k].fuchs), 1.1, Paint()..color = _fuchsrot);
  }
  if (rest < 0.7) {
    for (final (n, s) in jetzt.striche.indexed) {
      if (s != null) _gerade(c, j.ort(jetzt.wagen[n]), s, wagenfarben[n], (1 - rest / 0.7) * 0.9 + 0.1);
    }
  }
  if (jetzt.kniff == Kniff.doppel && i > 0) maleFuchs(c, j.ort(j.spur[i - 1].fuchs), gross: 0.55);
  if (rest < 0.45) {
    // So weit hat man ihn gehört.
    final weit = jetzt.kniff == Kniff.fluestern ? Jagd.fluesterweite : 60.0;
    c.drawCircle(
      j.ort(jetzt.fuchs),
      weit * rest / 0.45,
      Paint()
        ..color = const Color(0xFFFFD98C).withValues(alpha: 0.5 * (1 - rest / 0.45))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
  }
  for (var n = 0; n < jetzt.wagen.length; n++) {
    final (o, blick) = aufWeg(j.stadt, j.weg(jetzt.wagen[n], dann.wagen[n]), fahrt);
    maleWagen(c, o, blick, jetzt.striche[n] ?? 45, rahmen: wagenfarben[n]);
    _nummer(c, o + const Offset(2.7, -2.4), n);
  }
  maleFuchs(c, fuchs, gross: 1.15);
}

/// Was der Fuchs schon gesagt hat, Stück für Stück.
class Botschaft extends StatelessWidget {
  const Botschaft({super.key, required this.stuecke, required this.gesendet, required this.titel, required this.gross, this.alles = false, this.zeilen});
  final List<String> stuecke;
  final int gesendet;
  final String titel;
  final bool gross;

  /// So viele Zeilen höchstens.
  final int? zeilen;

  /// Auch das, was noch fehlt, aber blass: für den Fuchs selbst.
  final bool alles;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), noch = stuecke.length - gesendet;
    return Semantics(
      label: '$titel: ${stuecke.take(gesendet).join(' ')}. ${l.jagd_noch(noch)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 0; i < stuecke.length; i++)
                Expanded(
                  child: Container(
                    height: gross ? 9 : 6,
                    margin: EdgeInsets.only(right: i == stuecke.length - 1 ? 0 : 3),
                    decoration: BoxDecoration(color: i < gesendet ? (noch <= 2 ? f.signal : f.akzent) : f.linie, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
            ],
          ),
          SizedBox(height: gross ? 7 : 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: stuecke.take(gesendet).join(' ')),
                if (alles) TextSpan(text: ' ${stuecke.skip(gesendet).join(' ')}', style: TextStyle(color: f.papierLeise.withValues(alpha: 0.7))) else if (noch > 0) const TextSpan(text: ' …'),
              ],
            ),
            maxLines: zeilen ?? (gross ? 3 : 2),
            overflow: TextOverflow.ellipsis,
            style: s.text.copyWith(fontSize: gross ? 20 : 15.5, height: 1.25),
          ),
        ],
      ),
    );
  }
}
