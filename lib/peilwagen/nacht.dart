import 'package:flutter/services.dart';

import '../app/einmal.dart';
import '../ohrenzeuge/band.dart' show Satz;
import 'stadt.dart';

/// Wer spricht, und wer das ist.
class Stimme {
  const Stimme(this.id, this.name, this.was);
  final String id;
  final Satz name, was;
}

/// Eine Zeile im Wagen oder an der Tür. Beim Chor kommt sie aus dem Haus [haus].
class Rede {
  const Rede(this.wer, this.text, {this.haus});
  final String wer;
  final Satz text;
  final String? haus;
}

/// Was ein Sender von sich gibt: eine Rede, ein Geräusch oder eine Pause.
class Funkzeile {
  const Funkzeile({this.wer, this.text = Satz.leer, this.klang, this.pause});

  /// Leer bei Geräuschen und Pausen.
  final String? wer;

  /// Bei Geräuschen, was man hört; leer bei Pausen.
  final Satz text;
  final String? klang;

  /// So viele Sekunden nichts. Bei einem Gespräch über den Kanal redet hier der andere: [andere].
  final double? pause;
  String? get andere => klang?.startsWith('@') ?? false ? klang!.substring(1) : null;
}

/// Ein Sender. Steht er still, hat [spur] einen einzigen Eintrag.
class Sender {
  const Sender(this.id, this.spur, this.musik, this.zeilen);
  final String id;

  /// Ab welcher Minute er wo ist.
  final List<({String haus, int ab})> spur;
  final String? musik;
  final List<Funkzeile> zeilen;

  String hausBei(int minute) => spur.lastWhere((s) => s.ab <= minute, orElse: () => spur.first).haus;
  bool get wandert => spur.length > 1;

  Sender in_(String haus) => Sender(id, [(haus: haus, ab: 0)], musik, zeilen);
}

/// Jemand, der in der letzten Nacht mitpeilt: was er sagt und wonach er sich richtet.
class Freund {
  const Freund(this.wer, this.haus, this.zeichen, this.text, {this.falsch = false});
  final String wer, haus, zeichen;
  final Satz text;
  final bool falsch;
}

/// Was mit einem gefundenen Sender geschieht.
enum Urteil { anzeige, warnung, genehmigt }

/// Eine Nacht im Peilwagen (`content/peilwagen/NN.txt`).
class Nacht {
  Nacht({
    required this.id,
    required this.nr,
    required this.name,
    required this.datum,
    required this.unter,
    required this.uhr,
    required this.minuten,
    required this.start,
    required this.sender,
    required this.szenen,
    this.gleichlauf = false,
    this.suchen,
    this.scheu = 0,
    this.rauschen = 0,
    this.uebersteuert = 0,
    this.abende = 1,
    this.schnee = false,
    this.wahl = true,
    this.tuer = true,
    this.nurEnde = false,
    this.erst,
    this.gesperrt = const {},
    this.freunde = const [],
  });
  final String id;

  /// Ab 1; 0 bei gewürfelten Nächten.
  final int nr;
  final Satz name, datum, unter;

  /// Wann es losgeht, in Minuten seit Mitternacht.
  final int uhr;

  /// So lange ist er auf Sendung.
  final int minuten;
  final String start;
  final List<Sender> sender;
  final Map<String, List<Rede>> szenen;

  /// Alle Sender laufen im selben Takt, weil sie miteinander reden.
  final bool gleichlauf;

  /// Die Welle, auf der man ihn erst suchen muss.
  final int? suchen;

  /// Kommt der Wagen näher, schweigt der Sender.
  final double scheu;

  /// So hoch liegt das Rauschen, 0 bis 1.
  final double rauschen;

  /// Näher dran steht die Nadel überall am Anschlag.
  final double uebersteuert;

  /// So viele Nächte mit je einem einzigen Strich.
  final int abende;
  final bool schnee, wahl, tuer;

  /// Der Lastwagen bringt Kälber fort: Gestellt wird er erst in der Garage.
  final bool nurEnde;

  /// Diesen Sender muss man gehört haben, bevor man läutet.
  final String? erst;
  final Set<String> gesperrt;
  final List<Freund> freunde;

  List<Rede> szene(String name) => szenen[name] ?? const [];

  /// Wen man finden muss. Der Küchensender in der vierzehnten Nacht zählt nicht dazu.
  Iterable<Sender> get gesucht => sender.where((s) => s.id != erst);

