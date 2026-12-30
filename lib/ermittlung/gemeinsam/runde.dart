import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart';

import '../kapitel.dart';
import '../stand.dart';
import 'abgleich.dart';
import 'zugfolge.dart';

/// Unter dieser Kennung liegt der Stand, den eine Runde in [kapitel] hat.
String rundenPlatz(String kapitel) => '$kapitel@runde';

/// Kurze Zurufe, wenn man nicht nebenbei telefoniert.
enum Zuruf { schau, komm, gefunden, luegt, warte, gut }

/// Jemand anderes in der Runde, so wie dieses Gerät ihn sieht.
class Mitspieler {
  Mitspieler(this.id);

  /// Name und Aussehen aus einem Profil, das von außen kommt.
  static (String, LookDef) profil(Map<String, Object?> p) => (
        switch (p['name']) { final String n when n.trim().isNotEmpty => String.fromCharCodes(n.trim().runes.take(24)), _ => '?' },
        switch (p['look']) { final Map<Object?, Object?> j => LookDef.fromJson(j.cast<String, dynamic>()), _ => const LookDef() },
      );

  final String id;
  String name = '';
  LookDef look = const LookDef();
  bool da = false;

  /// Nummer der Farbe für Namensschild und Zeichen, je Runde verschieden.
  int farbe = 1;

  /// Kachel und Blickrichtung; `null`, solange die Person kein Kapitel offen hat.
  (double, double, double)? wo;
  String? raum;

  /// Was die Person gerade tut: `verhoer:<id>`, `gespraech:<person>`,
  /// `raetsel:<id>`, `bericht`, `liest` oder `null`.
  String? tut;

  /// Beweis, den die Person im Verhör [tut] gerade hochhält, und der Satz, über dem er schwebt.
  /// Vor Gericht auch die Antwort, die sie nehmen würde.
  ({String fakt, int? satz})? karte;

  /// Was die Person vom Beweis hält, den man gerade selbst hochhält.
  ({String fakt, bool ja})? nicken;

  /// Kapitel, in dem die Person ist.
  String? kapitel;

  Zuruf? zuruf;
  DateTime zurufSeit = DateTime.fromMillisecondsSinceEpoch(0);

  /// Was die Person am Treffpunkt gern spielen würde ([RundenKapitel.id]).
  String? wunsch;

  /// Kein Mensch, sondern ein großer Bildschirm.
  bool buehne = false;

  /// Stimme zur laufenden Entscheidung: Ereignis und Option.
  (String, String)? stimme;
}

/// Das Kapitel, das die Runde gerade spielt. [lauf] unterscheidet einen neuen
/// Anfang von einem alten Stand desselben Kapitels.
class RundenKapitel {
  const RundenKapitel({required this.id, required this.lauf, required this.mitgenommen, required this.merker});
  RundenKapitel.aus(Json j)
      : id = j['id'] as String,
        lauf = j['lauf'] as String,
        mitgenommen = {...(j['mit'] as List).cast<String>()},
        merker = {...(j['merker'] as List).cast<String>()};
  final String id, lauf;

  /// Was der Gastgeber aus früheren Kapiteln mitbringt; gilt für alle.
  final Set<String> mitgenommen, merker;

  /// Eine Verhandlung statt eines Kapitels; [mitgenommen] sind dann die Beweise, die der Gastgeber dabeihat.
  static const _gericht = 'gericht:';
  static String gerichtId(String akte) => '$_gericht$akte';
  static String? gerichtAus(String? id) => id != null && id.startsWith(_gericht) ? id.substring(_gericht.length) : null;

  /// Statt eines Kapitels: „Reihum der Dieb“ im Puppenhaus und die Partyspiele, siehe `Partyspiel`.
  static const puppenhaus = 'puppenhaus', bunterabend = 'bunterabend', alibi = 'alibi', augenzeuge = 'augenzeuge', kabinett = 'kabinett', unruh = 'unruh', geruecht = 'geruecht', maulwurf = 'maulwurf', vogelfrei = 'vogelfrei', fuchsjagd = 'fuchsjagd', gesucht = 'gesucht', hotel = 'hotel', rueckwaerts = 'rueckwaerts', butler = 'butler';
  factory RundenKapitel.spiel(String id) => RundenKapitel(id: id, lauf: Ermittlungsrunde.neuerLauf(), mitgenommen: const {}, merker: const {});

