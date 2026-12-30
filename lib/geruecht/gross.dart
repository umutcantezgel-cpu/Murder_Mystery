import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Bedenkzeit;
import '../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../grosse_buehne/finale.dart';
import '../grosse_buehne/leinwand.dart';
import '../grosse_buehne/saalseiten.dart';
import '../grosse_buehne/tafel.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'kritzelei.dart';
import 'seite.dart' show GeruechtrundeTischState, Zettelkette;
import 'teile.dart';
import 'tisch.dart';
import 'titelseite.dart';
import 'vorrat.dart';

/// „Das Gerücht“ auf dem großen Bildschirm. Solange die Zettel wandern, sieht man nur, wer noch einen in der Hand hat.
/// Vorgelesen wird dann hier, mit jedem Strich in der Reihenfolge, in der er gezeichnet wurde.
class Geruechtsaal extends StatelessWidget {
  const Geruechtsaal(this.a, {super.key});
  final GeruechtrundeTischState a;
  Geruechttisch get t => a.tisch;
  bool get _zuZweit => t.leute.length == 2;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.geruecht_titel, unter: l.geruecht_unter, mindestens: Geruechttisch.mindestens, schritte: [l.geruecht_1, l.geruecht_2, l.geruecht_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.geruecht_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.geruecht_ruht_text);
    return switch (t.phase) {
      Geruechtphase.zeichnen || Geruechtphase.raten => _unterwegs(context),
      Geruechtphase.lesen => _lesen(context),
      Geruechtphase.wahl => _wahl(context),
      Geruechtphase.zeitung => _zeitung(context),
      Geruechtphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {required String key, required String titel, String? text, Set<int> dran = const {}, required Widget child}) {
    final fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-$key'),
      marke: a.neben?.marke ?? (t.phase == Geruechtphase.lesen && t.zettel.length > 1 ? L.of(context).geruecht_zettel(t.liest + 1, t.zettel.length) : L.of(context).kab_turnier_runde(t.runde + 1, t.runden)),
      titel: titel,
      text: text,
      reihe: a.saalreihe(
        [for (final m in t.leute) (m.id, m.name)],
        dran: dran,
        fertig: t.phase == Geruechtphase.lesen ? const {} : {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i},
        dazu: _zuZweit ? null : (i) => '${t.leute[i].punkte}',
      ),
      child: child,
    );
  }

  Widget _unterwegs(BuildContext context) {
    final l = L.of(context), malen = t.phase == Geruechtphase.zeichnen;
    return _seite(
      context,
      key: 'unterwegs-${t.schritt}',
      titel: malen ? l.saal_geruecht_malen : l.saal_geruecht_raten,
      text: malen ? l.saal_geruecht_malen_text : l.saal_geruecht_raten_text,
      child: Row(
        children: [
          Expanded(child: Zettelkreis(a)),
          const SizedBox(width: 50),
          Bedenkzeit(key: ValueKey('saal-uhr-${t.schritt}'), sekunden: malen ? t.sekunden : GeruechtrundeTischState.ratezeit, groesse: 270, haelt: false),
          const SizedBox(width: 30),
        ],
      ),
    );
  }

  Widget _lesen(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), z = t.zettel[t.liest], st = z.stationen;
    final k = t.offen == 0 ? null : st[t.offen - 1], e = k == null ? null : z.eintraege[k], letzte = t.offen >= st.length, name = e == null ? '' : t.leute[e.wer].name, vorher = k == null ? z.anfang : z.satzVor(k);
    Widget satz(Satz x, {Satz? gegen, double breite = 640, double dreh = 0}) => SizedBox(width: breite, child: Lupe(faktor: 1.35, alignment: Alignment.center, child: Satzzettel(x, a.vorrat, gross: true, gegen: gegen, dreh: dreh)));
    return _seite(
      context,
      key: 'lesen-${t.liest}-${t.offen}',
      titel: e == null ? l.geruecht_anfang : (e.bild != null ? l.geruecht_malte(name) : l.geruecht_sah(name)),
      text: l.geruecht_liest(t.leute[t.vorleser].name),
      dran: {if (e != null) e.wer else t.vorleser},
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: switch (e) {
                  null => Column(children: [satz(z.anfang, breite: 860), const SizedBox(height: 26), a.kopf(z.weg.first, 190)]),
                  Eintrag(:final bild?) => Row(
                    children: [
                      satz(vorher, breite: 560),
                      const SizedBox(width: 46),
                      Kritzelfilm(bild, key: ValueKey('saal-film-${t.liest}-${t.offen}'), breite: 480),
                    ],
                  ),
                  Eintrag(satz: final x?) => Row(
                    children: [
                      CustomPaint(size: const Size.square(400), painter: Blockmaler(z.eintraege[k! - 1].bild!)),
                      const SizedBox(width: 46),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          satz(x, gegen: vorher, dreh: 0.01),
                          if (letzte) ...[
                            const SizedBox(height: 26),
                            Text(l.geruecht_anfang, style: s.ueber),
                            const SizedBox(height: 10),
                            satz(z.anfang, breite: 520),
                            const SizedBox(height: 14),
                            SizedBox(width: 640, child: Text([l.geruecht_uebrig_0, l.geruecht_uebrig_1, l.geruecht_uebrig_2, l.geruecht_uebrig_3][z.uebrig], style: s.fett.copyWith(color: f.akzentHell))),
                          ],
                        ],
                      ),
                    ],
                  ),
                  _ => const SizedBox.shrink(),
                },
              ),
            ),
          ),
          if (t.offen > 0) Padding(padding: const EdgeInsets.only(top: 10), child: Zettelkette(tisch: t, zettel: z, bis: t.offen, groesse: 66)),
        ],
      ),
    );
  }

  Widget _wahl(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), bilder = t.bilder;
    return _seite(
      context,
      key: 'wahl-${t.runde}',
      titel: l.geruecht_wahl,
      text: l.saal_geruecht_wahl,
      child: LayoutBuilder(
        builder: (context, box) {
          final reihen = bilder.length > 5 ? 2 : 1, spalten = (bilder.length / reihen).ceil(), b = math.min((box.maxHeight - (reihen - 1) * 14) / reihen - 48, (box.maxWidth - (spalten - 1) * 24) / math.max(1, spalten));
          return Center(
            child: Wrap(
              spacing: 24,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, x) in bilder.indexed)
                  Auftauchend(
                    nach: i,
                    child: SizedBox(
                      width: b,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomPaint(size: Size.square(b), painter: Blockmaler(t.zettel[x.zettel].eintraege[x.station].bild!)),
                          SizedBox(height: 48, child: Center(child: FittedBox(child: Text(t.leute[t.zettel[x.zettel].eintraege[x.station].wer].name, style: s.fett)))),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _zeitung(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), b = a.titelblatt;
    return _seite(
      context,
      key: 'zeitung-${t.runde}',
      titel: b == null ? l.geruecht_titel : l.geruecht_zeitung,
      text: b == null ? l.geruecht_nichts : null,
      child: Row(
        children: [
          if (b != null) Expanded(child: Center(child: FittedBox(child: Titelbild(b, breite: 520, dreh: -0.012)))),
          const SizedBox(width: 40),
          Expanded(
            flex: 2,
            child: _zuZweit
                ? Center(child: Text(l.geruecht_heil(t.heil, t.haette), textAlign: TextAlign.center, style: s.titel))
                : Rangtafel([for (final m in t.rangfolge) (platz: (look: a.lookVon(m.id), name: m.name), farbe: a.stiftVon(m.id), punkte: m.punkte, dazu: m.dazu ?? 0, zusatz: null)], key: ValueKey('stand-${t.runde}'), hoechstens: math.max(6, t.runden * 3 * t.zettel.first.weg.length)),
          ),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    final (:hand, :auge, :titel) = a.ehren;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.geruecht_titel,
        titel: _zuZweit ? l.geruecht_heil(t.heil, t.haette) : l.kab_turnier_sieg(rang.first.name),
        podest: !_zuZweit,
        rang: [
          for (final m in rang)
            (platz: (look: a.lookVon(m.id), name: m.name), farbe: a.stiftVon(m.id), punkte: m.punkte, ehren: [if (m == hand) l.geruecht_ehre_hand, if (m == auge) l.geruecht_ehre_auge, if (m == titel) l.geruecht_ehre_titel]),
        ],
      ),
    );
  }
}

/// Alle um einen Tisch, und die Zettel dazwischen. Wer fertig ist, schiebt seinen ein Stück weiter.
class Zettelkreis extends StatelessWidget {
  const Zettelkreis(this.a, {super.key});
  final GeruechtrundeTischState a;

  @override
  Widget build(BuildContext context) {
    final t = a.tisch, n = t.leute.length, malen = t.phase == Geruechtphase.zeichnen, ruhig = MediaQuery.disableAnimationsOf(context), s = Saalschrift.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth, h = box.maxHeight, g = math.min(130.0, h * 0.27), m = Offset(b / 2, h / 2 - 8), rx = b / 2 - g * 0.8, ry = h / 2 - g * 0.62;
        Offset rund(double i, double x, double y) {
          final w = i / n * math.pi * 2 - math.pi / 2;
          return m + Offset(math.cos(w) * x, math.sin(w) * y);
        }

        Offset ort(double i) => rund(i, rx, ry);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Tischmaler(m, rx * 0.78, ry * 0.72))),
            for (var i = 0; i < n; i++)
              Positioned(
                left: ort(i.toDouble()).dx - g / 2 - 30,
                top: ort(i.toDouble()).dy - g / 2,
                width: g + 60,
                child: Column(children: [a.kopf(i, g), Text(t.leute[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.fett.copyWith(fontSize: 25, height: 1.2))]),
              ),
            for (final z in t.zettel)
              if (z.weg.elementAtOrNull(t.station) case final i?)
                () {
                  final fertig = t.abgegeben(t.leute[i].id) != null, wo = fertig ? rund(i + 0.5, rx * 0.42, ry * 0.3) : rund(i.toDouble(), rx * 0.56, math.max(ry - g / 2 - 46, ry * 0.3));
                  return AnimatedPositioned(
                    duration: Duration(milliseconds: ruhig ? 0 : 700),
                    curve: Curves.easeInOutBack,
                    left: wo.dx - 42,
                    top: wo.dy - 32,
                    width: 84,
                    height: 64,
                    child: _Zettelchen(malen: malen, fertig: fertig, dreh: (i.isEven ? 0.09 : -0.07)),
                  );
                }(),
          ],
        );
      },
    );
  }
}