  /// Was hier jemand sagt, für die Aufnahmen.
  Iterable<Rede> get reden sync* {
    for (final s in sender) {
      for (final z in s.zeilen) {
        if (z.wer case final w?) yield Rede(w, z.text);
      }
    }
    for (final f in freunde) {
      yield Rede(f.wer, f.text);
    }
    yield* szenen.values.expand((x) => x);
  }
}

/// Ein kleiner Sender für die losen Nächte: Er kann überall wohnen.
class Kleinsender {
  const Kleinsender(this.id, this.name, this.sender, this.tuer);
  final String id;
  final Satz name;
  final Sender sender;
  final List<Rede> tuer;
}

/// Eine Fuchsjagd mit einem bestimmten Fuchs (`content/peilwagen/jagd.txt`).
class Jagdfall {
  Jagdfall(this.nr, this.wer, this.name);
  final int nr;
  final String wer;
  final Satz name;
  Satz datum = Satz.leer, unter = Satz.leer;
  int wagen = 2;

  /// Wie sehr ihn hohe Dächer locken, und wie gut er rechnet.
  double mut = 0.5, schlau = 0.5;

  /// Wie oft er flüstert, Vollgas gibt und das Tonband aufstellt.
  List<int> kniffe = const [1, 1, 1];

  /// Seine Nachricht in zwölf Stücken.
  List<Satz> nachricht = const [];
  late Sender sender;
  final Map<String, List<Rede>> szenen = {};
  List<Rede> szene(String name) => szenen[name] ?? const [];

  /// Dieselbe Nachricht in [teile] Stücken: Vorn hängen zwei zusammen.
  static List<Satz> stuecke(List<Satz> nachricht, int teile) {
    final zu = nachricht.length - teile;
    if (zu <= 0) return nachricht;
    return [
      for (var i = 0; i < zu; i++) Satz('${nachricht[2 * i].de} ${nachricht[2 * i + 1].de}', '${nachricht[2 * i].en} ${nachricht[2 * i + 1].en}'),
      ...nachricht.skip(2 * zu),
    ];
  }

  /// Bei so vielen Wagen ist der Fuchs schneller fertig.
  static int teile(int wagen) => wagen < 3 ? 12 : 10;

  /// Was in jeder Jagd vorkommen kann, und alle Jagden.
  static (Map<String, List<Rede>>, List<Jagdfall>) lies(String text) {
    final immer = <String, List<Rede>>{}, alle = <Jagdfall>[];
    var szenen = immer;
    for (final z in Peilbuch._zeilen(text)) {
      if (z.startsWith('stimme ')) continue;
      if (z.startsWith('> ')) {
        szenen[z.substring(2)] = [];
        continue;
      }
      if (z.startsWith('  ')) {
        alle.last.sender.zeilen.add(Peilbuch._funk(z.trim()));
        continue;
      }
      final [was, ...rest] = z.split(' ');
      final inhalt = z.substring(was.length).trim();
      if (was.endsWith(':')) {
        szenen.values.last.add(Peilbuch._sagt(z));
        continue;
      }
      final j = alle.lastOrNull;
      switch (was) {
        case 'jagd':
          alle.add(Jagdfall(alle.length + 1, rest.first, Satz.lies(inhalt.substring(rest.first.length + 3))));
          szenen = alle.last.szenen;
        case 'datum':
          j!.datum = Satz.lies(inhalt);
        case 'unter':
          j!.unter = Satz.lies(inhalt);
        case 'wagen':
          j!.wagen = int.parse(rest.first);
        case 'fuchs':
          for (final t in rest) {
            final [k, w] = t.split('=');
            switch (k) {
              case 'mut':
                j!.mut = double.parse(w);
              case 'schlau':
                j!.schlau = double.parse(w);
              case 'kniffe':
                j!.kniffe = [...w.split(',').map(int.parse)];
            }
          }
        case 'nachricht':
          final [de, en] = [for (final t in inhalt.split(' | ')) t.split(' / ')];
          if (de.length != 12 || en.length != 12) throw FormatException('Jagd ${j!.nr}: Die Nachricht hat ${de.length} und ${en.length} Stücke statt zwölf.');
          j!.nachricht = [for (final (i, d) in de.indexed) Satz(d.trim(), en[i].trim())];
        case 'sender':
          j!.sender = Peilbuch._sender([...rest, 'post']);
        default:
          throw FormatException('jagd.txt, unbekannte Zeile: $z');
      }
    }
    return (immer, alle);
  }
}

