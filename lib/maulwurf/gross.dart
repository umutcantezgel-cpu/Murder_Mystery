import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Bedenkzeit, Kopf;
import '../grosse_buehne/leinwand.dart';
import '../grosse_buehne/saalseiten.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'bericht.dart';
import 'nachtbild.dart';
import 'seite.dart' show MaulwurfTischState;
import 'teile.dart';
import 'tisch.dart';

const _lampe = Color(0xFFFFCB62), _hammer = Color(0xFFB5472C), _hoch = Color(0xFFB9CF6A);

/// „Maulwurf im Haus“ auf dem großen Bildschirm: die Nachtzentrale, der Auftrag und alles, was offen auf dem Tisch liegt.
/// Wer jemand ist, wer gepatzt hat und was auf einem Fund steht, bleibt auf den Handys, bis die Nacht vorbei ist.
class Maulwurfsaal extends StatefulWidget {
  const Maulwurfsaal(this.a, {super.key});
  final MaulwurfTischState a;

  @override
  State<Maulwurfsaal> createState() => _MaulwurfsaalState();
}

class _MaulwurfsaalState extends State<Maulwurfsaal> {
  MaulwurfTischState get a => widget.a;
  Maulwurftisch get t => a.tisch;

  /// Bei diesem Schritt sind alle Daumen schon zu sehen.
  int _gezaehlt = -1;

  /// Am Ende wechseln sich die Gesichter und die Wahrheit ab.
  int _ende = -1, _blatt = 0;
  Timer? _blaettern;

  @override
  void initState() {
    super.initState();
    _pruefeEnde();
  }

  @override
  void didUpdateWidget(Maulwurfsaal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pruefeEnde();
  }

  @override
  void dispose() {
    _blaettern?.cancel();
    super.dispose();
  }

  void _pruefeEnde() {
    final ende = t.leute.isNotEmpty && t.phase == Maulwurfphase.ende ? t.spiel : -1;
    if (ende == _ende) return;
    _ende = ende;
    _blatt = 0;
    _blaettern?.cancel();
    if (ende >= 0) _blaettern = Timer.periodic(const Duration(seconds: 15), (_) => mounted ? setState(() => _blatt = (_blatt + 1) % (t.urkunden.isEmpty ? 2 : 3)) : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.maul_titel, unter: l.maul_unter, mindestens: Maulwurftisch.mindestens, schritte: [l.maul_1, l.maul_2, l.maul_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.maul_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.maul_ruht_text);
    return switch (t.phase) {
      Maulwurfphase.rollen => _rollen(context),
      Maulwurfphase.wahl => _wahl(context),
      Maulwurfphase.abstimmung => _abstimmung(context),
      Maulwurfphase.urteil => _urteil(context),
      Maulwurfphase.einsatz => _einsatz(context),
      Maulwurfphase.ergebnis => _ergebnis(context),
      Maulwurfphase.leser => _leser(context),
      Maulwurfphase.lesen => _lesen(context),
      Maulwurfphase.anklage => _anklage(context),
      Maulwurfphase.jagd => _jagd(context),
      Maulwurfphase.ende => _schluss(context),
    };
  }

  // --- Rahmen ----------------------------------------------------------------------

  Widget _seite(BuildContext context, {required String key, String? marke, required String titel, String? text, Set<int> dran = const {}, bool hakt = false, required Widget child}) {
    final fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-maul-$key-${t.schritt}'),
      marke: marke ?? L.of(context).maul_auftrag(t.nacht + 1, Maulwurftisch.naechte),
      titel: titel,
      text: text,
      reihe: a.saalreihe([for (final h in t.leute) (h.id, h.name)], dran: dran, fertig: hakt ? {for (var i = 0; i < t.leute.length; i++) if (t.da(i) && !fehlen.contains(i)) i} : const {}),
      child: child,
    );
  }