  /// Eine Folge von „Auf Sendung“, an der alle zusammen die Geräusche machen.
  static const _funk = 'sendung:';
  static String sendungId(int nr) => '$_funk$nr';
  static int? sendungAus(String? id) => id != null && id.startsWith(_funk) ? int.tryParse(id.substring(_funk.length)) : null;
  factory RundenKapitel.sendung(int nr) => RundenKapitel(id: sendungId(nr), lauf: Ermittlungsrunde.neuerLauf(), mitgenommen: const {}, merker: const {});

  /// So viele passen hinein. In der Fuchsjagd flieht einer, bis zu vier sitzen in den Peilwagen.
  static int plaetze(String? id) => switch (id) { bunterabend || alibi || augenzeuge || kabinett || unruh || geruecht || butler => 8, maulwurf || gesucht => 12, hotel => 10, vogelfrei => 6, fuchsjagd => 5, _ => 4 };

  /// Die Akte, die verhandelt wird, sonst `null`.
  String? get gericht => gerichtAus(id);

  Json alsJson() => {'id': id, 'lauf': lauf, 'mit': mitgenommen.toList(), 'merker': merker.toList()};
}

/// Ein Wurf entscheidet, wenn die Runde sich nicht einig ist.
typedef Streitwurf = ({String ereignis, Map<String, int> augen, String option});

typedef Winkhoerer = void Function(String von, Object? was);

/// Leute, die zusammen spielen, jeder am eigenen Gerät: ein Kapitel zu viert, „Das falsche Alibi“ zu acht.
/// Lebt über Seiten und Kapitel hinweg; [laufend] ist die Runde dieses Geräts.
class Ermittlungsrunde extends ChangeNotifier {
  Ermittlungsrunde(this.gruppe, {required String name, required LookDef look, this.buehne = false, math.Random? zufall})
      : _zufall = zufall ?? math.Random(),
        ichName = name,
        ichLook = look {
    gruppe.pulsInhalt = _puls;
    _abos
      ..add(gruppe.leute.listen(_leute))
      ..add(gruppe.post.listen((p) => _post(p.von, p.inhalt)))
      ..add(gruppe.pulse.listen((p) => _pulsVon(p.von, p.inhalt)))
      ..add(gruppe.platz.listen((_) => notifyListeners()))
      ..add(gruppe.klopfende.listen((draussen) {
        notifyListeners();
        // Am Fernseher sitzt niemand, der jemanden hereinlassen könnte. Wer den Code sieht, steht im selben Zimmer.
        if (!buehne || !gastgeber || draussen.isEmpty) return;
        scheduleMicrotask(() => [for (final g in draussen) g.id].forEach(gruppe.aufnehmen));
      }))
      ..add(gruppe.verbunden.listen((v) {
        verbunden = v;
        notifyListeners();
      }));
  }

  /// Die Runde, in der dieses Gerät gerade sitzt.
  static final ValueNotifier<Ermittlungsrunde?> laufend = ValueNotifier(null);

  static Json profil(String name, LookDef look, {bool buehne = false}) => {'name': name, if (buehne) 'b': 1, 'look': {'coat': look.coat, 'hat': look.hat, 'skin': look.skin, 'hair': look.hair, 'gender': ?look.gender, 'clothing': ?look.clothing, 'feature': ?look.feature, 'build': look.build, 'outfit': look.outfit, 'headColor': ?look.headColor}};

  final Gruppe gruppe;

  /// Dieses Gerät ist die große Bühne, etwa der Fernseher: Es zeigt, was alle sehen dürfen, und spielt nicht mit
  /// (`lib/grosse_buehne/`).
  final bool buehne;
  final String ichName;
  final LookDef ichLook;
  final math.Random _zufall;
  final List<StreamSubscription<Object?>> _abos = [];
  final Map<String, Mitspieler> _mit = {};
  bool verbunden = true;

  String get ich => gruppe.ich;

