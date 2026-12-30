import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Bildzeile, Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'jagd.dart';
import 'netz.dart';
import 'notizen.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichenbild.dart';

/// In einer Stadt: drei Orte zum Fragen, der Bahnhof, und die Uhr läuft mit.
class Stadtseite extends StatefulWidget {
  const Stadtseite({super.key, required this.jagd, required this.vorrat, required this.auftrag, required this.onStand, required this.onOrt, required this.onTafel, required this.onZugriff, required this.onKarte, required this.onFuehrer, required this.onBrief, required this.onZu, this.von, this.vonName});
  final Jagd jagd;
  final Elsternvorrat vorrat;

  /// Steht klein über dem Titel.
  final String auftrag;
  final VoidCallback onStand, onTafel, onZugriff, onKarte, onFuehrer, onBrief, onZu;
  final ValueChanged<int> onOrt;

  /// Wie spät es eben noch war, damit die Uhr sichtbar weiterläuft.
  final int? von;
  final String? vonName;

  @override
  State<Stadtseite> createState() => _StadtseiteState();
}

class _StadtseiteState extends State<Stadtseite> {
  /// Der geschlossene Ort, vor dem man gerade steht.
  int? _zu;
  Sache? _wahl;
  bool? _telegramm;

  Jagd get j => widget.jagd;

  void _hinein(int ort, Ortsart art) {
    if (!j.besucht(ort) && !art.offen(j.zeit)) {
      Klang.instanz.spiele('tuer', varianten: 3, laut: 0.4);
      setState(() => _zu = _zu == ort ? null : ort);
      return;
    }
    if (!j.besucht(ort)) {
      j.betritt(ort, art);
      Klang.instanz.spiele('tuer_glocke', varianten: 2, laut: 0.7);
      widget.onStand();
    } else {
      Klang.instanz.spiele('tuer', varianten: 3, laut: 0.6);
    }
    widget.onOrt(ort);
  }

