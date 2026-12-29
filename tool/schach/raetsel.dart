// Sucht Schachaufgaben: „Matt in einem, zwei, drei Zügen“ mit genau einem richtigen ersten Zug.
//
//   dart run tool/schach/raetsel.dart <Minuten> [Saat]     schreibt content/schach/aufgaben.json
//
// Zwei mittelgute Spieler spielen Partien. In jeder Stellung wird nachgesehen, ob jemand ein Matt erzwingen kann. Behalten
// werden die schönsten: ein leiser erster Zug, ein Opfer, wenig Figuren auf dem Brett.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:mordakte/schach/denken.dart';
import 'package:mordakte/schach/regeln.dart';

const _wieViele = {1: 40, 2: 140, 3: 40};

typedef Aufgabe = ({String fen, int zuege, double schoen});

Future<void> main(List<String> args) async {
  final bis = DateTime.now().add(Duration(seconds: (double.parse(args.first) * 60).round()));
  final zufall = math.Random(args.length > 1 ? int.parse(args[1]) : 7);
  final gefunden = <String, Aufgabe>{};
  var partien = 0;
  while (DateTime.now().isBefore(bis)) {
    final b = Brett();
    partien++;
    final weise = [for (var i = 0; i < 2; i++) Spielweise(tiefe: 1 + zufall.nextInt(2), streuung: 30 + zufall.nextInt(90), uebersieht: zufall.nextDouble() * 0.15)];
    while (b.ausgang == Ausgang.laeuft && b.zahlDerZuege < 160 && DateTime.now().isBefore(bis)) {
      if (b.zahlDerZuege > 16) _pruefe(b, gefunden);
      final z = await Denker(b, weise[b.weiss ? 0 : 1], zufall).denke();
      b.ziehe(z!);
    }
  }
  final liste = <({double rang, int matt, String fen})>[];
  for (final MapEntry(key: n, value: menge) in _wieViele.entries) {
    final alle = [for (final a in gefunden.values) if (a.zuege == n) a]..sort((a, b) => b.schoen.compareTo(a.schoen));
    stdout.writeln('Matt in $n: ${alle.length} gefunden');
    // Die leichtesten zuerst: viel Holz auf dem Brett macht es unübersichtlich.
    final gut = alle.take(menge).toList()..sort((a, b) => _steine(a.fen).compareTo(_steine(b.fen)));
    // Erst zum Aufwärmen Matt in einem Zug, dann vor allem Matt in zwei, in der zweiten Hälfte die langen.
    final (ab, bis) = const {1: (0.0, 0.6), 2: (0.04, 1.0), 3: (0.4, 0.99)}[n]!;
    for (final (i, a) in gut.indexed) {
      liste.add((rang: ab + (bis - ab) * i / gut.length, matt: n, fen: a.fen));
    }
  }
  liste.sort((a, b) => a.rang.compareTo(b.rang));
  File('content/schach/aufgaben.json').writeAsStringSync('${const JsonEncoder.withIndent(' ').convert([for (final a in liste) {'matt': a.matt, 'fen': a.fen}])}\n');
  stdout.writeln('$partien Partien, ${liste.length} Aufgaben');
}

int _steine(String fen) => fen.split(' ').first.replaceAll(RegExp(r'[\d/]'), '').length;

void _pruefe(Brett b, Map<String, Aufgabe> gefunden) {
  if (_steine(b.fen) > 22) return;
  for (final n in _wieViele.keys) {
    if (n == 3 && _steine(b.fen) > 12) return;
    final wege = erzwingtMatt(b, n);
    if (wege.isEmpty) continue;
    if (wege.length > 1) return;
    final z = wege.single, stille = b.probiere(z, () => !b.schach)!;
    final art = b.figur(z.von)!, beute = b.figur(z.nach);
    // Ein Opfer: Dort, wo die Figur jetzt steht, darf sie jemand schlagen, und sie war mehr wert als das, was sie nahm.
    final opfer = b.probiere(z, () => b.zuege().any((a) => a.nach == z.nach))! && figurenwert[art.index] > (beute == null ? 0 : figurenwert[beute.index]) + 100;
    final fen = b.weiss ? b.fen : _gedreht(b.fen);
    // Zwei Stellungen derselben Partie sehen sich zu ähnlich.
    final kurz = '$n ${fen.split(' ').first.split('/').take(3).join('/')}';
    final a = (fen: fen, zuege: n, schoen: (stille ? 3.0 : 0) + (opfer ? 4 : 0) + (art == Figur.dame ? 0 : 1) + (z.wird != null && z.wird != Figur.dame ? 5 : 0) - _steine(fen) * 0.12 - (beute != null ? 1.5 : 0));
    if ((gefunden[kurz]?.schoen ?? -99) < a.schoen) gefunden[kurz] = a;
    return;
  }
}

/// Dieselbe Stellung mit vertauschten Farben: In den Aufgaben zieht immer Weiß.
String _gedreht(String fen) {
  String farbe(String s) => s.split('').map((z) => z == z.toUpperCase() ? z.toLowerCase() : z.toUpperCase()).join();
  final t = fen.split(' ');
  final r = t[2] == '-' ? '-' : (farbe(t[2]).split('')..sort()).join();
  final ep = t[3] == '-' ? '-' : '${t[3][0]}${9 - int.parse(t[3][1])}';
  return '${t[0].split('/').reversed.map(farbe).join('/')} w $r $ep ${t[4]}';
}