  /// Alle sitzen vor diesem einen Gerät und reichen es weiter, siehe `Reihumrunde`.
  bool get einGeraet => false;
  bool get gastgeber => gruppe.gastgeber;
  List<Mitspieler> get mitspieler => [for (final m in _mit.values) if (!m.buehne) m];
  List<Mitspieler> get anwesend => [for (final m in _mit.values) if (m.da && !m.buehne) m];

  /// Steht irgendwo in der Runde eine Bühne? Dann kommt der Ton von dort, und die Handys halten sich zurück.
  bool get hatBuehne => buehne || _mit.values.any((m) => m.da && m.buehne && (kapitel == null || m.kapitel == kapitel!.id));

  /// Aus diesem Gerät kommen Kapelle und Ansagen, damit sie in einem Zimmer nicht aus allen zugleich kommen.
  bool get fuehrtKlang => buehne || !hatBuehne && gastgeber;

  /// Hat die Bühne eingeladen, muss eine der Personen das Spiel einstellen.
  bool get wirtIstBuehne => gastgeber ? buehne : wer(_gastgeberId ?? '')?.buehne ?? false;

  /// So viele Geräte dürfen in den Raum: für jeden Platz am Tisch eins, und die Bühnen.
  int plaetze(String? id) => RundenKapitel.plaetze(id) + (buehne ? 1 : 0) + _mit.values.where((m) => m.buehne).length;

  /// Wer gerade im selben Kapitel ist; nur sie stimmen mit ab.
  List<Mitspieler> get imKapitel => [for (final m in anwesend) if (m.kapitel != null && m.kapitel == kapitel?.id) m];

  /// Raumcode zum Vorlesen: `ABC-DEF`.
  String get codeSchoen => gruppe.code.length == 6 ? '${gruppe.code.substring(0, 3)}-${gruppe.code.substring(3)}' : gruppe.code;

  /// Wer die Runde eröffnet hat, sofern schon bekannt.
  String get gastgeberName => gastgeber ? ichName : wer(_gastgeberId ?? '')?.name ?? '';
  Mitspieler? wer(String id) => _mit[id];
  String nameVon(String id) => id == ich ? ichName : _mit[id]?.name ?? '';

  /// Eigene Farbnummer.
  int farbe = 0;

  // --- Leute ---------------------------------------------------------------------

  void _leute(List<GruppenMitglied> l) {
    for (final m in l) {
      final x = _mit[m.id] ??= Mitspieler(m.id);
      final neuDa = m.da && !x.da;
      final (name, look) = Mitspieler.profil(m.profil);
      x
        ..name = name
        ..look = look
        ..buehne = m.profil['b'] == 1;
      if (!m.da) x.stimme = null;
      if (x.da != m.da) (m.da ? beiKommen : beiGehen)?.call(x);
      x.da = m.da;
      if (neuDa && gastgeber && kapitel != null) _sende({'los': kapitel!.alsJson()});
      if (neuDa && _vorhaben != null) _sende({'vor': _vorhaben});
      if (neuDa && _wunsch != null) _sende({'wu': _wunsch});
    }
    _mit.removeWhere((id, _) => !l.any((m) => m.id == id));
    // Dieselbe Reihenfolge auf allen Geräten, also auch dieselben Farben.
    final alle = [if (!buehne) ich, for (final m in mitspieler) m.id]..sort();
    farbe = math.max(0, alle.indexOf(ich));
    for (final m in mitspieler) {
      m.farbe = alle.indexOf(m.id);
    }
    _pruefeStimmen();
    notifyListeners();
  }

  void Function(Mitspieler m)? beiKommen, beiGehen;

  void _sende(Json m) => gruppe.sende(m);

  // --- Am Treffpunkt ---------------------------------------------------------------

  String? _vorhaben, _wunsch;

  /// Was der Gastgeber als Nächstes aufschlagen will ([RundenKapitel.id]).
  String? get vorhaben => _vorhaben;

  /// Was man selbst gern spielen würde.
  String? get wunsch => _wunsch;

