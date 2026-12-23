import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'kapitel.dart';
import 'stand.dart';

/// Ein Rätsel des Kapitels. Der Zwischenstand bleibt gespeichert, Hilfen gibt es
/// der Reihe nach; ein falscher Versuch kostet nur Sterne.
class RaetselFenster extends StatefulWidget {
  const RaetselFenster({super.key, required this.stand, required this.raetsel, required this.onGeloest, required this.onZu});
  final ErmittlungsStand stand;
  final Raetsel raetsel;
  final VoidCallback onGeloest, onZu;

  @override
  State<RaetselFenster> createState() => _RaetselFensterState();
}

class _RaetselFensterState extends State<RaetselFenster> {
  Raetsel get r => widget.raetsel;
  Json get d => r.daten;
  String? _meldung;

  /// Durchgestrichene Hinweise eines Gitterrätsels.
  final _gestrichen = <int>{};
  late int? _griff = switch (r.art) {
    // Beim Zuordnen ist die erste freie Zeile schon aufgeklappt.
    RaetselArt.zuordnen || RaetselArt.gitter when _wert.contains(-1) => _wert.indexOf(-1),
    _ => null,
  };

  /// Belegung: je nach Art Radstellungen, Reihenfolge oder Zuordnung (-1 frei).
  late List<int> _wert = (widget.stand.raetselStand(r.id) as List?)?.cast<int>() ?? _anfang();

  List<String> _texte(String feld) => (d[feld] as List).cast<String>();
  List<String> get _zeichen => (d['zeichen'] as String? ?? '0123456789').split('');

  /// Mischt immer gleich, damit eine Hilfe und ein Neustart dasselbe zeigen, und nie in die Lösung.
  late final List<int> _gemischt = () {
    final n = switch (r.art) { RaetselArt.reihe => _texte('teile').length, RaetselArt.zuordnen || RaetselArt.gitter => _texte('rechts').length, _ => 0 };
    final l = [for (var i = 0; i < n; i++) i]..shuffle(math.Random(r.id.codeUnits.fold(7, (a, b) => a! * 31 + b & 0xffff)));
    if (n > 1 && [for (var i = 0; i < n; i++) l[i] == i].every((x) => x)) l.add(l.removeAt(0));
    return l;
  }();

  List<int> _anfang() => switch (r.art) {
        RaetselArt.schloss => List.filled((d['loesung'] as String).length, 0),
        RaetselArt.reihe => [..._gemischt],
        RaetselArt.zuordnen || RaetselArt.gitter => List.filled(_texte('links').length, -1),
        RaetselArt.scheibe => [0],
        RaetselArt.auswahl => [],
        RaetselArt.handgriff || RaetselArt.schleichen => const [],
      };

  void _setze(VoidCallback f) {
    setState(() {
      f();
      _meldung = null;
    });
    widget.stand.merkeRaetsel(r.id, _wert);
  }

  bool get _bereit => switch (r.art) {
        RaetselArt.zuordnen || RaetselArt.gitter => !_wert.contains(-1),
        RaetselArt.auswahl => _wert.isNotEmpty,
        _ => true,
      };

  bool get _richtig => switch (r.art) {
        RaetselArt.schloss => [for (final i in _wert) _zeichen[i]].join() == d['loesung'],
        RaetselArt.reihe => [for (var i = 0; i < _wert.length; i++) _wert[i] == i].every((x) => x),
        RaetselArt.zuordnen || RaetselArt.gitter => [for (var i = 0; i < _wert.length; i++) _texte('rechts')[_wert[i]] == _texte('rechts')[i]].every((x) => x),
        RaetselArt.scheibe => _wert.single == d['schluessel'],
        RaetselArt.auswahl => {..._wert}.length == (d['loesung'] as List).length && (d['loesung'] as List).every(_wert.contains),
        RaetselArt.handgriff || RaetselArt.schleichen => false,
      };

