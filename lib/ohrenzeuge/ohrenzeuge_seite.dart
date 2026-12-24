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
import 'band.dart';
import 'band_seite.dart';
import 'kisten.dart';
import 'schuh_bild.dart';

/// Der Ohrenzeuge (Route `/ohrenzeuge`): acht Kisten mit je sechs Bändern.
class OhrenzeugeSeite extends StatefulWidget {
  const OhrenzeugeSeite({super.key, this.los = false, required this.zurueck});

  /// Gleich ins nächste Band ohne Zettel.
  final bool los;
  final String zurueck;

  /// So viele Bänder einer Kiste öffnen die nächste.
  static const oeffnetNach = 4;

  @override
  State<OhrenzeugeSeite> createState() => _OhrenzeugeSeiteState();
}

class _OhrenzeugeSeiteState extends State<OhrenzeugeSeite> {
  List<Kiste>? _kisten;
  (int kiste, int band)? _offen;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final k = await Kisten.laden();
    if (!mounted) return;
    setState(() {
      _kisten = k;
      if (widget.los) _offen = _naechstes(k, context.read<MetaStore>().baender);
    });
  }

  static (int, int)? _naechstes(List<Kiste> k, Map<String, int> da) {
    for (final (i, x) in k.indexed) {
      for (var b = 0; b < x.baender.length; b++) {
        if (!da.containsKey(x.kennung(b))) return (i, b);
      }
    }
    return null;
  }

  int _fertig(Kiste k, Map<String, int> da) => [for (var i = 0; i < k.baender.length; i++) if (da.containsKey(k.kennung(i))) i].length;

  void _oeffne(int kiste, int band) {
    Klang.instanz.spiele('bandtaste');
    setState(() => _offen = (kiste, band));
  }

  VoidCallback? _danach(int kiste, int band) {
    if (band + 1 < _kisten![kiste].baender.length) return () => _oeffne(kiste, band + 1);
    return kiste + 1 < _kisten!.length ? () => _oeffne(kiste + 1, 0) : null;
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'ohrenzeuge', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final k = _kisten, l = L.of(context);
    if (k == null) return Scaffold(backgroundColor: MFarben.von(context).grund, body: const SizedBox.expand());
    if (_offen case (final i, final b)) {
      final da = context.read<MetaStore>().baender, kiste = k[i];
      return BandSeite(
        key: ValueKey(kiste.kennung(b)),
        kiste: kiste,
        band: kiste.baender[b],
        titel: '${kiste.name.text}, ${l.ohr_band(b + 1)}',
        kennung: kiste.kennung(b),
        // Der Schluss der Kiste kommt, wenn damit alle Zettel geschrieben sind.
        schluss: [for (var n = 0; n < kiste.baender.length; n++) n == b || da.containsKey(kiste.kennung(n))].every((x) => x) ? kiste.nach : null,
        onWeiter: _danach(i, b),
        onZu: () => setState(() => _offen = null),
      );
    }
    return _uebersicht(context, k);
  }

  Widget _uebersicht(BuildContext context, List<Kiste> kisten) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final da = context.watch<MetaStore>().baender, naechstes = _naechstes(kisten, da);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.ohr_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        Text(l.ohr_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
        const SizedBox(height: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.ohr_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 14),
        if (naechstes case (final i, final b)) MKnopf(key: const ValueKey('ohr-beginnen'), text: l.ohr_beginnen, icon: Icons.play_arrow_rounded, onPressed: () => _oeffne(i, b)),
        const SizedBox(height: 6),
        Text(l.ohr_kopfhoerer, style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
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
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: kopf), ZuKnopf(onZu: () => context.go(widget.zurueck))]),
                    SizedBox(height: breit ? 34 : 22),
                    LayoutBuilder(
                      builder: (context, box) {
                        final spalten = box.maxWidth >= 860 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 28) / spalten;
                        return Wrap(
                          spacing: 28,
                          runSpacing: breit ? 28 : 16,
                          children: [
                            for (final (i, k) in kisten.indexed)
                              SizedBox(
                                width: b,
                                child: _Kistenkarte(
                                  kiste: k,
                                  da: da,
                                  breit: breit,
                                  fehlen: i == 0 || _fertig(k, da) > 0 ? 0 : math.max(0, OhrenzeugeSeite.oeffnetNach - _fertig(kisten[i - 1], da)),
                                  davor: i == 0 ? '' : kisten[i - 1].name.text,
                                  naechstes: naechstes?.$1 == i ? naechstes!.$2 : null,
                                  onBand: (b) => _oeffne(i, b),
                                ),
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

/// Eine Kiste aus Pappe: vorn der Name, darin die Spulen.
class _Kistenkarte extends StatelessWidget {
  const _Kistenkarte({required this.kiste, required this.da, required this.breit, required this.fehlen, required this.davor, required this.naechstes, required this.onBand});
  final Kiste kiste;
  final Map<String, int> da;
  final bool breit;
  final int fehlen;
  final String davor;
  final int? naechstes;
  final ValueChanged<int> onBand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = fehlen > 0;
    final fertig = [for (var i = 0; i < kiste.baender.length; i++) da.containsKey(kiste.kennung(i))].every((b) => b);
    return MTafelGrund(
      rand: naechstes != null ? f.akzent.withValues(alpha: 0.6) : null,
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kiste.jahr, style: s.marke.copyWith(fontSize: breit ? 18 : 15)),
                      Semantics(header: true, child: Text(kiste.name.text, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.08))),
                      const SizedBox(height: 3),
                      Text(zu ? l.ohr_zu(fehlen, davor) : kiste.unter.text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
                    ],
                  ),
                ),
                if (breit && !zu)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 6),
                    child: SizedBox(width: 150, child: Wrap(alignment: WrapAlignment.end, spacing: 4, runSpacing: 4, children: [for (final p in kiste.leute.values.take(6)) SchuhBild(p.schuh, breite: 46)])),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: zu ? 0.35 : 1,
              child: Wrap(
                spacing: breit ? 12 : 8,
                runSpacing: 8,
                children: [
                  for (final (i, b) in kiste.baender.indexed)
                    _Spule(nr: i + 1, titel: b.titel.text, sterne: da[kiste.kennung(i)], dran: naechstes == i, groesse: breit ? 78 : 62, onTap: zu ? null : () => onBand(i)),
                ],
              ),
            ),
            if (fertig) ...[const SizedBox(height: 10), Text(kiste.nach.text, style: s.kursiv.copyWith(fontSize: breit ? 18 : 16, height: 1.32, color: f.akzentHell))],
          ],
        ),
      ),
    );
  }
}

