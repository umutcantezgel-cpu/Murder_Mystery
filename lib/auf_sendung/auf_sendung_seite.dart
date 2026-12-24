import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'ding_bild.dart';
import 'kurzkrimi.dart';
import 'runde.dart';
import 'sendung_seite.dart';
import 'stueck.dart';
import 'uebung.dart';
import 'uebung_seite.dart';

/// Auf Sendung (Route `/auf-sendung`): zehn Live-Hörspiele, eines nach dem anderen.
class AufSendungSeite extends StatefulWidget {
  const AufSendungSeite({super.key, this.los = false, required this.zurueck});

  /// Gleich in die nächste Folge, die noch nicht gelaufen ist.
  final bool los;
  final String zurueck;

  @override
  State<AufSendungSeite> createState() => _AufSendungSeiteState();
}

class _AufSendungSeiteState extends State<AufSendungSeite> {
  Programm? _programm;
  Zettel? _zettel;
  Kurzbuch? _kurzbuch;

  /// Die kurze Folge, die gerade läuft.
  Folge? _kurz;
  int? _offen;
  bool _uebt = false;

  /// Wie viele an diesem Gerät am Tisch stehen.
  int _leute = 1;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final (p, z, k) = await (Programm.laden(), Zettel.laden(), Kurzbuch.laden()).wait;
    if (!mounted) return;
    setState(() {
      _programm = p;
      _zettel = z;
      _kurzbuch = k;
      if (widget.los) _offen = _naechste(p, context.read<MetaStore>().sendungen);
    });
  }

  static int? _naechste(Programm p, Map<String, int> da) {
    final i = p.folgen.indexWhere((f) => !da.containsKey(f.id));
    return i < 0 ? null : i;
  }

  void _oeffne(int i) {
    Klang.instanz.spiele('bandtaste');
    setState(() => _offen = i);
  }

  void _oeffneKurz([int? nr]) {
    Klang.instanz.spiele('bandtaste');
    setState(() => _kurz = _kurzbuch!.folge(nr ?? Kurzbuch.lose(math.Random().nextInt(900000))));
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'auf_sendung', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final p = _programm;
    if (p == null) return Scaffold(backgroundColor: MFarben.von(context).grund, body: const SizedBox.expand());
    if (_offen case final i?) {
      return SendungSeite(
        key: ValueKey(p.folgen[i].id),
        programm: p,
        folge: p.folgen[i],
        geduld: context.read<MetaStore>().sendungGeduldig,
        plan: _leute == 1 ? null : _plan(context, p.folgen[i]),
        onWeiter: i + 1 < p.folgen.length ? () => _oeffne(i + 1) : null,
        onZu: () => setState(() => _offen = null),
      );
    }
    if (_kurz case final f?) {
      return SendungSeite(
        key: ValueKey(f.id),
        programm: p,
        folge: f,
        geduld: context.read<MetaStore>().sendungGeduldig,
        plan: _leute == 1 ? null : _plan(context, f),
        onWeiter: _oeffneKurz,
        onZu: () => setState(() => _kurz = null),
      );
    }
    if (_uebt) return UebungSeite(programm: p, zettel: _zettel!, onZu: () => setState(() => _uebt = false));
    return _uebersicht(context, p);
  }

  /// Jede Woche rückt man einen Platz weiter.
  Sitzplan _plan(BuildContext context, Folge f) {
    final l = L.of(context), namen = [l.send_blau, l.send_gelb, l.send_gruen, l.send_rosa];
    return Sitzplan.fuer(f, [for (var i = 0; i < _leute; i++) (id: '$i', name: namen[i])], ab: f.nr - 1);
  }

  Widget _uebersicht(BuildContext context, Programm p) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), meta = context.watch<MetaStore>();
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), da = meta.sendungen, naechste = _naechste(p, da);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.send_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        Text(l.send_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
        const SizedBox(height: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.send_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 14),
        if (naechste != null) MKnopf(key: const ValueKey('send-beginnen'), text: l.send_beginnen, icon: Icons.mic_rounded, onPressed: () => _oeffne(naechste)),
        const SizedBox(height: 10),
        SendeSchalter(key: const ValueKey('send-geduld'), titel: l.send_geduld, text: l.send_geduld_text, breit: breit, wert: meta.sendungGeduldig, onChanged: (v) => meta.sendungGeduldig = v),
      ],
    );
    final leute = _Leute(
      breit: breit,
      leute: _leute,
      onLeute: (n) {
        Klang.instanz.spiele('bandtaste');
        setState(() => _leute = n);
      },
      onGeraete: () => context.go(Routes.sendungsrundeTreffen(naechste == null ? 1 : naechste + 1)),
    );
    final kurz = _Kurzkarte(
      breit: breit,
      heute: meta.kurzkrimis[Nachtkalender.kennung(Nachtkalender.heute)],
      serie: Nachtkalender.serie(meta.kurzkrimis),
      geloest: meta.kurzkrimisGeloest,
      onHeute: da.isEmpty ? null : () => _oeffneKurz(Kurzbuch.desTages(Nachtkalender.heute)),
      onNoch: _oeffneKurz,
    );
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: kopf),
                        if (breit) ExcludeSemantics(child: Image.asset('assets/plakate/auf_sendung.webp', height: 300, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                        ZuKnopf(onZu: () => context.go(widget.zurueck)),
                      ],
                    ),
                    SizedBox(height: breit ? 26 : 16),
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 24, children: [Expanded(child: kurz), Expanded(child: leute)]))
                    else ...[leute, const SizedBox(height: 12), kurz],
                    SizedBox(height: breit ? 20 : 12),
                    _Uebungskarte(
                      breit: breit,
                      rekord: meta.uebungRekord,
                      onTap: da.isEmpty
                          ? null
                          : () {
                              Klang.instanz.spiele('bandtaste');
                              setState(() => _uebt = true);
                            },
                    ),
                    SizedBox(height: breit ? 20 : 12),
                    LayoutBuilder(
                      builder: (context, box) {
                        final spalten = box.maxWidth >= 860 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 24) / spalten;
                        return Wrap(
                          spacing: 24,
                          runSpacing: breit ? 20 : 12,
                          children: [
                            for (final (i, x) in p.folgen.indexed)
                              SizedBox(
                                width: b,
                                child: _Folgenkarte(folge: x, dinge: p.dinge, sterne: da[x.id], breit: breit, dran: i == naechste, onTap: i == 0 || da.containsKey(x.id) || da.containsKey(p.folgen[i - 1].id) ? () => _oeffne(i) : null),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wie viele Leute an diesem Gerät am Tisch stehen, und der Weg zu eigenen Geräten.
class _Leute extends StatelessWidget {
  const _Leute({required this.breit, required this.leute, required this.onLeute, required this.onGeraete});
  final bool breit;
  final int leute;
  final ValueChanged<int> onLeute;
  final VoidCallback onGeraete;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.send_leute, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var n = 1; n <= 4; n++)
                  Semantics(
                    button: true,
                    selected: n == leute,
                    label: l.send_leute_zahl(n),
                    excludeSemantics: true,
                    onTap: () => onLeute(n),
                    child: MTipp(
                      key: ValueKey('send-leute-$n'),
                      onTap: () => onLeute(n),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: n == leute ? f.akzent.withValues(alpha: 0.3) : f.grund.withValues(alpha: 0.35), borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)), border: Border.all(color: n == leute ? f.akzentHell : f.linieStark, width: n == leute ? 2 : 1)),
                        child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [for (var i = 0; i < n; i++) SitzZeichen(i, groesse: breit ? 26 : 22)]),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(leute == 1 ? l.send_leute_allein : l.send_leute_text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28)),
            const SizedBox(height: 14),
            MKnopf(key: const ValueKey('send-geraete'), text: l.send_geraete, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: onGeraete),
            const SizedBox(height: 6),
            Text(l.send_geraete_text, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.28)),
          ],
        ),
      ),
    );
  }
}

