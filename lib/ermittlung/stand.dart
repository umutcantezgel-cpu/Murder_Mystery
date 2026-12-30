import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'kapitel.dart';

/// Was ein Zug gebracht hat: Text zum Lesen und neue Fakten.
typedef Ertrag = ({List<Zeile> zeilen, List<Fakt> neu});

/// Der Stand eines Kapitels: was der Detektiv weiß und schon getan hat. Kennt
/// alle Regeln, aber keine Oberfläche. Wissen wächst nur; nichts geht verloren,
/// und kein Fehler versperrt den Weg. Fehler zählen nur für die Sterne.
class ErmittlungsStand extends ChangeNotifier {
  ErmittlungsStand(this.kapitel, {Set<String> gemeinsam = const {}, Map<String, Fakt> mitgebracht = const {}, Json? stand})
      : _gemeinsam = {...gemeinsam},
        _mitgebracht = Map.unmodifiable(mitgebracht) {
    _merkmale.addAll(mitgebracht.keys);
    if (stand != null) _lies(stand);
  }

  final Kapitel kapitel;
  final Set<String> _gemeinsam;
  final Map<String, Fakt> _mitgebracht;
  final Set<String> _merkmale = {};
  final Map<String, ({int runde, int geduld, Set<int> gehoert})> _verhoer = {};
  final Map<String, int> _nichts = {};
  final Map<String, int> _hilfen = {};
  final Map<String, Object?> _raetsel = {};
  final Map<String, int> _bericht = {};
  final Set<String> _ungelesen = {};
  int fehler = 0;

  /// Die Stelle für vier Hände ist geschafft (`lib/vierhaendig/`).
  static const haendeMerkmal = 'm_haende';
  int sekunden = 0;

  /// Ändert sich mit jedem Schritt: zeigt, ob seit dem letzten Blick etwas geschah.
  int get abdruck => Object.hash(_merkmale.length, _gemeinsam.length, _umgelegt.length, _hilfen.length, Object.hashAllUnordered([for (final v in _verhoer.values) (v.runde, v.gehoert.length)]));

  /// Derselbe Stand noch einmal, zum Ausprobieren.
  ErmittlungsStand doppel() => ErmittlungsStand(kapitel, gemeinsam: _gemeinsam, mitgebracht: _mitgebracht, stand: alsJson());

  /// Letzte Stelle des Detektivs auf der Karte.
  (double, double)? stelle;

  // --- Wissen ------------------------------------------------------------------

  bool weiss(String merkmal) => _merkmale.contains(merkmal) || _gemeinsam.contains(merkmal);

  /// Wächst mit allem, was man in diesem Kapitel erfährt oder nachliest. Bleibt es stehen, kommt man gerade nicht voran.
  int get fortschritt => _merkmale.length + hilfenGesamt;
  bool _gilt(List<String> wenn) => gilt(wenn, weiss);

  Fakt? fakt(String id) => kapitel.faktVon[id] ?? _mitgebracht[id];

  /// Notizbuch in der Reihenfolge der Funde.
  List<Fakt> get notizbuch => [for (final m in _merkmale) ?fakt(m)];

  /// Aus einem früheren Kapitel mitgebracht?
  bool mitgebracht(String id) => _mitgebracht.containsKey(id);

  bool neu(String id) => _ungelesen.contains(id);
  int get ungelesen => _ungelesen.length;
  void gelesen(String id) {
    if (_ungelesen.remove(id)) notifyListeners();
  }

  /// Merker über alle Akten, die dieses Kapitel gesetzt hat.
  Set<String> get neueMerker => {for (final m in _merkmale) if (m.startsWith('g_')) m};

  /// Fakten, die in spätere Kapitel mitkommen.
  List<Fakt> get bleibende => [for (final f in kapitel.fakten) if (f.bleibt && weiss(f.id)) f];

  /// Meldet jede gelesene Szene (Kennungen in `gemeinsam/szenen.dart`), damit
  /// andere in der Runde mitlesen können.
  void Function(String szene)? beiSzene;

