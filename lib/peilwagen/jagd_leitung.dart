import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'fahrt.dart';
import 'jagd.dart';
import 'nacht.dart';
import 'stadt.dart';

/// Wer am Steuer sitzt; ohne [id] ist es der Computer.
typedef Fahrer = ({String? id, String name});

/// Eine Fuchsjagd, wie dieses Gerät sie sieht: was es selbst lenkt, und was gerade geschieht.
abstract class Jagdtisch extends ChangeNotifier {
  Jagd get jagd;
  List<Fahrer> get fahrer;
  Fahrer get fuchs;

  /// Welche Wagen auf diesem Gerät liegen, und ob hier der Fuchs sitzt.
  List<int> get meine;
  bool get binFuchs;

  /// Gerade fahren alle los; so lange tut niemand etwas.
  bool get unterwegs;

  /// Hier wird entschieden, wann es weitergeht.
  bool get leitet => false;

  void strich(int nr, double winkel);

  /// Sagt den anderen Wagen, wohin man will; [los] heißt: Es bleibt dabei.
  void ziel(int nr, String? ecke, {bool los = false});
  void fuchsZug(String ecke, Kniff? k);

  /// Fährt los, auch wenn jemand noch nicht so weit ist.
  void nichtWarten() {}

  /// Auf wen noch gewartet wird.
  List<String> get fehlen => [
    if (!jagd.fuchsFertig && fuchs.id != null) fuchs.name,
    for (final (i, f) in fahrer.indexed)
      if (f.id != null && !jagd.fertig[i]) f.name,
  ];
}

/// Führt die Jagd: rechnet für die Computerwagen und den Computerfuchs, und lässt alle losfahren, sobald alle so weit sind.
class Jagdleitung extends Jagdtisch {
  Jagdleitung(this.jagd, {required this.fahrer, required this.fuchs, required this.ich, this.kopf = const Fuchskopf(), this.fehler = 0.05, this.sende, math.Random? zufall, Map<String, double>? ahnung}) : _z = zufall ?? math.Random() {
    _ahnung = Ahnung(jagd, ahnung);
    _runde();
  }

  @override
  final Jagd jagd;
  @override
  List<Fahrer> fahrer;
  @override
  Fahrer fuchs;

  /// Diese Namen sitzen an diesem Gerät.
  final Set<String> ich;
  final Fuchskopf kopf;

  /// Wie oft sich die Computerwagen verschätzen.
  final double fehler;

  /// Schickt den ganzen Stand an die anderen Geräte.
  final void Function(Map<String, Object?> m)? sende;
  final math.Random _z;
  late final Ahnung _ahnung;
  Timer? _bald;
  bool _unterwegs = false, _weg = false;

  static const fahrzeit = Duration(milliseconds: 1700);

  @override
  List<int> get meine => [for (final (i, f) in fahrer.indexed) if (ich.contains(f.id)) i];
  @override
  bool get binFuchs => ich.contains(fuchs.id);
  @override
  bool get unterwegs => _unterwegs;
  @override
  bool get leitet => true;

  @override
  void dispose() {
    _weg = true;
    _bald?.cancel();
    super.dispose();
  }

  /// Alles, was man braucht, um morgen an derselben Stelle weiterzujagen.
  Map<String, Object?> stand() => {'jagd': jagd.alsJson(), 'wo': _ahnung.wo.map((e, v) => MapEntry(e, double.parse(v.toStringAsPrecision(4))))};

  void schicke() => sende?.call({
    'jagd': jagd.alsJson(),
    'wer': [for (final f in [fuchs, ...fahrer]) [f.id, f.name]],
    'faehrt': _unterwegs ? 1 : 0,
  });

  void _melde() {
    if (_weg) return;
    schicke();
    notifyListeners();
  }

  /// Der Fuchs hat gesendet: Die Computerwagen peilen gleich, der Computerfuchs überlegt sich seinen Zug.
  void _runde() {
    if (jagd.vorbei) return;
    for (final (i, f) in fahrer.indexed) {
      if (f.id == null) _peile(i);
    }
    if (fuchs.id == null) {
      final (nach, k) = kopf.zieh(jagd, _z);
      jagd.planeFuchs(nach, k);
    }
    _pruefe();
  }