  /// Der Gastgeber hat etwas ausgesucht; die anderen sehen es, bevor es losgeht.
  void plane(String? id) {
    if (!gastgeber || _vorhaben == id) return;
    _vorhaben = id;
    _sende({'vor': id ?? ''});
  }

  /// Die Bühne hat eingeladen, und jemand zieht am Handy den Vorhang auf.
  void schlageAuf(String id) => _sende({'auf': id});
  void Function(String id)? beiAufschlag;

  void wuensche(String? id) {
    if (_wunsch == id) return;
    _wunsch = id;
    _sende({'wu': id ?? ''});
    notifyListeners();
  }

  /// Wer sich was wünscht, das Beliebteste zuerst.
  Map<String, List<Mitspieler>> get wunschliste {
    final alle = <String, List<Mitspieler>>{};
    for (final m in anwesend) {
      if (m.wunsch case final w?) (alle[w] ??= []).add(m);
    }
    return Map.fromEntries(alle.entries.toList()..sort((a, b) => b.value.length - a.value.length));
  }

  /// Ist etwas aufgeschlagen, sind die Wünsche erledigt.
  void _wunschlos() {
    _wunsch = null;
    for (final m in _mit.values) {
      m.wunsch = null;
    }
  }

  // --- Kapitel -------------------------------------------------------------------

  RundenKapitel? kapitel;

  /// Meldet, dass die Runde ein Kapitel aufschlägt; die App wechselt dann die Seite.
  void Function(RundenKapitel k)? beiKapitel;

  /// Schlägt für alle ein Kapitel auf.
  void beginne(RundenKapitel k) {
    kapitel = k;
    _vorhaben = k.id;
    _wunschlos();
    gruppe.maxLeute = plaetze(k.id);
    _sende({'los': k.alsJson()});
    beiKapitel?.call(k);
    notifyListeners();
  }

  void _losgeht(Json j) {
    final k = RundenKapitel.aus(j);
    if (kapitel?.lauf == k.lauf) return;
    kapitel = k;
    _vorhaben = k.id;
    _wunschlos();
    beiKapitel?.call(k);
    notifyListeners();
  }

  // --- Stand ---------------------------------------------------------------------

  Abgleich? _abgleich;

  /// Was die anderen erlebt haben, das neueste zuletzt.
  final List<Nachricht> verlauf = [];
  void Function(Nachricht n)? beiNachricht;

  /// Der Stand hat sich durch andere geändert.
  void Function()? beiStand;

  /// Verbindet den Stand dieses Geräts mit den anderen.
  void verbinde(ErmittlungsStand stand, {Json? gespeichert}) {
    _abgleich?.schliessen();
    _zuege = null;
    verlauf.clear();
    _abgleich = Abgleich(
      stand,
      ich: ich,
      gespeichert: gespeichert,
      sende: (d) => _sende({'l': kapitel?.lauf, 'd': d}),
      beiNachricht: (n) {
        verlauf.add(n);
        beiNachricht?.call(n);
        notifyListeners();
      },
    );
    // Beim Kommen gleich alles austauschen, statt auf den Puls zu warten.
    _sende({'l': kapitel?.lauf, 'd': _abgleich!.alles(), 'antwort': 1});
  }

  /// Verlässt das Kapitel. Mit [von] nur, wenn dieser Stand noch der verbundene
  /// ist: Eine neue Seite meldet sich an, bevor die alte geht.
  void trenne([ErmittlungsStand? von]) {
    if (_abgleich == null || (von != null && _abgleich!.stand != von)) return;
    _loese();
  }

  Zugfolge? _zuege;

  /// Setzt sich mit den anderen in eine Verhandlung oder ans Puppenhaus. Was dort geschieht, steht in der Liste der Züge.
  Zugfolge verhandle({required bool Function(Zug z) darf, List<Zug> bisher = const []}) {
    _abgleich?.schliessen();
    _abgleich = null;
    verlauf.clear();
    final z = _zuege = Zugfolge(ich: ich, darf: darf, leitet: () => _leitet, sende: (m) => _sende({'l': kapitel?.lauf, 'z': m}), bisher: bisher);
    _sende({'l': kapitel?.lauf, 'z': {'hier': z.stand}, 'antwort': 1});
    return z;
  }