  /// Die Szene, die gerade erzählt wird, mit derselben Kennung. Endet das Spiel mittendrin (am Handy
  /// schließt das System die App ungefragt), beginnt sie beim nächsten Mal noch einmal.
  String? offeneSzene;

  Ertrag _gib(List<String> gibt, List<Zeile> zeilen, {String? dazu, String? szene}) {
    final neu = <Fakt>[];
    if (dazu != null) _merkmale.add(dazu);
    // Was die anderen schon erlebt haben, bringt auch hier noch seine Funde mit.
    final nachgeholt = _verpasst.remove(dazu);
    if (zeilen.isNotEmpty) {
      offeneSzene = szene ?? dazu;
      if (offeneSzene case final s?) beiSzene?.call(s);
    }
    for (final g in gibt) {
      if (!_merkmale.add(g)) {
        if (nachgeholt && _ungelesen.contains(g)) neu.add(kapitel.faktVon[g]!);
        continue;
      }
      if (kapitel.faktVon[g] case final f?) {
        neu.add(f);
        _ungelesen.add(g);
      }
    }
    notifyListeners();
    return (zeilen: zeilen, neu: neu);
  }

  // --- Gemeinsam ermitteln -----------------------------------------------------

  /// Szenen, die nur die anderen gesehen haben.
  final Set<String> _verpasst = {};

  /// Ereignisse, die bei den anderen schon geschehen sind, in deren Reihenfolge.
  final List<String> _angekuendigt = [];

  Set<String> get merkmale => Set.unmodifiable(_merkmale);
  bool verpasst(String merkmal) => _verpasst.contains(merkmal);
  Iterable<String> get verpasste => _verpasst;

  /// Die Szene wurde nun auch hier gelesen.
  void gesehen(String merkmal) {
    if (_verpasst.remove(merkmal)) notifyListeners();
  }

  /// Übernimmt, was die anderen herausgefunden haben. Ein Ereignis gilt erst,
  /// wenn es auch hier gezeigt wurde. Zurück kommen neue Fakten, die nicht ohnehin
  /// gleich in einer Szene auftauchen.
  List<Fakt> uebernimm(Iterable<String> merkmale) {
    final neu = <Fakt>[], spaeter = <String>{};
    for (final m in merkmale) {
      if (m.startsWith('ereignis:')) {
        final e = kapitel.ereignisse.where((e) => 'ereignis:${e.id}' == m).firstOrNull;
        if (e == null || weiss(m) || _angekuendigt.contains(e.id)) continue;
        _angekuendigt.add(e.id);
        _verpasst.add(m);
        spaeter.addAll(e.gibt);
      } else if (_merkmale.add(m)) {
        if (kapitel.faktVon[m] case final f?) {
          neu.add(f);
          _ungelesen.add(m);
        }
        if (_istSzene(m)) _verpasst.add(m);
        if (_wahlZu(m) case (_, final o)?) spaeter.addAll(o.gibt);
      }
    }
    notifyListeners();
    return [for (final f in neu) if (!spaeter.contains(f.id)) f];
  }

  static bool _istSzene(String m) => const ['stelle:', 'griff:', 'ding:', 'gruss:', 'thema:', 'verhoer:', 'raetsel:', 'schluss:', 'geprueft:', 'wahl:'].any(m.startsWith);

  (Ereignis, WahlOption)? _wahlZu(String m) {
    if (!m.startsWith('wahl:')) return null;
    for (final e in kapitel.ereignisse) {
      for (final o in e.wahl?.optionen ?? const <WahlOption>[]) {
        if (m == 'wahl:${e.id}=${o.id}') return (e, o);
      }
    }
    return null;
  }

  /// Eine Entscheidung, die gefallen ist, deren Folgen man hier aber noch nicht gesehen hat.
  (Ereignis, WahlOption)? get entschieden {
    for (final m in _verpasst) {
      if (_wahlZu(m) case (final e, final o)? when weiss('ereignis:${e.id}')) return (e, o);
    }
    return null;
  }