/// „Nebel in drei Minuten“: der Fall von heute, und danach so viele, wie man will.
class _Kurzkarte extends StatelessWidget {
  const _Kurzkarte({required this.breit, required this.heute, required this.serie, required this.geloest, required this.onHeute, required this.onNoch});
  final bool breit;

  /// Die Sterne von heute.
  final int? heute;
  final int serie, geloest;
  final VoidCallback? onHeute;
  final VoidCallback onNoch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onHeute == null;
    final stand = [if (geloest > 0) l.send_kurz_stand(geloest), if (serie > 1) l.ohr_serie(serie)].join(', ');
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stand.isNotEmpty) Text(stand, style: s.marke.copyWith(fontSize: breit ? 17.5 : 15)),
            Row(
              children: [
                Expanded(child: Semantics(header: true, child: Text(l.send_kurz, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null)))),
                if (heute == 4) Icon(Icons.mic_rounded, color: const Color(0xFFF0C24B), size: breit ? 26 : 22),
                if (heute case final n?) Sterne(math.min(3, n), groesse: breit ? 26 : 22),
              ],
            ),
            const SizedBox(height: 3),
            Text(zu ? l.send_kurz_zu : l.send_kurz_text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
            if (!zu) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MKnopf(key: const ValueKey('send-kurz-heute'), text: l.send_kurz_heute, art: heute == null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.today_rounded, onPressed: onHeute),
                  MKnopf(key: const ValueKey('send-kurz-noch'), text: l.send_kurz_noch, art: heute == null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.shuffle_rounded, onPressed: onNoch),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Die Fingerübung, zwischen den Sendungen.
class _Uebungskarte extends StatelessWidget {
  const _Uebungskarte({required this.breit, required this.rekord, required this.onTap});
  final bool breit;
  final int rekord;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onTap == null;
    final knopf = zu ? null : MKnopf(key: const ValueKey('send-uebung'), text: l.send_uebung_los, art: MKnopfArt.zweit, icon: Icons.back_hand_rounded, onPressed: onTap);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rekord > 0) Text(l.send_uebung_rekord(rekord), style: s.marke.copyWith(fontSize: breit ? 17.5 : 15)),
                  Semantics(header: true, child: Text(l.send_uebung, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null))),
                  const SizedBox(height: 3),
                  Text(zu ? l.send_uebung_zu : l.send_uebung_text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
                  if (!breit && knopf != null) Padding(padding: const EdgeInsets.only(top: 10), child: knopf),
                ],
              ),
            ),
            if (breit && knopf != null) Padding(padding: const EdgeInsets.only(left: 24), child: knopf),
          ],
        ),
      ),
    );
  }
}

