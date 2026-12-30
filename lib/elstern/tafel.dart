import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show papierschrift;
import '../stil/stil.dart';
import 'jagd.dart';
import 'netz.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Die Abfahrtstafel: alles, was in den nächsten vierundzwanzig Stunden fährt, in Fallblättern.
class Abfahrtstafel extends StatefulWidget {
  const Abfahrtstafel({super.key, required this.jagd, required this.vorrat, required this.onEinsteigen, required this.onFuehrer, required this.onZurueck});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final void Function(Fahrt f, {bool gueter, bool heizer}) onEinsteigen;
  final VoidCallback onFuehrer, onZurueck;

  @override
  State<Abfahrtstafel> createState() => _AbfahrtstafelState();
}

class _AbfahrtstafelState extends State<Abfahrtstafel> {
  late final List<Fahrt> _zuege = widget.jagd.netz.abfahrten(widget.jagd.stadt, widget.jagd.zeit);
  int? _wahl;
  bool _alle = false;
  final _karte = GlobalKey();

  @override
  void initState() {
    super.initState();
    Klang.instanz.spiele('rasten', varianten: 3, laut: 0.7);
  }

  void _waehle(int i) {
    Klang.instanz.spiele('karte', varianten: 3);
    setState(() => _wahl = _wahl == i ? null : i);
    if (_wahl == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_karte.currentContext case final k?) Scrollable.ensureVisible(k, duration: const Duration(milliseconds: 260), alignment: 0.5, curve: Curves.easeOutCubic);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), j = widget.jagd, v = widget.vorrat, breit = MRahmen.doppelseite(context);
    final sichtbar = [for (final (i, f) in _zuege.indexed) if (_alle || !j.gestrichen(f.nach)) (i, f)];
    final f = _wahl == null ? null : _zuege[_wahl!], weg = _zuege.length - sichtbar.length;
    return Tischseite(
      key: ValueKey('els-tafel-${j.stadt}'),
      marke: '${v.staedte[j.stadt]!.name}, ${tagname(l, j.zeit)} ${Uhr.schreibe(j.zeit)}',
      titel: l.els_tafel,
      text: f == null ? l.els_tafel_text : null,
      onZu: widget.onZurueck,
      knoepfe: [
        if (f != null) MKnopf(key: const ValueKey('els-einsteigen'), text: f.art == Zugart.schiff ? l.els_an_bord(v.staedte[f.nach]!.name) : l.els_einsteigen(v.staedte[f.nach]!.name), gross: true, icon: zugicon(f.art), onPressed: () => widget.onEinsteigen(f)),
        MKnopf(key: const ValueKey('els-tafel-fuehrer'), text: l.els_fuehrer, art: MKnopfArt.zweit, icon: Icons.menu_book_rounded, onPressed: widget.onFuehrer),
        MKnopf(key: const ValueKey('els-tafel-zu'), text: l.els_in_die_stadt, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(breit ? 18 : 8, 10, breit ? 18 : 8, 12),
            decoration: BoxDecoration(color: const Color(0xFF0A0C14), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF39405A), width: 3)),
            child: LayoutBuilder(
              builder: (context, box) {
                // Zeit, Ziel und Gleis in Klappen. Die Höhe richtet sich nach dem Platz.
                const zeit = 5, gleis = 1, luecken = 22.0;
                final ziel = breit ? 14 : 12, h = ((box.maxWidth * (breit ? 0.68 : 1) - luecken) / ((zeit + ziel + gleis) * 0.66)).clamp(18.0, 40.0);
                final kopf = MRohSchrift.marke.copyWith(fontSize: breit ? 15 : 12.5, height: 1.1, letterSpacing: 1.2, color: Bahn.gold);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          SizedBox(width: Klappen.breite(h, zeit) + luecken / 2, child: Text(l.els_spalte_ab, style: kopf)),
                          SizedBox(width: Klappen.breite(h, ziel) + luecken / 2, child: Text(l.els_spalte_ziel, style: kopf)),
                          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l.els_spalte_gleis, style: kopf))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final (n, (i, f)) in sichtbar.indexed) _zeile(context, n, i, f, h, ziel, luecken / 2, breit),
                    if (weg > 0 || _alle)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: MKnopf(key: const ValueKey('els-alle'), text: _alle ? l.els_nur_offene : l.els_auch_gestrichene(weg), art: MKnopfArt.leise, onPressed: () => setState(() {
                          _alle = !_alle;
                          _wahl = null;
                        })),
                      ),
                  ],
                );
              },
            ),
          ),
          if (f != null) ...[const SizedBox(height: 14), _fahrkarte(context, f)],
        ],
      ),
    );
  }

  Widget _zeile(BuildContext context, int n, int i, Fahrt f, double h, int ziel, double luecke, bool breit) {
    final l = L.of(context), v = widget.vorrat, j = widget.jagd, an = _wahl == i, morgen = Uhr.tagNr(f.ab) != Uhr.tagNr(j.zeit), dazu = '${zugname(l, f.art)}, ${l.els_ankunft(tagname(l, f.an), Uhr.schreibe(f.an))}';
    // Nur die ersten Zeilen blättern sich auf, sonst rattert es zu lange.
    final von = n < 9 ? '' : null, name = v.staedte[f.nach]!.name;
    final klappen = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Klappen(Uhr.schreibe(f.ab), hoehe: h, von: von, warte: n * 2, farbe: Bahn.gold),
        SizedBox(width: luecke),
        Klappen(name, stellen: ziel, hoehe: h, von: von, warte: n * 2 + 3, farbe: an ? const Color(0xFFFFFFFF) : (j.gestrichen(f.nach) ? const Color(0xFF7D7F8C) : Bahn.klappenschrift)),
        SizedBox(width: luecke),
        Klappen('${f.gleis}', stellen: 1, hoehe: h, von: von, warte: n * 2 + 10),
      ],
    );
    final angaben = Row(
      children: [
        Icon(zugicon(f.art), size: breit ? 22 : 15, color: const Color(0xFFB9C2E0)),
        SizedBox(width: breit ? 10 : 6),
        Expanded(child: Text('${morgen ? '${l.els_morgen}, ' : ''}$dazu', style: MSchrift.von(context).text.copyWith(fontSize: breit ? 17 : 14.5, height: 1.15, color: const Color(0xFFCAD2EC)))),
      ],
    );
    return Semantics(
      button: true,
      selected: an,
      label: '${Uhr.schreibe(f.ab)} $name, $dazu, ${l.els_gleis(f.gleis)}',
      excludeSemantics: true,
      onTap: () => _waehle(i),
      child: MTipp(
        key: ValueKey('els-zug-$i'),
        onTap: () => _waehle(i),
        child: Container(
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 5),
          decoration: BoxDecoration(color: an ? const Color(0xFF2B3A6E) : null, borderRadius: BorderRadius.circular(5)),
          child: breit
              ? Row(children: [klappen, const SizedBox(width: 18), Expanded(child: angaben)])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [klappen, const SizedBox(height: 3), Padding(padding: const EdgeInsets.only(left: 2), child: angaben)]),
        ),
      ),
    );
  }

  Widget _fahrkarte(BuildContext context, Fahrt f) {
    final l = L.of(context), v = widget.vorrat, j = widget.jagd, s = papierschrift(context), fett = s.copyWith(fontWeight: FontWeight.w800);
    Widget ort(String name, int zeit, CrossAxisAlignment wo) => Expanded(
      child: Column(
        crossAxisAlignment: wo,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(name, style: MRohSchrift.titel.copyWith(fontSize: 28, height: 1.1, color: Bahn.tinte))),
          Text('${tagname(l, zeit)} ${Uhr.schreibe(zeit)}', style: fett),
        ],
      ),
    );
    return CustomPaint(
      key: _karte,
      painter: const _Kartenform(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(zugname(l, f.art), textAlign: TextAlign.center, style: MRohSchrift.marke.copyWith(fontSize: 15, height: 1.1, letterSpacing: 2, color: Bahn.rot)),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ort(v.staedte[f.von]!.name, f.ab, CrossAxisAlignment.start),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Column(children: [Icon(zugicon(f.art), color: Bahn.rot, size: 30), Text(dauer(l, f.an - f.ab), style: s.copyWith(fontSize: 14.5))])),
                ort(v.staedte[f.nach]!.name, f.an, CrossAxisAlignment.end),
              ],
            ),
            const SizedBox(height: 6),
            Text(l.els_wartezeit(dauer(l, f.ab - j.zeit)), textAlign: TextAlign.center, style: s),
            if (f.an > j.fall.frist) ...[const SizedBox(height: 6), Text(l.els_zu_spaet, textAlign: TextAlign.center, style: fett.copyWith(color: Bahn.rot))],
            if (f.art != Zugart.schiff && j.sachen.contains(Sache.gueter)) ...[const SizedBox(height: 10), MKnopf(key: const ValueKey('els-gueter'), text: l.els_gueter, icon: Icons.local_shipping_rounded, onPressed: () => widget.onEinsteigen(f, gueter: true))],
            if (f.art != Zugart.schiff && j.sachen.contains(Sache.heizer)) ...[const SizedBox(height: 10), MKnopf(key: const ValueKey('els-heizer'), text: l.els_heizer, icon: Icons.local_fire_department_rounded, onPressed: () => widget.onEinsteigen(f, heizer: true))],
          ],
        ),
      ),
    );
  }
}