  /// Was sich hin und her ändern kann: Verhör, Rätsel, Bericht, Möbel, Hilfen.
  Map<String, Object?> get wechselndes => {
        for (final e in _verhoer.entries) 'v:${e.key}': [e.value.runde, e.value.geduld, ...e.value.gehoert.toList()..sort()],
        for (final e in _raetsel.entries) 'r:${e.key}': e.value,
        for (final e in _bericht.entries) 'b:${e.key}': e.value,
        for (final d in _umgelegt) 'd:$d': true,
        for (final e in _hilfen.entries) 'h:${e.key}': e.value,
      };

  /// Setzt einen Eintrag aus [wechselndes]; `null` nimmt ihn weg.
  void setze(String eintrag, Object? wert) {
    final k = eintrag.substring(2);
    switch (eintrag.substring(0, 2)) {
      case 'v:':
        final v = kapitel.verhoere.where((v) => v.id == k).firstOrNull;
        if (wert is List && v != null && (wert[0] as int) < v.runden.length) {
          _verhoer[k] = (runde: wert[0] as int, geduld: wert[1] as int, gehoert: {...wert.skip(2).cast<int>()});
        } else {
          _verhoer.remove(k);
        }
      case 'r:':
        wert == null ? _raetsel.remove(k) : _raetsel[k] = wert;
      case 'b:':
        wert is int ? _bericht[k] = wert : _bericht.remove(k);
      case 'd:':
        wert == true ? _umgelegt.add(k) : _umgelegt.remove(k);
      case 'h:':
        if (wert is int) _hilfen[k] = math.max(wert, _hilfen[k] ?? 0);
    }
    notifyListeners();
  }

  /// Setzt ein Merkmal des Ablaufs (Vorspann gelesen).
  void merke(String merkmal) => _gib(const [], const [], dazu: merkmal);

  // --- Karte -------------------------------------------------------------------

  List<Stelle> get stellen => [for (final s in kapitel.stellen) if (_gilt(s.wenn)) s];

  /// Gibt es an der Stelle noch etwas zu tun?
  bool offen(Stelle s) => !weiss('stelle:${s.id}') || handgriffe(s).any((h) => !weiss('griff:${s.id}.${h.id}') && (h.braucht == null || weiss(h.braucht!)));

  List<Handgriff> handgriffe(Stelle s) => [for (final h in s.handgriffe) if (_gilt(h.wenn)) h];

  Ertrag untersuche(Stelle s) => _gib(s.gibt, s.text, dazu: 'stelle:${s.id}');

  bool griffGetan(Stelle s, Handgriff h) => weiss('griff:${s.id}.${h.id}');

  /// Führt einen Handgriff aus; ohne das Nötige kommt nur der Hinweis darauf.
  /// Ein Rätsel öffnet die Oberfläche selbst.
  Ertrag greife(Stelle s, Handgriff h) {
    if (h.braucht != null && !weiss(h.braucht!)) return (zeilen: [Zeile(h.fehlt ?? '')], neu: const []);
    if (h.raetsel != null && !weiss('raetsel:${h.raetsel}')) throw StateError('Rätsel ${h.raetsel} ist offen');
    return _gib(h.gibt, h.zeilen, dazu: 'griff:${s.id}.${h.id}');
  }

  // --- Möbel, Lampen, Türen ----------------------------------------------------

  /// Was nicht mehr so steht wie zu Beginn des Kapitels.
  final Set<String> _umgelegt = {};

  bool umgelegt(String ding) => _umgelegt.contains(ding);

  /// Räume und Möbel, die gerade auf der Karte fehlen.
  Set<String> get verborgen => {for (final MapEntry(:key, :value) in kapitel.verborgen.entries) if (!_gilt(value)) key};

  bool verschlossen(String ding) => switch (kapitel.dinge[ding]) { null => false, final d => !_gilt(d.schluessel) };

  /// Öffnet oder schließt, löscht oder zündet an. Verschlossenes gibt nicht nach.
  Ertrag benutze(String ding) {
    final d = kapitel.dinge[ding];
    if (verschlossen(ding)) return (zeilen: d!.fehlt, neu: const []);
    if (!_umgelegt.remove(ding)) _umgelegt.add(ding);
    if (d == null || weiss('ding:$ding')) {
      notifyListeners();
      return (zeilen: const [], neu: const []);
    }
    return _gib(d.gibt, d.zeilen, dazu: 'ding:$ding');
  }

