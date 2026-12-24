import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/verschicken.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'ding_bild.dart';
import 'kurzkrimi.dart';
import 'kurzplan.dart';
import 'regie.dart';
import 'stueck.dart';
import 'tisch.dart';

/// Die Adresse, unter der genau dieser selbst geschriebene Fall auf Sendung geht. [von] steht dann als Name darüber.
String fallAdresse(Kurzplan p, {String? von, Uri? seite}) => spielAdresse('/auf-sendung?fall=${p.code}${von == null || von.isEmpty ? '' : '&von=${Uri.encodeQueryComponent(von)}'}', seite);

/// Der Schreibtisch: einen Fall für „Nebel in drei Minuten“ selbst ausdenken. Was fehlt, wer war in der Nähe, wie klingt
/// jeder, und wer war es. Alles, was man anfasst, hört man sofort, und die drei sagen gleich, was sie im Verhör sagen werden.
class SchreibSeite extends StatefulWidget {
  const SchreibSeite({super.key, required this.programm, required this.buch, required this.onProbe, required this.onZu, this.stumm = false});
  final Programm programm;
  final Kurzbuch buch;

  /// Den Fall einmal selbst senden.
  final ValueChanged<Kurzplan> onProbe;
  final VoidCallback onZu;

  /// Für Bilder und Proben.
  final bool stumm;

  @override
  State<SchreibSeite> createState() => _SchreibSeiteState();
}

class _SchreibSeiteState extends State<SchreibSeite> {
  late Kurzplan _p;
  late final Tisch _tisch;
  late final Sprecher _sprecher = widget.stumm ? Sprecher.stumm() : Sprecher(const ['sendung_kurz']);

  /// Was die drei zuletzt gesagt haben.
  final Map<int, Rede> _gesagt = {};
  int _dran = 0;

  Kurzbuch get _b => widget.buch;

  @override
  void initState() {
    super.initState();
    final meta = context.read<MetaStore>();
    _p = Kurzplan.lies(meta.eigenerKrimi, _b) ?? Kurzplan.wuerfle(_b, math.Random().nextInt(100000));
    final dinge = {
      for (final t in _b.taten) t.einsatz.ding,
      for (final (an, _) in _b.wetter) an.ding,
      for (final v in _b.leute) for (final m in Merkmal.values) for (final w in v.werte(m)) _ding(m, w),
    };
    _tisch = Tisch([for (final d in Dinge.alle) if (dinge.contains(d)) d], jetzt: () => DateTime.now().millisecondsSinceEpoch, stumm: widget.stumm);
    unawaited(_tisch.laden());
  }

  @override
  void dispose() {
    _dran = -1;
    _sprecher.dispose();
    _tisch.dispose();
    super.dispose();
  }

  static String _ding(Merkmal m, String wert) => m == Merkmal.rein && wert != 'telefon' ? 'knoechel' : wert;
  static int _mal(Merkmal m, String wert) => switch (wert) { 'zwei' || 'schluessel' || 'hupe' || 'stock' => 2, 'vier' => 4, 'herr' || 'dame' || 'ballon' => 3, 'kokos' => 6, _ => 1 };

  /// Erst das Geräusch, dann, wer etwas dazu zu sagen hat. Wer schon weiterblättert, schneidet beides ab.
  Future<void> _hoer(String ding, int mal, [String? rolle, Rede? r]) async {
    final meiner = ++_dran;
    _sprecher.stopp();
    _tisch.allesStill();
    if (Dinge.art(ding) == Dingart.tipp) {
      for (var i = 0; i < mal; i++) {
        if (i > 0) await Future<void>.delayed(Duration(milliseconds: ding == 'kokos' ? 230 : 430));
        if (meiner != _dran) return;
        _tisch.tippe(ding);
      }
      await Future<void>.delayed(Duration(milliseconds: Dinge.nachMs(ding) + 150));
    } else {
      _tisch.tippe(ding, ms: 1500);
      await Future<void>.delayed(const Duration(milliseconds: 1700));
      if (meiner == _dran) _tisch.allesStill();
    }
    if (meiner == _dran && rolle != null && r != null) await _sprecher.sag(rolle, r.text.text);
  }