  Widget _kopf(int i, double g, {bool name = true}) {
    final p = a.leute[i];
    if (!name) return Kopf(p, a.stiftVon(t.leute[i].id), groesse: g, name: false);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Kopf(p, a.stiftVon(t.leute[i].id), groesse: g, name: false),
        const SizedBox(height: 6),
        SizedBox(width: g * 1.25, height: 34, child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.name, maxLines: 1, style: Saalschrift.von(context).fett.copyWith(fontSize: 27, height: 1.2)))),
      ],
    );
  }

  /// Was die Zentrale durchs Telefon sagt, groß genug fürs Sofa.
  Widget _zentrale() => switch (a.wort) { final w? => SizedBox(height: 118, child: Passlupe(faktor: 1.35, child: Zentralenwort(w))), null => const SizedBox.shrink() };

  /// Das Haus, in das es geht, und darauf, was dort zu tun ist.
  Widget _haus(BuildContext context, {bool? hell, bool worte = true}) {
    final s = Saalschrift.von(context), o = a.ort;
    return Container(
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF6B4A2A), width: 3)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(child: Nachtbild(haus: o.haus, zeichen: o.zeichen, hell: hell, saat: t.nacht)),
            if (worte)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(26, 46, 26, 18),
                  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x0010160A), Color(0xEB10160A)], stops: [0, 0.42])),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueber.copyWith(color: const Color(0xFFFFF3D2))),
                      const SizedBox(height: 4),
                      Text(o.auftrag, maxLines: 3, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 26, height: 1.25, color: const Color(0xFFFFF3D2))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hinweis(BuildContext context, IconData zeichen, String text, {bool stark = false}) {
    final f = MFarben.von(context), s = Saalschrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(zeichen, size: 34, color: f.akzent),
          const SizedBox(width: 12),
          Flexible(child: Text(text, style: s.text.copyWith(fontSize: 26, height: 1.2, fontWeight: stark ? FontWeight.w700 : null, color: stark ? f.akzentHell : null))),
        ],
      ),
    );
  }

  /// Passt der Inhalt nicht, wird er kleiner.
  Widget _passend(Widget Function(double breite) baue, {Alignment alignment = Alignment.center}) => LayoutBuilder(
    builder: (context, box) => FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: SizedBox(width: box.maxWidth, child: baue(box.maxWidth))),
  );

  // --- Seiten ----------------------------------------------------------------------

  Widget _rollen(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'rollen',
      marke: l.maul_titel,
      titel: l.maul_wer_bist_du,
      text: l.saal_maul_rollen,
      hakt: true,
      child: Row(
        children: [
          Expanded(flex: 7, child: Passlupe(faktor: 1.7, child: Rollenliste(leute: t.leute.length, stufe: t.stufe))),
          const SizedBox(width: 40),
          const Expanded(flex: 4, child: AlsBild(child: FittedBox(child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Laternenkopf(groesse: 220), Maulwurfkopf(groesse: 200, huegel: true)])))),
        ],
      ),
    );
  }

  Widget _wahl(BuildContext context) {
    final l = L.of(context), name = t.leute[t.leiter].name, n = t.gebraucht, fund = Maulwurftisch.fundIn(t.nacht), vorige = t.nacht > 0 ? t.nachtbuch[t.nacht - 1] : null, denkt = a.vorgemerkt.take(n).toList();
    final hinweise = [
      if (t.ohneAbstimmung) _hinweis(context, Icons.gavel_rounded, l.maul_gilt_sofort, stark: true),
      if (Maulwurftisch.noetig(t.leute.length, t.nacht) > 1) _hinweis(context, Icons.exposure_plus_2_rounded, l.maul_zwei_patzer, stark: true),
      if (vorige?.leser case final wer? when vorige!.gezeigt.isNotEmpty && t.versuch == 0) _hinweis(context, Icons.forum_rounded, l.maul_hat_gesehen(t.leute[wer].name), stark: true),
      if (fund != null && t.laternen < Maulwurftisch.zumSieg - 1) _hinweis(context, fundzeichen(fund), switch (fund) { Fund.zettel => l.maul_vor_zettel, Fund.foto => l.maul_vor_foto, Fund.kartei => l.maul_vor_kartei }),
    ];
    return _seite(
      context,
      key: 'wahl',
      titel: l.maul_lampe(name),
      text: l.saal_maul_wahl(name, n),
      dran: {t.leiter},
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Expanded(child: _haus(context)),
                if (a.wort != null) ...[const SizedBox(height: 14), _zentrale()],
              ],
            ),
          ),
          const SizedBox(width: 40),
          Expanded(
            flex: 6,
            child: _passend(
              (_) => Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [for (var k = 0; k < n; k++) Padding(padding: const EdgeInsets.symmetric(horizontal: 9), child: k < denkt.length ? _Auftauchend(key: ValueKey('denkt-${denkt[k]}'), child: _kopf(denkt[k], 108)) : const _Leerplatz(108))],
                    ),
                  ),
                  ...hinweise.take(2),
                  const SizedBox(height: 22),
                  Nachtbuch(a),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _abstimmung(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'abstimmung',
      titel: l.maul_abst_titel,
      text: l.saal_maul_abst,
      hakt: true,
      child: Row(
        children: [
          Expanded(flex: 7, child: Center(child: _mannschaft(210))),
          const SizedBox(width: 30),
          Expanded(flex: 4, child: Column(children: [Expanded(child: _haus(context, worte: false)), const SizedBox(height: 12), Text(a.ort.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Saalschrift.von(context).ueber)])),
        ],
      ),
    );
  }

  /// Wer gehen soll oder schon unterwegs ist.
  Widget _mannschaft(double hoechstens) => LayoutBuilder(
    builder: (context, box) {
      final g = math.min(hoechstens, (box.maxWidth / t.team.length - 20) / 1.25);
      return Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final i in t.team) Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: _kopf(i, g))]);
    },
  );

  Widget _urteil(BuildContext context) {
    final l = L.of(context), v = t.jetzt.vorschlaege.last, offen = _gezaehlt == t.schritt || MediaQuery.disableAnimationsOf(context), da = [for (var i = 0; i < t.leute.length; i++) if (t.da(i) || v.dafuer!.contains(i)) i];
    return _seite(
      context,
      key: 'urteil',
      titel: !offen ? l.saal_maul_daumen : (v.angenommen ? l.maul_angenommen : l.maul_abgelehnt),
      text: !offen ? null : l.maul_zaehlt(v.dafuer!.length, da.length - v.dafuer!.length),
      child: Daumenschau(
        key: ValueKey('daumen-${t.schritt}'),
        leute: da,
        dafuer: v.dafuer!,
        kopf: _kopf,
        onUm: () => setState(() => _gezaehlt = t.schritt),
      ),
    );
  }

  Widget _einsatz(BuildContext context) {
    final l = L.of(context), team = t.jetzt.team, n = t.gemeldet.length;
    return _seite(
      context,
      key: 'einsatz',
      titel: l.maul_unterwegs,
      text: l.saal_maul_unterwegs,
      dran: {...team},
      child: Row(
        children: [
          Expanded(flex: 7, child: _haus(context)),
          const SizedBox(width: 40),
          Expanded(
            flex: 5,
            child: _passend(
              (_) => Column(
                children: [
                  _mannschaft(120),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 14,
                    children: [
                      for (var i = 0; i < team.length; i++)
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 350),
                          opacity: i < n ? 1 : 0.22,
                          child: AnimatedSlide(duration: const Duration(milliseconds: 450), curve: Curves.easeOutBack, offset: Offset(0, i < n ? 0 : 0.25), child: const CustomPaint(size: Size(170, 108), painter: Umschlag())),
                        ),
                    ],
                  ),
                  const SizedBox(height: 44),
                  Text(l.saal_maul_umschlag(n, team.length), textAlign: TextAlign.center, style: Saalschrift.von(context).text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ergebnis(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), n = t.jetzt, o = a.ort, gut = n.geglueckt!, offen = a.offen;
    return _seite(
      context,
      key: 'ergebnis',
      titel: !offen ? l.maul_umschlaege : (gut ? l.maul_geglueckt : l.maul_schief),
      text: !offen ? o.name : l.maul_patzer(n.patzer),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: FittedBox(
                      child: SizedBox(
                        width: n.team.length * 158.0,
                        child: Umschlagreihe(key: ValueKey('umschlag-${t.spiel}-${t.nacht}'), zahl: n.team.length, patzer: n.patzer, sofort: MediaQuery.disableAnimationsOf(context), onOffen: a.umschlaegeOffen),
                      ),
                    ),
                  ),
                ),
                if (offen) ...[
                  const SizedBox(height: 12),
                  Text(gut ? o.gut : o.schlecht, maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: s.fett.copyWith(fontSize: 27)),
                  const SizedBox(height: 12),
                  _zentrale(),
                  if (!gut && t.huegel < Maulwurftisch.zumSieg) _hinweis(context, Icons.record_voice_over_rounded, a.nachfrage, stark: true),
                ],
              ],
            ),
          ),
          const SizedBox(width: 40),
          Expanded(flex: 5, child: AnimatedSwitcher(duration: const Duration(milliseconds: 600), child: SizedBox.expand(key: ValueKey(offen), child: _haus(context, hell: offen ? gut : null, worte: false)))),
        ],
      ),
      dran: {...n.team},
    ).mitRand(offen ? (gut ? _lampe : f.signal) : null);
  }

  Widget _leser(BuildContext context) {
    final l = L.of(context), art = Maulwurftisch.fundIn(t.nacht)!, name = t.leute[t.leiter].name;
    return _seite(
      context,
      key: 'leser',
      titel: '${l.maul_fund}: ${fundname(l, art)}',
      text: l.maul_leser_text(name),
      dran: {t.leiter},
      child: Row(
        children: [
          Expanded(flex: 4, child: _Aufloesung(child: Fundblatt(fundzeichen(art), fundname(l, art)))),
          const SizedBox(width: 40),
          Expanded(
            flex: 8,
            child: Column(
              children: [
                _zentrale(),
                const SizedBox(height: 12),
                Text(l.saal_maul_lesen, style: Saalschrift.von(context).ueber),
                const SizedBox(height: 12),
                Expanded(child: _koepfe([for (var i = 0; i < t.leute.length; i++) if (t.darfLesen(i)) i], 120)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Gesichter in einer oder zwei Reihen, so groß wie Platz ist.
  Widget _koepfe(List<int> wer, double g, {Widget? Function(int i)? dazu}) {
    final je = wer.length > 6 ? (wer.length / 2).ceil() : math.max(1, wer.length);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            for (var i = 0; i < wer.length; i += je)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                child: Row(children: [for (final x in wer.skip(i).take(je)) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [_kopf(x, g), ?dazu?.call(x)]))]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _lesen(BuildContext context) {
    final l = L.of(context), art = Maulwurftisch.fundIn(t.nacht)!, wer = t.jetzt.leser!, name = t.leute[wer].name;
    return _seite(
      context,
      key: 'lesen',
      titel: l.maul_liest(name),
      text: l.saal_maul_liest(name),
      dran: {wer},
      child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [_kopf(wer, 260), const SizedBox(width: 60), SizedBox(width: 380, height: 380, child: Fundblatt(fundzeichen(art), fundname(l, art), zu: true))]))),
    );
  }

  Widget _anklage(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'anklage',
      titel: l.maul_anklage,
      text: l.saal_maul_anklage(t.graeber.length),
      hakt: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _zentrale()),
              const SizedBox(width: 30),
              const Bedenkzeit(sekunden: 180, groesse: 130, haelt: false),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(child: _passend((_) => Nachtbuch(a, gross: true))),
        ],
      ),
    );
  }

  Widget _jagd(BuildContext context) {
    final l = L.of(context), graeber = [...t.graeber], f = MFarben.von(context);
    return _seite(
      context,
      key: 'jagd',
      titel: l.maul_jagd,
      text: l.maul_jagd_text(aufzaehlung(l, [for (final i in graeber) t.leute[i].name])),
      dran: {...graeber},
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: _hammer, width: 4)),
              child: _koepfe(graeber, 150, dazu: (_) => const Padding(padding: EdgeInsets.only(top: 4), child: Icon(Icons.hardware_rounded, size: 40, color: Color(0xFFFF9C80)))),
            ),
          ),
          const SizedBox(width: 36),
          Expanded(
            flex: 7,
            child: Column(
              children: [
                _zentrale(),
                Expanded(child: _koepfe([for (var i = 0; i < t.leute.length; i++) if (!t.rollen[i].graebt) i], 130, dazu: (_) => const Padding(padding: EdgeInsets.only(top: 4), child: Icon(Icons.visibility_rounded, size: 36, color: _lampe)))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _schluss(BuildContext context) {
    final l = L.of(context);
    return a.saal(
      context,
      key: ValueKey('saal-maul-ende-${t.spiel}'),
      marke: l.maul_bericht,
      titel: t.laterneSiegt! ? l.maul_gerettet : l.maul_untergraben,
      text: schlusssatz(l, t),
      reihe: _blatt == 0 ? const SizedBox(height: 40) : a.saalreihe([for (final h in t.leute) (h.id, h.name)], fertig: {for (var i = 0; i < t.leute.length; i++) if (t.rollen[i].graebt != t.laterneSiegt!) i}),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: SizedBox.expand(
          key: ValueKey(_blatt),
          child: switch (_blatt) {
            0 => Column(
              children: [
                _zentrale(),
                const SizedBox(height: 14),
                Expanded(child: FittedBox(child: SizedBox(width: (t.leute.length > 6 ? (t.leute.length / 2).ceil() : t.leute.length) * 146.0, child: Enthuellung(key: ValueKey('enthuellung-${t.spiel}'), tisch: t, leute: a.leute)))),
              ],
            ),
            1 => _wahrheit(context),
            _ => _urkunden(context),
          },
        ),
      ),
    );
  }

  /// Alle Nächte nebeneinander: wer unterwegs war, wer gepatzt hat und was wirklich auf den Funden stand.
  Widget _wahrheit(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), naechte = t.nachtbuch.where((n) => n.geglueckt != null).toList(), klein = s.text.copyWith(fontSize: 23, height: 1.2);
    String namen(Iterable<int> wer) => aufzaehlung(l, [for (final i in wer) t.leute[i].name]);
    return LayoutBuilder(
      builder: (context, box) {
        // Schmale Schirme zeigen dasselbe etwas kleiner, statt die Spalten zu quetschen.
        final breit = math.max(box.maxWidth, naechte.length * 262.0);
        return FittedBox(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: breit,
            height: breit * box.maxHeight / box.maxWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (nr, n) in naechte.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: breit / naechte.length - 18,
                          child: Column(
                            children: [
                              ClipRRect(borderRadius: BorderRadius.circular(8), child: AspectRatio(aspectRatio: naechte.length > 3 ? 1.9 : 2.6, child: Nachtbild(haus: a.vorrat.orte[n.ort].haus, zeichen: a.vorrat.orte[n.ort].zeichen, hell: n.geglueckt, saat: nr))),
                              const SizedBox(height: 8),
                              FittedBox(fit: BoxFit.scaleDown, child: Text('${nr + 1}. ${a.vorrat.orte[n.ort].name}', maxLines: 1, style: s.fett)),
                              const SizedBox(height: 8),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final i in n.team)
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Kopf(a.leute[i], a.stiftVon(t.leute[i].id), groesse: 60, name: false),
                                        if (n.taten[i] == true) const Positioned(right: -4, bottom: -4, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: _hammer), child: Padding(padding: EdgeInsets.all(5), child: Icon(Icons.hardware_rounded, size: 20, color: Color(0xFFFFF3D2))))),
                                      ],
                                    ),
                                ],
                              ),
                              if (n.patzer > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text('${l.maul_b_patzer(namen([for (final e in n.taten.entries) if (e.value) e.key]))}.', textAlign: TextAlign.center, style: klein.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFFFF9C80))),
                                ),
                              if (n.vorschlaege.length > 1) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.maul_b_vorher(n.vorschlaege.length - 1), textAlign: TextAlign.center, style: klein)),
                              if (n.leser case final wer? when n.gezeigt.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 12),
                                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                                  decoration: BoxDecoration(color: const Color(0xFFFBF3DD), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFCDBB8C), width: 2)),
                                  child: Text('${l.maul_b_fund(t.leute[wer].name)} ${fundtext(l, t, n, Maulwurftisch.fundIn(nr)!)}', textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: 21, height: 1.2, fontStyle: FontStyle.italic)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _urkunden(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), alle = t.urkunden;
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = alle.length > 3 ? 2 : 1, breit = math.max(box.maxWidth, 620.0 * spalten);
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: breit,
            child: Wrap(
              spacing: 30,
              runSpacing: 22,
              alignment: WrapAlignment.center,
              children: [
                for (final u in alle)
                  SizedBox(
                    width: spalten == 1 ? 820 : (breit - 31) / 2,
                    child: Row(
                      children: [
                        _kopf(u.wer, 104, name: false),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(urkundenname(l, u.art), style: s.ueber.copyWith(color: f.akzentHell)),
                              const SizedBox(height: 4),
                              Text('${t.leute[u.wer].name} ${urkundentext(l, u.art)}.', style: s.text.copyWith(height: 1.22)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

extension on Widget {
  /// Ein Schein rundherum, sobald etwas entschieden ist.
  Widget mitRand(Color? farbe) => Stack(
    children: [
      Positioned.fill(child: this),
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 500),
            opacity: farbe == null ? 0 : 1,
            child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: farbe ?? Colors.transparent, width: 10))),
          ),
        ),
      ),
    ],
  );
}