  /// Wer gerade wo ist: die Plätze des Kapitels, verändert durch die Ereignisse.
  Map<String, Platz> get personen {
    final aus = {...kapitel.personen};
    for (final e in kapitel.ereignisse) {
      if (!weiss('ereignis:${e.id}')) continue;
      aus.addAll(e.personen);
      for (final o in e.wahl?.optionen ?? const <WahlOption>[]) {
        if (o.personen.isNotEmpty && weiss('wahl:${e.id}=${o.id}')) aus.addAll(o.personen);
      }
    }
    return {for (final e in aus.entries) if (e.value != null) e.key: e.value!};
  }

  Tageszeit get zeit {
    var z = kapitel.zeit;
    for (final e in kapitel.ereignisse) {
      if (e.zeit != null && weiss('ereignis:${e.id}')) z = e.zeit!;
    }
    return z;
  }

  /// Fällt gerade das Wetter der Akte? Ereignisse können es an- und abstellen.
  bool get wetter {
    var w = kapitel.wetter;
    for (final e in kapitel.ereignisse) {
      if (e.wetter != null && weiss('ereignis:${e.id}')) w = e.wetter!;
    }
    return w;
  }

  // --- Gespräche ---------------------------------------------------------------

  /// Das Gespräch, das gerade mit der Person möglich ist: Von mehreren gilt das
  /// letzte, dessen Bedingung erfüllt ist.
  Gespraech? gespraechMit(String person) => kapitel.gespraecheMit[person]?.where((g) => _gilt(g.wenn)).lastOrNull;

  List<Thema> themen(String person) => [for (final t in gespraechMit(person)?.themen ?? const <Thema>[]) if (_gilt(t.wenn)) t];

  bool gefragt(Thema t) => weiss('thema:${t.id}');

  bool gegruesst(String person) => switch ('gruss:${gespraechMit(person)?.id ?? person}') { final g => weiss(g) && !verpasst(g) };

  Ertrag gruesse(String person) => _gib(const [], gespraechMit(person)?.gruss ?? const [], dazu: 'gruss:${gespraechMit(person)?.id ?? person}');

  /// Hat die Person noch etwas Neues zu sagen, ohne dass man ihr etwas zeigt?
  bool hatNeues(String person) => themen(person).any((t) => !gefragt(t)) || verhoerMit(person) != null;

  Ertrag frage(Thema t) => _gib(t.gibt, t.zeilen, dazu: 'thema:${t.id}');

  /// Legt der Person einen Fakt vor.
  Ertrag zeige(String person, String faktId) {
    final g = gespraechMit(person);
    if (g == null) return (zeilen: const [], neu: const []);
    for (final (i, r) in g.reaktionen.indexed) {
      if (!r.fakten.contains(faktId) || !_gilt(r.wenn)) continue;
      final antwort = 'reaktion:${g.id}:$i:$faktId';
      _merkmale.add(antwort);
      return _gib(r.gibt, r.zeilen, dazu: 'gezeigt:$person:$faktId', szene: antwort);
    }
    final n = _nichts[person] = (_nichts[person] ?? -1) + 1;
    return _gib(const [], g.nichts.isEmpty ? const [] : [g.nichts[n % g.nichts.length]], dazu: 'gezeigt:$person:$faktId', szene: 'nichts:${g.id}:${g.nichts.isEmpty ? 0 : n % g.nichts.length}:$faktId');
  }

  /// Hat die Person zu dieser Karte etwas Eigenes zu sagen?
  bool antwortet(String person, String faktId) => gespraechMit(person)?.reaktionen.any((r) => r.fakten.contains(faktId) && _gilt(r.wenn)) ?? false;

