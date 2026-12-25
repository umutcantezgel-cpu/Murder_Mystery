import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier;

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Satz, der diktiert wird, und was davon ankommt.
class Diktatsatz {
  Diktatsatz(Map<String, Object?> d)
    : id = d.text('id'),
      kurz = d.text('kurz'),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh'),
      gehoert = d.text('hoert').isEmpty ? d.text('text') : d.text('hoert') {
    final a = text.split(' '), b = worte = gehoert.split(' ');
    falsch = a.length == b.length ? [for (var i = 0; i < a.length; i++) i].where((i) => a[i] != b[i]).firstOrNull : null;
    richtig = falsch == null ? '' : a[falsch!];
    _teile();
  }

  final String id, kurz, text, gut, frueh, gehoert;

  /// Was auf dem Papier landet, Wort für Wort, das wievielte davon falsch ist und wie es heißen muss.
  late final List<String> worte;
  late final int? falsch;
  late final String richtig;

  /// Nach diesen Wörtern holt man beim Vorsprechen Luft.
  late final List<int> stuecke;

  /// Drei, vier Wörter auf einmal, und am liebsten bis zum Komma.
  void _teile() {
    stuecke = [];
    var n = 0;
    for (final (i, w) in worte.indexed) {
      n += w.length + 1;
      final naechstes = i + 1 < worte.length ? worte[i + 1].length + 1 : 99;
      if (n > 9 && (w.endsWith(',') || n + naechstes > 21)) {
        stuecke.add(i + 1);
        n = 0;
      }
    }
    if (n > 0) stuecke.add(worte.length);
    // Ein einzelnes kurzes Wort bleibt nicht allein übrig.
    if (stuecke.length > 1 && _laenge(stuecke[stuecke.length - 2], worte.length) < 8) stuecke.removeAt(stuecke.length - 2);
  }

  int _laenge(int von, int bis) => worte.sublist(von, bis).fold(0, (s, w) => s + w.length + 1);

  /// So viele Zeichen sind es bis zum Ende von Stück [n].
  int zeichenBis(int n) => n <= 0 ? 0 : _laenge(0, stuecke[math.min(n, stuecke.length) - 1]) - 1;
  int get zeichen => gehoert.length;

  /// Was man sagt, nicht was ankommt.
  String stueck(int n) => text.split(' ').sublist(n == 0 ? 0 : stuecke[n - 1], stuecke[n]).join(' ');
}

/// Was gerade geschehen ist, damit man es hört.
enum Diktatding { frueh, beginnt, sagt, schnell, halb, punkt, berichtigt, stimmt, offen, fertig }

/// Jemandem diktieren, der langsam schreibt: Man sucht den nächsten Satz aus und spricht ihn Stück für Stück vor, nicht schneller, als
/// der Stift ist. Wer zu lange schweigt, bekommt einen Punkt mitten in den Satz. Und manches Wort kommt falsch an.
class DiktatSpiel extends ChangeNotifier {
  DiktatSpiel(this.szene) {
    saetze = [for (final d in szene.liste('saetze')) Diktatsatz(d)];
    stapel = mischeFest(saetze.length, '${szene.text('id')} diktat');
  }

  final Map<String, Object?> szene;
  late final List<Diktatsatz> saetze;

  /// Wie die Sätze durcheinanderliegen.
  late final List<int> stapel;

  /// Zeichen je Sekunde, so lange wartet er auf das nächste Stück, so lange auf den Punkt, und so lange winkt er ab.
  static const tempo = 15.0, geduld = 2.8, luft = 0.45, winken = 0.9, schluss = 1.8;

  /// So viele Sätze stehen da, und welcher gerade diktiert wird, das ist immer der nächste.
  int nummer = 0;
  bool laeuft = false, geschafft = false, halb = false, selbst = false;

  /// So viele Stücke des Satzes sind gesagt und so viele Zeichen geschrieben.
  int gesagt = 0;
  double geschrieben = 0;

  /// Welche falschen Wörter schon verbessert sind.
  final berichtigt = <int>{};
  double wartet = 0, winkt = 0, seit = 0;
  int fehler = 0, tipps = 0, halbe = 0, eilig = 0, daneben = 0;
  bool _hilfe = false, _offenGesagt = false;

  Diktatsatz get satz => saetze[math.min(nummer, saetze.length - 1)];
  bool get alleDa => nummer == saetze.length;
  bool get fertig => geschafft && seit > schluss;