/// Eine Fahrkarte aus Pappe, an beiden Seiten gezähnt und einmal gelocht.
class _Kartenform extends CustomPainter {
  const _Kartenform();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()..moveTo(0, 6);
    p
      ..quadraticBezierTo(0, 0, 6, 0)
      ..lineTo(s.width - 6, 0)
      ..quadraticBezierTo(s.width, 0, s.width, 6);
    for (var y = 14.0; y < s.height - 14; y += 13) {
      p
        ..lineTo(s.width, y)
        ..arcToPoint(Offset(s.width, y + 7), radius: const Radius.circular(3.5), clockwise: false);
    }
    p
      ..lineTo(s.width, s.height - 6)
      ..quadraticBezierTo(s.width, s.height, s.width - 6, s.height)
      ..lineTo(6, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - 6);
    for (var y = s.height - 14; y > 14; y -= 13) {
      p
        ..lineTo(0, y)
        ..arcToPoint(Offset(0, y - 7), radius: const Radius.circular(3.5), clockwise: false);
    }
    p.close();
    c
      ..drawPath(p.shift(const Offset(0, 4)), Paint()..color = const Color(0x55000000))
      ..drawPath(p, Paint()..color = const Color(0xFFF6E4B6))
      ..drawRect(Rect.fromLTWH(0, s.height - 9, s.width, 3), Paint()..color = const Color(0x33C8402E));
  }

  @override
  bool shouldRepaint(_Kartenform alt) => false;
}
