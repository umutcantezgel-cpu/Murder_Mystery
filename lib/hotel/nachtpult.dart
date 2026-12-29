import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bunterabend/ansagerin.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'empfang.dart';
import 'gespraech.dart';
import 'schluessel.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'stand.dart';

/// Allein am Pult: Herr Leise erzählt, man fragt, er nickt oder schüttelt den Kopf, und am Ende sagt man, wie es war.
class Nachtpult extends StatefulWidget {
  const Nachtpult({super.key, required this.gespraech, required this.stimme, required this.onStand, required this.onGeloest, required this.onZu, required this.knoepfe});
  final Gespraech gespraech;
  final Ansagerin stimme;

  /// Nach jeder Frage, damit ein halbes Gespräch nicht verloren geht.
  final ValueChanged<Map<String, Object?>> onStand;
  final VoidCallback onGeloest, onZu;

  /// Wohin es nach der Auflösung geht.
  final List<Widget> Function(BuildContext) knoepfe;

  @override
  State<Nachtpult> createState() => NachtpultState();
}

class NachtpultState extends State<Nachtpult> {
  Gespraech get g => widget.gespraech;
  Zimmer get _z => g.zimmer;

  int _thema = 0, _zahl = 0;
  Regung? _regung;
  late String _text;
  String? _kopf, _notiz;
  bool _raten = false;
  int? _wahl;
  PortraitStimmung _stimmung = PortraitStimmung.freundlich;
  final _rolle = ScrollController();

