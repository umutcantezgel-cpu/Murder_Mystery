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
  int sekunden = 0;

  /// Letzte Stelle des Detektivs auf der Karte.
  (double, double)? stelle;

  // --- Wissen ------------------------------------------------------------------

  bool weiss(String merkmal) => _merkmale.contains(merkmal) || _gemeinsam.contains(merkmal);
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

  Ertrag _gib(List<String> gibt, List<Zeile> zeilen, {String? dazu}) {
    final neu = <Fakt>[];
    if (dazu != null) _merkmale.add(dazu);
    for (final g in gibt) {
      if (!_merkmale.add(g)) continue;
      if (kapitel.faktVon[g] case final f?) {
        neu.add(f);
        _ungelesen.add(g);
      }
    }
    notifyListeners();
    return (zeilen: zeilen, neu: neu);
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
      if (weiss('ereignis:${e.id}')) aus.addAll(e.personen);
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

  // --- Gespräche ---------------------------------------------------------------

  /// Das Gespräch, das gerade mit der Person möglich ist: Von mehreren gilt das
  /// letzte, dessen Bedingung erfüllt ist.
  Gespraech? gespraechMit(String person) => kapitel.gespraecheMit[person]?.where((g) => _gilt(g.wenn)).lastOrNull;

  List<Thema> themen(String person) => [for (final t in gespraechMit(person)?.themen ?? const <Thema>[]) if (_gilt(t.wenn)) t];

  bool gefragt(Thema t) => weiss('thema:${t.id}');

  bool gegruesst(String person) => weiss('gruss:${gespraechMit(person)?.id ?? person}');

  Ertrag gruesse(String person) => _gib(const [], gespraechMit(person)?.gruss ?? const [], dazu: 'gruss:${gespraechMit(person)?.id ?? person}');

  /// Hat die Person noch etwas Neues zu sagen, ohne dass man ihr etwas zeigt?
  bool hatNeues(String person) => themen(person).any((t) => !gefragt(t)) || verhoerMit(person) != null;

  Ertrag frage(Thema t) => _gib(t.gibt, t.zeilen, dazu: 'thema:${t.id}');

  /// Legt der Person einen Fakt vor.
  Ertrag zeige(String person, String faktId) {
    final g = gespraechMit(person);
    if (g == null) return (zeilen: const [], neu: const []);
    for (final r in g.reaktionen) {
      if (r.fakten.contains(faktId) && _gilt(r.wenn)) return _gib(r.gibt, r.zeilen, dazu: 'gezeigt:$person:$faktId');
    }
    final n = _nichts[person] = (_nichts[person] ?? -1) + 1;
    return _gib(const [], g.nichts.isEmpty ? const [] : [g.nichts[n % g.nichts.length]], dazu: 'gezeigt:$person:$faktId');
  }

  bool gezeigt(String person, String faktId) => weiss('gezeigt:$person:$faktId');

  // --- Verhör ------------------------------------------------------------------

  /// Das Verhör, das mit dieser Person gerade ansteht.
  Verhoer? verhoerMit(String person) => kapitel.verhoere.where((v) => v.person == person && !weiss('verhoer:${v.id}') && _gilt(v.wenn)).firstOrNull;

  ({int runde, int geduld, Set<int> gehoert}) verhoerStand(Verhoer v) => _verhoer[v.id] ?? (runde: 0, geduld: v.geduld, gehoert: const {});

  Ertrag nachhaken(Verhoer v, int satz) {
    final st = verhoerStand(v);
    final b = v.runden[st.runde].behauptungen[satz];
    _verhoer[v.id] = (runde: st.runde, geduld: st.geduld, gehoert: {...st.gehoert, satz});
    return _gib(b.gibt, b.mehr);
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
        return (ertrag: _gib([...b.gibt, ...v.gibt], [...b.bruch, ...v.ende], dazu: 'verhoer:${v.id}'), gebrochen: true, fertig: true, abbruch: false);
      }
      _verhoer[v.id] = (runde: st.runde + 1, geduld: math.min(v.geduld, st.geduld + 1), gehoert: const {});
      return (ertrag: _gib(b.gibt, b.bruch), gebrochen: true, fertig: false, abbruch: false);
    }
    fehler++;
    final geduld = st.geduld - 1;
    if (geduld <= 0) {
      _verhoer[v.id] = (runde: st.runde, geduld: v.geduld, gehoert: st.gehoert);
      return (ertrag: _gib(const [], v.abbruch), gebrochen: false, fertig: false, abbruch: true);
    }
    _verhoer[v.id] = (runde: st.runde, geduld: geduld, gehoert: st.gehoert);
    return (ertrag: _gib(const [], v.falsch.isEmpty ? const [] : [v.falsch[fehler % v.falsch.length]]), gebrochen: false, fertig: false, abbruch: false);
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

  /// Hilfen eines Rätsels, eines Verhörs oder des Berichts.
  int hilfenGelesen(String id) => _hilfen[id] ?? 0;
  void hilfGelesen(String id) {
    _hilfen[id] = (_hilfen[id] ?? 0) + 1;
    notifyListeners();
  }

  int get hilfenGesamt => _hilfen.values.fold(0, (a, b) => a + b);

  // --- Ereignisse, Bericht, Ende -----------------------------------------------

  /// Was als Nächstes geschieht.
  Ereignis? get anstehend => kapitel.ereignisse.where((e) => !weiss('ereignis:${e.id}') && _gilt(e.wenn)).firstOrNull;

  Ertrag geschieht(Ereignis e) => _gib(e.gibt, e.zeilen, dazu: 'ereignis:${e.id}');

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

  bool get zuEnde => _gilt(kapitel.ende.isEmpty ? const ['bericht'] : kapitel.ende) && anstehend == null && offeneWahl == null;

  /// Fakten am Rand: gefunden und gesamt.
  (int, int) get amRand => (kapitel.fakten.where((f) => f.amRand && weiss(f.id)).length, kapitel.fakten.where((f) => f.amRand).length);

  /// Ein bis drei Sterne: einer fürs Lösen, einer für wenige Fehler und Hilfen, einer für Gründlichkeit.
  int get sterne {
    final (da, alle) = amRand;
    return 1 + (fehler + hilfenGesamt <= 6 ? 1 : 0) + (da * 4 >= alle * 3 ? 1 : 0);
  }

  // --- Speichern ---------------------------------------------------------------

  Json alsJson() => {
        'merkmale': _merkmale.toList(),
        if (_ungelesen.isNotEmpty) 'ungelesen': _ungelesen.toList(),
        if (_verhoer.isNotEmpty) 'verhoer': {for (final e in _verhoer.entries) e.key: [e.value.runde, e.value.geduld, ...e.value.gehoert]},
        if (_hilfen.isNotEmpty) 'hilfen': _hilfen,
        if (_raetsel.isNotEmpty) 'raetsel': _raetsel,
        if (_bericht.isNotEmpty) 'bericht': _bericht,
        if (_umgelegt.isNotEmpty) 'dinge': _umgelegt.toList(),
        'fehler': fehler,
        'sekunden': sekunden,
        if (stelle case (final x, final y)) 'stelle': [x, y],
      };

  void _lies(Json j) {
    _merkmale.addAll((j['merkmale'] as List? ?? const []).cast<String>());
    _ungelesen.addAll((j['ungelesen'] as List? ?? const []).cast<String>());
    _umgelegt.addAll((j['dinge'] as List? ?? const []).cast<String>());
    for (final e in ((j['verhoer'] as Map?) ?? const {}).entries) {
      final l = (e.value as List).cast<int>();
      final v = kapitel.verhoere.where((v) => v.id == e.key).firstOrNull;
      if (v != null && l[0] < v.runden.length) _verhoer[v.id] = (runde: l[0], geduld: l[1], gehoert: {...l.skip(2)});
    }
    _hilfen.addAll(((j['hilfen'] as Map?) ?? const {}).cast<String, int>());
    _raetsel.addAll(((j['raetsel'] as Map?) ?? const {}).cast<String, Object?>());
    _bericht.addAll(((j['bericht'] as Map?) ?? const {}).cast<String, int>());
    fehler = (j['fehler'] as num?)?.toInt() ?? 0;
    sekunden = (j['sekunden'] as num?)?.toInt() ?? 0;
    if (j['stelle'] case [final num x, final num y]) stelle = (x.toDouble(), y.toDouble());
  }
}
