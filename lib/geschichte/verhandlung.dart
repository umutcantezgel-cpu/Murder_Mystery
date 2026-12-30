import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher, sprecherIn;
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';

/// Ein Geschworener. Wovon er sich überzeugen lässt, steht in [traut]: von derselben Art Beweis.
typedef Stuhl = ({String id, FaktArt traut, String name, String text, LookDef look});

/// Wie die andere Hälfte vom Blatt getrennt wurde: mit der Schere, von Hand oder von einem Schwein.
enum Blattrand { schnitt, riss, biss }

/// Womit sich ein halber Satz ergänzen lässt; [rest] ist seine andere Hälfte.
typedef Ergaenzung = ({String fakt, bool stark, String rest, List<Zeile> zeilen});
typedef HalberSatz = ({String id, Blattrand rand, List<Zeile> auftakt, String satz, String hilfe, String falsch, List<Ergaenzung> antworten});

/// Eine Frage an einen Zeugen: Sie gewinnt einen Stuhl, verliert einen oder ist einfach nur schön.
typedef Zeugenfrage = ({String id, String text, List<Zeile> zeilen, String? gewinnt, bool verliert});

/// Wer aufgerufen werden kann. Ohne [fragen] kommt niemand, aber auch das kann jemanden bewegen. [bild]
/// zeigt, was statt einer Person auf dem Stuhl liegt oder sitzt (wie in `fundbilder.dart`).
typedef Zeuge = ({String person, String? bild, String name, String rolle, List<Zeile> auftakt, List<Zeugenfrage> fragen, String? gewinnt});

/// Ein Satz des Schlussworts, gerichtet an alle, die dieser Art Beweis trauen; ohne [traut] ist er falsch.
typedef Schlusssatz = ({FaktArt? traut, String text, List<Zeile> zeilen});
typedef Urteil = ({int ab, String titel, List<Zeile> zeilen});

/// Was die Übersicht von einer Verhandlung wissen muss. [nach] ist das Kapitel, nach dem sie beginnt.
typedef Vorladung = ({String akte, String nach, String titel, String untertitel, String wann});

/// Eine Verhandlung nach einer gelösten Akte (`content/verhandlung/<akte>.json`, gebaut mit
/// `tool/verhandlung/bauen.py`). Die Anklage liest halbe Sätze vor; die anderen Hälften stecken in den
/// Beweisen aus neun Kapiteln.
class Verhandlung {
  Verhandlung._({required this.akte, required this.angeklagt, required this.saal, required this.aufrufe, required this.titel, required this.wann, required this.leute, required this.stuehle, required this.mappe, required this.szenen, required this.halbe, required this.zeugen, required this.saetze, required this.urteile});

  final String akte, titel, wann;

  /// Um wen es geht, eine Kennung aus [leute].
  final String angeklagt;

  /// Wie der Saal aussieht ([Saalart]).
  final String saal;

  /// So viele Zeugen darf man aufrufen.
  final int aufrufe;
  final Map<String, Sprecher> leute;
  final List<Stuhl> stuehle;

  /// Die Beweise, die man dabeihat.
  final List<Fakt> mappe;
  final Map<String, List<Zeile>> szenen;
  final List<HalberSatz> halbe;
  final List<Zeuge> zeugen;
  final List<Schlusssatz> saetze;
  final List<Urteil> urteile;

  /// Sätze im Schlusswort.
  static const schluss = 3;

  static const _ordner = 'content/verhandlung';

  /// Zweisprachige Texte stehen als Paar in der Datei: deutsch, englisch.
  static String _wort(Object? paar) => (paar as List)[sprache.value == 'de' ? 0 : 1] as String;
  static List<Zeile> _zeilen(Object? v) => [for (final z in (v as List?) ?? const []) Zeile(_wort((z as List).sublist(1)), wer: z[0] as String?)];
  static List<T> _alle<T>(Object? v, T Function(Json j) f) => [for (final e in v as List) f((e as Map).cast())];

  static Future<List<Vorladung>> vorladungen() async {
    final j = jsonDecode(await rootBundle.loadString('$_ordner/index.json', cache: false)) as Json;
    return [
      for (final MapEntry(:key, :value) in j.entries)
        if (value case final Map<String, Object?> v) (akte: key, nach: v['nach'] as String, titel: _wort(v['titel']), untertitel: _wort(v['untertitel']), wann: _wort(v['wann'])),
    ];
  }

