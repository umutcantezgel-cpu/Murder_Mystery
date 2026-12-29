import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../beschattung/auftrag.dart' show Zeile;
import '../l10n/sprache.dart';
import 'leben.dart';
import 'stadt.dart';

/// Etwas aus dem Kanal. Fehlt es jemandem in der Stadt, ist es zugleich eine [sache].
class Kanalfund {
  Kanalfund(this._j) : sache = _j['besitzer'] == null ? null : Fundsache({..._j, 'orte': const []});
  final Map<String, Object?> _j;
  final Fundsache? sache;

  String get id => _j['id']! as String;
  String get was => _j['was']! as String;
  String get name => _j['name']! as String;
  String get text => _j['text']! as String;
  num get schwer => _j['schwer'] as num? ?? 1;
  num get gross => _j['gross'] as num? ?? 1;
}

typedef Schrottstueck = ({String was, int schwer, int stueck, List<String> texte});

/// Was im Kanal liegt und was der Angelverein dazu schreibt (`content/altstadt/kanal.json`, Quelle `tool/altstadt/kanal.py`).
class Kanal {
  Kanal(this._j)
    : sammlungen = [
        for (final s in (_j['sammlungen']! as List).cast<Map>()) (name: s['name'] as String, funde: [for (final f in s['funde'] as List) Kanalfund((f as Map).cast())]),
      ],
      schrott = [
        for (final s in (_j['schrott']! as List).cast<Map>()) (was: s['was'] as String, schwer: s['schwer'] as int, stueck: s['stueck'] as int, texte: (s['texte'] as List).cast()),
      ],
      kassette = Kanalfund({...(_j['kassette']! as Map).cast(), 'id': kasten}),
      protokoll = Kanalfund(((_j['kassette']! as Map)['fund'] as Map).cast());

  final Map<String, Object?> _j;
  final List<({String name, List<Kanalfund> funde})> sammlungen;
  final List<Schrottstueck> schrott;

  /// Ganz zuletzt: der eiserne Kasten, und was darin liegt.
  final Kanalfund kassette, protokoll;

  static const kasten = 'k_kassette', platte = 'k_platte';

  late final Map<String, Kanalfund> funde = {for (final s in sammlungen) for (final f in s.funde) f.id: f, kasten: kassette, protokoll.id: protokoll};
  late final List<Kanalfund> _alle = [for (final s in sammlungen) ...s.funde];

  String satz(String was) => _j[was]! as String;
  List<(double, double)> get stellen => [for (final s in (_j['stellen']! as List).cast<List>()) ((s[0] as num).toDouble(), (s[1] as num).toDouble())];
  (double, double) get reiher => switch (_j['reiher']! as List) { final l => ((l[0] as num).toDouble(), (l[1] as num).toDouble()) };
  List<({int ab, String text})> _stufen(String was) => [for (final s in (_j[was]! as List).cast<Map>()) (ab: s['ab'] as int, text: s['text'] as String)];
  late final laterne = _stufen('laterne'), verein = _stufen('verein');
  List<String> get blatt => ((_j['kassette']! as Map)['blatt'] as List).cast();
  String get ende => (_j['kassette']! as Map)['ende'] as String;
  Kleid get kleid => Kleid((_j['kleid']! as Map).cast());

  static final Map<String, Future<Kanal>> _geladen = {};

  /// Für Tests: beim nächsten Mal neu lesen.
  static void vergiss() => _geladen.clear();

  static Future<Kanal> laden() {
    final pfad = sprache.value == 'de' ? 'content/altstadt/kanal.json' : 'content/altstadt/${sprache.value}/kanal.json';
    return _geladen[pfad] ??= rootBundle.loadString(pfad).then((t) => Kanal((jsonDecode(t) as Map).cast()));
  }
}

/// Was vom Kanal gemerkt wird.
class Kanalstand {
  Kanalstand();

  factory Kanalstand.ausJson(Map<String, Object?> j) => Kanalstand()
    ..gefunden.addAll((j['gefunden'] as List? ?? const []).cast())
    ..schrott = j['schrott'] as int? ?? 0
    ..ruhe.addAll({for (final e in (j['ruhe'] as Map? ?? const {}).entries) int.parse(e.key as String): e.value as int});

  /// In der Reihenfolge, in der es herauskam.
  final Set<String> gefunden = {};
  int schrott = 0;

  /// Stelle → Tag und Licht, als dort zuletzt geangelt wurde.
  final Map<int, int> ruhe = {};

  Map<String, Object?> toJson() => {
    'gefunden': [...gefunden],
    'schrott': schrott,
    'ruhe': {for (final e in ruhe.entries) '${e.key}': e.value},
  };
}

/// Was an einer Stelle gerade unten liegt, und die Szene dazu.
typedef Wurf = ({int stelle, List<Kanalfund?> funde, List<Schrottstueck?> schrott, Map<String, Object?> szene});