/// Ein Eintrag im Programmheft: wann, was, und was dabei auf dem Tisch liegt.
class _Folgenkarte extends StatelessWidget {
  const _Folgenkarte({required this.folge, required this.dinge, required this.sterne, required this.breit, required this.dran, required this.onTap});
  final Folge folge;
  final Map<String, Dingname> dinge;
  final int? sterne;
  final bool breit, dran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onTap == null, g = breit ? 48.0 : 38.0;
    final stand = switch (sterne) { null => '', 4 => ', ${l.send_gold}', final n => ', $n' };
    return Semantics(
      button: true,
      enabled: !zu,
      excludeSemantics: true,
      onTap: onTap,
      label: '${l.send_folge(folge.nr)}, ${folge.datum.text}. ${folge.titel.text}. ${zu ? l.send_zu(folge.nr - 1) : folge.unter.text}$stand',
      child: MTipp(
        key: ValueKey('folge-${folge.nr}'),
        onTap: onTap,
        child: MTafelGrund(
          rand: dran ? f.akzent : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: breit ? 176 : 0),
            child: Padding(
              padding: EdgeInsets.all(breit ? 20 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('${l.send_folge(folge.nr)}, ${folge.datum.text}', style: s.marke.copyWith(fontSize: breit ? 17.5 : 15))),
                      if (sterne == 4) Icon(Icons.mic_rounded, color: const Color(0xFFF0C24B), size: breit ? 26 : 22),
                      if (sterne case final n?) Sterne(math.min(3, n), groesse: breit ? 24 : 20),
                    ],
                  ),
                  Text(folge.titel.text, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null)),
                  const SizedBox(height: 3),
                  Text(zu ? l.send_zu(folge.nr - 1) : folge.unter.text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
                  if (!zu) ...[
                    const SizedBox(height: 10),
                    Wrap(spacing: 4, runSpacing: 4, children: [for (final d in folge.tisch) DingBild(d, groesse: g)]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
