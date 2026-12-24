import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'ding_bild.dart';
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
  int? _offen;
  bool _uebt = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final p = await Programm.laden(), z = await Zettel.laden();
    if (!mounted) return;
    setState(() {
      _programm = p;
      _zettel = z;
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
        onWeiter: i + 1 < p.folgen.length ? () => _oeffne(i + 1) : null,
        onZu: () => setState(() => _offen = null),
      );
    }
    if (_uebt) return UebungSeite(programm: p, zettel: _zettel!, onZu: () => setState(() => _uebt = false));
    return _uebersicht(context, p);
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
        _Geduld(breit: breit, wert: meta.sendungGeduldig, onChanged: (v) => meta.sendungGeduldig = v),
      ],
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

/// Der Schalter für die geduldige Regie, mit seiner Erklärung.
class _Geduld extends StatelessWidget {
  const _Geduld({required this.breit, required this.wert, required this.onChanged});
  final bool breit, wert;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Semantics(
        toggled: wert,
        label: '${l.send_geduld}. ${l.send_geduld_text}',
        onTap: () => onChanged(!wert),
        excludeSemantics: true,
        child: MTipp(
          key: const ValueKey('send-geduld'),
          onTap: () => onChanged(!wert),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ExcludeFocus(child: MSchalter(wert: wert, onChanged: onChanged)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.send_geduld, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.2, fontWeight: FontWeight.w700)),
                      Text(l.send_geduld_text, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25)),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