  /// Hat die Person zu dieser Karte schon alles gesagt? Antwortet sie im jetzigen Gespräch anders als beim
  /// letzten Mal, gilt die Karte wieder als neu. Sonst stünde „Schon gezeigt“ auf der, die man gerade braucht.
  bool gezeigt(String person, String faktId) {
    if (!weiss('gezeigt:$person:$faktId')) return false;
    final g = gespraechMit(person);
    final i = g?.reaktionen.indexWhere((r) => r.fakten.contains(faktId) && _gilt(r.wenn)) ?? -1;
    return i < 0 || weiss('reaktion:${g!.id}:$i:$faktId');
  }

  // --- Verhör ------------------------------------------------------------------

  /// Das Verhör, das mit dieser Person gerade ansteht.
  Verhoer? verhoerMit(String person) => kapitel.verhoere.where((v) => v.person == person && !weiss('verhoer:${v.id}') && _gilt(v.wenn)).firstOrNull;

  ({int runde, int geduld, Set<int> gehoert}) verhoerStand(Verhoer v) => _verhoer[v.id] ?? (runde: 0, geduld: v.geduld, gehoert: const {});

  Ertrag nachhaken(Verhoer v, int satz) {
    final st = verhoerStand(v);
    final b = v.runden[st.runde].behauptungen[satz];
    _verhoer[v.id] = (runde: st.runde, geduld: st.geduld, gehoert: {...st.gehoert, satz});
    return _gib(b.gibt, b.mehr, szene: 'mehr:${v.id}:${st.runde}:$satz');
  }

  /// Hält der Person den Fakt gegen ihren Satz. `gebrochen`: Die Runde ist gewonnen,
  /// `fertig`: das Verhör auch. Ist die Geduld am Ende, beginnt die Runde von vorn.
  ({Ertrag ertrag, bool gebrochen, bool fertig, bool abbruch}) widersprich(Verhoer v, int satz, String faktId) {
    final st = verhoerStand(v);
    final b = v.runden[st.runde].behauptungen[satz];
    if (b.bricht.contains(faktId)) {
      final fertig = st.runde + 1 >= v.runden.length;
      if (fertig) {
        _verhoer.remove(v.id);
        return (ertrag: _gib([...b.gibt, ...v.gibt], [...b.bruch, ...v.ende], dazu: 'verhoer:${v.id}', szene: 'bruch:${v.id}:${st.runde}:$satz'), gebrochen: true, fertig: true, abbruch: false);
      }
      _verhoer[v.id] = (runde: st.runde + 1, geduld: math.min(v.geduld, st.geduld + 1), gehoert: const {});
      return (ertrag: _gib(b.gibt, b.bruch, szene: 'bruch:${v.id}:${st.runde}:$satz'), gebrochen: true, fertig: false, abbruch: false);
    }
    fehler++;
    _merkmale.add('daneben:${v.id}');
    final geduld = st.geduld - 1;
    if (geduld <= 0) {
      _verhoer[v.id] = (runde: st.runde, geduld: v.geduld, gehoert: st.gehoert);
      return (ertrag: _gib(const [], v.abbruch, szene: 'abbruch:${v.id}'), gebrochen: false, fertig: false, abbruch: true);
    }
    _verhoer[v.id] = (runde: st.runde, geduld: geduld, gehoert: st.gehoert);
    return (ertrag: _gib(const [], v.falsch.isEmpty ? const [] : [v.falsch[fehler % v.falsch.length]], szene: 'falsch:${v.id}:${v.falsch.isEmpty ? 0 : fehler % v.falsch.length}'), gebrochen: false, fertig: false, abbruch: false);
  }

  // --- Schriftstücke, Rätsel, Schlüsse -----------------------------------------

  bool geprueft(String faktId) => weiss('geprueft:$faktId');
  bool pruefbar(String faktId) => switch (fakt(faktId)?.pruefung) { null => false, final p => !geprueft(faktId) && _gilt(p.wenn) };

  /// Streicht Zeilen an; `null`, wenn es nicht genau die richtigen sind.
  Ertrag? pruefe(String faktId, Set<int> zeilen) {
    final p = fakt(faktId)!.pruefung!;
    if (!setEquals(zeilen, p.loesung)) {
      fehler++;
      notifyListeners();
      return null;
    }
    return _gib(p.gibt, [Zeile(p.text)], dazu: 'geprueft:$faktId');
  }