/// Alle fünf Aufträge nebeneinander: Laterne oder Hügel, wer dabei war und wer einen Fund gesehen hat. Was hier steht,
/// haben alle gesehen, es vergisst sich nur so schnell.
class Nachtbuch extends StatelessWidget {
  const Nachtbuch(this.a, {super.key, this.gross = false});
  final MaulwurfTischState a;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context), t = a.tisch, s = Saalschrift.von(context), h = gross ? 180.0 : 130.0, g = gross ? 62.0 : 42.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var n = 0; n < Maulwurftisch.naechte; n++)
          Expanded(
            child: Builder(
              builder: (context) {
                final buch = n < t.nachtbuch.length ? t.nachtbuch[n] : null, war = buch?.geglueckt, jetzt = n == t.nacht && t.laeuft, zahl = Maulwurftisch.besetzung(t.leute.length, n);
                return Semantics(
                  label: switch (war) { true => l.maul_laterne_an(n + 1), false => l.maul_laterne_aus(n + 1), null => l.maul_laterne_offen(n + 1, zahl) },
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      SizedBox(height: h, width: double.infinity, child: AlsBild(rand: 8, child: CustomPaint(painter: Stelle(war, jetzt: jetzt)))),
                      const SizedBox(height: 10),
                      if (war == null)
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.person_rounded, size: 30, color: jetzt ? f.akzent : f.papierLeise), Text('$zahl', style: s.fett.copyWith(color: jetzt ? f.akzent : f.papierLeise))])
                      else ...[
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          runSpacing: 4,
                          children: [for (final i in buch!.team) Kopf(a.leute[i], a.stiftVon(t.leute[i].id), groesse: g, name: false)],
                        ),
                        if (gross) ...[
                          const SizedBox(height: 8),
                          Text(l.maul_patzer(buch.patzer), style: s.text.copyWith(fontSize: 24)),
                          if (buch.leser case final wer? when buch.gezeigt.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [Icon(fundzeichen(Maulwurftisch.fundIn(n)!), size: 28, color: f.akzent), const SizedBox(width: 6), Kopf(a.leute[wer], a.stiftVon(t.leute[wer].id), groesse: 48, name: false)],
                            ),
                        ],
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Ein Platz, für den noch niemand ausgesucht ist.
class _Leerplatz extends StatelessWidget {
  const _Leerplatz(this.g);
  final double g;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SizedBox(
      height: g + 40,
      width: g * 1.25,
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: g,
          height: g,
          decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche.withValues(alpha: 0.6), border: Border.all(color: f.linieStark, width: 4)),
          child: Icon(Icons.directions_walk_rounded, size: g * 0.5, color: f.papierLeise),
        ),
      ),
    );
  }
}