/// Was heraufkam. [post] ist ein Brief vom Angelverein, [stufe] eine neue Stufe von Wandas Laterne.
typedef Fang = ({List<Kanalfund> funde, List<({String was, String text})> schrott, String? post, String? stufe, bool kassette});

/// Magnetangeln am Kanal.
extension Angeln on Stadtleben {
  Kanalstand get _k => stand.kanal;
  int get _jetzt => stand.tag * 3 + stand.zeit;

  /// Hier wurde eben schon geangelt, das Wasser muss sich erst beruhigen.
  bool ruhtStelle(int stelle) => _k.ruhe[stelle] == _jetzt;
  bool get kanalLeer => _k.gefunden.contains(Kanal.kasten);

  /// Hat Wanda ihre Platte, wird aus dem Schrott eine Laterne: 0 ist der Kreidekreis, −1 heißt, noch weiß niemand davon.
  int get laternenstufe {
    if (!stand.zurueck.contains(Kanal.platte)) return -1;
    return kanal!.laterne.lastIndexWhere((s) => s.ab <= _k.schrott);
  }

  /// Der Magnet geht hinunter. Was unten liegt, hängt nur von Tag, Licht und Stelle ab.
  Wurf wirf(int stelle, {required String titel, required String auftrag}) {
    final k = kanal!, r = math.Random(_jetzt * 7919 + stelle * 104729 + 5);
    final offen = [for (final f in k._alle) if (!_k.gefunden.contains(f.id)) f];
    // Die ersten beiden Male liegt hier, womit man etwas anfangen kann.
    final zuerst = [for (final id in const ['k_krummloeffel', 'k_pokal', Kanal.platte, 'k_zwerg']) ...offen.where((f) => f.id == id)];
    offen.shuffle(r);
    final gut = _k.gefunden.length < 4 ? zuerst.take(2).toList() : offen.take(2).toList();
    if (offen.isEmpty && !kanalLeer && stelle == k.stellen.length - 1) gut.add(k.kassette);
    final dazu = [...k.schrott]..shuffle(r);
    final liste = <(Kanalfund?, Schrottstueck?)>[for (final f in gut) (f, null), for (final s in dazu.take(5 - gut.length)) (null, s)]..shuffle(r);
    // Mal liegt einer dicht am anderen, aber nie zwei an derselben Stelle.
    final breite = 84 / liste.length;
    return (
      stelle: stelle,
      funde: [for (final (f, _) in liste) f],
      schrott: [for (final (_, s) in liste) s],
      szene: {
        'handgriff': 'magnet',
        'titel': titel,
        'auftrag': auftrag,
        'kanal': {'licht': zeit, 'stelle': stelle, 'wetter': wetter},
        'funde': [
          for (final (i, (f, s)) in liste.indexed)
            {
              'id': '$i',
              'was': f?.was ?? s!.was,
              'farbe': f?.sache?.farbe ?? '',
              'text': f?.text ?? s!.texte[(_k.schrott + i) % s.texte.length],
              'x': 8 + breite * (i + 0.2 + 0.6 * r.nextDouble()),
              // Leichtes hängt manchmal im Kraut.
              'tief': (f?.schwer ?? s!.schwer) < 2 && r.nextInt(3) == 0 ? 58 + r.nextInt(24) : 92 + r.nextInt(4),
              'schwer': f?.schwer ?? s!.schwer,
              'gross': f?.gross ?? 1,
              'muss': true,
            },
        ],
      },
    );
  }

  /// Trägt ein, was von [w] oben ist.
  Fang verbuche(Wurf w, Iterable<int> oben) {
    final k = kanal!, vorher = _k.gefunden.length, stufe = laternenstufe;
    final funde = <Kanalfund>[], schrott = <({String was, String text})>[];
    for (final i in oben) {
      if (w.funde[i] case final f?) {
        if (!_k.gefunden.add(f.id)) continue;
        funde.add(f);
        if (f.sache != null) stand.tasche.add(f.id);
      } else if (w.schrott[i] case final s?) {
        _k.schrott += s.stueck;
        schrott.add((was: s.was, text: ((w.szene['funde']! as List)[i] as Map)['text'] as String));
      }
    }
    if (oben.isNotEmpty) _k.ruhe[w.stelle] = _jetzt;
    final kassette = funde.contains(k.kassette);
    if (kassette) {
      stand.tasche.add(k.protokoll.id);
      schenkeKleid(k.kleid.id);
    }
    gesichert();
    return (
      funde: funde,
      schrott: schrott,
      post: k.verein.where((p) => vorher < p.ab && _k.gefunden.length >= p.ab).lastOrNull?.text,
      stufe: laternenstufe > stufe ? k.laterne[laternenstufe].text : null,
      kassette: kassette,
    );
  }

  /// Was im Kasten auf dem Blatt steht.
  Gespraech get kassettenblatt => Gespraech(<Zeile>[for (final t in [...kanal!.blatt, kanal!.ende]) (wer: '', text: t, wenn: null)]);
}
