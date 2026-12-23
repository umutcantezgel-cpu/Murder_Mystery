import 'package:flutter/material.dart';
import 'package:mordakte_core/party_druck.dart';

import '../karten/katalog_laden.dart' show KartenFigur;
import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import 'datei_knopf.dart';
import 'druck_auftrag.dart';

L get _de => oberflaeche;

/// Das Kammerspiel in der Druckmappe (B1, B3, ARCHITEKTUR A2/A3): fester Fall,
/// ein Satz PDFs für die Personenzahl und den Detektiv des [kontext]. Es ersetzt
/// dort die alte Druckfassung (`DruckTafel` mit Druckspiel); eine Erzählerakte
/// bietet die Tafel nie an (E16).
///
/// Zuerst der Hinweis, dann „Alles in einer Datei“ ([kammerAlles]), die acht
/// Teile ([kammerDruckteile]) und unter „Rollenhefte einzeln senden“ je besetzter
/// Rolle ein Knopf „Senden an …“ ([kammerEinzeldatei]): mit dem Spielernamen der
/// Gästeliste ([KammerKontext.sendenAn]), sonst dem Namen der Rolle. Titel und
/// Dateinamen der Teile kommen aus dem Inhalt (`ui/*.json`), die Sätze der App
/// aus der Lokalisierung; im Code steht kein Text.
///
/// Jede Datei entsteht erst beim Tipp auf ihren Knopf ([DateiKnopf]): auf iOS
/// und am Rechner geht sie gleich an das Teilen des Systems, im Browser und in
/// der Android-App mit einem zweiten Tipp („Herunterladen“, „Teilen“). Die
/// Knöpfe tragen Personenzahl und Detektiv im Schlüssel: Kommt ein Kontext mit
/// anderen Einstellungen, entsteht jede Datei neu.
///
/// Aufbau wie die DruckTafel ([DruckAuftrag]).
class KammerTafel extends StatelessWidget {
  const KammerTafel({super.key, required this.kontext, this.figuren = const {}});

  /// Inhalt, Besetzung, Stil, Detektiv und Spielernamen des Satzes.
  final KammerKontext kontext;

  /// Gesichter der Rollen neben ihren Heften, je Kanon-Figur.
  final Map<String, KartenFigur> figuren;

  KammerKontext get k => kontext;

  /// Ein Knopf, der die Datei aus [bauen] erst beim Tipp setzt; [datei] nennt sie
  /// auf den Knöpfen der fertigen Datei, wenn [text] sie nicht nennt. [id] macht
  /// den Schlüssel eindeutig, Personenzahl und Detektiv machen ihn neu.
  Widget _knopf(String id, String text, Future<DruckDatei> Function() bauen,
          {bool haupt = false, IconData icon = Icons.ios_share_rounded, String? datei}) =>
      DateiKnopf(
        key: ValueKey('kammer-$id-${k.personen}-${k.detektiv}'),
        text: text,
        datei: datei,
        haupt: haupt,
        icon: icon,
        bauen: () async {
          final d = await bauen();
          return (name: d.name, bytes: d.bytes);
        },
      );

  /// Name der fertigen Datei je Person: Rollenheft (Platz 1–10) oder Zusatzheft (11–18).
  String _heftVon(KammerPlatz p) =>
      p.art == KammerArt.zusatz ? _de.druck_zusatzheft_von(k.sendenAn(p)) : _de.druck_rollenheft_von(k.sendenAn(p));

  @override
  Widget build(BuildContext context) => DruckAuftrag(
        titel: kammerKlartext(k.spielTitel),
        hinweis: _de.druck_kammer_hinweis('${k.personen}', '${k.besetzung.rollen}'),
        alles: _knopf('alles', kammerKlartext(k.uiGemeinsam('titel.alles')), () => kammerAlles(k), haupt: true, icon: Icons.picture_as_pdf_rounded),
        teile: [for (final t in kammerDruckteile(k)) _knopf('teil-${t.nr}', kammerKlartext(t.titel), () => kammerTeilDatei(k, t))],
        jePerson: _de.druck_je_person,
        jePersonHinweis: _de.druck_kammer_je_person_hinweis,
        hefte: [
          for (final p in k.besetzung.besetzt)
            (
              look: figuren[p.kanonFigur]?.look,
              farbe: figuren[p.kanonFigur]?.farbe,
              knopf: _knopf(
                'einzeln-${p.id}',
                _de.druck_senden_an(k.sendenAn(p)),
                () => kammerEinzeldatei(k, p),
                icon: Icons.send_rounded,
                // Nach dem Bauen „Herunterladen: Rollenheft Mia“, nicht „Herunterladen: Senden an Mia“.
                datei: _heftVon(p),
              ),
            ),
        ],
      );
}