  static Future<Verhandlung> laden(MetaStore meta, String akte, {Set<String>? mitgenommen}) async {
    final j = jsonDecode(await rootBundle.loadString('$_ordner/$akte.json')) as Json;
    final alle = await Ermittlungen.verzeichnis();
    final kapitel = <String, Future<Kapitel>>{};
    Future<Kapitel> lies(String id) => kapitel[id] ??= alle.lies(id);

    final leute = <String, Sprecher>{};
    for (final MapEntry(:key, :value) in (j['leute'] as Json).entries) {
      final p = (value as Map).cast<String, Object?>();
      if (p['aus'] case [final String k, final String id]) {
        final kap = await lies(k);
        if (sprecherIn(kap, await Ermittlungen.ort(kap.akte), id) case final wer?) leute[key] = wer;
      } else {
        leute[key] = (name: _wort(p['name']), rolle: _wort(p['rolle']), look: LookDef.fromJson((p['look'] as Map).cast()));
      }
    }
    final mappe = <Fakt>[];
    for (final id in (j['mappe'] as List).cast<String>()) {
      final f = (await lies(alle.bleibende[id]!)).faktVon[id]!;
      // Was am Rand lag, hat nur dabei, wer es gefunden hat.
      if (!f.amRand || (mitgenommen ?? meta.mitgenommen).contains(id)) mappe.add(f);
    }
    return Verhandlung._(
      akte: akte,
      angeklagt: j['angeklagt'] as String,
      saal: j['saal'] as String,
      aufrufe: j['aufrufe'] as int,
      titel: _wort(j['titel']),
      wann: _wort(j['wann']),
      leute: leute,
      stuehle: _alle(j['stuehle'], (s) => (id: s['id'] as String, traut: FaktArt.values.byName(s['traut'] as String), name: _wort(s['name']), text: _wort(s['text']), look: LookDef.fromJson((s['look'] as Map).cast()))),
      mappe: mappe,
      szenen: {for (final MapEntry(:key, :value) in (j['szenen'] as Json).entries) key: _zeilen(value)},
      halbe: _alle(
        j['halbe'],
        (h) => (
          id: h['id'] as String,
          rand: Blattrand.values.byName(h['rand'] as String? ?? 'schnitt'),
          auftakt: _zeilen(h['auftakt']),
          satz: _wort(h['satz']),
          hilfe: _wort(h['hilfe']),
          falsch: _wort(h['falsch']),
          antworten: _alle(h['antworten'], (a) => (fakt: a['fakt'] as String, stark: a['stark'] == true, rest: _wort(a['rest']), zeilen: _zeilen(a['zeilen']))),
        ),
      ),
      zeugen: _alle(
        j['zeugen'],
        (z) => (
          person: z['person'] as String,
          bild: z['bild'] as String?,
          name: z['name'] == null ? leute[z['person']]!.name : _wort(z['name']),
          rolle: _wort(z['rolle']),
          auftakt: _zeilen(z['auftakt']),
          fragen: _alle(z['fragen'], (f) => (id: f['id'] as String, text: _wort(f['text']), zeilen: _zeilen(f['zeilen']), gewinnt: f['gewinnt'] as String?, verliert: f['verliert'] == true)),
          gewinnt: z['gewinnt'] as String?,
        ),
      ),
      saetze: _alle(j['saetze'], (s) => (traut: s['traut'] == null ? null : FaktArt.values.byName(s['traut'] as String), text: _wort(s['text']), zeilen: _zeilen(s['zeilen']))),
      urteile: _alle(j['urteile'], (u) => (ab: u['ab'] as int, titel: _wort(u['titel']), zeilen: _zeilen(u['zeilen']))),
    );
  }
}

enum Prozessteil { halbe, zeugen, schluss, urteil }

/// Der Stand einer Verhandlung und ihre Regeln: wer schon überzeugt ist, welcher Satz dran ist, welche
/// Beweise schon beim Gericht liegen.
class Prozess extends ChangeNotifier {
  Prozess(this.v, {Json? stand}) {
    if (stand == null) return;
    List<String> liste(String k) => (stand[k] as List? ?? const []).cast<String>();
    gewonnen.addAll(liste('gewonnen'));
    _gespielt.addAll(liste('gespielt'));
    gerufen.addAll(liste('gerufen'));
    gesagt.addAll((stand['gesagt'] as List? ?? const []).cast<int>());
    runde = (stand['runde'] as int? ?? 0).clamp(0, v.halbe.length);
    _fehler = stand['fehler'] as int? ?? 0;
    hilfe = stand['hilfe'] == true;
  }

