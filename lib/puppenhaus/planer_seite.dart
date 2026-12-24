import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bauer.dart';
import 'buehne.dart';
import 'haeuser.dart';
import 'haus_bild.dart';
import 'nacht.dart';
import 'verschicken.dart';

/// „Du bist der Dieb“: Man geht selbst durch den Abend, muss einmal mit dem Fundstück allein sein und denkt sich eine
/// Ausrede aus. Was die anderen erzählen, schreibt das Spiel, und zwar so, dass genau eine Lösung bleibt.
class PlanerSeite extends StatefulWidget {
  const PlanerSeite({super.key, required this.welt, this.onProbe, this.onFertig, required this.onZu, this.leiste, this.saat});
  final Puppenwelt welt;

  /// Die fertige Nacht selbst lösen.
  final ValueChanged<Nacht>? onProbe;

  /// Zu mehreren: Die fertige Nacht kommt auf den Tisch, statt verschickt zu werden.
  final ValueChanged<Nacht>? onFertig;

  /// Zu mehreren: eine Zeile unter dem Titel.
  final Widget? leiste;
  final VoidCallback onZu;

  /// Für Proben immer gleich.
  final int? saat;

  @override
  State<PlanerSeite> createState() => _PlanerSeiteState();
}

enum _Schritt { haus, weg, ausrede, fertig }

class _PlanerSeiteState extends State<PlanerSeite> {
  late int _saat = widget.saat ?? math.Random().nextInt(1 << 30);
  Puppenhaus? _haus;
  int _ich = 0, _ding = 0, _ort = 0, _zeit = 0;
  Wege _andere = const [];
  final List<int> _weg = [];
  int? _tat, _ausrede;
  Nacht? _nacht;
  bool _schlecht = false;
  int _fassung = 0;

  _Schritt get _schritt => _haus == null ? _Schritt.haus : (_nacht != null ? _Schritt.fertig : (_tat != null ? _Schritt.ausrede : _Schritt.weg));

  /// Fünf Puppen spielen mit; wer man selbst ist, wird gewürfelt.
  static const _puppen = 5;

  void _beginne(Puppenhaus h) {
    final w = Wuerfel(_saat);
    _haus = h;
    _ding = w.bis(h.dinge.length);
    _ich = w.bis(_puppen);
    _neueGaeste(w);
  }

  /// Würfelt die Wege der anderen, bis das Fundstück wenigstens einmal unbewacht ist.
  void _neueGaeste(Wuerfel w) {
    final h = _haus!, nachbarn = Haus.nachbarn(h.tueren);
    while (true) {
      final alle = spaziere(w, _puppen, h.tueren);
      final ort = w.bis(Haus.zimmer), start = alle[_ich][0];
      bool frei(int t) => [for (var p = 0; p < _puppen; p++) if (p != _ich) alle[p][t]].every((r) => r != ort);
      // Der Weg dorthin muss zu schaffen sein, und ganz von allein darf es nicht gehen.
      final wann = [for (var t = 1; t < Haus.zeiten; t++) if (frei(t) && _schritte(nachbarn, start, ort) <= t) t];
      if (start == ort || wann.isEmpty) continue;
      _andere = alle;
      _ort = ort;
      break;
    }
    _weg
      ..clear()
      ..add(_andere[_ich][0]);
    _tat = _ausrede = _nacht = null;
    _schlecht = false;
    _zeit = 0;
  }

  static int _schritte(List<int> nachbarn, int von, int nach) {
    var da = 1 << von, n = 0;
    while (da >> nach & 1 == 0) {
      for (var r = 0, vorher = da; r < Haus.zimmer; r++) {
        if (vorher >> r & 1 == 1) da |= nachbarn[r];
      }
      n++;
    }
    return n;
  }

  List<List<int?>> get _wege => [
        for (var p = 0; p < _puppen; p++)
          p == _ich ? [for (var t = 0; t < Haus.zeiten; t++) t < _weg.length ? _weg[t] : null] : [for (var t = 0; t < Haus.zeiten; t++) t < _weg.length || _tat != null ? _andere[p][t] : null],
      ];

  bool _allein(int t) => _weg[t] == _ort && [for (var p = 0; p < _puppen; p++) if (p != _ich) _andere[p][t]].every((r) => r != _ort);

  void _geh(int zimmer) {
    Klang.instanz.spiele('figur', laut: 0.6);
    Haptics.light();
    setState(() {
      _weg.add(zimmer);
      _zeit = _weg.length - 1;
      if (_weg.length == Haus.zeiten) {
        // Die späteste Gelegenheit ist die unauffälligste.
        _tat = [for (var t = 0; t < Haus.zeiten; t++) if (_allein(t)) t].lastOrNull;
        if (_tat case final t?) _zeit = t;
      }
    });
  }

  void _zurueck() => setState(() {
        if (_nacht != null) {
          _nacht = null;
          _ausrede = null;
        } else if (_weg.length > 1) {
          _tat = null;
          _schlecht = false;
          _weg.removeLast();
          _zeit = _weg.length - 1;
        }
      });