  Future<void> _sag(String rolle, Rede r) {
    _dran++;
    _tisch.allesStill();
    return _sprecher.sag(rolle, r.text.text);
  }

  void _aendere(VoidCallback was) {
    setState(was);
    if (_p.fehler(_b).isEmpty) context.read<MetaStore>().eigenerKrimi = _p.nummer;
  }

  void _waehle(int i, Merkmal m, int n) {
    final v = _b.leute[_p.leute[i].wer], w = v.werte(m)[n], r = m == Merkmal.gang ? null : v.erzaehlt[m]![w];
    _aendere(() {
      _p.leute[i].wie[m] = n;
      if (r != null) _gesagt[i] = r;
    });
    unawaited(_hoer(_ding(m, w), _mal(m, w), v.id, r));
  }

  /// Der oder die Nächste in der Kartei, die nicht schon am Tisch sitzt.
  void _tausche(int i, int schritt) {
    final da = {for (final p in _p.leute) p.wer};
    var n = _p.leute[i].wer;
    do {
      n = (n + schritt) % _b.leute.length;
    } while (da.contains(n));
    final v = _b.leute[n], r = v.ist[_p.saat % v.ist.length];
    _aendere(() {
      _p.leute[i] = Planperson(n);
      _gesagt[i] = r;
    });
    unawaited(_sag(v.id, r));
  }

  void _taeter(int i) {
    final v = _b.leute[_p.leute[i].wer], r = v.ja[_p.saat % v.ja.length];
    _aendere(() {
      _p.taeter = i;
      _gesagt[i] = r;
    });
    unawaited(_sag(v.id, r));
  }

  void _tat(int n) {
    final t = _b.taten[n];
    _aendere(() => _p.tat = n);
    unawaited(_hoer(t.einsatz.ding, t.einsatz.mal, 'nebel', t.fund));
  }