  /// Steht auf und geht; wie [trenne] nur, wenn noch dieselbe Verhandlung läuft.
  void verlasseSaal(Zugfolge z) {
    if (_zuege == z) _loese();
  }

  Zugfolge? _nebenbei;

  /// Eine zweite Liste neben dem Stand eines Kapitels: Zwei packen etwas an, während die anderen weiterermitteln
  /// (`lib/vierhaendig/`). Sie endet mit dem Kapitel.
  Zugfolge nebenbei({required bool Function(Zug z) darf}) {
    final z = _nebenbei = Zugfolge(ich: ich, darf: darf, leitet: () => _leitet, sende: (m) => _sende({'l': kapitel?.lauf, 'n': m}));
    _sende({'l': kapitel?.lauf, 'n': {'frag': 1}});
    return z;
  }

  void _loese() {
    _sende({'weg': 1});
    beiNachricht = null;
    beiStand = null;
    beiEntscheidung = null;
    beiKommen = null;
    beiGehen = null;
    beiZuruf = null;
    _winkhoerer.clear();
    _frage = null;
    _abgleich?.schliessen();
    _abgleich = null;
    _zuege = null;
    _nebenbei = null;
    _wo = null;
    _tut = null;
    _karte = null;
    _stimme = null;
    wurf = null;
  }

  Json? get abgleichStand => _abgleich?.alsJson();
  bool verbundenMit(ErmittlungsStand stand) => _abgleich?.stand == stand;

  /// Was im Funkhaus geschieht (`lib/auf_sendung/runde.dart`); nur für Geräte im selben Lauf.
  void Function(String von, Json m)? beiFunk;
  void funke(Json m) => _sende({'l': kapitel?.lauf, 'f': m});

  // --- Wo und was ----------------------------------------------------------------

  (double, double, double)? _wo;
  String? _raum, _tut;
  DateTime _woGesendet = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _woSpaeter;

  /// Meldet den eigenen Platz. Laufen schickt höchstens zwei Punkte je Sekunde,
  /// und nur, wenn jemand im selben Raum zusieht; sonst genügt der Raum.
  void bewegt(double x, double y, double blick, String? raum) {
    final alt = _wo, raumNeu = raum != _raum;
    if (alt != null && !raumNeu && (alt.$1 - x).abs() + (alt.$2 - y).abs() < 0.05 && (alt.$3 - blick).abs() < 0.4) return;
    _wo = (_rund(x), _rund(y), _rund(blick));
    _raum = raum;
    if (!raumNeu && !anwesend.any((m) => m.raum == raum)) return;
    final seit = DateTime.now().difference(_woGesendet);
    const takt = Duration(milliseconds: 450);
    if (seit >= takt) return _sendeWo();
    _woSpaeter ??= Timer(takt - seit, _sendeWo);
  }

  static double _rund(double v) => (v * 100).roundToDouble() / 100;

  Json get _woJson => {'wo': [_wo!.$1, _wo!.$2, _wo!.$3], 'r': _raum};

  void _sendeWo() {
    _woSpaeter?.cancel();
    _woSpaeter = null;
    if (_wo == null) return;
    _woGesendet = DateTime.now();
    _sende(_woJson);
  }

  /// Was man gerade tut, siehe [Mitspieler.tut].
  void tut(String? was) {
    if (_tut == was) return;
    _tut = was;
    if (!(was ?? '').startsWith('verhoer:')) _karte = null;
    _sende({'t': was ?? ''});
  }

  (String, int)? _karte;

  /// Hält im Verhör einen Beweis hoch, [satz] ist der Satz darunter. Gesendet wird nur, was sich ändert.
  void halte(String? fakt, [int? satz]) {
    final neu = fakt == null ? null : (fakt, satz ?? -1);
    if (_karte == neu) return;
    _karte = neu;
    _sende({'vk': [?neu?.$1, ?neu?.$2]});
  }

  /// Sagt den anderen, was man von dem Beweis hält, den jemand hochhält.
  void nicke(String fakt, {required bool ja}) => _sende({'nick': [fakt, ja ? 1 : 0]});