  @override
  void initState() {
    super.initState();
    _text = _z.raetsel;
    widget.stimme.sag([_z.raetsel], warte: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _rolle.dispose();
    super.dispose();
  }

  void _sage(String text, {String? kopf, String? notiz, PortraitStimmung stimmung = PortraitStimmung.freundlich}) {
    _text = text;
    _kopf = kopf;
    _notiz = notiz;
    _stimmung = stimmung;
  }

  void erzaehl() {
    widget.stimme.sag([_z.raetsel]);
    setState(() {
      _regung = null;
      _sage(_z.raetsel);
    });
  }

  void frage(int nr) {
    final l = L.of(context), f = _z.fragen[nr], vorher = {...g.funde}, schon = g.gefragt.contains(nr), neu = g.stelle(nr), k = Klang.instanz;
    switch (f.antwort) {
      case Antwort.ja:
        k.spiele('tisch_glocke', varianten: 2, laut: 0.8);
      case Antwort.nein:
        k.spiele('klopfen', varianten: 2, laut: 0.8);
      case Antwort.egal:
        k.spiele('blatt', varianten: 4, laut: 0.7);
    }
    if (neu) {
      k.spiele('stift', laut: 0.7, nach: const Duration(milliseconds: 380));
      Haptics.medium();
    }
    final wort = '${switch (f.antwort) { Antwort.ja => l.hotel_ja, Antwort.nein => l.hotel_nein, Antwort.egal => l.hotel_egal }}.';
    widget.stimme.sag([wort, ?f.dazu], warte: const Duration(milliseconds: 500));
    setState(() {
      _regung = (zahl: ++_zahl, antwort: f.antwort);
      _sage(
        f.dazu ?? '',
        kopf: wort,
        notiz: neu ? l.hotel_notiert(_z.funde[f.fund!]) : null,
        stimmung: neu ? PortraitStimmung.erschrocken : (f.antwort == Antwort.nein ? PortraitStimmung.ruhig : PortraitStimmung.freundlich),
      );
      if (neu) _springe(vorher);
    });
    if (!schon) widget.onStand(g.stand);
  }

  /// Steht zu einem Fund etwas Neues zu fragen und hier nichts mehr, dann dorthin.
  void _springe(Set<int> vorher) {
    bool offen(int t) => [for (final i in _nummern(t)) if (g.sichtbar(i) && !g.gefragt.contains(i)) i].isNotEmpty;
    if (offen(_thema)) return;
    final neues = [for (var t = 0; t < _z.themen.length; t++) t].where((t) => _nummern(t).any((i) => _neu(i) && !vorher.containsAll(_z.fragen[i].nach))).firstOrNull;
    if (neues != null) _thema = neues;
  }

  /// Die Nummern der Fragen zu einem Thema.
  Iterable<int> _nummern(int thema) {
    final von = _z.themen.take(thema).fold(0, (a, t) => a + t.fragen.length);
    return [for (var i = 0; i < _z.themen[thema].fragen.length; i++) von + i];
  }

  bool _neu(int nr) => _z.fragen[nr].nach.isNotEmpty && g.sichtbar(nr) && !g.gefragt.contains(nr);

  void wink() {
    final w = g.wink();
    if (w == null) return;
    Klang.instanz.spiele('blatt', varianten: 4);
    widget.stimme.sag([w]);
    setState(() {
      _regung = null;
      _sage(w, stimmung: PortraitStimmung.misstrauisch);
    });
    widget.onStand(g.stand);
  }

  void rate({bool los = true}) {
    Klang.instanz.spiele('blatt', varianten: 4, laut: 0.7);
    if (los) widget.stimme.sag([L.of(context).hotel_nun], warte: const Duration(milliseconds: 300));
    setState(() {
      _raten = los;
      _wahl = null;
      _regung = null;
      _sage(los ? L.of(context).hotel_nun : _z.raetsel);
    });
  }

  void waehle(int i) {
    Klang.instanz.spiele('rasten', laut: 0.6);
    setState(() => _wahl = i);
  }

  void sage() {
    final i = _wahl;
    if (i == null) return;
    final k = Klang.instanz;
    if (g.rate(i)) {
      k
        ..spiele('eigen_schluessel', varianten: 2)
        ..spiele('erfolg', laut: 0.8, nach: const Duration(milliseconds: 450));
      Haptics.heavy();
      widget.stimme.sag([_z.loesung], warte: const Duration(milliseconds: 1600));
      setState(() {
        _regung = (zahl: ++_zahl, antwort: Antwort.ja);
        _sage('');
      });
      widget.onGeloest();
      return;
    }
    k.spiele('klopfen', varianten: 2);
    final a = _z.falsch[i - 1].antwort;
    widget.stimme.sag([a], warte: const Duration(milliseconds: 500));
    setState(() {
      _wahl = null;
      _regung = (zahl: ++_zahl, antwort: Antwort.nein);
      _sage(a, kopf: '${L.of(context).hotel_nein}.', stimmung: PortraitStimmung.ruhig);
    });
    widget.onStand(g.stand);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: MFarben.von(context).grund,
    body: LayoutBuilder(builder: (context, box) => MRahmen.doppelseite(context) ? _quer(context, box) : _hoch(context, box)),
  );

  Widget _halle() => ListenableBuilder(
    listenable: widget.stimme,
    builder: (context, _) => Empfang(regung: _regung, stimmung: g.geloest ? PortraitStimmung.freundlich : _stimmung, spricht: widget.stimme.redet),
  );

  Widget _hoch(BuildContext context, BoxConstraints box) {
    final oben = MediaQuery.paddingOf(context).top, unten = MediaQuery.paddingOf(context).bottom, h = box.maxHeight, halle = (h - oben - unten - 604).clamp(112.0, 270.0);
    return Column(
      children: [
        SizedBox(height: oben + 4),
        _titel(context, 18, 6),
        SizedBox(height: halle, width: double.infinity, child: _halle()),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: g.geloest
                ? _aufgeloest(context)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(constraints: BoxConstraints(maxHeight: h * 0.27), child: SingleChildScrollView(child: _zettel())),
                      const SizedBox(height: 10),
                      Expanded(child: _raten ? _erklaerungen(context) : _fragen(context, mitBuch: true)),
                    ],
                  ),
          ),
        ),
        _leiste(context, EdgeInsets.fromLTRB(14, 8, 14, 10 + unten)),
      ],
    );
  }

  Widget _quer(BuildContext context, BoxConstraints box) {
    final h = box.maxHeight;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _halle()),
              Container(
                color: const Color(0xFF2A170E),
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 22),
                constraints: BoxConstraints(minHeight: h * 0.24, maxHeight: h * 0.46),
                child: SingleChildScrollView(child: g.geloest ? Gaestebuch(zimmer: _z, funde: {for (var i = 0; i < _z.funde.length; i++) i}) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_zettel(), const SizedBox(height: 14), Gaestebuch(zimmer: _z, funde: g.funde)])),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 10,
          child: Column(
            children: [
              const SizedBox(height: 14),
              _titel(context, 30, 16),
              const SizedBox(height: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: g.geloest ? _aufgeloest(context) : (_raten ? _erklaerungen(context) : _fragen(context, mitBuch: false)),
                ),
              ),
              _leiste(context, const EdgeInsets.fromLTRB(30, 12, 30, 22)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _titel(BuildContext context, double links, double rechts) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Padding(
      padding: EdgeInsets.only(left: links, right: rechts),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(zimmername(l, _z.nummer), maxLines: 1, style: s.text.copyWith(fontSize: breit ? 18 : 15, height: 1.15, color: f.akzentHell)),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(_z.titel, maxLines: 1, style: s.ueberschrift.copyWith(fontSize: breit ? 36 : 23, height: 1.12))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(label: '${g.sterne}/3', child: Sterne(g.sterne, groesse: breit ? 32 : 23)),
          const SizedBox(width: 6),
          ZuKnopf(onZu: widget.onZu),
        ],
      ),
    );
  }

  Widget _zettel() => Sprechzettel(key: const ValueKey('hotel-zettel'), kopf: _kopf, text: _text, notiz: _notiz, spitze: 0.41);

  // --- Fragen ---

  Widget _fragen(BuildContext context, {required bool mitBuch}) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text;
    final buch = _thema == _z.themen.length, thema = math.min(_thema, _z.themen.length - 1);
    final nummern = _nummern(thema), da = nummern.where(g.sichtbar).toList(), fehlt = nummern.length - da.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, t) in _z.themen.indexed) Expanded(child: _reiter(context, i, t.name, neu: _nummern(i).any(_neu))),
            if (mitBuch) _reiter(context, _z.themen.length, l.hotel_buch, zeichen: '${g.funde.length}/${_z.funde.length}'),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            controller: _rolle,
            padding: const EdgeInsets.only(bottom: 8),
            children: buch && mitBuch
                ? [Gaestebuch(zimmer: _z, funde: g.funde)]
                : [
                    for (final i in da) Padding(padding: const EdgeInsets.only(bottom: 7), child: Fragekarte(key: ValueKey('hotel-frage-$i'), frage: _z.fragen[i], gestellt: g.gefragt.contains(i), neu: _neu(i), onTap: () => frage(i))),
                    if (fehlt > 0)
                      Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linie)),
                        child: Row(
                          children: [
                            Icon(Icons.lock_rounded, size: 18, color: f.papier.withValues(alpha: 0.5)),
                            const SizedBox(width: 10),
                            Expanded(child: Text(l.hotel_fehlt, style: text.copyWith(fontSize: breit ? 18 : 16, height: 1.2, color: f.papier.withValues(alpha: 0.65)))),
                          ],
                        ),
                      ),
                  ],
          ),
        ),
      ],
    );
  }

  Widget _reiter(BuildContext context, int i, String name, {bool neu = false, String? zeichen}) {
    final f = MFarben.von(context), an = _thema == i, breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 15.5, height: 1.1, fontWeight: FontWeight.w700, color: an ? f.akzentAuf : f.papier);
    void hin() {
      if (an) return;
      Klang.instanz.spiele('blatt', varianten: 4, laut: 0.4);
      setState(() => _thema = i);
      if (_rolle.hasClients) _rolle.jumpTo(0);
    }

    return Semantics(
      button: true,
      selected: an,
      label: '$name${neu ? ' (${L.of(context).hotel_neu})' : ''}${zeichen == null ? '' : ' $zeichen'}',
      excludeSemantics: true,
      onTap: hin,
      child: MTipp(
        key: ValueKey('hotel-thema-$i'),
        onTap: hin,
        child: Container(
          height: breit ? 56 : 48,
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: an ? f.akzent : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: neu && !an ? f.akzent : f.linieStark, width: neu && !an ? 2 : 1.2)),
          child: zeichen == null
              ? Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: text)
              : Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.menu_book_rounded, size: 21, color: text.color), const SizedBox(width: 5), Text(zeichen, style: text)]),
        ),
      ),
    );
  }

  // --- Erklärungen ---

  Widget _erklaerungen(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 17, height: 1.25);
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final i in g.erklaerungen)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              enabled: !g.verworfen.contains(i),
              selected: _wahl == i,
              label: g.erklaerung(i),
              excludeSemantics: true,
              onTap: g.verworfen.contains(i) ? null : () => waehle(i),
              child: MTipp(
                key: ValueKey('hotel-erklaerung-$i'),
                onTap: g.verworfen.contains(i) ? null : () => waehle(i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 58),
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: _wahl == i ? f.akzent : (g.verworfen.contains(i) ? f.flaeche.withValues(alpha: 0.4) : f.flaecheHoch),
                    borderRadius: BorderRadius.circular(MMass.r6),
                    border: Border.all(color: _wahl == i ? f.akzentHell : f.linieStark, width: _wahl == i ? 2 : 1.2),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    g.erklaerung(i),
                    style: _wahl == i
                        ? text.copyWith(color: f.akzentAuf, fontWeight: FontWeight.w700)
                        : (g.verworfen.contains(i) ? text.copyWith(color: f.papier.withValues(alpha: 0.5), decoration: TextDecoration.lineThrough, decorationColor: f.signal, decorationThickness: 2) : text),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _leiste(BuildContext context, EdgeInsets rand) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), f = MFarben.von(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 17 : 14.5, height: 1.15, color: f.akzentHell);
    if (g.geloest) return Padding(padding: rand, child: Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.center, children: widget.knoepfe(context)));
    return Padding(
      padding: rand,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_raten) ...[
            Text(switch (g.nochFrei) { 0 => g.gefragt.length > g.frei ? (g.gefragt.length == 1 ? l.hotel_gefragt_1 : l.hotel_gefragt(g.gefragt.length)) : l.hotel_frei_0, 1 => l.hotel_frei_1, final n => l.hotel_frei(n) }, maxLines: 1, style: text),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              if (_raten) ...[
                Expanded(child: MKnopf(key: const ValueKey('hotel-fragen'), text: l.hotel_noch_fragen, art: MKnopfArt.zweit, breit: true, onPressed: () => rate(los: false))),
                const SizedBox(width: 10),
                Expanded(child: MKnopf(key: const ValueKey('hotel-sagen'), text: l.hotel_sagen, breit: true, onPressed: _wahl == null ? null : sage)),
              ] else ...[
                _klein(context, 'hotel-nochmal', Icons.replay_rounded, l.hotel_nochmal, erzaehl),
                const SizedBox(width: 8),
                _klein(context, 'hotel-wink', Icons.lightbulb_outline_rounded, g.winke < _z.winke.length ? l.hotel_wink : l.hotel_winke_aus, g.winke < _z.winke.length ? wink : null, stern: true),
                const SizedBox(width: 10),
                Expanded(child: MKnopf(key: const ValueKey('hotel-weiss'), text: l.hotel_ich_weiss, breit: true, onPressed: rate)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _klein(BuildContext context, String schluessel, IconData zeichen, String name, VoidCallback? tut, {bool stern = false}) {
    final f = MFarben.von(context), farbe = tut == null ? f.papier.withValues(alpha: 0.35) : f.akzentHell;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: tut != null,
        label: name,
        excludeSemantics: true,
        onTap: tut,
        child: MTipp(
          key: ValueKey(schluessel),
          onTap: tut,
          child: Container(
            height: 50,
            constraints: const BoxConstraints(minWidth: 52),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(zeichen, size: 26, color: farbe), if (stern) Icon(Icons.star_rounded, size: 15, color: farbe)]),
          ),
        ),
      ),
    );
  }

  Widget _aufgeloest(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.only(top: 12, bottom: 12),
    child: Aufloesung(zimmer: _z, sterne: g.sterne, fragen: g.gefragt.length),
  );
}

