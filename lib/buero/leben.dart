import 'dart:math' as math;

import '../game/scene/figure_painter.dart' show fnv32;
import '../meta/meta_store.dart';
import 'besuch.dart';
import 'moebel.dart';
import 'stand.dart';

/// Was in deinem Büro gerade los ist: wer da ist, wer klopft, was sich jemand wünscht und wo etwas wartet.
/// Kennt keine Oberfläche und keine Karte.
class Bueroleben {
  Bueroleben(this.buero, this.buch, this.meta, {this.offen = const {}, DateTime? jetzt}) : jetzt = jetzt ?? DateTime.now();

  final Buero buero;
  final Besuchsbuch buch;
  final MetaStore meta;

  /// Wo gerade etwas wartet, nach [Moebel.tut]: `tagesfall`, `post`, `radio`.
  final Set<String> offen;
  final DateTime jetzt;

  /// `tag`, `abend` oder `nacht`, nach der Uhr des Geräts.
  String get zeit => switch (jetzt.hour) { >= 7 && < 17 => 'tag', >= 17 && < 23 => 'abend', _ => 'nacht' };

  /// Im Winter schneit es manchmal, sonst regnet es ab und zu. Den ganzen Tag dasselbe.
  String get wetter {
    final wurf = fnv32('${jetzt.year}-${jetzt.month}-${jetzt.day}') % 10;
    return switch (jetzt.month) { 12 || 1 || 2 => wurf < 5 ? 'snow' : 'none', _ => wurf < 3 ? 'rain' : 'none' };
  }

  bool alle(Iterable<String> wenn) => wenn.every(gilt);

  /// Bedingungen aus `besuche.txt`: `nach:<kapitel>`, `steht:<moebel>`, `m:<merker>`, `war:<besuch>` oder
  /// `war:<besuch>:<antwort>`, `zeit:abend`, `monat:12`, `wetter:snow`, `offen:post`; mit `!` das Gegenteil, mit `|` eines von beiden.
  bool gilt(String b) {
    if (b.contains('|')) return b.split('|').any(gilt);
    if (b.startsWith('!')) return !gilt(b.substring(1));
    final schnitt = b.indexOf(':'), was = b.substring(schnitt + 1);
    return switch (b.substring(0, schnitt)) {
      'nach' => buero.geloest(was),
      'steht' => buero.steht.any((s) => s.moebel.id == was),
      'm' => meta.mitgenommen.contains(was) || meta.merker.contains(was),
      'war' => switch (was.split(':')) { [final id, final nr] => buero.besucht[id] == int.parse(nr), [final id] => buero.besucht.containsKey(id), _ => false },
      'zeit' => zeit == was,
      'monat' => jetzt.month == int.parse(was),
      'wetter' => wetter == was,
      'offen' => offen.contains(was),
      _ => throw FormatException('Bedingung: $b'),
    };
  }

  /// Wie voll es hier geworden ist, 0 bis 1: wer schon alles da war und was seit dem Einzug dazukam.
  /// Danach richtet sich, wie viele in der Musik mitspielen.
  double get fuelle => ((2 * buero.besucht.length + buero.steht.where((s) => s.moebel.heim == null).length) / 70).clamp(0.0, 1.0);

  /// Wer heute im Haus ist: Marlies fast immer, von den anderen jeden halben Tag andere drei.
  late final List<Bekannter> hausleute = () {
    final da = [for (final p in buch.leute.values) if (p.plaetze.isNotEmpty && alle(p.wenn)) p];
    final los = math.Random(fnv32('${jetzt.year}-${jetzt.month}-${jetzt.day}/${jetzt.hour ~/ 6}'));
    final andere = [for (final p in da) if (p.id != 'marlies') p]..shuffle(los);
    return [...da.where((p) => p.id == 'marlies'), ...andere.take(zeit == 'nacht' ? 1 : 3)];
  }();

  /// Der nächste Besuch, der noch nicht war.
  Besuch? get besuch => buch.besuche.where((b) => !buero.besucht.containsKey(b.id) && alle(b.wenn)).firstOrNull;

  /// Höchstens zwei offene Wünsche auf einmal.
  List<Wunsch> get wuensche => buch.wuensche.where((w) => !buero.wuensche.contains(w.id) && alle(w.wenn)).take(2).toList();

  /// Steht gerade alles so, wie es sich [w] wünscht?
  bool steht(Wunsch w) {
    bool passt(Stueck s, List<String> was) => was.contains(s.moebel.id) || was.contains('@${s.moebel.gruppe.name}');
    final bei = [for (final s in buero.steht) if (passt(s, w.bei)) s];
    final da = buero.steht.where((s) => passt(s, w.dinge) && (w.raum == null || buero.plan.raum(s.x, s.y)?.id == w.raum));
    return (w.bei.isEmpty ? da : da.where((s) => bei.any((b) => !identical(b, s) && math.max((b.x - s.x).abs(), (b.y - s.y).abs()) <= w.weit))).length >= w.zahl;
  }

  /// Wünsche, die seit dem letzten Mal in Erfüllung gingen.
  List<Wunsch> erfuelle() {
    final neu = wuensche.where(steht).toList();
    for (final w in neu) {
      buero.erfuellt(w.id);
    }
    return neu;
  }

  final Map<String, int> _dran = {};

  /// Was jemand aus dem Haus sagt; beim nächsten Mal etwas anderes. Was gerade nur unter einer Bedingung gilt, zuerst.
  List<Satz> sagt(Bekannter p) {
    final jetzt = [for (final a in p.alltag) if (alle(a.wenn)) a]..sort((a, b) => b.wenn.length.compareTo(a.wenn.length));
    if (jetzt.isEmpty) return const [];
    final n = _dran[p.id] ??= fnv32('${p.id}/${this.jetzt.day}/${this.jetzt.hour}') % jetzt.length;
    _dran[p.id] = n + 1;
    return jetzt[n % jetzt.length].saetze;
  }
}