  void _peile(int i) {
    if (jagd.stille(i) case (final w, _)?) {
      // Drei Würfe machen aus dem Zufall eine ruhige Hand, die manchmal zittert.
      final zittern = (_z.nextDouble() + _z.nextDouble() + _z.nextDouble() - 1.5) * (3 + 6 * fehler);
      jagd.strich(i, (w + zittern + 180) % 180);
    }
  }

  @override
  void strich(int nr, double winkel) {
    if (_unterwegs || jagd.vorbei || jagd.fertig[nr]) return;
    jagd.strich(nr, winkel);
    _melde();
  }

  @override
  void ziel(int nr, String? ecke, {bool los = false}) {
    if (_unterwegs || jagd.vorbei) return;
    if (ecke != null && !jagd.plane(nr, ecke)) return;
    if (los) jagd.bereit(nr);
    _pruefe();
  }

  @override
  void fuchsZug(String ecke, Kniff? k) {
    if (_unterwegs || jagd.vorbei || !jagd.planeFuchs(ecke, k)) return;
    _pruefe();
  }

  void _pruefe() {
    final wartet = [for (final (i, f) in fahrer.indexed) if (f.id != null && !jagd.fertig[i]) i];
    if (wartet.isEmpty && jagd.fuchsFertig) return _los();
    _melde();
  }

  @override
  void nichtWarten() {
    if (!_unterwegs && !jagd.vorbei) _los();
  }

  void _los() {
    _ahnung.hoere();
    final bots = [for (final (i, f) in fahrer.indexed) if (f.id == null) i];
    if (bots.isNotEmpty) {
      final fest = {for (var i = 0; i < fahrer.length; i++) if (!bots.contains(i)) i: jagd.ziele[i] ?? jagd.wagen[i]};
      _ahnung.plane(bots, fest: fest, fehler: fehler * 3, z: _z).forEach(jagd.plane);
    }
    jagd.fahre();
    _ahnung.weiter();
    _unterwegs = true;
    _melde();
    _bald?.cancel();
    _bald = Timer(fahrzeit, () {
      _unterwegs = false;
      _runde();
      _melde();
    });
  }

  /// Jemand ist gegangen: Der Computer übernimmt das Steuer.
  void ohne(String id) {
    if (fuchs.id == id) {
      fuchs = (id: null, name: fuchs.name);
      if (!jagd.fuchsFertig && !_unterwegs && !jagd.vorbei) {
        final (nach, k) = kopf.zieh(jagd, _z);
        jagd.planeFuchs(nach, k);
      }
    }
    if (fahrer.any((f) => f.id == id)) {
      fahrer = [for (final f in fahrer) f.id == id ? (id: null, name: f.name) : f];
      if (!_unterwegs && !jagd.vorbei) {
        for (final (i, f) in fahrer.indexed) {
          if (f.id == null && jagd.striche[i] == null) _peile(i);
        }
      }
    }
    if (!_unterwegs && !jagd.vorbei) _pruefe();
  }

  /// Was ein anderes Gerät getan hat.
  void hoere(String von, Map<String, Object?> m) {
    if (m['tu'] case [final String was, ...final List<Object?> rest]) {
      final nr = fahrer.indexWhere((f) => f.id == von);
      switch ((was, rest)) {
        case ('strich', [final num w]) when nr >= 0:
          strich(nr, w.toDouble() % 180);
        case ('ziel', [final String? e, final int los]) when nr >= 0:
          ziel(nr, jagd.stadt.ecken.containsKey(e) ? e : null, los: los == 1);
        case ('fuchs', [final String e, final Object? k]) when fuchs.id == von:
          fuchsZug(e, Jagd.kniffAus(k));
      }
    }
  }
}

