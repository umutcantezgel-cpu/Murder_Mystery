import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschah.
enum Ordnungsklang { schaut, nein, frage, weiter, genehmigt, falschding, falschzeichen, stimmtnicht, schon, fertig }

/// Wie es im Zimmer gerade aussieht. Nur was angegeben ist, kommt auch vor.
class Zimmer {
  Zimmer(Map<Object?, Object?> m)
    : himmel = m['himmel'] as String?,
      zug = m['zug'] as bool?,
      uhr = m['uhr'] as String?,
      tag = (m['tag'] as num?)?.toInt(),
      grad = (m['grad'] as num?)?.toInt(),
      durst = m['durst'] as bool?,
      tropft = m['tropft'] as bool?;

  /// `sonne`, `mond` oder `regen`.
  final String? himmel;

  /// Ob ein Papierstreifen am Fenster flattert.
  final bool? zug;

  /// `12:20`.
  final String? uhr;

  /// Montag ist eins.
  final int? tag;
  final int? grad;

  /// Ob der Gummibaum die Blätter hängen lässt.
  final bool? durst;
  final bool? tropft;

  /// An welchem Ding man sieht, ob eine Bedingung stimmt.
  static const zeichen = {'tag': 'fenster', 'nacht': 'fenster', 'regen': 'fenster', 'zug': 'streifen', 'mittag': 'uhr', 'sonntag': 'kalender', 'kaelte': 'thermometer', 'durst': 'pflanze', 'tropft': 'decke'};

  int get stunde => int.parse((uhr ?? '9:00').split(':').first);
  int get minute => int.parse((uhr ?? '9:00').split(':').last);

  bool gilt(String was) => switch (was) {
    'tag' => himmel != 'mond',
    'nacht' => himmel == 'mond',
    'regen' => himmel == 'regen',
    'zug' => zug ?? false,
    'mittag' => stunde == 12,
    'sonntag' => tag == 7,
    'kaelte' => (grad ?? 20) < 10,
    'durst' => durst ?? false,
    'tropft' => tropft ?? false,
    _ => false,
  };

  /// Woran man etwas ablesen kann.
  late final List<String> da = [
    if (himmel != null) 'fenster',
    if (zug != null) 'streifen',
    if (uhr != null) 'uhr',
    if (tag != null) 'kalender',
    if (grad != null) 'thermometer',
    if (durst != null) 'pflanze',
    if (tropft != null) 'decke',
  ];
}

/// Eine Regel der Hausordnung: Sie gilt für ein Ding, wenn alle Bedingungen stimmen und keine Ausnahme zutrifft.
class Paragraf {
  Paragraf(Map<Object?, Object?> m)
    : nr = (m['nr']! as num).toInt(),
      text = m['text']! as String,
      ding = m['ding'] as String?,
      wenn = [for (final x in ((m['wenn'] as String?) ?? '').split(',')) if (x.isNotEmpty) x],
      ausser = [for (final x in ((m['ausser'] as String?) ?? '').split(',')) if (x.isNotEmpty) x],
      nein = (m['nein'] as String?) ?? '',
      gut = (m['gut'] as String?) ?? '',
      fragen = [for (final x in (m['fragen'] as List?) ?? const []) x as String],
      nebenbei = m['nebenbei'] == true;

  final int nr;
  final String text;

  /// Wofür sie gilt. Ohne Ding ist damit nichts anzufangen.
  final String? ding;
  final List<String> wenn, ausser;

  /// Was der Wachdienst dazu sagt: wenn nichts damit anzufangen ist, bei jeder Bedingung und beim Stempeln.
  final String nein, gut;
  final List<String> fragen;

  /// Gilt zwar, aber darum ging es nicht.
  final bool nebenbei;

  bool erlaubt = false, abgelehnt = false;

  /// Der Reihe nach, was zu beweisen ist und ob es stimmen soll.
  late final beweise = [for (final x in wenn) (x, true), for (final x in ausser) (x, false)];

  /// Der Text ohne die Zahl davor, denn die steht groß auf der Karte.
  String get satz {
    final i = text.indexOf(': ');
    if (i < 0 || i > 24) return text;
    final t = text.substring(i + 2);
    return t[0].toUpperCase() + t.substring(1);
  }
}

/// Die Hausordnung beim Wort nehmen: eine Regel auf ein Ding im Zimmer legen und beweisen, dass sie gerade gilt.
class HausordnungSpiel extends ChangeNotifier {
  HausordnungSpiel(Map<String, Object?> szene)
    : zimmer = Zimmer(szene['zimmer']! as Map),
      regeln = [for (final r in szene['regeln']! as List) Paragraf(r as Map)],
      sehen = {for (final MapEntry(:key, :value) in ((szene['sehen'] as Map?) ?? const {}).entries) key as String: value as String},
      wirkt = szene['wirkt'] == true;

  final Zimmer zimmer;
  final List<Paragraf> regeln;

  /// Was man über ein Ding denkt, wenn man es nur ansieht.
  final Map<String, String> sehen;

