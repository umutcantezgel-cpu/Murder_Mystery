import '../../party/ablauf.dart';
import '../runden_uhr.dart' show abendZeitFeld;
import '../schlosskeller_raum.dart' show PartyRaumFehler;
import 'raum_modul.dart';

/// Was auf einem Zettel stehen kann. Der Raum kennt nur die Sätze, nie freien Text; den Wortlaut hat die App in ihrer
/// Sprache. So bleibt alles jugendfrei, und jeder Satz passt an jeden Tisch.
enum ZettelSatz {
  weissWas,
  luegst,
  schweige,
  angebot,
  hilfe,
  zusammen,
  beobachtet,
  ablenken,
  verzeih,
  danke,
  ja,
  nein,
  traueNicht(figur: true),
  luegt(figur: true),
  gesehen(figur: true),
  fragNoch(figur: true),
  treffen(ort: true),
  schauNach(ort: true),
  warDort(ort: true, figur: true);

  const ZettelSatz({this.figur = false, this.ort = false});

  /// Nennt der Satz eine Figur oder einen Raum? Dann gehören sie dazu, sonst dürfen sie nicht dabei sein.
  final bool figur;
  final bool ort;

  static ZettelSatz? lesen(Object? name) => values.where((s) => s.name == name).firstOrNull;
}

/// Ein Zwischenruf, der kurz auf allen Geräten erscheint.
enum Zwischenruf {
  oh,
  verdacht,
  unsinn,
  bravo,
  ruhe;

  static Zwischenruf? lesen(Object? name) => values.where((r) => r.name == name).firstOrNull;
}

class _Zettel {
  _Zettel(this.nr, this.von, this.an, this.satz, this.figur, this.ort, this.runde, {required this.unterschrieben});

  final int nr;
  final String von;
  final String an;
  final ZettelSatz satz;
  final String? figur;
  final String? ort;
  final int runde;
  final bool unterschrieben;
  bool gelesen = false;

  Map<String, Object?> get inhalt => {'satz': satz.name, 'figur': ?figur, 'ort': ?ort, 'runde': runde};
}

/// Zettel unter dem Tisch und Zwischenrufe im Online-Abend.
///
/// - `zettel {an, satz, figur?, ort?, unterschrieben?}` steckt einem anderen Platz heimlich einen Zettel zu, höchstens
///   [jeRunde] je Runde und Platz. Ohne Unterschrift erfährt der Empfänger nicht, von wem er kommt.
/// - `zettelGelesen {nr}` meldet, dass der Empfänger ihn aufgefaltet hat.
/// - `ruf {art}` ruft für alle sichtbar dazwischen, je Platz höchstens alle [rufPause].
///
/// Alle sehen nur, wie viele Zettel unterwegs waren. Erst ab dem Finale liegen alle offen auf dem Tisch, mit Absender.
/// Zettel sagen nichts über den Fall: Sie kommen von Menschen, und die dürfen lügen. Der Partie ändern sie nichts.
class ZettelModul extends RaumModul {
  static const jeRunde = 3;
  static const rufPause = Duration(seconds: 4);

  /// So viele Rufe trägt die Ansicht: genug, damit ein Gerät nach kurzer Funkstille keinen verpasst.
  static const _rufe = 4;

  final _zettel = <_Zettel>[];
  final _gerufen = <({int nr, String von, Zwischenruf art})>[];
  final _letzterRuf = <String, int>{};
  var _rufNr = 0;

  @override
  Map<String, Set<String>> get nachrichten => const {
    'zettel': {'an', 'satz', 'figur', 'ort', 'unterschrieben'},
    'zettelGelesen': {'nr'},
    'ruf': {'art'},
  };

  /// Zugesteckt wird vom ersten Erzählen bis zur Anklage. Danach ist alles heraus.
  static bool _offen(PartyPhase? p) => p != null && p.index > PartyPhase.rollen.index && p.index < PartyPhase.finale.index;

  int _frei(RaumKontext k, String id) => jeRunde - _zettel.where((z) => z.von == id && z.runde == k.runde).length;

  @override
  void nachricht(RaumKontext k, String id, String typ, Map<String, Object?> inhalt) {
    switch (typ) {
      case 'zettel':
        final an = inhalt['an'], satz = ZettelSatz.lesen(inhalt['satz']), figur = inhalt['figur'], ort = inhalt['ort'];
        final unterschrieben = inhalt['unterschrieben'] ?? false;
        if (an is! String || an == id || !k.spielerIds.contains(an) || satz == null || unterschrieben is! bool) {
          throw const PartyRaumFehler('invalid');
        }
        if (satz.figur ? figur is! String || k.kanon.figur(figur) == null : figur != null) throw const PartyRaumFehler('invalid');
        if (satz.ort ? ort is! String || !k.kanon.graph.raeume.containsKey(ort) : ort != null) throw const PartyRaumFehler('invalid');
        if (!_offen(k.phase)) throw const PartyRaumFehler('invalid_phase');
        if (_frei(k, id) <= 0) throw const PartyRaumFehler('zettel_leer');
        _zettel.add(
          _Zettel(_zettel.length + 1, id, an, satz, figur as String?, ort as String?, k.runde, unterschrieben: unterschrieben),
        );
      case 'zettelGelesen':
        final z = _zettel.where((z) => z.nr == inhalt['nr'] && z.an == id).firstOrNull;
        if (z == null) throw const PartyRaumFehler('invalid');
        z.gelesen = true;
      case 'ruf':
        final art = Zwischenruf.lesen(inhalt['art']), zeit = inhalt[abendZeitFeld];
        if (art == null || zeit is! int) throw const PartyRaumFehler('invalid');
        final zuletzt = _letzterRuf[id];
        if (zuletzt != null && zeit - zuletzt < rufPause.inMilliseconds) throw const PartyRaumFehler('zu_schnell');
        _letzterRuf[id] = zeit;
        _gerufen.add((nr: ++_rufNr, von: id, art: art));
        if (_gerufen.length > _rufe) _gerufen.removeAt(0);
    }
  }

  @override
  void phaseGewechselt(RaumKontext k) => _gerufen.clear();

  @override
  Map<String, Object?> oeffentlich(RaumKontext k, String id) {
    final phase = k.phase;
    if (phase == null || phase == PartyPhase.rollen) return const {};
    return {
      'zettel': {
        'zahl': _zettel.length,
        if (_gerufen.isNotEmpty) 'rufe': [for (final r in _gerufen) {'nr': r.nr, 'von': r.von, 'art': r.art.name}],
        if (phase.index >= PartyPhase.aufloesung.index)
          'alle': [for (final z in _zettel) {'von': z.von, 'an': z.an, ...z.inhalt, 'unterschrieben': z.unterschrieben}],
      },
    };
  }

  @override
  Map<String, Object?> privat(RaumKontext k, String id) {
    final phase = k.phase;
    if (phase == null || phase == PartyPhase.rollen) return const {};
    return {
      'zettel': {
        if (_offen(phase)) 'frei': _frei(k, id),
        'post': [
          for (final z in _zettel)
            if (z.an == id) {'nr': z.nr, ...z.inhalt, 'gelesen': z.gelesen, if (z.unterschrieben) 'von': z.von},
        ],
        'gesendet': [
          for (final z in _zettel)
            if (z.von == id) {'nr': z.nr, 'an': z.an, ...z.inhalt, 'gelesen': z.gelesen, 'unterschrieben': z.unterschrieben},
        ],
      },
    };
  }
}
