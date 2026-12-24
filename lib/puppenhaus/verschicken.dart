import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../netz/web_adresse.dart';
import '../party/rechner_datei.dart' if (dart.library.js_interop) '../party/rechner_datei_web.dart';
import '../party/teilen.dart';
import 'code.dart';
import 'haeuser.dart';
import 'nacht.dart';

/// Die Adresse, unter der sich eine Nacht öffnet: im Browser und mit der App auf dem Handy.
String nachtAdresse(Nacht n, {Uri? seite}) {
  final hier = seite ?? (kIsWeb ? Uri.base : Uri.parse(webAdresse));
  return '${hier.replace(fragment: '', query: '').toString().replaceAll(RegExp(r'[?#]+$'), '').replaceAll(RegExp(r'/+$'), '')}/#/puppenhaus?nacht=${Nachtcode.schreibe(n)}';
}

/// Gibt eine Nacht weiter: über das Teilen des Geräts, am PC in die Zwischenablage.
Future<void> verschicke(BuildContext knopf, Nacht n, Erzaehler e) async {
  final l = L.of(knopf), melder = ScaffoldMessenger.of(knopf);
  final text = '${l.phaus_schicken_text(e.haus.dinge[n.ding].name)}\n${nachtAdresse(n)}';
  final box = knopf.findRenderObject() as RenderBox?;
  final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  if (!amRechner && await nachrichtTeilen(text, betreff: l.phaus_titel, ursprung: ort)) return;
  await Clipboard.setData(ClipboardData(text: text));
  melder.showSnackBar(SnackBar(content: Text(l.phaus_kopiert)));
}
