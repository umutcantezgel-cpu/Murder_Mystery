import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'kino_seite.dart' show Standbild;
import 'orte.dart';
import 'programm.dart';
import 'vogel.dart';

/// Vilmas Film auf der Eingangsseite: zwölf Drehtage und das Daumenkino aus den Bildern, die niemand gedreht hat.
class Drehplan extends StatelessWidget {
  const Drehplan({super.key, required this.programm, required this.breit, required this.onTag});
  final Kinoprogramm programm;
  final bool breit;
  final void Function(int nr, int teil) onTag;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), k = context.watch<MetaStore>().kino;
    final offen = k.fertig >= Kinoprogramm.anzahl, n = math.min(k.drehFertig + 1, Kinoprogramm.anzahl), teil = switch (k.drehMitten) { (final nr, final t) when nr == n => t, _ => 0 }, alles = k.drehFertig >= Kinoprogramm.anzahl;
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.kino_dreh_titel, style: s.titel.copyWith(fontSize: breit ? 44 : 32, height: 1.05, color: const Color(0xFFFFF3D6))),
        const SizedBox(height: 6),
        Text(offen ? l.kino_dreh_text : l.kino_dreh_zu, style: s.text.copyWith(fontSize: breit ? 19.5 : 17, height: 1.35)),
        if (offen) ...[
          const SizedBox(height: 14),
          MKnopf(
            key: const ValueKey('kino-dreh'),
            text: alles ? l.kino_dreh_wieder : l.kino_dreh_weiter(n, programm.drehtage[n - 1].titel.text),
            icon: Icons.movie_creation_rounded,
            onPressed: () => onTag(n, teil),
          ),
          // Solange es noch kein Daumenkino gibt: der Platz hinter der Leinwand, an dem gedreht wird.
          if (k.drehFertig == 0 && breit) ...[
            const SizedBox(height: 22),
            ClipRRect(borderRadius: BorderRadius.circular(6), child: const AspectRatio(aspectRatio: 1.5, child: RepaintBoundary(child: CustomPaint(painter: Ortsbild(Ort.dahinter))))),
          ],
          if (k.drehFertig > 0) ...[const SizedBox(height: 20), Daumenkino(bilder: math.min(k.drehFertig, 12), breit: breit)],
        ],
      ],
    );
    if (!offen) return MTafelGrund(child: Padding(padding: EdgeInsets.all(breit ? 26 : 16), child: Row(children: [Icon(Icons.movie_creation_outlined, size: breit ? 60 : 42, color: const Color(0xFFC9923C)), SizedBox(width: breit ? 24 : 14), Expanded(child: kopf)])));
    final tage = LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 560 ? 4 : 3, luecke = breit ? 14.0 : 8.0, b = (box.maxWidth - luecke * (spalten - 1)) / spalten;
        return Wrap(
          spacing: luecke,
          runSpacing: luecke,
          children: [
            for (final (i, a) in programm.drehtage.indexed)
              SizedBox(
                width: b,
                child: _Tag(
                  key: ValueKey('kino-dreh-${i + 1}'),
                  tag: a,
                  gedreht: k.klappenAm(i + 1),
                  blatt: k.klappen(i + 1, a.plakat.$1).lastOrNull,
                  dran: i == k.drehFertig,
                  onTap: i <= k.drehFertig ? () => onTag(i + 1, i + 1 == n ? teil : 0) : null,
                ),
              ),
          ],
        );
      },
    );
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 26 : 16),
        child: breit
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 40, child: kopf), const SizedBox(width: 30), Expanded(flex: 60, child: tage)])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, const SizedBox(height: 16), tage]),
      ),
    );
  }
}

