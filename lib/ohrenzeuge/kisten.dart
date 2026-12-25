import 'dart:convert' show LineSplitter;
import 'dart:ui' show Color;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../app/einmal.dart';
import 'band.dart';
import 'figur.dart' show Gestalt;

/// Liest die Kisten aus `content/ohrenzeuge/`. Aufbau einer Datei: siehe dort `LIESMICH.md`.
abstract final class Kisten {
  static const namen = ['laden', 'stiege', 'theater', 'zug', 'hotel', 'uhren', 'schere', 'poldi'];

  static final _alle = Einmal<List<Kiste>>();

  /// Alle Kisten der Reihe nach, einmal gelesen.
  static Future<List<Kiste>> laden([AssetBundle? bundle]) => _alle.hole(() async {
        final b = bundle ?? rootBundle;
        final texte = await Future.wait([for (final n in namen) b.loadString('content/ohrenzeuge/$n.txt')]);
        return [for (final (i, t) in texte.indexed) lies(t, i)];
      });

  static Kiste lies(String text, int nr) {
    String id = '', jahr = '', atmo = 'atmo_buero';
    var atmoLaut = 0.5, kistenteil = true;
    Satz name = Satz.leer, unter = Satz.leer, vor = Satz.leer, nach = Satz.leer;
    final orte = <String, Ort>{}, leute = <String, Person>{}, baender = <Band>[];

    // Das Band, das gerade gelesen wird.
    Satz titel = Satz.leer, bVor = Satz.leer, tipp = Satz.leer, bNach = Satz.leer;
    var zeilen = <String>[], fragen = <Frage>[], tempo = 1.0, pendel = 0.0, spuren = true;
    Satz? frage;
    var antworten = <Antwort>[], richtig = 0, art = Frageart.wahl, spiel = 1200;
    String? pruefung, marke;
    (String, Satz, Satz)? person;

    Antwort antwort(String s) => leute[s] == null ? (orte[s] == null ? Antwort(Satz.lies(s)) : Antwort(orte[s]!.name)) : Antwort(leute[s]!.name, person: s);

    final stellen = <int, String>{};
    void frageZu() {
      if (frage == null) return;
      if (marke != null) stellen[fragen.length] = marke!;
      fragen.add(Frage(art: art, text: frage!, antworten: antworten, richtig: richtig, spiel: spiel, pruefung: pruefung));
      frage = null;
      antworten = [];
      richtig = 0;
      art = Frageart.wahl;
      pruefung = marke = null;
      spiel = 1200;
    }

    void bandZu() {
      frageZu();
      if (kistenteil) return;
      var b = Band(id: '$id.${baender.length + 1}', titel: titel, vor: bVor, zeilen: zeilen, fragen: fragen, tipp: tipp, nach: bNach, tempo: tempo, pendel: pendel, spuren: spuren);
      if (stellen.isNotEmpty) {
        // Eine gesuchte Stelle steht erst fest, wenn das Band abgelaufen ist.
        final ton = Tonband(Kiste(id: id, nr: nr, name: name, unter: unter, jahr: jahr, atmo: atmo, atmoLaut: atmoLaut, orte: orte, leute: leute, baender: const []), b);
        b = Band(
          id: b.id, titel: b.titel, vor: b.vor, zeilen: b.zeilen, tipp: b.tipp, nach: b.nach, tempo: b.tempo, pendel: b.pendel, spuren: b.spuren,
          fragen: [for (final (i, f) in fragen.indexed) stellen[i] == null ? f : Frage(art: f.art, text: f.text, richtig: ton.marken[stellen[i]] ?? (throw FormatException('${b.id}: Marke? ${stellen[i]}')), spiel: f.spiel)],
        );
        stellen.clear();
      }
      baender.add(b);
      titel = bVor = tipp = bNach = Satz.leer;
      zeilen = [];
      fragen = [];
      tempo = 1;
      pendel = 0;
      spuren = true;
    }

    for (final roh in const LineSplitter().convert(text)) {
      if (roh.trim().isEmpty || roh.startsWith('//')) continue;
      final i = roh.trim().indexOf(' '), kopf = i < 0 ? roh.trim() : roh.trim().substring(0, i), rest = i < 0 ? '' : roh.trim().substring(i + 1);
      if (roh.startsWith('  ') && !kistenteil) {
        zeilen.add(roh.trim());
        continue;
      }
      final w = rest.split(' | ').first.trim().split(RegExp(r'\s+'));
      Satz nachStrich() => Satz.lies(rest.substring(rest.indexOf(' | ') + 3));
      (double, double) ort(String s) => (double.parse(s.split(',')[0]), double.parse(s.split(',')[1]));
      switch (kopf) {
        case 'kiste':
          id = w.first;
          name = nachStrich();
        case 'unter':
          unter = Satz.lies(rest);
        case 'jahr':
          jahr = rest;
        case 'atmo':
          atmo = w[0];
          atmoLaut = double.parse(w[1]);
        case 'schluss':
          nach = Satz.lies(rest);
        case 'tuer' || 'ding':
          final (x, y) = ort(w[1]);
          final bild = w.where((s) => s.startsWith('bild=')).firstOrNull?.substring(5);
          w.removeWhere((s) => s.startsWith('bild='));
          orte[w[0]] = Ort(w[0], nachStrich(), x, y, klang: w.length > 2 && w[2] != '-' ? w[2] : null, laut: w.length > 3 ? double.parse(w[3]) : 1, tuer: kopf == 'tuer', bild: bild);
        case 'person':
          final t = rest.split(' | ');
          person = (t[0].trim(), Satz(t[1].trim(), t[2].trim()), Satz(t[3].trim(), t[4].trim()));
        case 'gang':
          final (pid, pn, pw) = person!;
          final o = {for (final x in w.skip(3)) x.split('=')[0]: x.split('=')[1]};
          double z(String s, double sonst) => o[s] == null ? sonst : double.parse(o[s]!);
          leute[pid] = Person(
            id: pid, name: pn, was: pw, takt: int.parse(w[1]), hinkt: z('hinkt', 0), laut: z('laut', 1), hoehe: z('hoehe', 1), eigen: switch (o['eigen']) { null => null, final s when s.contains('_') => s, final s => 'eigen_$s' },
            gestalt: Gestalt.values.asNameMap()[o['figur']] ?? switch (w[0]) { 'absatz' => Gestalt.frau, 'pfote' => Gestalt.hund, _ => Gestalt.mann },
            schuh: Schuhwerk(w[0].contains('_') ? w[0] : 'gang_${w[0]}', Color(0xFF000000 | int.parse(w[2].substring(1), radix: 16)), zweiter: switch (o['zweiter']) { null => null, 'stock' => 'stock', final s => 'gang_$s' }),
          );
        case 'band':
          bandZu();
          kistenteil = false;
          titel = Satz.lies(rest);
        case 'vor':
          kistenteil ? vor = Satz.lies(rest) : bVor = Satz.lies(rest);
        case 'tipp':
          tipp = Satz.lies(rest);
        case 'nach':
          frageZu();
          final s = Satz.lies(rest);
          bNach = bNach.de.isEmpty ? s : Satz('${bNach.de}\n\n${s.de}', '${bNach.en}\n\n${s.en}');
        case 'laeuft':
          tempo = double.parse(rest);
        case 'pendel':
          pendel = double.parse(rest);
        case 'ohnespuren':
          spuren = false;
        case '?':
          frageZu();
          frage = Satz.lies(rest);
        case '=':
          richtig = antworten.length;
          antworten.add(antwort(rest));
        case '-':
          antworten.add(antwort(rest));
        case '#':
          art = Frageart.zahl;
          richtig = int.parse(rest);
        case '>':
          art = Frageart.reihe;
          antworten.add(antwort(rest));
        case '@':
          art = Frageart.stelle;
          marke = w[0];
          if (w.length > 1) spiel = int.parse(w[1]);
        case '!':
          pruefung = rest;
        default:
          throw FormatException('$id: Zeile? $roh');
      }
    }
    bandZu();
    return Kiste(id: id, nr: nr, name: name, unter: unter, jahr: jahr, atmo: atmo, atmoLaut: atmoLaut, orte: orte, leute: leute, baender: baender, vor: vor, nach: nach);
  }
}
