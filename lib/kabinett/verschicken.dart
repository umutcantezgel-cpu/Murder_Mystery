import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../netz/web_adresse.dart';
import '../party/kopieren.dart';
import '../party/rechner_datei.dart' if (dart.library.js_interop) '../party/rechner_datei_web.dart';
import '../party/teilen.dart';
import '../puppenhaus/tage.dart';
import 'runde.dart';

/// Die Adresse, unter der sich genau diese Aufgabe öffnet: im Browser und mit der App auf dem Handy.
String aufgabenAdresse(Aufgabe a, {Uri? seite}) => _adresse('aufgabe=${Aufgabencode.schreibe(a)}', seite);
String rundenAdresse(DateTime tag, {Uri? seite}) => _adresse('tag=${Nachtkalender.schreibe(tag)}', seite);

String _adresse(String was, Uri? seite) {
  final hier = seite ?? (kIsWeb ? Uri.base : Uri.parse(webAdresse));
  return '${hier.replace(fragment: '', query: '').toString().replaceAll(RegExp(r'[?#]+$'), '').replaceAll(RegExp(r'/+$'), '')}/#/kabinett?$was';
}

/// Minuten und Sekunden, wie auf einer Stoppuhr.
String uhrzeit(int sekunden) => '${sekunden ~/ 60}:${'${sekunden % 60}'.padLeft(2, '0')}';

Future<void> verschickeAufgabe(BuildContext knopf, Aufgabe a, String titel) => _gibWeiter(knopf, '${L.of(knopf).kab_verschicken_text(titel)}\n${aufgabenAdresse(a)}');

/// Fünf Kreise, voll für jede Aufgabe ohne Hilfe. Was drankam, verrät das nicht.
Future<void> verschickeRunde(BuildContext knopf, DateTime tag, List<int> stempel, int sekunden) => _gibWeiter(
  knopf,
  '${L.of(knopf).kab_tag_teilen_text(DateFormat.MMMMd(sprache.value).format(tag), [for (final g in stempel) g == 3 ? '●' : (g == 2 ? '◐' : '○')].join(), uhrzeit(sekunden))}\n${rundenAdresse(tag)}',
);

/// Das Ergebnis eines Turniers, die Besten zuerst.
Future<void> verschickeTurnier(BuildContext knopf, List<(String name, int punkte)> rang) => _gibWeiter(
  knopf,
  '${L.of(knopf).kab_turnier_teilen_text([for (final (n, p) in rang) '$n $p'].join(', '))}\n${_adresse('turnier=1', null)}',
);

/// Über das Teilen des Geräts, am PC in die Zwischenablage.
Future<void> _gibWeiter(BuildContext knopf, String text) async {
  final l = L.of(knopf), box = knopf.findRenderObject() as RenderBox?;
  final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  if (!amRechner && await nachrichtTeilen(text, betreff: l.kab_titel, ursprung: ort)) return;
  if (knopf.mounted) await kopiereMitMeldung(knopf, text, l.kab_kopiert);
}
