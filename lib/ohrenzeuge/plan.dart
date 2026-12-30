import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'band.dart';
import 'kulisse.dart' show dingBilder;

const _tinte = Color(0xFF2B2622), _feld = Color(0xFFE9DEC4), _gewaehlt = Color(0xFFFFE7A6), _rand = Color(0xFFC0622F);

/// Der Raum von oben, in Feldern: vorn das Mikrofon, hinten die Wand. Ein Tipp sagt: Hier war es.
class Raumplan extends StatelessWidget {
  const Raumplan({super.key, required this.kiste, required this.frage, required this.stelle, required this.onStelle, required this.breit});
  final Kiste kiste;
  final int frage;
  final (double x, double y)? stelle;
  final ValueChanged<(double, double)> onStelle;
  final bool breit;

  static const spalten = 7, reihen = 4;

  static (double, double) mitte(int spalte, int reihe) => (-1 + (spalte + 0.5) * 2 / spalten, 1 - (reihe + 0.5) / reihen);

  /// Das Feld, in dem eine Stelle liegt.
  static (int spalte, int reihe) feld(double x, double y) => (((x + 1) / 2 * spalten).floor().clamp(0, spalten - 1), ((1 - y) * reihen).floor().clamp(0, reihen - 1));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    final drin = <(int, int), List<Ort>>{};
    for (final o in kiste.orte.values) {
      if (o.h == 0) (drin[feld(o.x, o.y)] ??= []).add(o);
    }
    final hier = stelle == null ? null : feld(stelle!.$1, stelle!.$2);
    Widget zelle(int c, int r) {
      final dinge = drin[(c, r)] ?? const <Ort>[], an = hier == (c, r);
      final (x, y) = mitte(c, r);
      final boden = kiste.boeden.values.where((b) => b.hat(x, y)).firstOrNull;
      return Semantics(
        button: true,
        selected: an,
        label: '${l.ohr_plan_feld(r + 1, c + 1)}${[for (final o in dinge) ', ${o.name.text}', if (boden != null) ', ${boden.name.text}'].join()}',
        excludeSemantics: true,
        onTap: () => onStelle((x, y)),
        child: MTipp(
          key: ValueKey('plan-$frage-$c-$r'),
          onTap: () {
            Klang.instanz.spiele('stiftfall', laut: 0.5);
            onStelle((x, y));
          },
          child: Container(
            height: breit ? 58 : 46,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: an ? _gewaehlt : (boden == null ? _feld : Color.lerp(_feld, const Color(0xFF8E9C9A), 0.34)),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: an ? _rand : const Color(0x332B2622), width: an ? 2.4 : 1),
            ),
            alignment: Alignment.center,
            child: an
                ? Icon(Icons.place_rounded, size: breit ? 32 : 26, color: _rand)
                : (dinge.isEmpty ? null : Icon(dinge.first.tuer ? Icons.door_front_door_outlined : dingBilder[dinge.first.bild] ?? Icons.circle_outlined, size: breit ? 25 : 20, color: _tinte.withValues(alpha: 0.72))),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.ohr_plan, style: s.leise.copyWith(fontSize: breit ? 16 : 14, color: const Color(0xFF6A5A3C))),
        const SizedBox(height: 4),
        for (var r = 0; r < reihen; r++) Row(children: [for (var c = 0; c < spalten; c++) Expanded(child: zelle(c, r))]),
        const SizedBox(height: 2),
        const Center(child: Icon(Icons.mic_rounded, size: 24, color: _tinte)),
      ],
    );
  }
}

/// Das Klopfalphabet als Tafel zum Schreiben: Reihe und Platz zählen, Feld antippen.
class Klopftafel extends StatelessWidget {
  const Klopftafel({super.key, required this.frage, required this.wort, required this.onWort, required this.breit});
  final int frage;
  final String wort;
  final ValueChanged<String> onWort;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    final zahl = s.marke.copyWith(fontSize: breit ? 17 : 15, color: const Color(0xFF8A4A2C));
    Widget kopf(int n) => Text('$n', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: zahl);
    Widget feld(String b, int r, int c) => Expanded(
          child: MTipp(
            key: ValueKey('klopf-$frage-$b'),
            onTap: () {
              Klang.instanz.spiele('stiftsitz', laut: 0.5);
              if (wort.length < 10) onWort(wort + b);
            },
            child: Semantics(
              button: true,
              label: l.ohr_tafel_feld(b, r, c),
              excludeSemantics: true,
              child: Container(
                height: breit ? 46 : 42,
                margin: const EdgeInsets.all(1.5),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _feld, borderRadius: BorderRadius.circular(2), border: Border.all(color: const Color(0x552B2622))),
                child: Text(b == 'I' ? 'I J' : b, textScaler: TextScaler.noScaling, style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 21, height: 1, color: _tinte)),
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.ohr_tafel, style: s.leise.copyWith(fontSize: breit ? 16 : 14, color: const Color(0xFF6A5A3C))),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Container(
                  height: 46,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: _gewaehlt, borderRadius: BorderRadius.circular(2), border: Border.all(color: _rand)),
                  child: Text(wort.isEmpty ? '…' : wort, textScaler: TextScaler.noScaling, style: s.ueberschrift.copyWith(fontSize: 28, height: 1, letterSpacing: 5, color: _tinte)),
                ),
              ),
            ),
            IconButton(key: ValueKey('klopf-weg-$frage'), onPressed: wort.isEmpty ? null : () => onWort(wort.substring(0, wort.length - 1)), icon: const Icon(Icons.backspace_outlined, size: 24), tooltip: l.ohr_tafel_weg, style: IconButton.styleFrom(foregroundColor: _tinte, minimumSize: const Size.square(MMass.tippflaeche))),
          ],
        ),
        const SizedBox(height: 6),
        Row(children: [const SizedBox(width: 26), for (var c = 1; c <= 5; c++) Expanded(child: kopf(c))]),
        for (final (r, reihe) in Klopfalphabet.reihen.indexed)
          Row(children: [SizedBox(width: 26, child: kopf(r + 1)), for (final (c, b) in reihe.split('').indexed) feld(b, r + 1, c + 1)]),
      ],
    );
  }
}