  void _wuerfle() {
    Klang.instanz.spiele('bandtaste');
    _dran++;
    _sprecher.stopp();
    _tisch.allesStill();
    _aendere(() {
      _p = Kurzplan.wuerfle(_b, math.Random().nextInt(100000));
      _gesagt.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final gross = s.ueberschrift.copyWith(fontSize: breit ? 29 : 22, height: 1.1), text = s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28);
    final fehler = _p.fehler(_b);
    final tat = _b.taten[_p.tat];
    final was = MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.send_schreib_was, style: gross)),
            const SizedBox(height: 10),
            if (!breit)
              // Am Handy eine nach der anderen, sonst scrollt man an vierzehn Taten vorbei.
              _blaettern(l, 'tat', Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: [DingBild(tat.einsatz.ding, groesse: 40), Flexible(child: Text(tat.titel.text, style: s.ueberschrift.copyWith(fontSize: 21, height: 1.1)))]), (n) => _tat((_p.tat + n) % _b.taten.length))
            else
              Wrap(spacing: 8, runSpacing: 8, children: [for (final (n, t) in _b.taten.indexed) _Wahl(key: ValueKey('tat-${t.id}'), an: n == _p.tat, ding: t.einsatz.ding, groesse: breit ? 34 : 28, text: t.titel.text, onTap: () => _tat(n))]),
            const SizedBox(height: 12),
            Text(tat.ort.text.text, style: text),
            Text(l.send_schreib_sagt(tat.fund.text.text), style: text.copyWith(color: f.akzentHell)),
          ],
        ),
      ),
    );
    final wie = MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.send_schreib_worauf, style: gross)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (n, t) in [l.send_schreib_stufe1, l.send_schreib_stufe2, l.send_schreib_stufe3].indexed)
                  _Wahl(
                    key: ValueKey('stufe-${n + 1}'),
                    an: _p.stufe == n + 1,
                    text: t,
                    onTap: () {
                      Klang.instanz.spiele('bandtaste');
                      _aendere(() => _p.stufe = n + 1);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(header: true, child: Text(l.send_schreib_wetter, style: gross)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (n, (an, _)) in _b.wetter.indexed)
                  _Wahl(
                    key: ValueKey('wetter-$n'),
                    an: _p.wetter == n,
                    ding: an.ding,
                    groesse: breit ? 34 : 28,
                    text: an.text.text,
                    onTap: () {
                      _aendere(() => _p.wetter = n);
                      unawaited(_hoer(an.ding, 1));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    final leute = [for (var i = 0; i < 3; i++) _person(context, i, breit, text)];
    final schluss = MTafelGrund(
      rand: fehler.isEmpty ? f.akzent : null,
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(liveRegion: true, child: Text(fehler.isEmpty ? switch (_p.kniff(_b)) { 1 => l.send_schreib_leicht, 2 => l.send_schreib_mittel, _ => l.send_schreib_schwer } : _satz(l, fehler.first), key: const ValueKey('schreib-stand'), style: gross.copyWith(fontSize: breit ? 25 : 20, color: fehler.isEmpty ? null : f.akzentHell))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Builder(
                  builder: (knopf) => MKnopf(
                    key: const ValueKey('schreib-schicken'),
                    text: l.send_schreib_schicken,
                    icon: Icons.ios_share_rounded,
                    onPressed: fehler.isEmpty ? () => unawaited(gibWeiter(knopf, '${l.send_schreib_gruss(tat.titel.text)}\n${fallAdresse(_p, von: context.read<MetaStore>().name)}', betreff: l.send_kurz)) : null,
                  ),
                ),
                MKnopf(key: const ValueKey('schreib-probe'), text: l.send_schreib_probe, art: MKnopfArt.zweit, icon: Icons.mic_rounded, onPressed: fehler.isEmpty ? () => widget.onProbe(_p) : null),
                MKnopf(key: const ValueKey('schreib-runde'), text: l.send_schreib_runde, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: fehler.isEmpty ? () => context.go(Routes.sendungsrundeTreffen(_p.nummer)) : null),
                MKnopf(key: const ValueKey('schreib-wuerfeln'), text: l.send_schreib_wuerfeln, art: MKnopfArt.leise, icon: Icons.casino_rounded, onPressed: _wuerfle),
              ],
            ),
            if (fehler.isEmpty) ...[
              const SizedBox(height: 12),
              Text(l.send_schreib_code, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25)),
              SelectableText(_p.code, key: const ValueKey('schreib-code'), style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 26, letterSpacing: 3)),
            ],
          ],
        ),
      ),
    );
    final luft = SizedBox(height: breit ? 20 : 12);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 8), breit ? 48 : 14, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(header: true, child: Text(l.send_schreib, style: s.titel.copyWith(fontSize: breit ? 50 : 32, height: 1.05))),
                              const SizedBox(height: 6),
                              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: Text(l.send_schreib_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
                            ],
                          ),
                        ),
                        ZuKnopf(onZu: widget.onZu),
                      ],
                    ),
                    luft,
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: [Expanded(flex: 3, child: was), Expanded(flex: 2, child: wie)]))
                    else ...[was, luft, wie],
                    luft,
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: [for (final x in leute) Expanded(child: x)]))
                    else
                      for (final (i, x) in leute.indexed) ...[if (i > 0) luft, x],
                    luft,
                    schluss,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _name(int i) => _b.leute[_p.leute[i].wer].name.text;

  String _satz(L l, Planfehler x) => switch (x) {
        Doppelgaenger(:final wer) => l.send_schreib_gleich(_name(wer), _name(_p.taeter)),
        NurEineStimme() => l.send_schreib_stimme,
      };

  Widget _person(BuildContext context, int i, bool breit, TextStyle text) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), v = _b.leute[_p.leute[i].wer], war = _p.taeter == i;
    final anders = _p.anders(_b, i), marke = s.marke.copyWith(fontSize: breit ? 17 : 15);
    final rede = _gesagt[i] ?? v.ist[_p.saat % v.ist.length];
    return MTafelGrund(
      rand: war ? f.akzent : null,
      child: Padding(
        padding: EdgeInsets.all(breit ? 18 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _blaettern(l, '$i', FittedBox(fit: BoxFit.scaleDown, child: Text(v.name.text, maxLines: 1, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 22, height: 1.1))), (n) => _tausche(i, n)),
            const SizedBox(height: 4),
            ConstrainedBox(
              // Platz für die meisten Sätze, damit beim Reden nichts springt.
              constraints: BoxConstraints(minHeight: MediaQuery.textScalerOf(context).scale(text.fontSize!) * 1.28 * (breit ? 4 : 3)),
              child: Text(l.send_schreib_sagt(rede.text.text), style: text.copyWith(color: f.akzentHell)),
            ),
            for (final m in _p.offen) ...[
              const SizedBox(height: 10),
              Row(
                spacing: 8,
                children: [
                  Text(switch (m) { Merkmal.gang => l.send_schreib_gang, Merkmal.mit => l.send_schreib_mit, Merkmal.fort => l.send_schreib_fort, Merkmal.rein => l.send_schreib_rein }, style: marke),
                  if (!war && anders.contains(m)) Flexible(child: Text(l.send_schreib_anders, maxLines: 1, overflow: TextOverflow.ellipsis, style: marke.copyWith(color: f.akzentHell))),
                ],
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (n, w) in v.werte(m).indexed)
                    _Wahl(
                      key: ValueKey('wie-$i-${m.name}-$w'),
                      an: _p.leute[i].wie[m] == n,
                      ding: _ding(m, w),
                      groesse: breit ? 46 : 42,
                      text: m == Merkmal.rein ? switch (w) { 'zwei' => '2×', 'vier' => '4×', _ => '' } : '',
                      semantik: _laut(l, m, w),
                      onTap: () => _waehle(i, m, n),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            MKnopf(key: ValueKey('taeter-$i'), text: war ? l.send_schreib_war : l.send_schreib_war_nicht, art: war ? MKnopfArt.haupt : MKnopfArt.zweit, icon: war ? Icons.fingerprint_rounded : null, onPressed: () => _taeter(i)),
          ],
        ),
      ),
    );
  }

  /// Etwas in der Mitte, links und rechts ein Pfeil zum Weiterblättern.
  Widget _blaettern(L l, String id, Widget mitte, ValueChanged<int> onSchritt) {
    IconButton pfeil(int n) => IconButton(
          key: ValueKey('${n < 0 ? 'zurueck' : 'vor'}-$id'),
          onPressed: () => onSchritt(n),
          icon: Icon(n < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 30),
          tooltip: n < 0 ? l.send_schreib_vorige : l.send_schreib_naechste,
          constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
        );
    return Row(children: [pfeil(-1), Expanded(child: Semantics(header: true, child: Center(child: mitte))), pfeil(1)]);
  }

  /// Wie etwas klingt, in Worten: das, was im Manuskript rot dasteht.
  String _laut(L l, Merkmal m, String w) => _b.rot(m, w).text.text;
}

/// Etwas zum Antippen, mit Bild oder Wort oder beidem.
class _Wahl extends StatelessWidget {
  const _Wahl({super.key, required this.an, this.ding, this.groesse = 34, this.text = '', this.semantik, required this.onTap});
  final bool an;
  final String? ding;
  final double groesse;
  final String text;
  final String? semantik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Semantics(
      button: true,
      selected: an,
      label: semantik ?? text,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche, minWidth: MMass.tippflaeche),
          padding: EdgeInsets.symmetric(horizontal: text.isEmpty ? 6 : 11, vertical: 5),
          decoration: BoxDecoration(color: an ? f.akzent.withValues(alpha: 0.3) : f.grund.withValues(alpha: 0.35), borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)), border: Border.all(color: an ? f.akzentHell : f.linieStark, width: an ? 2 : 1)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 7,
            children: [
              if (ding case final d?) DingBild(d, groesse: groesse),
              if (text.isNotEmpty) Flexible(child: Text(text, style: s.text.copyWith(fontSize: breit ? 17.5 : 15.5, height: 1.15, fontWeight: an ? FontWeight.w700 : null))),
            ],
          ),
        ),
      ),
    );
  }
}