/// Alles aus `content/peilwagen/`.
class Peilbuch {
  const Peilbuch(this.stadt, this.stimmen, this.naechte, this.kleine, this.immer, this.jagden, this.jagdrufe);
  final Stadt stadt;
  final Map<String, Stimme> stimmen;
  final List<Nacht> naechte;
  final List<Kleinsender> kleine;

  /// Was in jeder Nacht vorkommen kann: Sendeschluss, falsche Türen.
  final Map<String, List<Rede>> immer;

  /// Die Fuchsjagden, und was die beiden vorn dabei sagen.
  final List<Jagdfall> jagden;
  final Map<String, List<Rede>> jagdrufe;

  static const zahl = 16;
  static String datei(int nr) => '$nr'.padLeft(2, '0');

  static final _da = Einmal<Peilbuch>();
  static Future<Peilbuch> laden([AssetBundle? b]) => _da.hole(() async {
    final buendel = b ?? rootBundle;
    Future<String> hole(String n) => buendel.loadString('content/peilwagen/$n.txt');
    final [stadt, besetzung, kurz, immer, jagd, ...naechte] = await Future.wait([for (final n in const ['stadt', 'besetzung', 'kurz', 'immer', 'jagd']) hole(n), for (var i = 1; i <= zahl; i++) hole(datei(i))]);
    return lies(stadt, besetzung, naechte, kurz, immer, jagd);
  });

  static Peilbuch lies(String stadt, String besetzung, List<String> naechte, String kurz, String immer, String jagd) {
    final stimmen = <String, Stimme>{};
    for (final z in [..._zeilen(besetzung), ..._zeilen(kurz), ..._zeilen(jagd)]) {
      if (!z.startsWith('stimme ')) continue;
      final [kopf, de, en, ...rest] = z.split(' | ');
      final was = rest.firstOrNull ?? '', wasEn = rest.lastOrNull ?? '';
      final id = kopf.split(' ')[1];
      stimmen[id] = Stimme(id, Satz(de, en), Satz(was, wasEn));
    }
    final s = Stadt.lies(stadt);
    final (rufe, jagden) = Jagdfall.lies(jagd);
    return Peilbuch(s, stimmen, [for (final (i, n) in naechte.indexed) _nacht(n, i + 1, s)], _kleine(kurz), _szenen(immer), jagden, rufe);
  }

  static Iterable<String> _zeilen(String t) => t.split('\n').map((z) => z.trimRight()).where((z) => z.isNotEmpty && !z.startsWith('//'));

  static final _rede = RegExp(r'^([a-z0-9]+)(?: ([a-z0-9]+))?: (.+)$');

  static Funkzeile _funk(String z) {
    if (z.startsWith('@')) return Funkzeile(klang: z, pause: 0);
    if (z.startsWith('~ ')) {
      final [kopf, ...text] = z.substring(2).split(' | ');
      final [klang, ...zahl] = kopf.split(' ');
      final pause = zahl.isEmpty ? null : double.parse(zahl.first);
      return klang == 'stille' ? Funkzeile(pause: pause) : Funkzeile(klang: klang, pause: pause, text: Satz(text[0], text[1]));
    }
    final m = _rede.firstMatch(z);
    if (m == null) throw FormatException('Keine Funkzeile: $z');
    return Funkzeile(wer: m[1], text: Satz.lies(m[3]!));
  }

  static Rede _sagt(String z) {
    final m = _rede.firstMatch(z);
    if (m == null) throw FormatException('Keine Rede: $z');
    return Rede(m[1]!, Satz.lies(m[3]!), haus: m[2]);
  }

  static Map<String, List<Rede>> _szenen(String text) {
    final alle = <String, List<Rede>>{};
    for (final z in _zeilen(text)) {
      z.startsWith('> ') ? alle[z.substring(2)] = [] : alle.values.last.add(_sagt(z));
    }
    return alle;
  }