/// Ein Gerät, das nur mitspielt: Es zeigt, was die Leitung schickt, und sagt ihr, was man tut.
class Jagdgast extends Jagdtisch {
  Jagdgast(this.stadt, this.ich, {required this.sende});
  final Stadt stadt;
  final String ich;
  final void Function(Map<String, Object?> m) sende;

  Jagd? _jagd;
  bool get da => _jagd != null;
  @override
  Jagd get jagd => _jagd!;
  @override
  List<Fahrer> fahrer = const [];
  @override
  Fahrer fuchs = (id: null, name: '');
  bool _unterwegs = false;
  @override
  bool get unterwegs => _unterwegs;
  @override
  List<int> get meine => [for (final (i, f) in fahrer.indexed) if (f.id == ich) i];
  @override
  bool get binFuchs => fuchs.id == ich;

  void hoere(Map<String, Object?> m) {
    if ((m['jagd'], m['wer']) case (final Map<Object?, Object?> j, final List<Object?> w)) {
      _jagd = Jagd.aus(stadt, j.cast());
      final alle = [for (final x in w) if (x case [final String? id, final String name]) (id: id, name: name)];
      fuchs = alle.first;
      fahrer = alle.skip(1).toList();
      _unterwegs = m['faehrt'] == 1;
      notifyListeners();
    }
  }

  @override
  void strich(int nr, double winkel) {
    jagd.strich(nr, winkel);
    sende({'tu': ['strich', double.parse(winkel.toStringAsFixed(1))]});
    notifyListeners();
  }

  @override
  void ziel(int nr, String? ecke, {bool los = false}) {
    if (ecke != null) jagd.plane(nr, ecke);
    if (los) jagd.bereit(nr);
    sende({'tu': ['ziel', ecke, los ? 1 : 0]});
    notifyListeners();
  }

  @override
  void fuchsZug(String ecke, Kniff? k) {
    if (!jagd.planeFuchs(ecke, k)) return;
    sende({'tu': ['fuchs', ecke, k?.name]});
    notifyListeners();
  }
}

/// Der Drehrahmen eines Wagens in der Jagd: Es gibt keine Häuser und keine Uhr, nur den Fuchs.
class Jagdfahrt extends Fahrt {
  Jagdfahrt(Stadt stadt, Sender sender, this.jagd, this.nr)
    : super(
        stadt,
        Nacht(id: 'jagd', nr: 0, name: sender.zeilen.first.text, datum: sender.zeilen.first.text, unter: sender.zeilen.first.text, uhr: 14 * 60, minuten: 999, start: jagd.wagen[nr], sender: [sender], szenen: const {}, wahl: false),
      ) {
    aufSendung = true;
  }

  Jagd jagd;
  final int nr;

  /// Übernimmt, wo der Wagen inzwischen steht.
  void gleiche(Jagd j) {
    jagd = j;
    final da = stadt.ecken[j.wagen[nr]]!;
    if (da.id == ecke.id) return;
    ecke = da;
    notifyListeners();
  }

  @override
  bool get gestoert => jagd.gestoert(nr);
  @override
  double pegel(Sender s) => jagd.hoert(nr) ? jagd.nadel(nr, winkel) : 0;
  @override
  double get nadel => math.max(pegel(nacht.sender.first), 0.04);
  @override
  List<String> wegVon(String von, String zu) => jagd.weg(von, zu);
}

/// Für die Karte des Fuchses: Der Weg geht von seiner Ecke aus.
class Fuchsfahrt extends Fahrt {
  Fuchsfahrt(Stadt stadt, Sender sender, this.jagd)
    : super(stadt, Nacht(id: 'fuchs', nr: 0, name: sender.zeilen.first.text, datum: sender.zeilen.first.text, unter: sender.zeilen.first.text, uhr: 14 * 60, minuten: 999, start: jagd.fuchs, sender: [sender], szenen: const {}, wahl: false));
  Jagd jagd;

  void gleiche(Jagd j) {
    jagd = j;
    ecke = stadt.ecken[j.fuchs]!;
  }

  @override
  List<String> wegVon(String von, String zu) => jagd.weg(von, zu);
}
