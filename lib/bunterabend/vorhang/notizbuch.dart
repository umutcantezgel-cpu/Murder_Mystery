import 'package:flutter/material.dart';

import '../../ermittlung/zitat.dart';
import '../../kabinett/siegerehrung.dart' show Brustbild;
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import 'orte_bild.dart';
import '../ansagerin.dart';
import '../buehne.dart' show Redebild;
import 'staffel.dart';

/// Ein Fund, wie er im Notizbuch steht: wo, von wem, und ob ihn nur diese Person kennt.
typedef Notiz = ({Theaterort ort, String text, String von, bool geheim});

/// Alle Verdächtigen des Abends mit dem, was man über sie weiß, darunter die Funde.
///
/// Ohne [onWahl] streicht ein Tipp jemanden aus, das bleibt auf diesem Gerät. Mit [onWahl] klagt er an.
class Notizbuch extends StatelessWidget {
  const Notizbuch({super.key, required this.folge, required this.leute, required this.funde, required this.gestrichen, this.onStrich, this.gewaehlt, this.onWahl, this.ansagerin});
  final Folge folge;
  final Map<String, Hausmensch> leute;
  final List<Notiz> funde;
  final Set<int> gestrichen;
  final ValueChanged<int>? onStrich;
  final int? gewaehlt;
  final ValueChanged<int>? onWahl;

  /// Lässt alle noch einmal selbst zu Wort kommen.
  final Ansagerin? ansagerin;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.vorhang_verdaechtig, style: ueber),
        if (onStrich != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(l.vorhang_streichen_text, style: text)),
        const SizedBox(height: 10),
        for (final (i, p) in folge.leute.indexed) Padding(padding: const EdgeInsets.only(bottom: 8), child: _zeile(context, i, leute[p.wer]!, p.sagt, text)),
        const SizedBox(height: 14),
        Text(l.vorhang_funde, style: ueber),
        const SizedBox(height: 8),
        if (funde.isEmpty) Text(l.vorhang_keine_funde, style: text),
        for (final n in funde) Padding(padding: const EdgeInsets.only(bottom: 10), child: Fundkarte(n)),
      ],
    );
  }

  Widget _zeile(BuildContext context, int i, Hausmensch p, String sagt, TextStyle text) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), an = i == gewaehlt, weg = gestrichen.contains(i), groesse = breit ? 104.0 : 78.0;
    final VoidCallback? tippt = onWahl != null ? () => onWahl!(i) : (onStrich != null ? () => onStrich!(i) : null);
    final leise = text.copyWith(fontSize: text.fontSize! - 1.5);
    return Semantics(
      button: tippt != null,
      selected: onWahl == null ? null : an,
      label: '${p.name}, ${p.rolle}. ${p.merkmale(l)}. $sagt',
      hint: onWahl != null ? null : (weg ? l.vorhang_zurueck(p.name) : l.vorhang_streichen(p.name)),
      excludeSemantics: true,
      onTap: tippt,
      child: MTipp(
        key: ValueKey('verdaechtig-$i'),
        onTap: tippt,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: an ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : f.linie, width: an ? 2.5 : 1.4)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Redebild(ansagerin: ansagerin, wer: folge.leute[i].wer, child: Brustbild(p.look, breite: groesse, hoehe: groesse * 1.12)),
                  if (weg) Positioned.fill(child: CustomPaint(painter: const _Strich())),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: text.copyWith(fontSize: text.fontSize! + 3, height: 1.15, fontWeight: FontWeight.w700, decoration: weg ? TextDecoration.lineThrough : null, decorationThickness: 2, color: weg ? f.papierLeise : null)),
                    Text('${p.rolle} · ${p.merkmale(l)}', style: leise.copyWith(color: weg ? f.papierLeise : f.akzentHell)),
                    const SizedBox(height: 3),
                    Text(zitat(l, sagt), style: weg ? leise.copyWith(color: f.papierLeise) : text),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Strich extends CustomPainter {
  const _Strich();

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xE6E2465A)
      ..strokeWidth = s.width * 0.07
      ..strokeCap = StrokeCap.round;
    c
      ..drawRect(Offset.zero & s, Paint()..color = const Color(0x8C140806))
      ..drawLine(Offset(s.width * 0.16, s.height * 0.2), Offset(s.width * 0.86, s.height * 0.8), p)
      ..drawLine(Offset(s.width * 0.84, s.height * 0.18), Offset(s.width * 0.14, s.height * 0.84), p);
  }

  @override
  bool shouldRepaint(_Strich alt) => false;
}

/// Ein Fund auf einer Karteikarte: links der Ort, rechts, was dort zu sehen war.
class Fundkarte extends StatelessWidget {
  const Fundkarte(this.notiz, {super.key, this.gross = false});
  final Notiz notiz;

  /// Das Bild steht darüber und füllt die Breite.
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = notiz, breit = MRahmen.doppelseite(context), text = MDruckSchrift.text.copyWith(fontSize: gross ? (breit ? 24 : 19.5) : (breit ? 19 : 17), height: 1.32, color: MDruck.tinte);
    final worte = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(n.ort.titel(l), style: MDruckSchrift.titel.copyWith(fontSize: gross ? (breit ? 32 : 25) : (breit ? 23 : 20), height: 1.1, color: const Color(0xFF7A2859))),
        const SizedBox(height: 4),
        Text(n.text, style: text),
        if (n.von != '') ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(n.geheim ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 18, color: MDruck.tinteLeiseKlar),
              const SizedBox(width: 6),
              Expanded(child: Text(n.geheim ? l.vorhang_nur_du : l.vorhang_gezeigt(n.von), style: MDruckSchrift.leise.copyWith(fontSize: 15.5, height: 1.2, color: MDruck.tinteLeiseKlar, fontWeight: FontWeight.w700))),
            ],
          ),
        ],
      ],
    );
    return MergeSemantics(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(3), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 3))]),
        child: gross
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: breit ? 330 : 210, child: Ortbild(n.ort)),
                  Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 16), child: worte),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: breit ? 116 : 84, height: breit ? 116 : 84, child: Ortbild(n.ort)),
                    const SizedBox(width: 12),
                    Expanded(child: worte),
                  ],
                ),
              ),
      ),
    );
  }
}
