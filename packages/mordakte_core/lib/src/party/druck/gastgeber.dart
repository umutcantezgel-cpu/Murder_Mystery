import 'package:pdf/widgets.dart' as pw;

import 'satz.dart';
import 'satz_stil.dart';

/// Ein Abschnitt des Gastgeberzettels: Überschrift und Ideen mit Namen.
typedef GastgeberTeil = ({String titel, List<({String name, String text})> punkte});

/// Der Gastgeberzettel als Datei (`ideen-fuer-den-abend.pdf`): Ideen für Essen, Deko, Kleidung und
/// Klang, darunter der Zeitplan mit Kästchen zum Abhaken. Alle Texte kommen fertig herein.
Future<DruckDatei> gastgeberDatei(
  DruckStil stil, {
  required String fallTitel,
  required String titel,
  required String einleitung,
  required List<GastgeberTeil> teile,
  required String planTitel,
  required List<({String wann, List<String> schritte})> plan,
}) async {
  final doc = stil.neuesDokument('$fallTitel · $titel');
  doc.addPage(pw.MultiPage(
    pageFormat: DruckStil.format,
    margin: DruckStil.rand,
    footer: (c) => pw.Padding(padding: const pw.EdgeInsets.only(top: 6), child: stil.fuss(c, fallTitel)),
    build: (c) => [
      stil.kopf(fallTitel, titel),
      pw.Text(einleitung, style: stil.text(12)),
      pw.SizedBox(height: 14),
      for (final t in teile) ...[
        for (final (i, p) in t.punkte.indexed)
          // Die Überschrift bleibt bei der ersten Idee, keine steht allein unten auf der Seite.
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (i == 0) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 5), child: pw.Text(t.titel, style: stil.titel(15))),
              pw.Text(p.name, style: stil.ueberschrift(11.5)),
              pw.SizedBox(height: 1),
              pw.Text(p.text, style: stil.text()),
              pw.SizedBox(height: i == t.punkte.length - 1 ? 13 : 7),
            ],
          ),
      ],
      pw.NewPage(freeSpace: 180),
      pw.Text(planTitel, style: stil.titel(15)),
      pw.SizedBox(height: 7),
      for (final a in plan)
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(a.wann, style: stil.ueberschrift(11.5)),
            pw.SizedBox(height: 4),
            for (final s in a.schritte)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(width: 11, height: 11, margin: const pw.EdgeInsets.only(top: 1, right: 8), decoration: pw.BoxDecoration(border: pw.Border.all(color: DruckStil.tinte, width: 0.9))),
                    pw.Expanded(child: pw.Text(s, style: stil.text())),
                  ],
                ),
              ),
            pw.SizedBox(height: 6),
          ],
        ),
    ],
  ));
  return DruckDatei('ideen-fuer-den-abend.pdf', await doc.save());
}
