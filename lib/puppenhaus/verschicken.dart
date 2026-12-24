import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../netz/web_adresse.dart';
import '../party/rechner_datei.dart' if (dart.library.js_interop) '../party/rechner_datei_web.dart';
import '../party/teilen.dart';
import 'code.dart';
import 'haeuser.dart';
import 'nacht.dart';
import 'tage.dart';

/// Die Adresse, unter der sich eine Nacht öffnet: im Browser und mit der App auf dem Handy.
String nachtAdresse(Nacht n, {Uri? seite}) => _adresse('nacht=${Nachtcode.schreibe(n)}', seite);

/// Die Nacht eines Tages; wer sie öffnet, bekommt dieselbe.
String tagAdresse(DateTime tag, {Uri? seite}) => _adresse('tag=${Nachtkalender.schreibe(tag)}', seite);

String _adresse(String was, Uri? seite) {
  final hier = seite ?? (kIsWeb ? Uri.base : Uri.parse(webAdresse));
  return '${hier.replace(fragment: '', query: '').toString().replaceAll(RegExp(r'[?#]+$'), '').replaceAll(RegExp(r'/+$'), '')}/#/puppenhaus?$was';
}

/// Gibt eine Nacht weiter.
Future<void> verschicke(BuildContext knopf, Nacht n, Erzaehler e) => _gibWeiter(knopf, '${L.of(knopf).phaus_schicken_text(e.haus.dinge[n.ding].name)}\n${nachtAdresse(n)}');

/// Erzählt, wie die Nacht eines Tages ausging, ohne zu verraten, wer es war.
Future<void> verschickeTag(BuildContext knopf, DateTime tag, int sterne) =>
    _gibWeiter(knopf, '${L.of(knopf).phaus_tag_teilen_text(DateFormat.MMMMd(sprache.value).format(tag), '★' * sterne + '☆' * (3 - sterne))}\n${tagAdresse(tag)}');

/// Über das Teilen des Geräts, am PC in die Zwischenablage.
Future<void> _gibWeiter(BuildContext knopf, String text) async {
  final l = L.of(knopf), melder = ScaffoldMessenger.of(knopf);
  final box = knopf.findRenderObject() as RenderBox?;
  final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  if (!amRechner && await nachrichtTeilen(text, betreff: l.phaus_titel, ursprung: ort)) return;
  await Clipboard.setData(ClipboardData(text: text));
  melder.showSnackBar(SnackBar(content: Text(l.phaus_kopiert)));
}