class _Zettelchen extends StatelessWidget {
  const _Zettelchen({required this.malen, required this.fertig, required this.dreh});
  final bool malen, fertig;
  final double dreh;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: dreh,
    child: Container(
      decoration: const BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.all(Radius.circular(3)), boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 7, offset: Offset(0, 4))]),
      child: Icon(fertig ? Icons.check_rounded : (malen ? Icons.edit_rounded : Icons.visibility_rounded), size: 40, color: fertig ? const Color(0xFF2E7D3C) : MDruck.tinte),
    ),
  );
}

class _Tischmaler extends CustomPainter {
  const _Tischmaler(this.m, this.rx, this.ry);
  final Offset m;
  final double rx, ry;

  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromCenter(center: m, width: rx * 2, height: ry * 2);
    c
      ..drawOval(r.shift(const Offset(0, 14)), Paint()..color = const Color(0x73000000))
      ..drawOval(r, Paint()..color = const Color(0xFF5A3A22))
      ..drawOval(r.deflate(9), Paint()..color = const Color(0xFF2F6B52))
      ..drawOval(
        r.deflate(20),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x59F2CF7B),
      );
  }

  @override
  bool shouldRepaint(_Tischmaler alt) => alt.m != m || alt.rx != rx || alt.ry != ry;
}