class _Auftauchend extends StatelessWidget {
  const _Auftauchend({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.4, end: 1),
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutBack,
    builder: (_, x, kind) => Transform.scale(scale: x, child: kind),
    child: child,
  );
}

/// Der Fund kommt auf den Tisch.
class _Aufloesung extends StatelessWidget {
  const _Aufloesung({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeOutBack,
    builder: (_, x, kind) => Transform.rotate(angle: -0.03 - (1 - x) * 0.5, child: Transform.scale(scale: 0.3 + 0.7 * x, child: kind)),
    child: FittedBox(child: SizedBox(width: 380, height: 380, child: child)),
  );
}

/// Ein Fund von außen: was es ist, aber nicht, was darauf steht.
class Fundblatt extends StatelessWidget {
  const Fundblatt(this.zeichen, this.name, {super.key, this.zu = false});
  final IconData zeichen;
  final String name;

  /// Schon in der Hand von jemandem: Da steht nur noch ein Fragezeichen.
  final bool zu;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFFFBF3DD), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFCDBB8C), width: 3), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 18, offset: Offset(0, 9))]),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(zu ? Icons.question_mark_rounded : zeichen, size: 190, color: const Color(0xFF6B4A2A)),
        const SizedBox(height: 14),
        Text(name, style: MRohSchrift.titel.copyWith(fontSize: 44, height: 1.1, color: MDruck.tinte)),
      ],
    ),
  );
}