  void _rede(int zimmer) {
    _ausrede = zimmer;
    _fassung = 0;
    _schreibe();
  }

  /// Lässt die Puppen erzählen und nimmt von einigen Fassungen die verzwickteste.
  void _schreibe() {
    final h = _haus!, wege = [for (var p = 0; p < _puppen; p++) p == _ich ? [..._weg] : _andere[p]];
    Nacht? beste;
    var am = 0.0;
    for (var i = 0; i < 24; i++) {
      final w = Wuerfel(_saat + 7919 * (_fassung * 24 + i) + _ausrede! * 31);
      final n = baueNacht(w, haus: h.nr, tueren: h.tueren, ding: _ding, wege: wege, dieb: _ich, zeit: _tat!, ausrede: _ausrede!, vorgabe: stufen[i.isEven ? 3 : 2]);
      if (n == null) continue;
      final k = knifflig(n);
      if (k > am) (beste, am) = (n, k);
    }
    _fassung++;
    Klang.instanz.spiele(beste == null ? 'pech' : 'erfolg', laut: 0.7);
    setState(() {
      _nacht = beste;
      _schlecht = beste == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: Padding(
          padding: EdgeInsets.only(top: rand.top),
          child: _schritt == _Schritt.haus
              ? _wahl(context, breit)
              : LayoutBuilder(
                  builder: (context, box) {
                    final b = breit ? math.min(box.maxWidth * 0.5, PuppenBuehne.breiteFuer(box.maxHeight - 96, brett: false)) : math.min(box.maxWidth - 16, PuppenBuehne.breiteFuer(box.maxHeight * 0.55, brett: false));
                    final bild = SizedBox(width: b, child: Column(mainAxisSize: MainAxisSize.min, children: [_buehne(), const SizedBox(height: 6), _uhren(breit ? 40 : 34)]));
                    final text = Padding(padding: EdgeInsets.fromLTRB(breit ? 0 : 16, 8, breit ? 40 : 16, rand.bottom + 24), child: _text(context, breit));
                    if (breit) {
                      return Row(
                        children: [
                          Expanded(child: Center(child: bild)),
                          SizedBox(width: math.min(box.maxWidth * 0.46, 640), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_kopf(context, true), Expanded(child: RollFlaeche(child: text))])),
                        ],
                      );
                    }
                    return RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_kopf(context, false), Center(child: bild), text]));
                  },
                ),
        ),
      ),
    );
  }

  Widget _kopf(BuildContext context, bool breit) => Padding(
        padding: breit ? const EdgeInsets.fromLTRB(0, 22, 16, 10) : const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Row(
          children: [
            Expanded(child: Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(L.of(context).phaus_planen, style: MSchrift.von(context).titel.copyWith(fontSize: breit ? 40 : 25, height: 1.1))))),
            ZuKnopf(onZu: widget.onZu),
          ],
        ), ?widget.leiste]),
      );

  Widget _wahl(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    return RollFlaeche(
      child: Padding(
        padding: EdgeInsets.fromLTRB(breit ? 48 : 0, 0, breit ? 48 : 0, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _kopf(context, breit),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: breit ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.phaus_planen_text, style: s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.3)),
                  const SizedBox(height: MMass.s16),
                  Text(l.phaus_plan_haus, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22)),
                  const SizedBox(height: MMass.s12),
                  LayoutBuilder(
                    builder: (context, box) {
                      final spalten = box.maxWidth > 1000 ? 6 : (box.maxWidth > 560 ? 3 : 2);
                      final b = (box.maxWidth - (spalten - 1) * 18) / spalten;
                      return Wrap(
                        spacing: 18,
                        runSpacing: 18,
                        children: [
                          for (final h in widget.welt.haeuser)
                            Semantics(
                              button: true,
                              label: h.name,
                              excludeSemantics: true,
                              onTap: () => setState(() => _beginne(h)),
                              child: MTipp(
                                key: ValueKey('haus-${h.id}'),
                                onTap: () => setState(() => _beginne(h)),
                                child: SizedBox(
                                  width: b,
                                  child: Column(
                                    children: [
                                      AspectRatio(aspectRatio: Hausmass.breite / Hausmass.hoehe, child: HausBild(id: h.id, arten: h.arten, tueren: h.tueren)),
                                      const SizedBox(height: 5),
                                      Text(h.name, textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: breit ? 21 : 18, height: 1.1)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buehne() {
    final h = _haus!;
    final offen = switch (_schritt) {
      _Schritt.weg when _weg.length < Haus.zeiten => Haus.nachbarn(h.tueren)[_weg.last],
      _Schritt.ausrede => Haus.alleZimmer & ~(1 << _ort),
      _ => null,
    };
    return PuppenBuehne(
      welt: widget.welt,
      haus: h,
      wege: _wege,
      zeit: _zeit,
      ding: _ding,
      ort: _ort,
      wann: _tat == null ? const [] : [_tat!],
      gewaehlt: _ich,
      offeneZimmer: offen,
      beute: _tat != null && _zeit >= _tat! ? _ich : null,
      brett: false,
      onZimmer: offen == null ? null : (r) => _schritt == _Schritt.weg ? _geh(r) : _rede(r),
    );
  }

  Widget _uhren(double groesse) => Row(
        children: [
          for (var t = 0; t < Haus.zeiten; t++)
            Expanded(
              child: Opacity(
                opacity: t < _weg.length ? 1 : 0.4,
                child: Uhrknopf(stunde: t, text: L.of(context).phaus_stunden.split(',')[t], an: t == _zeit, tatzeit: t == _tat, groesse: groesse, onTap: t < _weg.length && _schritt != _Schritt.weg ? () => setState(() => _zeit = t) : null),
              ),
            ),
        ],
      );

  Widget _text(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), h = _haus!;
    final e = Erzaehler(l, widget.welt, h), ding = h.dinge[_ding].name, wo = h.zimmer[_ort].wo;
    final gross = s.ueberschrift.copyWith(fontSize: breit ? 28 : 21, height: 1.15);
    final text = s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.28);
    final zurueck = MKnopf(key: const ValueKey('plan-zurueck'), text: l.phaus_plan_zurueck, art: MKnopfArt.leise, onPressed: _zurueck);
    final ziel = Text(l.phaus_plan_start(e.name(_ich), ding[0].toUpperCase() + ding.substring(1), wo), style: text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...switch (_schritt) {
          _Schritt.weg when _weg.length < Haus.zeiten => [
              ziel,
              const SizedBox(height: MMass.s12),
              Semantics(liveRegion: true, child: Text(l.phaus_plan_weg(e.stunden[_weg.length]), style: gross.copyWith(color: f.akzentHell))),
              const SizedBox(height: MMass.s12),
              Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [
                if (_weg.length > 1)
                  zurueck
                else
                  MKnopf(
                    text: l.phaus_plan_neu,
                    art: MKnopfArt.leise,
                    icon: Icons.casino_rounded,
                    onPressed: () => setState(() {
                      _saat += 101;
                      _beginne(h);
                    }),
                  ),
              ]),
            ],
          _Schritt.weg => [
              Text(l.phaus_plan_nie_allein(wo), style: text.copyWith(color: f.akzentHell)),
              const SizedBox(height: MMass.s12),
              Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('plan-zurueck'), text: l.phaus_plan_zurueck, onPressed: _zurueck)),
            ],
          _Schritt.ausrede => [
              Semantics(liveRegion: true, child: Text(l.phaus_plan_ausrede(e.stunden[_tat!]), style: gross.copyWith(color: f.akzentHell))),
              if (_schlecht) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.phaus_plan_schlecht, style: text)),
              const SizedBox(height: MMass.s12),
              Align(alignment: Alignment.centerLeft, child: zurueck),
            ],
          _ => [
              Semantics(liveRegion: true, child: Text(l.phaus_plan_fertig, style: gross.copyWith(color: f.akzentHell))),
              Text(l.phaus_plan_stufe('${_verzwickt(_nacht!)}'), style: text),
              const SizedBox(height: MMass.s8),
              Wrap(
                spacing: MMass.s8,
                runSpacing: MMass.s8,
                children: [
                  if (widget.onFertig case final fertig?)
                    MKnopf(key: const ValueKey('plan-fertig'), text: l.phaus_runde_abgeben, icon: Icons.check_rounded, onPressed: () => fertig(_nacht!))
                  else
                    Builder(builder: (knopf) => MKnopf(key: const ValueKey('plan-schicken'), text: l.phaus_schicken, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschicke(knopf, _nacht!, e)))),
                  if (widget.onProbe case final probe?) MKnopf(key: const ValueKey('plan-probe'), text: l.phaus_plan_probe, art: MKnopfArt.zweit, onPressed: () => probe(_nacht!)),
                  MKnopf(text: l.phaus_plan_mischen, art: MKnopfArt.leise, onPressed: _schreibe),
                  zurueck,
                ],
              ),
              const SizedBox(height: MMass.s16),
              for (final (i, x) in _nacht!.saetze.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i > 0 && _nacht!.saetze[i - 1].wer != x.wer ? 7 : 1),
                  child: Text.rich(
                    TextSpan(children: [
                      if (x.wer >= 0) TextSpan(text: '${e.name(x.wer)}: ', style: TextStyle(color: f.papierLeise)),
                      // Die Ausrede ist der einzige Satz, der nicht stimmt.
                      TextSpan(text: e.satz(x), style: stimmt(x, _nacht!.wege) == false ? TextStyle(color: f.akzentHell) : null),
                    ]),
                    style: text.copyWith(fontSize: breit ? 18 : 15.5),
                  ),
                ),
            ],
        },
      ],
    );
  }

  static int _verzwickt(Nacht n) => switch (knifflig(n)) { < 1.8 => 1, < 2.8 => 2, < 4 => 3, _ => 4 };
}