  void rufe(Zuruf z) {
    _sende({'ruf': z.name});
    eigenerZuruf = z;
    eigenerZurufSeit = DateTime.now();
    notifyListeners();
  }

  Zuruf? eigenerZuruf;
  DateTime eigenerZurufSeit = DateTime.fromMillisecondsSinceEpoch(0);

  /// Schickt etwas, das nur jetzt zählt, zum Beispiel einen Strich, der gerade entsteht. Geht es verloren, fehlt es niemandem.
  void winke(Object? was) => _sende({'l': kapitel?.lauf, 'wink': was});

  /// Winke von jemand anderem aus demselben Spiel hört, wer zuletzt kam: eine Nummer vor dem Spiel, in dem sie steckt.
  final List<Winkhoerer> _winkhoerer = [];
  void hoereWinke(Winkhoerer wer) => _winkhoerer.add(wer);
  void hoereWeg(Winkhoerer wer) => _winkhoerer.remove(wer);

  /// Zeigt den anderen eine Stelle auf dem Boden.
  void zeige(double x, double y) {
    _sende({'zeig': [_rund(x), _rund(y)]});
    _zeigt(ich, x, y);
  }

  /// Gezeigte Stellen mit Person und Zeitpunkt.
  final List<({String von, double x, double y, DateTime seit})> gezeigt = [];
  void _zeigt(String von, double x, double y) {
    gezeigt
      ..removeWhere((z) => DateTime.now().difference(z.seit).inSeconds > 8)
      ..add((von: von, x: x, y: y, seit: DateTime.now()));
    notifyListeners();
  }

  // --- Entscheidungen ------------------------------------------------------------

  (String, String)? _stimme;
  Streitwurf? wurf;

  /// Entscheidung, zu der hier gerade abgestimmt wird.
  Ereignis? _frage;

  /// Eigene Stimme zu [e], sonst `null`.
  String? stimmeZu(Ereignis e) => _stimme?.$1 == e.id ? _stimme!.$2 : null;

  /// Wer für welche Option ist.
  Map<String, String> stimmen(Ereignis e) => {
        if (_stimme case (final f, final o)? when f == e.id) ich: o,
        for (final m in imKapitel)
          if (m.stimme case (final f, final o)? when f == e.id) m.id: o,
      };

  /// Wer noch nicht gewählt hat.
  List<Mitspieler> fehlen(Ereignis e) => [for (final m in imKapitel) if (m.stimme?.$1 != e.id) m];

  /// Die Entscheidung ist gefallen; nur das leitende Gerät hört das, die anderen
  /// erfahren es über den Stand.
  void Function(Ereignis e, WahlOption o)? beiEntscheidung;

  void frage(Ereignis e) {
    if (_frage?.id == e.id) return;
    _frage = e;
    wurf = null;
    _pruefeStimmen();
  }

  void stimme(Ereignis e, WahlOption o) {
    _stimme = (e.id, o.id);
    _frage = e;
    _sende({'st': [e.id, o.id]});
    _pruefeStimmen();
    notifyListeners();
  }

  /// Führt das Protokoll der Abstimmung: der Gastgeber, sofern er mitspielt, sonst
  /// die kleinste Kennung.
  bool get _leitet => (_abgleich != null || _zuege != null) && (gastgeber || _dabei.every((m) => !istGastgeber(m.id) && ich.compareTo(m.id) < 0));

  /// Alle Geräte im selben Kapitel, auch die Bühne: Eines davon führt die Liste.
  Iterable<Mitspieler> get _dabei => _mit.values.where((m) => m.da && m.kapitel != null && m.kapitel == kapitel?.id);
  String? get _gastgeberId => gruppe.gastgeberId;
  bool istGastgeber(String id) => id == _gastgeberId;

  void _pruefeStimmen() {
    final e = _frage;
    if (e == null || !_leitet || wurf != null || stimmeZu(e) == null || fehlen(e).isNotEmpty) return;
    final alle = stimmen(e).values.toSet();
    if (alle.length == 1) _entscheide(e, alle.single);
  }

