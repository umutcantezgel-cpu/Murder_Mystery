import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'schleichen.dart';
import 'welt_szene.dart';

/// Ein heimlicher Gang, wie ihn eine Akte beschreibt (`docs/SPIELWELT.md`).
/// Personen und Orte stehen mit ihren Kennungen aus dem Kanon da; [baue] macht
/// daraus den Gang für die Szene.
class SchleichPlan {
  const SchleichPlan._(this.json);

  factory SchleichPlan.fromJson(Map<String, Object?> json) {
    final art = json['art'];
    if (art != 'belauschen' && art != 'folgen') throw FormatException('Unbekannter Gang: $art');
    return SchleichPlan._(json);
  }

  final Map<String, Object?> json;

  bool get istFolgen => json['art'] == 'folgen';

  /// Alle Beteiligten (Kanon-Kennungen).
  List<String> get personen => istFolgen ? [json['wer'] as String] : [for (final p in json['leute'] as List) p is Map ? p['wer'] as String : p as String];

  static const _nachsicht = {'leicht': 1.8, 'mittel': 1.0, 'schwer': 0.65};

  Schleichen baue(WeltSzene szene, {VoidCallback? onNah, void Function(SchleichEnde ende)? onEnde}) {
    final nachsicht = _nachsicht[json['schwer'] ?? 'mittel'] ?? 1.0;
    String id(String person) => szene.daten.npcKennung[person] ?? person;
    (double, double) punkt(Object? p) => _punkt(szene, p) ?? (throw FormatException('Unbekannter Ort: $p'));
    if (istFolgen) {
      return Verfolgen(
        szene.raster,
        person: id(json['wer'] as String),
        start: _frei(szene, punkt(json['start'])),
        halte: [
          for (final h in json['weg'] as List)
            if (_frei(szene, punkt(h is Map ? h['ort'] : h)) case (final x, final y))
              SchleichHalt(x, y, pause: h is Map ? (h['pause'] as num? ?? 0).toDouble() : 0, umdrehen: h is Map && h['umdrehen'] == true),
        ],
        tempo: (json['tempo'] as num? ?? 1.55).toDouble(),
        nachsicht: nachsicht,
        onNah: onNah,
        onEnde: onEnde,
      );
    }
    final leute = json['leute'] as List;
    final ort = json['ort'] == null ? null : _frei(szene, punkt(json['ort']));
    final kreis = ort == null ? const <(double, double)>[] : _kreis(szene.raster, ort, leute.length);
    return Belauschen(
      szene.raster,
      leute: {
        for (final (i, p) in leute.indexed) id(p is Map ? p['wer'] as String : p as String): p is Map && p['ort'] != null ? _frei(szene, punkt(p['ort'])) : kreis[i],
      },
      saetze: [for (final s in (json['saetze'] as List).cast<Map>()) LauschSatz(id(s['wer'] as String), s['text'] as String)],
      hoerweite: (json['hoerweite'] as num? ?? 3.8).toDouble(),
      nachsicht: nachsicht,
      onNah: onNah,
      onEnde: onEnde,
    );
  }

  /// Ort, Möbel oder Tür des Kanons, oder `[x, y]`.
  static (double, double)? _punkt(WeltSzene szene, Object? p) {
    if (p is List) return ((p[0] as num).toDouble(), (p[1] as num).toDouble());
    final g = szene.daten.kanon.graph;
    if (g.orte[p] case final o?) return (o.x, o.y);
    if (g.einrichtung[p] case final e?) return (e.x + 0.5, e.y + 0.5);
    if (g.tueren[p] case final t?) return (t.kacheln.first.x + 0.5, t.kacheln.first.y + 0.5);
    return null;
  }

  /// Der Punkt selbst oder die nächste freie Stelle daneben.
  static (double, double) _frei(WeltSzene szene, (double, double) p) {
    if (szene.raster.canStand(p.$1, p.$2, Tuning.playerRadius)) return p;
    final n = szene.raster.nearestWalkable(p.$1.floor(), p.$2.floor());
    return n == null ? p : (n.x + 0.5, n.y + 0.5);
  }

  /// [anzahl] freie Plätze im Kreis um [m], einander zugewandt.
  static List<(double, double)> _kreis(TileGrid raster, (double, double) m, int anzahl) {
    if (anzahl <= 1) return [m];
    final r = anzahl == 2 ? 0.55 : 0.75;
    List<(double, double)>? best;
    var fehlt = anzahl + 1;
    for (var k = 0; k < 8; k++) {
      final plaetze = [
        for (var i = 0; i < anzahl; i++) (m.$1 + math.cos(k * math.pi / 8 + i * 2 * math.pi / anzahl) * r, m.$2 + math.sin(k * math.pi / 8 + i * 2 * math.pi / anzahl) * r),
      ];
      final zu = plaetze.where((p) => !raster.canStand(p.$1, p.$2, Tuning.playerRadius)).length;
      if (zu < fehlt) {
        fehlt = zu;
        best = plaetze;
      }
    }
    return best!;
  }
}
