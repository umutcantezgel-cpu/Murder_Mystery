import 'package:flutter/material.dart';

import '../geschichte/bildkarte.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'dienst.dart';
import 'pinsel.dart';
import 'vorrat.dart';

/// Was im Arbeitszeugnis steht: feine Sätze, und darunter, was sie bedeuten.
class Zeugnisangaben {
  Zeugnisangaben({required this.klingeln, required this.saetze, required this.note, required this.unterschrift, this.marke});

  /// Zwei Sätze zur Note, dazu bis zu zwei zu dem, was danebenging.
  factory Zeugnisangaben.fuer(Dienst d, Butlervorrat v, {String? marke}) {
    final note = d.note, alle = v.zeugnis[note], daneben = <String>[];
    for (final (id, gut) in d.ergebnis.reversed) {
      if (!gut && !daneben.contains(id)) daneben.add(id);
    }
    final n = d.plan.saat + d.nr;
    return Zeugnisangaben(
      klingeln: d.geschafft,
      note: note,
      unterschrift: v.contenance,
      marke: marke,
      saetze: [
        alle[n % alle.length],
        for (final id in daneben.take(2)) (satz: v.auftraege[id]!.zeugnis, klar: v.auftraege[id]!.klar),
        if (daneben.length < 2) alle[(n + 1) % alle.length],
      ],
    );
  }

  final int klingeln, note;
  final List<Zeugnissatz> saetze;
  final String unterschrift;

  /// Etwa der Titel des Abends oder das Datum.
  final String? marke;
}

/// Das Arbeitszeugnis, so groß wie verschickt.
class Zeugnis extends StatelessWidget {
  const Zeugnis(this.z, {super.key});
  final Zeugnisangaben z;

  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;
  static const _tinte = Color(0xFF241B33), _rot = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), text = MDruckSchrift.text.copyWith(fontSize: 15.5, height: 1.2, color: _tinte);
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: CustomPaint(
          painter: const _Briefbogen(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 26, 30, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l.but_zeugnis_agentur(z.unterschrift).toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 14, letterSpacing: 2, color: _tinte)),
                ),
                Text(l.but_zeugnis_motto, textAlign: TextAlign.center, style: text.copyWith(fontSize: 12.5, fontStyle: FontStyle.italic)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 40,
                  child: FittedBox(child: Text(l.but_zeugnis, style: MRohSchrift.titel.copyWith(fontSize: 40, height: 1, color: _tinte))),
                ),
                if (z.marke case final m?) Text(m, textAlign: TextAlign.center, style: text.copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 300,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.but_zeugnis_kopf(z.klingeln), style: text),
                          for (final s in z.saetze) ...[
                            const SizedBox(height: 7),
                            Text(s.satz, style: text),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: '${l.but_klartext} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  TextSpan(text: s.klar),
                                ],
                              ),
                              style: text.copyWith(color: _rot, fontStyle: FontStyle.italic, fontSize: 14.5),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 24,
                            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(z.unterschrift, style: text.copyWith(fontSize: 21, fontStyle: FontStyle.italic, color: const Color(0xFF2B3E8C)))),
                          ),
                          const SizedBox(width: 150, height: 1.5, child: ColoredBox(color: _tinte)),
                        ],
                      ),
                    ),
                    SizedBox(width: 92, height: 60, child: CustomPaint(painter: _Siegel(z.note))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Briefbogen extends CustomPainter {
  const _Briefbogen();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, fuell(const Color(0xFFFFF9EA)));
    c.drawRect(r.deflate(9), stift(const Color(0xFFC59A3A), 2.4, rund: false));
    c.drawRect(r.deflate(14), stift(const Color(0xFFC59A3A), 1, rund: false));
    for (final e in [r.deflate(9).topLeft, r.deflate(9).topRight, r.deflate(9).bottomLeft, r.deflate(9).bottomRight]) {
      c.kreis(e, 6, const Color(0xFFFFF9EA));
      c.drawCircle(e, 6, stift(const Color(0xFFC59A3A), 2));
    }
  }

  @override
  bool shouldRepaint(_Briefbogen alt) => false;
}

/// Rotes Siegelwachs mit einem Handschuh darin, dazu ein Handschuh für jeden Stern.
class _Siegel extends CustomPainter {
  const _Siegel(this.note);
  final int note;

  @override
  void paint(Canvas c, Size s) {
    final m = Offset(s.width - 30, 28);
    for (var i = 0; i < 9; i++) {
      c.kreis(m + Offset.fromDirection(i * 0.7, 21), 8, const Color(0xFFB3261E));
    }
    c.ball(m, 24, const Color(0xFFC8322A));
    c.drawCircle(m, 18, stift(const Color(0xFF8E1B16), 2));
    handschuh(c, m + const Offset(0, 9), Haltung.offen, gross: 0.3, arm: 0);
    for (var i = 0; i < 3; i++) {
      final o = Offset(6 + i * 15, 52);
      c.kreis(o, 5.5, i < note ? const Color(0xFFC59A3A) : const Color(0xFFE5DCC4));
    }
  }

  @override
  bool shouldRepaint(_Siegel alt) => alt.note != note;
}

/// Das Zeugnis auf der Seite, antippen macht es groß und verschickt es.
class Zeugniskarte extends StatelessWidget {
  const Zeugniskarte(this.z, {super.key, this.breite = 330});
  final Zeugnisangaben z;
  final double breite;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${L.of(context).but_zeugnis}. ${z.saetze.map((s) => '${s.satz} ${L.of(context).but_klartext} ${s.klar}').join(' ')}',
    excludeSemantics: true,
    child: MTipp(
      key: const ValueKey('butler-zeugnis'),
      onTap: () => zeigeZeugnis(context, z),
      child: DecoratedBox(
        decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 14, offset: Offset(0, 6))]),
        child: SizedBox(
          width: breite,
          height: breite / Zeugnis.groesse.aspectRatio,
          child: FittedBox(child: RepaintBoundary(child: Zeugnis(z))),
        ),
      ),
    ),
  );
}

Future<void> zeigeZeugnis(BuildContext context, Zeugnisangaben z) {
  final l = L.of(context);
  return zeigeBildkarte(context, karte: Zeugnis(z), groesse: Zeugnis.groesse, schaerfe: Zeugnis.schaerfe, beschreibung: '${l.but_zeugnis}. ${z.saetze.map((s) => s.satz).join(' ')}', knopf: l.but_teilen, datei: 'arbeitszeugnis.png');
}