  void _entscheide(Ereignis e, String option) {
    final o = e.wahl!.optionen.where((o) => o.id == option).firstOrNull;
    if (o == null || _frage?.id != e.id) return;
    _frage = null;
    beiEntscheidung?.call(e, o);
  }

  /// Uneinig oder jemand fehlt: Jede Stimme würfelt, die höchste Zahl gilt.
  void wuerfle(Ereignis e) => _leitet ? _wuerfle(e) : _sende({'wuerfle': e.id});

  void _wuerfle(Ereignis e) {
    final s = stimmen(e);
    if (wurf != null || s.isEmpty || _frage?.id != e.id) return;
    if (s.values.toSet().length == 1) return _entscheide(e, s.values.first);
    Map<String, int> augen;
    List<String> beste;
    do {
      augen = {for (final id in s.keys) id: 1 + _zufall.nextInt(6)};
      final hoch = augen.values.reduce(math.max);
      beste = [for (final a in augen.entries) if (a.value == hoch) a.key];
    } while ({for (final b in beste) s[b]}.length > 1);
    _sende({'wurf': {'e': e.id, 'w': augen, 'o': s[beste.first]}});
    _zeigeWurf((ereignis: e.id, augen: augen, option: s[beste.first]!));
  }

  /// So lange liegen die Würfel, bevor es weitergeht.
  static const wurfDauer = Duration(milliseconds: 3400);

  void _zeigeWurf(Streitwurf w) {
    wurf = w;
    notifyListeners();
    if (!_leitet) return;
    Timer(wurfDauer, () {
      if (_frage case final e? when wurf?.ereignis == e.id && !_zu) _entscheide(e, w.option);
    });
  }

  // --- Eingang -------------------------------------------------------------------

  Json _puls() => {
        if (gastgeber) 'g': 1,
        if (kapitel case final k?) ...{'k': k.id, 'l': k.lauf},
        if (_abgleich case final a?) 'h': a.abdruck,
        if (_zuege case final z?) 'zs': z.stand,
        if (_nebenbei case final z? when z.laenge > 0) 'ns': z.stand,
        if (_wo != null) ..._woJson,
        't': _tut ?? '',
        if (_karte case (final f, final s)?) 'vk': [f, s],
        if (_stimme case (final e, final o)?) 'st': [e, o],
        if (gastgeber) 'vor': ?_vorhaben,
        'wu': ?_wunsch,
      };

  void _pulsVon(String von, Json p) {
    final m = _mit[von];
    if (m != null) m.kapitel = p['h'] == null && p['zs'] == null ? null : p['k'] as String?;
    if (kapitel == null && p['k'] != null && gastgeber) return;
    // Wer den Anfang verpasst hat, bekommt ihn noch einmal.
    if (gastgeber && kapitel != null && p['l'] != kapitel!.lauf) _sende({'los': kapitel!.alsJson()});
    if (_abgleich case final a? when p['l'] == kapitel?.lauf) {
      if (p['h'] case final int h) {
        if (a.weichtAb(von, h)) _sende({'l': kapitel!.lauf, 'd': a.alles()});
      }
    }
    if (_zuege case final z? when p['l'] == kapitel?.lauf && p['zs'] != null) z.empfange(von, {'hier': p['zs']});
    if (_nebenbei case final z? when p['l'] == kapitel?.lauf && p['ns'] != null) z.empfange(von, {'hier': p['ns']});
    _person(von, p);
  }

