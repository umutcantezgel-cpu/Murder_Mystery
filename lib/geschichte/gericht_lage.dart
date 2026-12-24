import 'dart:math' as math;

import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../ermittlung/kapitel.dart';
import 'verhandlung.dart';

/// Was ein Zug im Saal ausgelöst hat. [vorbei]: Das Gericht geht zum nächsten Punkt über.
typedef Wirkung = ({Ergaenzung? antwort, List<Stuhl> neu, Stuhl? weg, bool vorbei});

/// Eine Verhandlung samt allen, die gemeinsam auf der Bank sitzen: wer welche Beweise in der Hand hält und
/// wer als Nächstes aufrufen oder sprechen darf. Allein hat man alles in der Hand und ist immer dran.
///
/// Alles ändert sich nur durch Züge, darum steht nach denselben Zügen auf jedem Gerät dasselbe:
/// `lege <Fakt>`, `hilfe`, `rufe <Person>`, `frage <Frage>`, `sage <Satz>` und `sitz <Kennung>…`.
class Gerichtslage {
  Gerichtslage(Verhandlung v, {required this.lauf, List<String> sitze = const [], Json? stand}) : p = Prozess(v, stand: stand) {
    setze(sitze);
  }

  final Prozess p;

  /// Mischt die Beweise in jedem Durchgang anders.
  final String lauf;

  /// Wer auf der Bank sitzt, in fester Reihenfolge.
  List<String> sitze = const [];

  /// Wer gerade im Zeugenstand steht und auf eine Frage wartet.
  Zeuge? aufgerufen;

  Verhandlung get v => p.v;

  /// Wer aufrufen, fragen oder sprechen darf; bei den halben Sätzen `null`, da legt, wer den Beweis hat.
  String? get dran => sitze.isEmpty || p.teil == Prozessteil.halbe || p.teil == Prozessteil.urteil ? null : sitze[(p.gerufen.length + p.gesagt.length + _streu(lauf)) % sitze.length];

  // --- Beweise verteilen ---------------------------------------------------------

  Map<String, String> _bei = const {};

  /// Wer den Beweis in der Hand hält.
  String? bei(String fakt) => _bei[fakt];

  /// Was [wer] noch in der Hand hat.
  List<Fakt> handVon(String wer) => [for (final f in p.hand) if (_bei[f.id] == wer) f];

  /// Im Browser genauso wie auf dem Handy, darum keine großen Zahlen.
  static int _streu(String s) {
    var h = 7;
    for (final c in s.codeUnits) {
      h = (h * 131 + c) % 67108859;
    }
    // Sonst lägen ähnliche Wörter nebeneinander.
    for (var i = 0; i < 2; i++) {
      h = h * (h % 8191 + 3) % 67108859;
    }
    return h;
  }

  /// Verteilt die Beweise neu. Jeder bekommt gleich viele, und wer bleibt, behält fast alles, was er hat.
  void setze(List<String> wer) {
    sitze = [...wer];
    if (sitze.isEmpty) return;
    final alle = [for (final f in v.mappe) f.id]..sort((a, b) => _streu('$lauf$a').compareTo(_streu('$lauf$b')));
    final platz = {for (final s in sitze) s: (alle.length / sitze.length).ceil()};
    _bei = {
      for (final f in alle)
        f: () {
          final frei = sitze.where((s) => platz[s]! > 0).toList()..sort((a, b) => _streu('$lauf$b$f').compareTo(_streu('$lauf$a$f')));
          platz[frei.first] = platz[frei.first]! - 1;
          return frei.first;
        }(),
    };
  }

  // --- Züge ----------------------------------------------------------------------

  /// Darf [z] jetzt geschehen?
  bool darf(Zug z) => switch (z.was) {
        ['sitz', ...final wer] => wer.isNotEmpty && wer.every((x) => x is String),
        ['lege', final String f] => p.teil == Prozessteil.halbe && _bei[f] == z.von && p.hand.any((x) => x.id == f),
        ['hilfe'] => p.teil == Prozessteil.halbe && !p.hilfe && sitze.contains(z.von),
        ['rufe', final String wer] => p.teil == Prozessteil.zeugen && aufgerufen == null && dran == z.von && !p.gerufen.contains(wer) && v.zeugen.any((x) => x.person == wer),
        ['frage', final String f] => dran == z.von && (aufgerufen?.fragen.any((x) => x.id == f) ?? false),
        ['sage', final int i] => p.teil == Prozessteil.schluss && dran == z.von && i >= 0 && i < v.saetze.length && !p.gesagt.contains(i),
        _ => false,
      };

  /// Führt [z] aus. `null`, wenn der Zug nicht passt; dann ist nichts geschehen, und zwar auf keinem Gerät.
  Wirkung? wende(Zug z) {
    if (!darf(z)) return null;
    const nichts = (antwort: null, neu: <Stuhl>[], weg: null, vorbei: false);
    Wirkung bewegt(({Stuhl? neu, Stuhl? weg}) r) => (antwort: null, neu: [?r.neu], weg: r.weg, vorbei: false);
    switch (z.was) {
      case ['sitz', ...final wer]:
        setze(wer.cast<String>());
        return nichts;
      case ['lege', final String f]:
        final r = p.lege(f);
        return (antwort: r.antwort, neu: r.neu, weg: null, vorbei: r.vorbei);
      case ['hilfe']:
        p.hilfGelesen();
        return nichts;
      case ['rufe', final String wer]:
        final x = v.zeugen.firstWhere((x) => x.person == wer);
        if (x.fragen.isEmpty) return bewegt(p.frage(x, null));
        aufgerufen = x;
        return nichts;
      case ['frage', final String f]:
        final x = aufgerufen!;
        aufgerufen = null;
        return bewegt(p.frage(x, x.fragen.firstWhere((y) => y.id == f)));
      case ['sage', final int i]:
        return bewegt(p.sage(i));
    }
    return null;
  }

  /// Schlusssätze in einer Reihenfolge, die nichts verrät: In der Datei stehen die falschen am Ende.
  List<int> get satzfolge => [for (var i = 0; i < v.saetze.length; i++) i]..shuffle(math.Random(7));
}