  /// Zum Schluss geschieht auch, was genehmigt ist.
  final bool wirkt;

  bool gilt(Paragraf r) => r.ding != null && r.beweise.every((b) => zimmer.gilt(b.$1) == b.$2);

  late final List<Paragraf> gesucht = [for (final r in regeln) if (!r.nebenbei && gilt(r)) r];

  /// Alles, worauf man eine Regel legen kann.
  late final Set<String> dinge = {for (final r in regeln) ?r.ding};
  late final Set<String> gewuenscht = {for (final r in gesucht) r.ding!};

  /// Über welche Regel gerade gestritten wird und was davon schon bewiesen ist.
  Paragraf? offen;
  int bewiesen = 0;

  int fehler = 0, tipps = 0;

  /// Wie weit der Tipp schon ist, der zuletzt kam.
  int hilfe = 0;
  bool fertig = false;

  /// Sekunden seit dem letzten Stempel, seit dem letzten Nein und wie weit zum Schluss alles wirkt.
  double seitStempel = 99, seitNein = 99, wirkung = 0;
  Paragraf? gestempelt;

  int get erlaubt => gesucht.where((r) => r.erlaubt).length;
  bool get geschafft => erlaubt == gesucht.length;

  /// Was gerade zu beweisen ist.
  String? get frage => offen?.beweise[bewiesen].$1;
  String get fragetext => offen == null || bewiesen >= offen!.fragen.length ? '' : offen!.fragen[bewiesen];

  Paragraf? erlaubtFuer(String ding) => regeln.where((r) => r.erlaubt && r.ding == ding).firstOrNull;

  /// Die Regel [r] auf ein Ding legen, `person` ist der Wachdienst selbst.
  Ordnungsklang? lege(Paragraf r, String? ding) {
    if (geschafft || ding == null) return null;
    hilfe = 0;
    offen = null;
    notifyListeners();
    if (r.erlaubt) return Ordnungsklang.schon;
    if (r.ding == null || r.abgelehnt) {
      if (!r.abgelehnt) fehler++;
      r.abgelehnt = true;
      seitNein = 0;
      return Ordnungsklang.nein;
    }
    if (ding != r.ding) {
      fehler++;
      seitNein = 0;
      return Ordnungsklang.falschding;
    }
    if (erlaubtFuer(ding) != null) return Ordnungsklang.schon;
    offen = r;
    bewiesen = 0;
    return r.beweise.isEmpty ? _stemple() : Ordnungsklang.frage;
  }

  /// Auf etwas im Zimmer zeigen: als Beweis, wenn gerade gefragt ist, sonst nur zum Ansehen.
  Ordnungsklang? zeige(String was) {
    if (geschafft) return null;
    final r = offen;
    if (r == null) return Ordnungsklang.schaut;
    hilfe = 0;
    notifyListeners();
    final (bedingung, soll) = r.beweise[bewiesen];
    if (Zimmer.zeichen[bedingung] != was) {
      fehler++;
      seitNein = 0;
      return Ordnungsklang.falschzeichen;
    }
    if (zimmer.gilt(bedingung) != soll) {
      fehler++;
      seitNein = 0;
      r.abgelehnt = true;
      offen = null;
      return Ordnungsklang.stimmtnicht;
    }
    bewiesen++;
    return bewiesen < r.beweise.length ? Ordnungsklang.weiter : _stemple();
  }

  Ordnungsklang _stemple() {
    final r = offen!;
    r.erlaubt = true;
    gestempelt = r;
    offen = null;
    bewiesen = 0;
    seitStempel = 0;
    notifyListeners();
    return Ordnungsklang.genehmigt;
  }

  void zurueck() {
    offen = null;
    hilfe = 0;
    notifyListeners();
  }

  /// Die nächste Regel, die weiterhilft.
  Paragraf? get naechste => gesucht.where((r) => !r.erlaubt).firstOrNull;

  /// Erst leuchtet es, beim zweiten Mal geschieht es.
  (Ordnungsklang?, Paragraf?) tipp() {
    if (geschafft) return (null, null);
    tipps++;
    final r = offen;
    // Was sich nicht beweisen lässt, kommt zurück an die Wand.
    if (r != null && !gilt(r)) {
      r.abgelehnt = true;
      zurueck();
      return (Ordnungsklang.stimmtnicht, r);
    }
    if (hilfe == 0) {
      hilfe = 1;
      notifyListeners();
      return (null, r ?? naechste);
    }
    final x = r ?? naechste!;
    return (r != null ? zeige(Zimmer.zeichen[frage]!) : lege(x, x.ding), x);
  }

  bool schritt(double dt) {
    seitStempel += dt;
    seitNein += dt;
    if (geschafft && !fertig) {
      if (seitStempel > 1.5 && wirkt) wirkung = math.min(1, wirkung + dt / 1.6);
      if (seitStempel > (wirkt ? 3.4 : 1.8)) {
        fertig = true;
        notifyListeners();
      }
    }
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