  void _warte(int bis) {
    Klang.instanz.spiele('ticken', varianten: 2, laut: 0.8);
    setState(() {
      j.warteBis(bis);
      _zu = null;
    });
    widget.onStand();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, s = v.staedte[j.stadt]!, breit = MRahmen.doppelseite(context), frueh = j.netz.offenAb(j.stadt, j.zeit);
    final traeger = [for (final n in j.notizen) if (n.stadt == j.stadt && n.ort < 0 && const {Notizart.richtung, Notizart.gleis, Notizart.niemand, Notizart.eben}.contains(n.art)) n].lastOrNull;
    final klein = MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25);
    return Tischseite(
      key: ValueKey('els-stadt-${j.stadt}'),
      marke: widget.auftrag,
      titel: s.name,
      text: l.els_frist(tagname(l, j.fall.frist), Uhr.schreibe(j.fall.frist)),
      onZu: widget.onZu,
      knoepfe: [
        if (j.weissDassDa) MKnopf(key: const ValueKey('els-zugriff'), text: l.els_zum_gleis, gross: true, icon: Icons.train_rounded, onPressed: widget.onZugriff),
        MKnopf(key: const ValueKey('els-tafel'), text: l.els_tafel, gross: !j.weissDassDa, art: j.weissDassDa ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.departure_board_rounded, onPressed: widget.onTafel),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stadtkopf(stadt: s, zeit: j.zeit, von: widget.von, vonName: widget.vonName),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (key, icon, name, tu) in [
                ('karte', Icons.map_rounded, l.els_karte, widget.onKarte),
                ('fuehrer', Icons.menu_book_rounded, l.els_fuehrer, widget.onFuehrer),
                ('brief', Icons.person_search_rounded, l.els_steckbrief, widget.onBrief),
              ])
                Expanded(child: Padding(padding: EdgeInsets.only(left: key == 'karte' ? 0 : 8), child: _Werkzeug(key: ValueKey('els-$key'), icon: icon, name: name, zahl: key == 'brief' ? j.brief.bekannt : null, onTap: tu))),
            ],
          ),
          const SizedBox(height: 14),
          for (final (i, o) in s.orte.indexed) ...[
            _ortszeile(context, i, o),
            if (_zu == i) _verschlossen(context, i, o),
            const SizedBox(height: 8),
          ],
          Bildzeile.icon(
            ortsicon(Ortsart.bahnhof),
            l.els_traeger,
            j.traegerGefragt ? l.els_traeger_war : l.els_traeger_text,
            key: const ValueKey('els-traeger'),
            farbe: Bahn.rot,
            hinten: j.traegerGefragt ? null : _Kosten(l.els_minuten(30)),
            leise: false,
            onTap: j.traegerGefragt
                ? null
                : () {
                    Klang.instanz.spiele('karte', varianten: 3);
                    setState(j.frageTraeger);
                    widget.onStand();
                  },
          ),
          if (j.traegerGefragt && traeger != null) Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Durchsage(zeilen: [for (final x in notizstimme(l, v, traeger)) ('zeuge', x)], ruhe: elsternruhe, child: Notizzettel(traeger, vorrat: v)),
            ),
          if (frueh > j.zeit) ...[
            const SizedBox(height: 8),
            Bildzeile.icon(Icons.hotel_rounded, l.els_schlafen, l.els_schlafen_text(Uhr.schreibe(frueh)), key: const ValueKey('els-schlafen'), farbe: const Color(0xFF7E8FD0), hinten: _Kosten(dauer(l, frueh - j.zeit)), onTap: () => _warte(frueh)),
          ],
          const SizedBox(height: 16),
          Taschen(
            jagd: j,
            vorrat: v,
            wahl: _wahl,
            onWahl: (x) => setState(() => _wahl = x),
            unten: _wahl == Sache.telegramm
                ? MKnopf(key: const ValueKey('els-telegramm'), text: l.els_telegramm, icon: Icons.outgoing_mail, onPressed: () {
                    Klang.instanz.spiele('tippen', varianten: 6);
                    setState(() {
                      _telegramm = j.telegramm();
                      _wahl = null;
                    });
                    widget.onStand();
                  })
                : null,
          ),
          if (_telegramm case final t?) ...[const SizedBox(height: 10), Weichselwort(v.rede(t ? 'telegramm ja' : 'telegramm nein', 0))],
          const SizedBox(height: 16),
          Text(l.els_sterne_bis(tagname(l, j.fall.dreiSterne), Uhr.schreibe(j.fall.dreiSterne)), style: klein.copyWith(color: MFarben.von(context).akzentHell)),
        ],
      ),
    );
  }

  Widget _ortszeile(BuildContext context, int i, ({Ortsart art, String name}) o) {
    final l = L.of(context), war = j.besucht(i), auf = o.art.offen(j.zeit), fertig = j.fragen(i) == 2;
    return Bildzeile.icon(
      ortsicon(o.art),
      o.name,
      war ? (fertig ? l.els_ort_fertig : l.els_ort_wieder) : (auf ? l.els_offen(o.art.bis) : l.els_zu(o.art.von, o.art.bis)),
      key: ValueKey('els-ort-$i'),
      farbe: auf || war ? Bahn.gold : const Color(0xFF8A8FA3),
      gewaehlt: _zu == i,
      leise: war && fertig,
      hinten: war ? const Icon(Icons.check_rounded, size: 26) : (auf ? _Kosten(l.els_stunden(1)) : const Icon(Icons.lock_clock_rounded, size: 26)),
      onTap: () => _hinein(i, o.art),
    );
  }

  Widget _verschlossen(BuildContext context, int i, ({Ortsart art, String name}) o) {
    final l = L.of(context), wann = o.art.naechstes(j.zeit);
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 14),
      child: Blatt(
        rand: Bahn.rot,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Durchsage(zeilen: [(null, widget.vorrat.rede('zu', 0))], ruhe: elsternruhe, child: Text(widget.vorrat.rede('zu', 0), style: papierschrift(context))),
            const SizedBox(height: 8),
            MKnopf(key: ValueKey('els-warten-$i'), text: l.els_warten(Uhr.schreibe(wann), dauer(l, wann - j.zeit)), icon: Icons.hourglass_bottom_rounded, onPressed: () => _warte(wann)),
            if (j.sachen.contains(Sache.kanne)) ...[
              const SizedBox(height: 8),
              MKnopf(key: ValueKey('els-kanne-$i'), text: l.els_kaffee, icon: Icons.coffee_rounded, onPressed: () {
                Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.6);
                j.betritt(i, o.art, kanne: true);
                widget.onStand();
                widget.onOrt(i);
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _Kosten extends StatelessWidget {
  const _Kosten(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.schedule_rounded, size: 18, color: MFarben.von(context).akzentHell),
      const SizedBox(width: 4),
      Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 15, height: 1.1, color: MFarben.von(context).akzentHell)),
    ],
  );
}