  void _post(String von, Json p) {
    if (p['los'] case final Map<Object?, Object?> k) {
      _losgeht(k.cast<String, Object?>());
    }
    if (p['weg'] != null) {
      if (_mit[von] case final m?) {
        m
          ..kapitel = null
          ..wo = null
          ..raum = null
          ..tut = null
          ..karte = null
          ..stimme = null;
        _pruefeStimmen();
        notifyListeners();
      }
      return;
    }
    if (p['d'] case final Map<Object?, Object?> d when p['l'] == kapitel?.lauf && _abgleich != null) {
      final m = _mit[von], neu = m != null && m.kapitel != kapitel!.id;
      if (neu) m.kapitel = kapitel!.id;
      _abgleich!.empfange(von, d.cast<String, Object?>());
      beiStand?.call();
      if (neu) notifyListeners();
      if (p['antwort'] != null) _sende({'l': kapitel!.lauf, 'd': _abgleich!.alles()});
    }
    if (p['z'] case final Map<Object?, Object?> z when p['l'] == kapitel?.lauf && _zuege != null) {
      final m = _mit[von], neu = m != null && m.kapitel != kapitel!.id;
      if (neu) m.kapitel = kapitel!.id;
      if (p['antwort'] != null) _sende({'l': kapitel!.lauf, 'z': {'hier': _zuege!.stand}, 't': _tut ?? ''});
      _zuege!.empfange(von, z.cast<String, Object?>());
      if (neu) notifyListeners();
    }
    if (p['n'] case final Map<Object?, Object?> n when p['l'] == kapitel?.lauf) _nebenbei?.empfange(von, n.cast<String, Object?>());
    if (p['f'] case final Map<Object?, Object?> f when p['l'] == kapitel?.lauf) beiFunk?.call(von, f.cast<String, Object?>());
    if (p.containsKey('wink') && p['l'] == kapitel?.lauf) _winkhoerer.lastOrNull?.call(von, p['wink']);
    if (p['auf'] case final String id when buehne && gastgeber) beiAufschlag?.call(id);
    if (p['wuerfle'] case final String e when _leitet && _frage?.id == e) _wuerfle(_frage!);
    if (p['wurf'] case {'e': final String e, 'w': final Map<Object?, Object?> w, 'o': final String o}) {
      _zeigeWurf((ereignis: e, augen: w.cast<String, int>(), option: o));
    }
    _person(von, p);
  }

  void _person(String von, Json p) {
    final m = _mit[von];
    if (m == null) return;
    var neu = false;
    if (p['wo'] case [final num x, final num y, final num b]) {
      m.wo = (x.toDouble(), y.toDouble(), b.toDouble());
      neu = m.raum != p['r'];
      m.raum = p['r'] as String?;
      beiBewegung?.call();
    }
    if (p['t'] case final String t) {
      final was = t.isEmpty ? null : t;
      neu |= m.tut != was;
      m.tut = was;
      if (!t.startsWith('verhoer:')) m.karte = null;
    }
    if (p['vk'] case final List<Object?> k) {
      m.karte = switch (k) { [final String fakt, final int satz] => (fakt: fakt, satz: satz < 0 ? null : satz), _ => null };
      neu = true;
    }
    if (p['nick'] case [final String fakt, final int ja]) {
      m.nicken = (fakt: fakt, ja: ja == 1);
      neu = true;
    }
    if (p['st'] case [final String e, final String o]) {
      neu |= m.stimme != (e, o);
      m.stimme = (e, o);
      _pruefeStimmen();
    }
    if (p['vor'] case final String v when !gastgeber && _vorhaben != (v.isEmpty ? null : v)) {
      _vorhaben = v.isEmpty ? null : v;
      neu = true;
    }
    if (p['wu'] case final String w when m.wunsch != (w.isEmpty ? null : w)) {
      m.wunsch = w.isEmpty ? null : w;
      neu = true;
    }
    if (p['ruf'] case final String r) {
      m
        ..zuruf = Zuruf.values.asNameMap()[r]
        ..zurufSeit = DateTime.now();
      if (m.zuruf case final z?) beiZuruf?.call(m, z);
      neu = true;
    }
    if (p['zeig'] case [final num x, final num y]) _zeigt(von, x.toDouble(), y.toDouble());
    if (neu) notifyListeners();
  }

  void Function()? beiBewegung;
  void Function(Mitspieler m, Zuruf z)? beiZuruf;

  bool _zu = false;

  Future<void> verlassen() async {
    if (_zu) return;
    _zu = true;
    if (_abgleich != null || _zuege != null) _loese();
    if (laufend.value == this) laufend.value = null;
    _woSpaeter?.cancel();
    for (final a in _abos) {
      await a.cancel();
    }
    await gruppe.schliessen();
    dispose();
  }

  /// Kennung eines neuen Anfangs.
  static String neuerLauf([math.Random? zufall]) => base64Url.encode(zufallsBytes(6, zufall));
}