  bool raetselGeloest(String id) => weiss('raetsel:$id');

  /// [r] ist gelöst; [gefunden] nennt, was bei einem Handgriff zutage kam.
  Ertrag loese(Raetsel r, {Set<String> gefunden = const {}}) {
    _raetsel.remove(r.id);
    return _gib([...r.gibt, for (final f in gefunden) ...?r.funde[f]], r.geloest, dazu: 'raetsel:${r.id}');
  }

  /// Beim Belauschen oder Folgen bemerkt worden: Die Leute erinnern sich daran
  /// (`wenn=entdeckt:<rätsel>`), der Weg bleibt trotzdem offen.
  void entdeckt(String raetsel) {
    fehler++;
    merke('entdeckt:$raetsel');
  }

  /// Zwischenstand eines Rätsels, damit nichts verloren geht.
  Object? raetselStand(String id) => _raetsel[id];
  void merkeRaetsel(String id, Object? stand) => _raetsel[id] = stand;

  /// Verbindet Fakten; `null`, wenn sich daraus nichts ergibt.
  Ertrag? verbinde(Set<String> fakten) {
    for (final s in kapitel.schluesse) {
      if (setEquals(s.aus, fakten)) return _gib(s.gibt, s.zeilen, dazu: 'schluss:${_schluessel(s)}');
    }
    fehler++;
    notifyListeners();
    return null;
  }

  /// Gehören die [fakten] zu einem Schluss, dem noch etwas fehlt?
  bool fehltNoch(Set<String> fakten) => kapitel.schluesse.any((s) => !verbunden(s) && s.aus.length > fakten.length && s.aus.containsAll(fakten));

  static String _schluessel(Schluss s) => (s.aus.toList()..sort()).join('+');
  bool verbunden(Schluss s) => weiss('schluss:${_schluessel(s)}');

  /// Schlüsse, für die alles im Notizbuch steht.
  int get offeneSchluesse => kapitel.schluesse.where((s) => !verbunden(s) && s.aus.every(weiss)).length;

  // --- Ziele und Hilfe ---------------------------------------------------------

  List<Ziel> get ziele => [for (final z in kapitel.ziele) if (_gilt(z.wenn)) z];
  bool erreicht(Ziel z) => _gilt(z.fertig);

  /// Schon gelesene Hilfen eines Ziels.
  List<String> hilfen(Ziel z) => z.hilfen.take(_hilfen[z.id] ?? 0).toList();
  bool mehrHilfe(Ziel z) => (_hilfen[z.id] ?? 0) < z.hilfen.length;
  void hilf(Ziel z) {
    if (!mehrHilfe(z)) return;
    _hilfen[z.id] = (_hilfen[z.id] ?? 0) + 1;
    notifyListeners();
  }

  /// Alle Hilfen gelesen und noch einmal gefragt: Dann steht der nächste Schritt da, bis das Ziel erreicht ist.
  bool gefuehrt(Ziel z) => (_hilfen[z.id] ?? 0) > z.hilfen.length;
  void fuehre(Ziel z) {
    _hilfen[z.id] = z.hilfen.length + 1;
    notifyListeners();
  }

  /// Hilfen eines Rätsels, eines Verhörs oder des Berichts.
  int hilfenGelesen(String id) => _hilfen[id] ?? 0;
  void hilfGelesen(String id) {
    _hilfen[id] = (_hilfen[id] ?? 0) + 1;
    notifyListeners();
  }

  int get hilfenGesamt => _hilfen.values.fold(0, (a, b) => a + b);

  // --- Goldenes Siegel ---------------------------------------------------------

  /// Mit diesem Fehler bricht das Siegel; eine Hilfe bricht es sofort.
  static const siegelFehler = 3;
  static const siegelMerkmal = 'siegel:gold';

  /// Liegt auf diesem Kapitel ein Siegel, heil oder nicht?
  bool get mitSiegel => weiss(siegelMerkmal);
  int get siegelRisse => !mitSiegel ? 0 : (hilfenGesamt > 0 ? siegelFehler : math.min(fehler, siegelFehler));
  bool get siegelHeil => mitSiegel && siegelRisse < siegelFehler;