class _Werkzeug extends StatelessWidget {
  const _Werkzeug({super.key, required this.icon, required this.name, required this.onTap, this.zahl});
  final IconData icon;
  final String name;
  final int? zahl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: name,
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
        decoration: BoxDecoration(color: Bahn.papier, borderRadius: BorderRadius.circular(6), border: const Border(bottom: BorderSide(color: Bahn.gold, width: 4))),
        child: Column(
          children: [
            Badge(isLabelVisible: (zahl ?? 0) > 0, backgroundColor: Bahn.rot, label: Text('${zahl ?? 0}', style: MRohSchrift.marke.copyWith(fontSize: 12, height: 1.1, color: Bahn.papier)), child: Icon(icon, color: Bahn.blau, size: 28)),
            const SizedBox(height: 3),
            FittedBox(child: Text(name, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: 15.5, height: 1.1, fontWeight: FontWeight.w800, color: Bahn.tinte))),
          ],
        ),
      ),
    ),
  );
}

/// Im Gespräch: zwei Fragen, und manchmal liegt etwas herum. Wer genau hinsieht, entdeckt eine Feder.
class Zeugenseite extends StatefulWidget {
  const Zeugenseite({super.key, required this.jagd, required this.vorrat, required this.ort, required this.onStand, required this.onAufgabe, required this.onLupe, required this.onZurueck, this.neu = const []});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final int ort;

  /// Was das Fundstück gerade verraten hat.
  final List<Notiz> neu;
  final VoidCallback onStand, onZurueck;
  final void Function(({int ort, int art, int saat}) fund) onAufgabe;
  final VoidCallback onLupe;

  @override
  State<Zeugenseite> createState() => _ZeugenseiteState();
}

class _ZeugenseiteState extends State<Zeugenseite> {
  Notiz? _wahrheit;

  /// Was hier schon gesagt war, als man wiederkam.
  late final int _schon = _hier.length;
  List<Notiz> get _hier => [for (final n in j.notizen) if (n.stadt == j.stadt && n.ort == widget.ort) n];

  Jagd get j => widget.jagd;

  void _frage(bool wohin, {bool brot = false}) {
    setState(() {
      final n = j.frage(widget.ort, wohin: wohin, brot: brot);
      Klang.instanz.spiele(n.art == Notizart.niemand ? 'karte_ab' : 'feder', varianten: 3, laut: 0.8);
    });
    widget.onStand();
  }