  void _pruefe() {
    if (_richtig) return widget.onGeloest();
    widget.stand.fehler++;
    setState(() => _meldung = L.of(context).ermittlung_noch_nicht);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final hilfen = widget.stand.hilfenGelesen('raetsel:${r.id}');
    return ErmittlungsFenster(
      titel: r.titel,
      onZu: widget.onZu,
      kinder: [
        for (final z in r.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z.text, style: s.text)),
        const SizedBox(height: MMass.s8),
        ...switch (r.art) {
          RaetselArt.schloss => [_schloss()],
          RaetselArt.reihe => _reihe(l),
          RaetselArt.zuordnen => _zuordnen(l),
          RaetselArt.gitter => [
              _hinweise(),
              ..._zuordnen(l),
            ],
          RaetselArt.scheibe => _scheibe(l),
          RaetselArt.auswahl => [
              for (final (i, o) in _texte('optionen').indexed)
                WahlZeile(o, gewaehlt: _wert.contains(i), onTap: () => _setze(() {
                      if ((d['loesung'] as List).length == 1) _wert = [];
                      if (!_wert.remove(i)) _wert.add(i);
                    })),
            ],
          RaetselArt.handgriff || RaetselArt.schleichen => const [],  // spielt in HandgriffSzene
        },
        if (_meldung case final m?) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Semantics(liveRegion: true, child: Text(m, style: s.erzaehler))),
        for (final h in r.hilfen.take(hilfen)) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(h, style: s.leise)),
      ],
      knoepfe: [
        if (hilfen < r.hilfen.length) MKnopf(text: hilfen == 0 ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen('raetsel:${r.id}')),
        MKnopf(text: l.ermittlung_pruefen, onPressed: _bereit ? _pruefe : null),
      ],
    );
  }

  /// Zahlenschloss: je Stelle ein Rad.
  Widget _schloss() {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final z = _zeichen;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final (i, w) in _wert.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(children: [
              IconButton(iconSize: 34, icon: const Icon(Icons.keyboard_arrow_up_rounded), tooltip: '${i + 1}: ${z[(w + 1) % z.length]}', onPressed: () => _setze(() => _wert[i] = (w + 1) % z.length)),
              Container(
                width: 56,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(MMass.r6),
                  border: Border.all(color: f.messing),
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund, f.flaecheHoch, f.grund]),
                ),
                // Die Schmuckschrift hat Mediävalziffern, eine Null sähe aus wie ein kleines o.
                child: Text(z[w], style: s.titel.copyWith(color: f.akzentHell, fontFeatures: const [FontFeature.liningFigures(), FontFeature.tabularFigures()])),
              ),
              IconButton(iconSize: 34, icon: const Icon(Icons.keyboard_arrow_down_rounded), tooltip: '${i + 1}: ${z[(w - 1 + z.length) % z.length]}', onPressed: () => _setze(() => _wert[i] = (w - 1 + z.length) % z.length)),
            ]),
          ),
      ]),
    );
  }

  /// Reihenfolge: ein Stück antippen, dann den Platz, mit dem es tauscht.
  List<Widget> _reihe(L l) {
    final teile = _texte('teile');
    return [
      Text(l.ermittlung_reihe_anleitung, style: MSchrift.von(context).leise),
      for (final (i, t) in _wert.indexed)
        WahlZeile('${i + 1}. ${teile[t]}', gewaehlt: _griff == i, onTap: () => _setze(() {
              final g = _griff;
              if (g == null) {
                _griff = i;
              } else {
                _griff = null;
                _wert.insert(i, _wert.removeAt(g));
              }
            })),
    ];
  }

  /// Hinweise eines Gitterrätsels auf einem Zettel; was man verbraucht hat, streicht man durch.
  Widget _hinweise() => MTafel(
        papier: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, h) in _texte('hinweise').indexed)
            Semantics(
              button: true,
              checked: _gestrichen.contains(i),
              child: InkWell(
                onTap: () => setState(() => _gestrichen.remove(i) || _gestrichen.add(i)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: MMass.s4),
                  child: Text(
                    h,
                    style: MPapierSchrift.maschine.copyWith(
                      fontSize: 13,
                      height: 1.3,
                      decoration: _gestrichen.contains(i) ? TextDecoration.lineThrough : null,
                      color: _gestrichen.contains(i) ? MPapierSchrift.maschine.color?.withValues(alpha: 0.45) : null,
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );

  /// Zuordnen: eine Zeile antippen, darunter klappen die Kärtchen auf.
  List<Widget> _zuordnen(L l) {
    final links = _texte('links'), rechts = _texte('rechts');
    final f = MFarben.von(context);
    return [
      const SizedBox(height: MMass.s8),
      Text(l.ermittlung_zuordnen_anleitung, style: MSchrift.von(context).leise),
      for (final (i, t) in links.indexed) ...[
        WahlZeile(t, unter: _wert[i] < 0 ? '…' : rechts[_wert[i]], gewaehlt: _griff == i, onTap: () => _setze(() => _griff = _griff == i ? null : i)),
        if (_griff == i)
          Padding(
            padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s8, 0, MMass.s8),
            child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [
              for (final g in _gemischt)
                ActionChip(
                  label: Text(rechts[g]),
                  // Schon vergeben: tritt zurück, wandert aber beim Antippen hierher.
                  backgroundColor: _wert[i] == g ? f.akzentSchwach : null,
                  labelStyle: _wert.contains(g) && _wert[i] != g ? TextStyle(color: f.papierLeise) : null,
                  onPressed: () => _setze(() {
                    // Gleiche Wörter dürfen mehrfach vorkommen; jedes Kärtchen gibt es einmal.
                    final alt = _wert.indexOf(g);
                    if (alt >= 0) _wert[alt] = -1;
                    _wert[i] = g;
                    final frei = _wert.indexOf(-1);
                    _griff = frei < 0 ? null : frei;
                  }),
                ),
            ]),
          ),
      ],
    ];
  }

  /// Geheimschrift: Die Scheibe verschiebt jeden Buchstaben gleich weit.
  List<Widget> _scheibe(L l) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final weit = (_wert.single - (d['schluessel'] as int)) % 26;
    String dreh(String t, int um) => String.fromCharCodes([
          for (final c in t.toUpperCase().codeUnits) c >= 65 && c <= 90 ? (c - 65 + um + 26) % 26 + 65 : c,
        ]);
    return [
      MTafel(papier: true, child: Text(dreh(d['klartext'] as String, weit), style: MPapierSchrift.maschine.copyWith(fontSize: 18, letterSpacing: 1.5))),
      const SizedBox(height: MMass.s8),
      Row(children: [
        IconButton(icon: const Icon(Icons.rotate_left_rounded), iconSize: 34, tooltip: l.ermittlung_zurueckdrehen, onPressed: () => _setze(() => _wert = [(_wert.single + 25) % 26])),
        Expanded(
          child: Column(children: [
            FittedBox(child: Text('ABCDEFGHIJKLMNOPQRSTUVWXYZ', style: s.text.copyWith(fontFamily: MPapierSchrift.maschine.fontFamily, letterSpacing: 3))),
            FittedBox(child: Text(dreh('ABCDEFGHIJKLMNOPQRSTUVWXYZ', _wert.single), style: s.text.copyWith(fontFamily: MPapierSchrift.maschine.fontFamily, letterSpacing: 3, color: f.akzentHell))),
          ]),
        ),
        IconButton(icon: const Icon(Icons.rotate_right_rounded), iconSize: 34, tooltip: l.ermittlung_weiterdrehen, onPressed: () => _setze(() => _wert = [(_wert.single + 1) % 26])),
      ]),
    ];
  }
}