/// Ein Drehtag als Filmdose mit einem Bild aus der Klappe, die im Film ist.
class _Tag extends StatelessWidget {
  const _Tag({super.key, required this.tag, required this.gedreht, required this.blatt, required this.dran, required this.onTap});
  final Abend tag;
  final int gedreht;
  final String? blatt;
  final bool dran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onTap == null, von = tag.film.fold(0, (a, z) => a + z.klappen.length);
    return Semantics(
      button: !zu,
      enabled: !zu,
      label: zu ? l.kino_drehtag(tag.nr) : '${l.kino_drehtag(tag.nr)}. ${tag.titel.text}. ${l.kino_dreh_klappen(gedreht, von)}',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xFF1D1210),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: BorderSide(color: dran ? f.akzent : const Color(0xFFC9923C).withValues(alpha: zu ? 0.25 : 0.7), width: dran ? 3.5 : 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: gedreht == 0
                      ? Center(child: Text('${tag.nr}', style: s.titel.copyWith(fontSize: 38, height: 1, color: Color(dran ? 0xFFE9B85A : 0xFF6A4A34))))
                      : Standbild(key: ValueKey('${tag.nr}-$blatt'), abend: tag, blatt: blatt ?? tag.film[tag.plakat.$1].klappen.firstWhere((k) => k.gut).blatt),
                ),
                SizedBox(
                  height: 56,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(zu ? '' : tag.titel.text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: 15.5, height: 1.05, color: const Color(0xFFF7E9CF))),
                      if (gedreht > 0) Text('$gedreht/$von', style: s.leise.copyWith(fontSize: 14, height: 1.2, color: gedreht == von ? const Color(0xFFB9DFAB) : const Color(0xFFDCC9A6))),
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

/// Die gefundenen Vogelbilder zum Durchblättern. Zusammen lernt er fliegen.
class Daumenkino extends StatefulWidget {
  const Daumenkino({super.key, required this.bilder, required this.breit});
  final int bilder;
  final bool breit;

  @override
  State<Daumenkino> createState() => _DaumenkinoState();
}

class _DaumenkinoState extends State<Daumenkino> {
  late int _bild = widget.bilder;
  Timer? _lauf;

  @override
  void didUpdateWidget(Daumenkino alt) {
    super.didUpdateWidget(alt);
    if (alt.bilder != widget.bilder) _bild = widget.bilder;
  }

  @override
  void dispose() {
    _lauf?.cancel();
    super.dispose();
  }

  void _blaettere() {
    _lauf?.cancel();
    Klang.instanz.spiele('blatt');
    var noch = widget.bilder * 3;
    setState(() => _bild = 1);
    _lauf = Timer.periodic(const Duration(milliseconds: 95), (t) {
      if (--noch <= 0) t.cancel();
      setState(() => _bild = _bild % widget.bilder + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return Row(
      children: [
        Semantics(
          button: true,
          label: '${l.kino_daumenkino}. ${l.kino_daumenkino_los}',
          excludeSemantics: true,
          child: Material(
            color: const Color(0xFFF1E5C8),
            elevation: 5,
            borderRadius: BorderRadius.circular(3),
            clipBehavior: Clip.antiAlias,
            child: InkWell(key: const ValueKey('kino-daumenkino'), onTap: _blaettere, child: SizedBox(width: widget.breit ? 188 : 132, height: widget.breit ? 126 : 90, child: CustomPaint(painter: _Vogelflug(_bild)))),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.kino_daumenkino, style: s.ueberschrift.copyWith(fontSize: widget.breit ? 24 : 20)),
              Text(l.kino_daumenkino_text(widget.bilder), style: s.leise.copyWith(fontSize: widget.breit ? 17 : 15.5)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Vogelflug extends CustomPainter {
  const _Vogelflug(this.bild);
  final int bild;

  @override
  void paint(Canvas c, Size g) {
    final k = (bild - 1) / 11;
    c.drawRect(Rect.fromLTWH(0, 0, g.width * 0.045, g.height), Paint()..color = const Color(0x33000000));
    c.drawLine(Offset(g.width * 0.1, g.height * 0.88), Offset(g.width * 0.94, g.height * 0.88), Paint()
      ..color = const Color(0xAA2A1B12)
      ..strokeWidth = 1.4);
    c.save();
    c.translate(g.width * (0.3 + 0.42 * k), g.height * (0.74 - 0.42 * k));
    c.scale(g.width / 215);
    maleUebungsvogel(c, bild);
    c.restore();
  }

  @override
  bool shouldRepaint(_Vogelflug alt) => alt.bild != bild;
}