/// Wie es wirklich war, mit dem Schlüssel, der jetzt golden ist.
class Aufloesung extends StatelessWidget {
  const Aufloesung({super.key, required this.zimmer, required this.sterne, this.fragen});
  final Zimmer zimmer;
  final int sterne;
  final int? fragen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(width: breit ? 74 : 54, height: breit ? 110 : 80, child: CustomPaint(painter: Schluesselbild(sterne > 0 ? Schluesselart.gold : Schluesselart.silber, fahne: zimmer.nummer))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.hotel_so_wars, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 26, height: 1.1)),
                  if (sterne > 0) Semantics(label: '$sterne/3', child: Sterne(sterne, groesse: breit ? 40 : 30)),
                  if (fragen case final n?) Text(n == 1 ? l.hotel_gefragt_1 : l.hotel_gefragt(n), style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.2)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Sprechzettel(text: zimmer.loesung, gross: true),
        if (zimmer.nummer == Hotelstand.letzter) ...[const SizedBox(height: 16), const Uebergabe()],
      ],
    );
  }
}

/// Zweimal am Tag um sechs: Die beiden am Brett, dazwischen der eine Schlüssel.
class Uebergabe extends StatelessWidget {
  const Uebergabe({super.key});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.9,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LayoutBuilder(
        builder: (context, box) {
          final b = box.maxWidth, h = box.maxHeight, g = h * 0.98;
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: const _Morgenhalle())),
              Positioned(left: b * 0.24 - g / 2, top: h * 0.1, child: LebendesPortrait(look: herrLeise, size: g, stimmung: PortraitStimmung.freundlich)),
              Positioned(right: b * 0.24 - g / 2, top: h * 0.08, child: LebendesPortrait(look: dieKoechin, size: g, stimmung: PortraitStimmung.freundlich)),
              Positioned(left: b / 2 - h * 0.16, top: h * 0.4, width: h * 0.32, height: h * 0.44, child: const CustomPaint(painter: Schluesselbild(Schluesselart.gold, fahne: 0))),
            ],
          );
        },
      ),
    ),
  );
}

class _Morgenhalle extends CustomPainter {
  const _Morgenhalle();

  @override
  void paint(Canvas c, Size s) {
    final e = s.height / 120;
    c
      ..save()
      ..scale(e);
    final r = Rect.fromLTWH(0, 0, s.width / e, 120);
    maleHallenwand(c, r, tafel: 200);
    maleSchluesselwand(c, Rect.fromCenter(center: Offset(r.width / 2, 34), width: r.width * 0.5, height: 60));
    c
      ..drawRect(r, Paint()..shader = RadialGradient(radius: 0.9, colors: const [Color(0x66FFD48A), Color(0x00FFD48A), Color(0x66060A10)]).createShader(r))
      ..restore();
  }

  @override
  bool shouldRepaint(_Morgenhalle alt) => false;
}