  // --- Ereignisse, Bericht, Ende -----------------------------------------------

  /// Was als Nächstes geschieht. Eine offene Wahl geht vor: Sie gehört zu dem, was eben erzählt wurde.
  Ereignis? get anstehend => offeneWahl == null ? folgendes : null;

  /// Wie [anstehend], auch wenn noch eine Wahl offen ist.
  Ereignis? get folgendes =>
      _angekuendigt.isNotEmpty ? kapitel.ereignisse.where((e) => e.id == _angekuendigt.first).first : kapitel.ereignisse.where((e) => !weiss('ereignis:${e.id}') && _gilt(e.wenn)).firstOrNull;

  Ertrag geschieht(Ereignis e) {
    _angekuendigt.remove(e.id);
    return _gib(e.gibt, e.zeilen, dazu: 'ereignis:${e.id}');
  }

  Ertrag waehle(Ereignis e, WahlOption o) => _gib(o.gibt, o.zeilen, dazu: 'wahl:${e.id}=${o.id}');

  /// Eine Wahl, die nach einem Neustart noch offen ist.
  Ereignis? get offeneWahl =>
      kapitel.ereignisse.where((e) => e.wahl != null && weiss('ereignis:${e.id}') && !e.wahl!.optionen.any((o) => weiss('wahl:${e.id}=${o.id}'))).firstOrNull;

  bool get berichtOffen => switch (kapitel.bericht) { null => false, final b => !weiss('bericht') && _gilt(b.wenn) };

  List<(int, Wort)> woerter(String liste) => [
        for (final (i, w) in (kapitel.bericht?.listen[liste] ?? const <Wort>[]).indexed)
          if (_gilt(w.wenn)) (i, w),
      ];

  int? eingesetzt(String luecke) => _bericht[luecke];
  void setzeEin(String luecke, int? wort) {
    if (wort == null) {
      _bericht.remove(luecke);
    } else {
      _bericht[luecke] = wort;
    }
    notifyListeners();
  }

  bool get berichtVoll => kapitel.bericht!.luecken.keys.every(_bericht.containsKey);

  /// Wie viele Lücken falsch sind; bei 0 ist der Bericht fertig.
  int reicheEin() {
    final b = kapitel.bericht!;
    final falsch = b.luecken.entries.where((e) => _bericht[e.key] != e.value.wort).length;
    if (falsch == 0) {
      _gib(b.gibt, const [], dazu: 'bericht');
    } else {
      fehler++;
      notifyListeners();
    }
    return falsch;
  }

  /// Der Fall des Kapitels ist gelöst; vielleicht geschieht danach noch etwas.
  bool get geschafft => _gilt(kapitel.ende.isEmpty ? const ['bericht'] : kapitel.ende);

  bool get zuEnde => geschafft && anstehend == null && offeneWahl == null && entschieden == null;

  /// Fakten am Rand: gefunden und gesamt.
  (int, int) get amRand => (kapitel.fakten.where((f) => f.amRand && weiss(f.id)).length, kapitel.fakten.where((f) => f.amRand).length);

  /// Ein bis drei Sterne: einer fürs Lösen, einer für wenige Fehler und Hilfen, einer für Gründlichkeit.
  int get sterne {
    final (da, alle) = amRand;
    // Wer zu zweit angepackt hat, dem verzeiht der Bericht einmal etwas.
    return 1 + (fehler + hilfenGesamt <= (weiss(haendeMerkmal) ? 7 : 6) ? 1 : 0) + (da * 4 >= alle * 3 ? 1 : 0);
  }

  // --- Speichern ---------------------------------------------------------------

