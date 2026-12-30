import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../rueckwaerts/aufgaben/telefon.dart' show Gespraech;
import '../rueckwaerts/nacht.dart';
import '../rueckwaerts/vorrat.dart' show Nachtvorrat;
import 'vorrat.dart';

enum Handphase {
  /// Noch hat niemand angepackt.
  frei,

  /// Jemand steht da und hat gerufen.
  gerufen,

  /// Zwei packen an.
  spiel,

  /// Die Seite liegt offen, und es fehlt noch, was die beiden darunterschreiben.
  seite,
  fertig,
}

/// Der Stand einer [Handstelle], auf jedem Gerät im Kapitel derselbe. Er ändert sich nur durch Züge.
class Handtisch {
  Handtisch(this.stelle, this.saat, this._gespraech);
  final Handstelle stelle;
  final int saat;
  final Gespraech Function(String kennung, int saat) _gespraech;

  Handphase phase = Handphase.frei;

  /// Zählt die Anläufe: Ein Ruf gilt nur für den laufenden.
  int anlauf = 0;

  /// Kennung und Name der beiden, zuerst wer gerufen hat.
  List<(String, String)> leute = const [];

  /// Wer beim letzten Mal mittendrin gegangen ist, und wer dann allein dastand.
  ({(String, String) wer, String allein})? gegangen;
  Nachttisch? nacht;

  /// Wer was darunterschreiben möchte.
  final Map<String, int> wuensche = {};
  int? antwort;

  String? get rufer => leute.firstOrNull?.$1;
  int? platz(String wer) => switch (leute.indexWhere((l) => l.$1 == wer)) { < 0 => null, final i => i };

  bool darf(Zug z) => switch (z.was) {
    ['ruf', final int n, final String _] => phase == Handphase.frei && n == anlauf,
    ['komm', final int n, final String _] => phase == Handphase.gerufen && n == anlauf && z.von != rufer,
    // Gehen kann nur, wer dabei ist. Ist jemand einfach fort, räumt der andere auf.
    ['geh', final int n] => (phase == Handphase.gerufen || phase == Handphase.spiel) && n == anlauf && platz(z.von) != null,
    ['n', ...final was] => phase == Handphase.spiel && nacht!.darf((von: z.von, was: was)),
    ['wort', final int i] => phase == Handphase.seite && platz(z.von) != null && i >= 0 && i < stelle.antworten.length && wuensche[z.von] != i,
    _ => false,
  };

  bool wende(Zug z) {
    if (!darf(z)) return false;
    switch (z.was) {
      case ['ruf', _, final String name]:
        leute = [(z.von, name)];
        gegangen = null;
        phase = Handphase.gerufen;
      case ['komm', _, final String name]:
        leute = [leute.first, (z.von, name)];
        _anfangen();
      case ['geh', _]:
        if (leute.length == 2) gegangen = (wer: leute.firstWhere((l) => l.$1 == z.von), allein: leute.firstWhere((l) => l.$1 != z.von).$1);
        leute = const [];
        nacht = null;
        anlauf++;
        phase = Handphase.frei;
      case ['n', ...final was]:
        nacht!.wende((von: z.von, was: was));
        if (nacht!.phase == Nachtphase.morgen) phase = stelle.antworten.isEmpty ? Handphase.fertig : Handphase.seite;
      case ['wort', final int i]:
        wuensche[z.von] = i;
        final menschen = [for (final (id, _) in leute) if (id != Nachttisch.oma) id];
        if (menschen.every((m) => wuensche[m] == i)) {
          antwort = i;
          phase = Handphase.fertig;
        }
    }
    return true;
  }

  void _anfangen() {
    final plan = Nachtvorrat.haende(stelle.art, stelle.stufe, saat + anlauf), n = nacht = Nachttisch(_gespraech);
    n
      ..wende((von: '', was: ['sitz', for (final (id, name) in leute) [id, name]]))
      ..wende((von: leute.first.$1, was: ['los', plan.kennung, plan.saat, Nachtvorrat.fassung, plan.stationen]));
    phase = Handphase.spiel;
  }
}