  final Verhandlung v;

  /// Überzeugte Stühle in der Reihenfolge, in der sie sich umgedreht haben.
  final List<String> gewonnen = [];
  final Set<String> _gespielt = {};
  final List<String> gerufen = [];
  final List<int> gesagt = [];
  int runde = 0;
  int _fehler = 0;

  /// Hat man sich für diesen Satz helfen lassen?
  bool hilfe = false;

  /// So oft darf ein Beweis danebenliegen, bevor das Gericht zum nächsten Punkt übergeht.
  static const versuche = 2;

  Json get stand => {'runde': runde, 'fehler': _fehler, 'hilfe': hilfe, 'gewonnen': gewonnen, 'gespielt': _gespielt.toList(), 'gerufen': gerufen, 'gesagt': gesagt};

  bool get frisch => runde == 0 && _fehler == 0 && gewonnen.isEmpty;

  Prozessteil get teil => runde < v.halbe.length
      ? Prozessteil.halbe
      : gerufen.length < v.aufrufe
          ? Prozessteil.zeugen
          : gesagt.length < Verhandlung.schluss
              ? Prozessteil.schluss
              : Prozessteil.urteil;

  HalberSatz get satz => v.halbe[runde];

  /// Was noch nicht beim Gericht liegt.
  List<Fakt> get hand => [for (final f in v.mappe) if (!_gespielt.contains(f.id)) f];

  Urteil get urteil => v.urteile.firstWhere((u) => gewonnen.length >= u.ab);

  /// Wen die Zeugen bewegen können, der wartet, solange noch andere derselben Art da sind.
  late final _spaet = {for (final z in v.zeugen) ...[z.gewinnt, for (final f in z.fragen) f.gewinnt]};

  List<Stuhl> _gewinne(FaktArt art, int zahl) {
    final offen = [for (final s in v.stuehle) if (s.traut == art && !gewonnen.contains(s.id)) s];
    final neu = [...offen.where((s) => !_spaet.contains(s.id)), ...offen.where((s) => _spaet.contains(s.id))].take(zahl).toList();
    gewonnen.addAll(neu.map((s) => s.id));
    return neu;
  }

  Stuhl? _verliere() => gewonnen.isEmpty ? null : _stuhl(gewonnen.removeLast());
  Stuhl _stuhl(String id) => v.stuehle.firstWhere((s) => s.id == id);

  void hilfGelesen() {
    hilfe = true;
    notifyListeners();
  }

  /// Legt einen Beweis an den halben Satz. Passt er, zählt er nach einem Fehlversuch oder mit Hilfe nur noch
  /// einfach; `antwort` ist `null`, wenn er nicht passt, `vorbei`, wenn das Gericht weitergeht.
  ({Ergaenzung? antwort, List<Stuhl> neu, bool vorbei}) lege(String fakt) {
    final antwort = satz.antworten.where((a) => a.fakt == fakt).firstOrNull;
    if (antwort == null) {
      final vorbei = ++_fehler >= versuche;
      if (vorbei) _naechster();
      notifyListeners();
      return (antwort: null, neu: const [], vorbei: vorbei);
    }
    _gespielt.add(fakt);
    final neu = _gewinne(v.mappe.firstWhere((f) => f.id == fakt).art, antwort.stark && _fehler == 0 && !hilfe ? 2 : 1);
    _naechster();
    notifyListeners();
    return (antwort: antwort, neu: neu, vorbei: true);
  }

  void _naechster() {
    runde++;
    _fehler = 0;
    hilfe = false;
  }

  /// Was ein Zeuge oder eine Frage an ihn bewirkt hat.
  ({Stuhl? neu, Stuhl? weg}) frage(Zeuge z, Zeugenfrage? f) {
    gerufen.add(z.person);
    final wer = f == null ? z.gewinnt : f.gewinnt;
    Stuhl? neu, weg;
    if (wer != null && !gewonnen.contains(wer)) {
      gewonnen.add(wer);
      neu = _stuhl(wer);
    }
    if (f?.verliert ?? false) weg = _verliere();
    notifyListeners();
    return (neu: neu, weg: weg);
  }

  ({Stuhl? neu, Stuhl? weg}) sage(int satz) {
    gesagt.add(satz);
    final art = v.saetze[satz].traut;
    final r = art == null ? (neu: null, weg: _verliere()) : (neu: _gewinne(art, 1).firstOrNull, weg: null);
    notifyListeners();
    return r;
  }
}