  static Nacht _nacht(String text, int nr, Stadt stadt) {
    var id = '', start = 'posthof', uhr = 0, minuten = 45, abende = 1;
    Satz name = Satz.leer, datum = Satz.leer, unter = Satz.leer;
    int? suchen;
    String? erst;
    var scheu = 0.0, rauschen = 0.0, ueber = 0.0;
    var gleich = false, schnee = false, wahl = true, tuer = true, nurEnde = false;
    final gesperrt = <String>{}, sender = <Sender>[], freunde = <Freund>[], szenen = <String, List<Rede>>{};
    List<Rede>? szene;
    (String, String, String)? freund;
    var falsch = false;
    for (final z in _zeilen(text)) {
      if (z.startsWith('  ')) {
        final t = z.trim();
        if (freund case (final wer, final haus, final zeichen)) {
          freunde.add(Freund(wer, haus, zeichen, _sagt(t).text, falsch: falsch));
          freund = null;
        } else {
          sender.last.zeilen.add(_funk(t));
        }
        continue;
      }
      if (z.startsWith('> ')) {
        szene = szenen[z.substring(2)] = [];
        continue;
      }
      if (szene != null) {
        szene.add(_sagt(z));
        continue;
      }
      final [was, ...rest] = z.split(' ');
      final inhalt = z.substring(was.length).trim();
      switch (was) {
        case 'nacht':
          id = rest.first;
          name = Satz.lies(inhalt.substring(id.length + 3));
        case 'datum':
          datum = Satz.lies(inhalt);
        case 'unter':
          unter = Satz.lies(inhalt);
        case 'uhr':
          final [h, m] = rest.first.split(':');
          uhr = int.parse(h) * 60 + int.parse(m);
        case 'minuten':
          minuten = int.parse(rest.first);
        case 'start':
          start = rest.first;
        case 'gleichlauf':
          gleich = true;
        case 'suchen':
          suchen = int.parse(rest.first);
        case 'scheu':
          scheu = double.parse(rest.first);
        case 'rauschen':
          rauschen = double.parse(rest.first);
        case 'uebersteuert':
          ueber = double.parse(rest.first);
        case 'abende':
          abende = int.parse(rest.first);
        case 'schnee':
          schnee = true;
        case 'ohnewahl':
          wahl = false;
        case 'ohnetuer':
          tuer = false;
        case 'nurende':
          nurEnde = true;
        case 'erst':
          erst = rest.first;
        case 'gesperrt':
          for (final g in rest) {
            final [a, b] = g.split('-');
            gesperrt.add(Stadt.strecke(a, b));
          }
        case 'freund':
          freund = (rest[0], rest[1], rest[2]);
          falsch = rest.contains('falsch');
        case 'sender':
          sender.add(_sender(rest));
        default:
          throw FormatException('Nacht $nr, unbekannte Zeile: $z');
      }
    }
    for (final s in sender) {
      for (final (:haus, ab: _) in s.spur) {
        if (!stadt.haeuser.containsKey(haus)) throw FormatException('Nacht $nr: kein Haus $haus');
      }
    }
    return Nacht(
      id: id,
      nr: nr,
      name: name,
      datum: datum,
      unter: unter,
      uhr: uhr,
      minuten: minuten,
      start: start,
      sender: sender,
      szenen: szenen,
      gleichlauf: gleich,
      suchen: suchen,
      scheu: scheu,
      rauschen: rauschen,
      uebersteuert: ueber,
      abende: abende,
      schnee: schnee,
      wahl: wahl,
      tuer: tuer,
      nurEnde: nurEnde,
      erst: erst,
      gesperrt: gesperrt,
      freunde: freunde,
    );
  }

  static Sender _sender(List<String> w) {
    String? musik;
    final spur = <({String haus, int ab})>[];
    for (final t in w.skip(1)) {
      if (t.startsWith('musik=')) {
        if (t.length > 6) musik = t.substring(6);
      } else {
        final [haus, ...ab] = t.split('@');
        spur.add((haus: haus, ab: ab.isEmpty ? 0 : int.parse(ab.first)));
      }
    }
    return Sender(w.first, spur, musik, []);
  }

  static List<Kleinsender> _kleine(String text) {
    final alle = <Kleinsender>[];
    for (final z in _zeilen(text)) {
      if (z.startsWith('stimme ')) continue;
      if (z.startsWith('sender ')) {
        final i = z.indexOf(' | ');
        final s = _sender(z.substring(7, i).split(' '));
        alle.add(Kleinsender(s.id, Satz.lies(z.substring(i + 3)), s, []));
      } else if (z.startsWith('  ')) {
        alle.last.sender.zeilen.add(_funk(z.trim()));
      } else if (!z.startsWith('> ')) {
        alle.last.tuer.add(_sagt(z));
      }
    }
    return alle;
  }
}