/// Eine Tonbandspule. Beschriftet zeigt sie ihre Sterne, mit goldenem Ohr leuchtet sie.
class _Spule extends StatelessWidget {
  const _Spule({required this.nr, required this.titel, required this.sterne, required this.dran, required this.groesse, required this.onTap});
  final int nr;
  final String titel;
  final int? sterne;
  final bool dran;
  final double groesse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$nr. $titel${sterne == null ? '' : ', ${math.min(3, sterne!)}'}',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: titel,
        child: MTipp(
          key: ValueKey('spule-$nr-$titel'),
          onTap: onTap,
          child: SizedBox(
            width: groesse,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: groesse,
                  child: CustomPaint(
                    painter: _SpulenMaler(fertig: sterne != null, gold: sterne == 4, dran: dran, f: f),
                    child: Center(child: Text('$nr', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: groesse * 0.24, height: 1, color: sterne != null ? const Color(0xFF241A12) : f.papier))),
                  ),
                ),
                const SizedBox(height: 2),
                Sterne(math.min(3, sterne ?? 0), groesse: groesse * 0.24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpulenMaler extends CustomPainter {
  _SpulenMaler({required this.fertig, required this.gold, required this.dran, required this.f});
  final bool fertig, gold, dran;
  final MFarben f;

  @override
  void paint(Canvas canvas, Size g) {
    final m = g.center(Offset.zero), r = g.width / 2 - 2;
    final band = Paint()..color = fertig ? const Color(0xFF7A4326) : const Color(0xFF33222A);
    final metall = Paint()..color = gold ? const Color(0xFFF0C24B) : (fertig ? const Color(0xFFD9CDB6) : const Color(0xFF5B5262));
    canvas
      ..drawCircle(m, r, band)
      ..drawCircle(m, r, Paint()
        ..color = dran ? f.signal : metall.color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = dran ? 3 : 1.5);
    // Drei Speichen und die Nabe.
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 3;
      canvas.drawPath(
        Path()
          ..moveTo(m.dx + r * 0.3 * math.cos(a - 0.5), m.dy + r * 0.3 * math.sin(a - 0.5))
          ..lineTo(m.dx + r * 0.96 * math.cos(a - 0.2), m.dy + r * 0.96 * math.sin(a - 0.2))
          ..lineTo(m.dx + r * 0.96 * math.cos(a + 0.2), m.dy + r * 0.96 * math.sin(a + 0.2))
          ..lineTo(m.dx + r * 0.3 * math.cos(a + 0.5), m.dy + r * 0.3 * math.sin(a + 0.5))
          ..close(),
        metall,
      );
    }
    canvas.drawCircle(m, r * 0.42, metall);
  }

  @override
  bool shouldRepaint(_SpulenMaler alt) => alt.fertig != fertig || alt.gold != gold || alt.dran != dran || alt.f != f;
}