  /// Der Stift ist unterwegs.
  bool get schreibt => laeuft && winkt <= 0 && geschrieben < satz.zeichenBis(gesagt);

  /// Der Satz ist ganz gesagt.
  bool get ausgeredet => gesagt >= satz.stuecke.length;

  /// Sätze, die schon ganz auf dem Papier stehen und in denen noch ein falsches Wort ist.
  Iterable<int> get offene => [for (var i = 0; i < nummer; i++) if (saetze[i].falsch != null && !berichtigt.contains(i)) i];

  /// Nach dem ersten Tipp leuchtet der richtige Satz oder das falsche Wort.
  int? get glimmtSatz => _hilfe && !laeuft && offene.isEmpty && !alleDa ? nummer : null;
  int? get glimmtFalsch => _hilfe && !laeuft ? offene.firstOrNull : null;

  /// Einen Satz anfangen. Das erste Stück spricht man dabei gleich mit.
  Diktatding? nimm(int i) {
    if (laeuft || alleDa || i < nummer) return null;
    if (i != nummer) {
      fehler++;
      notifyListeners();
      return Diktatding.frueh;
    }
    laeuft = true;
    _hilfe = halb = false;
    gesagt = 1;
    geschrieben = wartet = winkt = 0;
    notifyListeners();
    return Diktatding.beginnt;
  }

  /// Das nächste Stück sagen. Mehr als eins im Voraus behält niemand.
  Diktatding? sag() {
    if (!laeuft || ausgeredet) return null;
    final rest = satz.zeichenBis(gesagt) - geschrieben, letztes = satz.zeichenBis(gesagt) - satz.zeichenBis(gesagt - 1);
    if (winkt > 0 || rest > letztes) {
      if (winkt > 0) return null;
      winkt = winken;
      eilig++;
      notifyListeners();
      return Diktatding.schnell;
    }
    gesagt++;
    wartet = 0;
    halb = false;
    notifyListeners();
    return Diktatding.sagt;
  }

  /// Auf ein Wort zeigen, das schon dasteht.
  Diktatding? zeige(int s, int wort) {
    if (geschafft || s > nummer || s == nummer && !laeuft) return null;
    final x = saetze[s];
    if (s == nummer && x.worte.take(wort + 1).fold(0, (n, w) => n + w.length + 1) - 1 > geschrieben) return null;
    if (x.falsch == wort && !berichtigt.contains(s)) {
      berichtigt.add(s);
      _hilfe = false;
      notifyListeners();
      return _amEnde() ?? Diktatding.berichtigt;
    }
    if (laeuft) return null;
    daneben++;
    return Diktatding.stimmt;
  }

  Diktatding? _amEnde() {
    if (!alleDa || laeuft || geschafft) return null;
    if (offene.isNotEmpty) {
      if (_offenGesagt) return null;
      _offenGesagt = true;
      return Diktatding.offen;
    }
    geschafft = true;
    seit = 0;
    return Diktatding.fertig;
  }

  Diktatding? schritt(double dt) {
    seit += dt;
    winkt = math.max(0, winkt - dt);
    if (geschafft) {
      if (seit < schluss + 0.5) notifyListeners();
      return null;
    }
    if (!laeuft || winkt > 0) return null;
    final bis = satz.zeichenBis(gesagt).toDouble();
    if (geschrieben < bis) {
      geschrieben = math.min(bis, geschrieben + tempo * dt);
      wartet = 0;
      notifyListeners();
      return null;
    }
    wartet += dt;
    if (ausgeredet) {
      if (wartet < luft) return null;
      laeuft = selbst = false;
      nummer++;
      wartet = 0;
      notifyListeners();
      // Mit dem letzten Punkt ist es fertig, wenn alles stimmt.
      return _amEnde() ?? Diktatding.punkt;
    }
    if (selbst && wartet > 0.12) return sag();
    if (!halb && wartet > geduld) {
      halb = true;
      halbe++;
      notifyListeners();
      return Diktatding.halb;
    }
    return null;
  }

  /// Erst leuchtet, was dran ist, beim zweiten Mal geschieht es.
  Diktatding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (laeuft) {
      selbst = true;
      notifyListeners();
      return null;
    }
    if (!_hilfe) {
      _hilfe = true;
      notifyListeners();
      return null;
    }
    if (offene.firstOrNull case final i?) return zeige(i, saetze[i].falsch!);
    final was = nimm(nummer);
    selbst = true;
    return was;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + halbe ~/ 2 + eilig ~/ 3 + daneben ~/ 3;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