  Json alsJson() => {
        'merkmale': _merkmale.toList(),
        if (_ungelesen.isNotEmpty) 'ungelesen': _ungelesen.toList(),
        if (_verpasst.isNotEmpty) 'verpasst': _verpasst.toList(),
        if (_angekuendigt.isNotEmpty) 'angekuendigt': _angekuendigt,
        if (_verhoer.isNotEmpty) 'verhoer': {for (final e in _verhoer.entries) e.key: [e.value.runde, e.value.geduld, ...e.value.gehoert]},
        if (_hilfen.isNotEmpty) 'hilfen': _hilfen,
        if (_raetsel.isNotEmpty) 'raetsel': _raetsel,
        if (_bericht.isNotEmpty) 'bericht': _bericht,
        if (_umgelegt.isNotEmpty) 'dinge': _umgelegt.toList(),
        'fehler': fehler,
        'sekunden': sekunden,
        'szene': ?offeneSzene,
        if (stelle case (final x, final y)) 'stelle': [x, y],
      };

  /// Der Weg durch das gelöste Kapitel, in der Reihenfolge des Erlebten (`MetaStore.verlauf`).
  Json get verlauf => {'merkmale': _merkmale.toList(), if (_hilfen.isNotEmpty) 'hilfen': _hilfen, 'fehler': fehler, 'sekunden': sekunden};

  /// Der Stand im [verlauf], in dem das Ereignis [ereignis] schon erzählt, aber noch nichts entschieden
  /// ist; `null`, wenn dieser Weg daran nicht vorbeikam. Das Siegel bleibt liegen: Es gilt nur für einen
  /// Durchgang von vorn.
  static Json? abzweig(Json? verlauf, String ereignis) {
    final m = (verlauf?['merkmale'] as List?)?.cast<String>() ?? const [];
    final bis = m.indexWhere((x) => x.startsWith('wahl:$ereignis='));
    if (bis < 0 || !m.take(bis).contains('ereignis:$ereignis')) return null;
    return {...verlauf!, 'merkmale': [for (final x in m.take(bis)) if (x != siegelMerkmal) x]};
  }

  /// Liest einen gespeicherten Stand. Er kann aus einer älteren Fassung des Kapitels stammen: Was
  /// nicht mehr passt, fällt einzeln weg, damit es nie das ganze Kapitel versperrt.
  void _lies(Json j) {
    void teil(String name, void Function(Object wert) lies) {
      final wert = j[name];
      if (wert == null) return;
      try {
        lies(wert);
      } catch (e) {
        debugPrint('Ermittlung ${kapitel.id}: „$name“ im Stand passt nicht mehr ($e)');
      }
    }

    void namen(String name, void Function(Iterable<String>) nimm) => teil(name, (w) => nimm((w as List).whereType<String>()));
    namen('merkmale', _merkmale.addAll);
    namen('ungelesen', (ids) => _ungelesen.addAll(ids.where((id) => fakt(id) != null)));
    namen('verpasst', _verpasst.addAll);
    namen('angekuendigt', (ids) => _angekuendigt.addAll(ids.where((id) => kapitel.ereignisse.any((e) => e.id == id))));
    namen('dinge', _umgelegt.addAll);
    teil('verhoer', (w) {
      for (final e in (w as Map).entries) {
        final l = (e.value as List).cast<int>();
        final v = kapitel.verhoere.where((v) => v.id == e.key).firstOrNull;
        if (v != null && l[0] < v.runden.length) _verhoer[v.id] = (runde: l[0], geduld: l[1], gehoert: {...l.skip(2)});
      }
    });
    teil('hilfen', (w) => _hilfen.addAll((w as Map).cast()));
    teil('raetsel', (w) => _raetsel.addAll((w as Map).cast()));
    teil('bericht', (w) {
      for (final MapEntry(key: luecke, value: wort) in (w as Map).cast<String, int>().entries) {
        final liste = kapitel.bericht?.listen[kapitel.bericht!.luecken[luecke]?.liste];
        if (liste != null && wort >= 0 && wort < liste.length) _bericht[luecke] = wort;
      }
    });
    teil('fehler', (w) => fehler = (w as num).toInt());
    teil('sekunden', (w) => sekunden = (w as num).toInt());
    teil('szene', (w) => offeneSzene = w as String);
    if (j['stelle'] case [final num x, final num y]) stelle = (x.toDouble(), y.toDouble());
  }
}
