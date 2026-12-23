import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/karte.dart';
import 'package:mordakte/altstadt/leben.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte_core/mordakte_core.dart' show Pt;

import '../beschattung/hilfe.dart' show stadtDaten;
import 'hilfe.dart';

StadtKarte karteFuer(Stadtleben leben, {void Function(Stadttat)? onTat}) => StadtKarte(stadtDaten(wetter: leben.wetter, zeit: leben.zeit), leben, onTat: onTat ?? (_) {});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final stadt = stadtInhalt();

  test('Jeder Ort, an dem jemand etwas zu tun hat, ist zu Fuß zu erreichen', () async {
    final k = karteFuer(neuesLeben(stadt)), tuer = k.platz(StadtKarte.tuer)!;
    final fehler = <String>[];
    void pruefe(String wer, Object? ort, {bool stehen = true}) {
      if (ort == null) return;
      final genau = ort is List ? ((ort[0] as num).toDouble(), (ort[1] as num).toDouble()) : k.platz(ort);
      if (genau == null) return fehler.add('$wer: $ort gibt es nicht');
      final (x, y) = genau;
      if (stehen && !k.raster.canStand(x, y, 0.04)) return fehler.add('$wer: bei $ort kann niemand stehen');
      final (zx, zy) = k.platz([x, y]) ?? genau;
      if (k.raster.findPath(Pt(tuer.$1.floor(), tuer.$2.floor()), Pt(zx.floor(), zy.floor())) == null) fehler.add('$wer: kein Weg nach $ort');
    }

    for (final m in stadt.leute.values) {
      for (final p in m.plaene) {
        pruefe(m.id, p.gang.start);
        for (final s in p.gang.weg) {
          pruefe(m.id, s.ort);
        }
      }
    }
    for (final g in stadt.gefallen) {
      for (final (i, s) in g.schritte.indexed) {
        final wo = '${g.id} $i';
        pruefe(wo, s.hin);
        for (final o in s.orte.keys) {
          pruefe(wo, o.contains(',') ? [for (final z in o.split(',')) double.parse(z)] : o);
        }
        for (final o in s.stellen) {
          pruefe(wo, o);
        }
        for (final p in s.buehne) {
          pruefe('$wo ${p.id}', p.start);
          for (final x in p.weg) {
            pruefe('$wo ${p.id}', x.ort);
          }
        }
      }
    }
    for (final v in stadt.vorfaelle.values) {
      pruefe('fall ${v.id}', v.ort);
    }
    for (final f in stadt.fundsachen.values) {
      for (final o in f.orte) {
        pruefe(f.id, o);
      }
    }
    for (final t in stadt.tiere.where((t) => t.benimmt == 'streift' || t.hoch == 0 && t.benimmt == 'sitzt')) {
      for (final o in t.orte) {
        pruefe('tier ${t.id}', o);
      }
    }
    for (final s in stadt.sehenswertes) {
      pruefe('ding ${s.id}', s.ort, stehen: false);
    }
    expect(fehler.toSet().join('\n'), '');
    await k.dispose();
  });

  test('Vierzehn Tage lang kommt jeder an, wo er hinwill', () async {
    final leben = neuesLeben(stadt);
    for (var i = 0; i < 42; i++, leben.bleibSitzen()) {
      final k = karteFuer(leben)..halte(false);
      final wo = '${leben.heute.tag} ${leben.zeit} ${leben.wetter}';
      expect(k.leute.keys.where((id) => !k.istPassant(id)).toSet(), {for (final m in stadt.leute.keys) if (leben.planVon(m) != null) m}, reason: wo);
      for (var t = 0.0; t < 40; t += 1 / 15) {
        k.szenenSchritt(1 / 15);
        k.gang.schritt(1 / 15, k.standort.$1, k.standort.$2);
      }
      for (final l in k.leute.values.where((l) => l.zuSehen)) {
        expect(k.raster.canStand(l.x, l.y, 0.1), isTrue, reason: '$wo: ${l.id} steckt fest bei ${l.x}, ${l.y}');
      }
      await k.dispose();
    }
  });

  test('Der Ball rollt bis zum Poller und lässt sich dort festhalten', () async {
    final leben = neuesLeben(stadt, stand: Stadtstand()..offen['ball'] = 0), taten = <Stadttat>[];
    final k = karteFuer(leben, onTat: taten.add)..halte(false);
    final g = leben.gefallen('ball')!, s = g.schritte.first;
    for (final o in s.stellen) {
      final [x as num, y as num] = o! as List;
      // ignore: invalid_use_of_protected_member
      k.stelleDetektiv(x.toDouble() - 1, y.toDouble());
      for (var t = 0.0; t < 8; t += 1 / 20) {
        k.szenenSchritt(1 / 20);
      }
    }
    final ball = k.kleines.singleWhere((x) => x.id == 'fang:ball');
    expect(ball.aktion, isNotNull);
    expect((ball.x, ball.y), (((s.stellen.last! as List)[0] as num).toDouble(), ((s.stellen.last! as List)[1] as num).toDouble()));
    await k.dispose();
  });
}