/// Die Daumen gehen einer nach dem anderen hoch oder runter. Erst danach steht oben, wie es ausging.
class Daumenschau extends StatefulWidget {
  const Daumenschau({super.key, required this.leute, required this.dafuer, required this.kopf, required this.onUm});
  final List<int> leute;
  final Set<int> dafuer;
  final Widget Function(int i, double g) kopf;
  final VoidCallback onUm;

  static const _takt = Duration(milliseconds: 420), _davor = Duration(milliseconds: 900);

  /// So lange dauert es bei so vielen Leuten.
  static Duration dauer(int leute) => _davor + _takt * leute + const Duration(milliseconds: 500);

  @override
  State<Daumenschau> createState() => _DaumenschauState();
}

class _DaumenschauState extends State<Daumenschau> {
  int _da = 0;
  Timer? _uhr;

  @override
  void initState() {
    super.initState();
    _uhr = Timer(Daumenschau._davor, _naechster);
  }

  void _naechster() {
    if (!mounted) return;
    if (_da >= widget.leute.length) return widget.onUm();
    final hoch = widget.dafuer.contains(widget.leute[_da]);
    setState(() => _da++);
    Klang.instanz.spiele('karte', laut: 0.5, tonhoehe: hoch ? 1.1 : 0.85);
    _uhr = Timer(_da == widget.leute.length ? const Duration(milliseconds: 500) : Daumenschau._takt, _naechster);
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.leute.length, je = n > 6 ? (n / 2).ceil() : n, ruhig = MediaQuery.disableAnimationsOf(context), signal = MFarben.von(context).signal;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            for (var r = 0; r < n; r += je)
              Padding(
                padding: EdgeInsets.only(top: r == 0 ? 0 : 18),
                child: Row(
                  children: [
                    for (final (k, i) in widget.leute.indexed.skip(r).take(je))
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          children: [
                            widget.kopf(i, n > 6 ? 122 : 176),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 84,
                              height: 84,
                              child: k < _da || ruhig
                                  ? TweenAnimationBuilder<double>(
                                      tween: Tween(begin: ruhig ? 1 : 0, end: 1),
                                      duration: const Duration(milliseconds: 340),
                                      curve: Curves.easeOutBack,
                                      builder: (_, x, kind) => Transform.scale(scale: x, child: kind),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: widget.dafuer.contains(i) ? const Color(0xFF55682A) : signal),
                                        child: Icon(widget.dafuer.contains(i) ? Icons.thumb_up_rounded : Icons.thumb_down_rounded, size: 48, color: widget.dafuer.contains(i) ? _hoch : const Color(0xFFFFF3D2)),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