  void _feder() {
    if (j.ertappt(widget.ort)) return;
    Klang.instanz
      ..spiele('aufhorchen', varianten: 2)
      ..spiele('bunt_glueck', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 500));
    setState(() => _wahrheit = j.ertappe(widget.ort));
    widget.onStand();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, s = v.staedte[j.stadt]!, o = s.orte[widget.ort], breit = MRahmen.doppelseite(context), wo = '${j.stadt} ${widget.ort}';
    final weiblich = j.fall.zufall('$wo zeuge', 2) == 0, z = v.zeuge(o.art, j.fall.zufall('$wo beruf', 1 << 16), weiblich: weiblich);
    final look = aussehen([j.fall.zufall('$wo haar', 4), j.fall.zufall('$wo hut', 9) == 0 ? 3 : 0, j.fall.zufall('$wo brille', 3) == 0 ? 0 : 4], weiblich: weiblich, haut: j.fall.zufall('$wo haut', 6), kleidung: j.fall.zufall('$wo kleid', 1 << 16));
    final antworten = _hier, ertappt = j.ertappt(widget.ort), feder = j.feder(widget.ort);
    final fund = j.fall.fund(j.stadt, v.fundarten.length), liegt = fund != null && fund.ort == widget.ort && j.zeit >= j.fall.weg[j.stelle].an, erledigt = j.getan.contains('${j.stadt} fund');
    final g = breit ? 260.0 : 170.0, brot = j.sachen.contains(Sache.brot);
    final spricht = switch (_wahrheit) {
      final n? => [v.rede('ertappt', j.fall.zufall('$wo feder', 1 << 16)), ...notizstimme(l, v, n)],
      _ when antworten.length > _schon => notizstimme(l, v, antworten.last),
      _ => [if (_schon == 0) z.gruss],
    };
    return Tischseite(
      key: ValueKey('els-zeuge-$wo'),
      marke: '${s.name}, ${Uhr.schreibe(j.zeit)}',
      titel: o.name,
      onZu: widget.onZurueck,
      knoepfe: [
        for (final wohin in [true, false])
          if (!j.gefragt(widget.ort, wohin)) ...[
            MKnopf(
              key: ValueKey(wohin ? 'els-wohin' : 'els-wer'),
              text: '${wohin ? l.els_frage_wohin : l.els_frage_wer}${j.fragen(widget.ort) == 0 ? '' : ' (${l.els_minuten(30)})'}',
              art: wohin || j.gefragt(widget.ort, true) ? MKnopfArt.haupt : MKnopfArt.zweit,
              icon: wohin ? Icons.explore_rounded : Icons.face_rounded,
              onPressed: () => _frage(wohin),
            ),
            if (brot && j.fragen(widget.ort) == 1) MKnopf(key: const ValueKey('els-brot'), text: l.els_brot, art: MKnopfArt.zweit, icon: Icons.lunch_dining_rounded, onPressed: () => _frage(wohin, brot: true)),
          ],
        MKnopf(key: const ValueKey('els-in-die-stadt'), text: l.els_in_die_stadt, art: j.fragen(widget.ort) == 2 ? MKnopfArt.haupt : MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck),
      ],
      child: Durchsage(
        zeilen: [for (final x in spricht) (weiblich ? 'zeugin' : 'zeuge', x)],
        nach: const Duration(milliseconds: 450),
        ruhe: elsternruhe,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: g,
                  height: g * 1.06,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: DecoratedBox(
                            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF48619E), Color(0xFF1D2F63)])),
                            child: Align(alignment: Alignment.bottomCenter, child: AlsBild(child: Portrait(look: look, size: g, stimmung: ertappt ? PortraitStimmung.erschrocken : (antworten.isEmpty ? PortraitStimmung.ruhig : PortraitStimmung.freundlich)))),
                          ),
                        ),
                      ),
                      if (feder && !ertappt)
                        Positioned(
                          left: g * 0.6,
                          top: g * 0.72,
                          // Klein, aber nicht versteckt. Ohne Hinweis auch für Vorleser zu finden.
                          child: Semantics(
                            button: true,
                            label: l.els_feder,
                            excludeSemantics: true,
                            onTap: _feder,
                            child: MTipp(key: const ValueKey('els-feder'), onTap: _feder, child: SizedBox(width: 48, height: 48, child: Center(child: Federbild(hoehe: g * 0.2, drehung: 0.5)))),
                          ),
                        ),
                      Positioned(left: 8, top: 8, child: Icon(ortsicon(o.art), color: Bahn.gold, size: breit ? 34 : 26)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Blatt(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(z.beruf, style: papierschrift(context).copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF8A6A2E))),
                        Text(ertappt ? v.rede('ertappt', j.fall.zufall('$wo feder', 1 << 16)) : z.gruss, style: papierschrift(context)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final n in antworten) Padding(padding: const EdgeInsets.only(bottom: 9), child: Notizzettel(n, vorrat: v, gelogen: ertappt)),
            if (_wahrheit case final n?) Padding(padding: const EdgeInsets.only(bottom: 9), child: Notizzettel(n, vorrat: v)),
            if (liegt) ...[
              const SizedBox(height: 4),
              if (widget.neu.isNotEmpty)
                for (final n in widget.neu) Padding(padding: const EdgeInsets.only(bottom: 9), child: Notizzettel(n, vorrat: v))
              else if (erledigt)
                Text(l.els_fund_fertig, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16))
              else
                Bildzeile.icon(Icons.pageview_rounded, l.els_fund, v.rede('fund ${v.fundarten[fund.art]}', 0), key: const ValueKey('els-fund'), farbe: Bahn.rot, onTap: () => widget.onAufgabe(fund)),
              if (!erledigt && j.sachen.contains(Sache.lupe)) Padding(padding: const EdgeInsets.only(top: 8), child: MKnopf(key: const ValueKey('els-lupe'), text: l.els_lupe, art: MKnopfArt.zweit, icon: Icons.search_rounded, onPressed: widget.onLupe)),
            ],
          ],
        ),
      ),
    );
  }
}
