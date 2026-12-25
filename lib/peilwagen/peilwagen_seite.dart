import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'funk.dart';
import 'leute.dart';
import 'lose.dart';
import 'nacht.dart';
import 'nacht_seite.dart';
import 'stadt.dart';
import 'stadt_bild.dart';

/// Der Peilwagen (Route `/peilwagen`): sechzehn Nächte, die Nacht des Tages und lose Nächte.
class PeilwagenSeite extends StatefulWidget {
  const PeilwagenSeite({super.key, this.los = false, this.heute = false, this.fund, this.von, required this.zurueck});

  /// Gleich in die nächste Nacht.
  final bool los;

  /// Gleich in die Nacht des Tages.
  final bool heute;

  /// Eine lose Nacht, die jemand geschickt hat (`4711.2`), und wer es war.
  final String? fund, von;
  final String zurueck;

  static String kennung(int nr) => 'nacht.${Peilbuch.datei(nr)}';

  @override
  State<PeilwagenSeite> createState() => _PeilwagenSeiteState();
}

class _PeilwagenSeiteState extends State<PeilwagenSeite> with Inhaltholer<PeilwagenSeite> {
  Peilbuch? _buch;
  Kapitelstimme _stimme = Kapitelstimme.stumm('peilwagen');
  Nacht? _nacht;
  LoseNacht? _lose;

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  @override
  void dispose() {
    _stimme.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    final (b, s, _) = await (Peilbuch.laden(), Kapitelstimme.laden('peilwagen'), Funkzeiten.laden()).wait;
    if (!mounted) return s.dispose();
    setState(() {
      _buch = b;
      _stimme = s;
      if (widget.los) _nacht = _naechste(context.read<MetaStore>().peilungen) ?? b.naechte.first;
      if (widget.heute) _lose = LoseNacht.desTages(b, Nachtkalender.heute, Nachtkalender.kennung(Nachtkalender.heute));
      if (LoseNacht.ausFund(widget.fund) case (final saat, final schwer)?) _lose = LoseNacht.lose(b, saat, schwer);
    });
  }

  Nacht? _naechste(Map<String, int> da) => _buch!.naechte.where((n) => !da.containsKey(PeilwagenSeite.kennung(n.nr))).firstOrNull;

  void _heim() => setState(() => _nacht = _lose = null);

  void _oeffne(Nacht n) {
    Klang.instanz.einmal('szene_motor', laut: 0.4);
    setState(() {
      _nacht = n;
      _lose = null;
    });
  }

  void _oeffneLose(int schwer) => setState(() => _lose = LoseNacht.lose(_buch!, 1 + math.Random().nextInt(LoseNacht.funde), schwer));
  void _oeffneTag() => setState(() => _lose = LoseNacht.desTages(_buch!, Nachtkalender.heute, Nachtkalender.kennung(Nachtkalender.heute)));

  String? get _von {
    final n = widget.von?.trim() ?? '';
    return n.isEmpty || _lose?.fund != widget.fund ? null : n.characters.take(24).toString();
  }

  void _schicke(BuildContext knopf, int minuten, int sterne) {
    final x = _lose!, l = L.of(knopf), name = (context.read<MetaStore>().name ?? '').trim(), punkte = '★' * math.min(3, sterne) + '☆' * (3 - math.min(3, sterne));
    final text = x.tag == null ? l.peil_schicken_text(minuten, punkte) : l.peil_schicken_tag(minuten, punkte);
    final ort = x.tag == null ? '/peilwagen?fund=${x.fund}${name.isEmpty ? '' : '&von=${Uri.encodeQueryComponent(name)}'}' : '/peilwagen?tag=heute';
    unawaited(gibWeiter(knopf, '$text\n${spielAdresse(ort)}'));
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => _nacht == null && _lose == null ? context.go(widget.zurueck) : _heim(),
    child: AkteThema(akte: 'peilwagen', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final b = _buch, l = L.of(context);
    if (b == null) return wartebild(() => context.go(widget.zurueck));
    if (_nacht case final n?) {
      return NachtSeite(
        key: ValueKey('nacht ${n.nr}'),
        buch: b,
        nacht: n,
        stimme: _stimme,
        kennung: PeilwagenSeite.kennung(n.nr),
        onWeiter: n.nr < b.naechte.length ? () => _oeffne(b.naechte[n.nr]) : null,
        onZu: _heim,
      );
    }
    if (_lose case final x?) {
      return NachtSeite(
        key: ValueKey('lose ${x.fund}'),
        buch: b,
        nacht: x.nacht,
        stimme: _stimme,
        titel: x.tag != null ? l.peil_tag : (_von == null ? l.peil_lose_nr(x.saat) : l.peil_lose_von(_von!)),
        kennung: x.tag,
        onFertig: x.tag == null ? context.read<MetaStore>().zaehleLosePeilung : null,
        onSchicken: _schicke,
        onWeiter: x.tag == null ? () => _oeffneLose(x.schwer) : null,
        weiter: l.peil_noch_eine,
        onZu: _heim,
      );
    }
    return _uebersicht(context, b);
  }

  /// Wen man schon gefunden hat, mit dem Haus.
  List<(Nacht, Sender)> _gefunden(Peilbuch b, Map<String, int> da) => [
    for (final n in b.naechte)
      if (n.tuer && da.containsKey(PeilwagenSeite.kennung(n.nr)))
        for (final s in n.gesucht) (n, s),
  ];

  String _wer(Nacht n, Sender s) => s.id == 'kueche' ? 'poldi' : s.id;

  void _hoerNach(Nacht n, Sender s) {
    final wer = _wer(n, s);
    unawaited(showDialog<void>(context: context, builder: (_) => AkteThema(akte: 'peilwagen', child: _Nachhoeren(buch: _buch!, nacht: n, sender: s, wer: wer))));
  }

  Widget _uebersicht(BuildContext context, Peilbuch b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), meta = context.watch<MetaStore>();
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), da = meta.peilungen, naechste = _naechste(da);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.peil_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        Text(l.peil_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
        const SizedBox(height: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.peil_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 14),
        MKnopf(key: const ValueKey('peil-beginnen'), text: naechste == null || naechste.nr == 1 ? l.peil_beginnen : l.peil_weiterfahren(naechste.nr), icon: Icons.play_arrow_rounded, onPressed: () => _oeffne(naechste ?? b.naechte.first)),
        const SizedBox(height: 6),
        Text(l.peil_kopfhoerer, style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
      ],
    );
    final leute = _gefunden(b, da);
    final karte = _Wohnkarte(stadt: b.stadt, leute: leute, wer: _wer, onTap: _hoerNach, breit: breit);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          key: const PageStorageKey('peilwagen'),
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
                        if (breit) ExcludeSemantics(child: Image.asset('assets/plakate/peilwagen.webp', height: 270, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                        ZuKnopf(onZu: () => context.go(widget.zurueck)),
                      ],
                    ),
                    SizedBox(height: breit ? 26 : 18),
                    _zusatz(context, breit, meta),
                    SizedBox(height: breit ? 28 : 18),
                    karte,
                    SizedBox(height: breit ? 28 : 18),
                    LayoutBuilder(
                      builder: (context, box) {
                        final spalten = box.maxWidth >= 1200 ? 3 : (box.maxWidth >= 760 ? 2 : 1), w = (box.maxWidth - (spalten - 1) * 20) / spalten;
                        return Wrap(
                          spacing: 20,
                          runSpacing: breit ? 20 : 12,
                          children: [
                            for (final n in b.naechte)
                              SizedBox(
                                width: w,
                                child: _Nachtkarte(
                                  nacht: n,
                                  sterne: da[PeilwagenSeite.kennung(n.nr)],
                                  urteil: meta.peilurteile[PeilwagenSeite.kennung(n.nr)],
                                  offen: n.nr == 1 || da.containsKey(PeilwagenSeite.kennung(n.nr - 1)) || da.containsKey(PeilwagenSeite.kennung(n.nr)),
                                  dran: naechste == n,
                                  breit: breit,
                                  onTap: () => _oeffne(n),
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

  /// Die Nacht des Tages und die losen Nächte.
  Widget _zusatz(BuildContext context, bool breit, MetaStore meta) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), da = meta.peilungen;
    final heute = da[Nachtkalender.kennung(Nachtkalender.heute)], serie = Nachtkalender.serie(da), lose = meta.losePeilungen;
    Widget karte(String titel, String text, List<Widget> unten, {Widget? neben}) => MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 18 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Expanded(child: Semantics(header: true, child: Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)))), ?neben]),
            const SizedBox(height: 3),
            Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.28)),
            const SizedBox(height: 11),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: unten),
          ],
        ),
      ),
    );
    Widget stand(String wort) => Text(wort, style: s.marke.copyWith(fontSize: breit ? 17 : 15, color: f.akzentHell));
    final tag = karte(
      l.peil_tag,
      heute == null ? l.peil_tag_text : l.peil_tag_fertig,
      [
        MKnopf(key: const ValueKey('peil-tag'), text: l.peil_beginnen, icon: Icons.today_rounded, art: heute == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: _oeffneTag),
        if (serie > 0) stand(l.ohr_serie(serie)),
      ],
      neben: heute == null ? null : Sterne(math.min(3, heute), groesse: 24),
    );
    final los = karte(l.peil_lose, l.peil_lose_text, [
      for (final (i, wort) in [l.ohr_leicht, l.ohr_mittel, l.ohr_schwer].indexed) MKnopf(key: ValueKey('peil-lose-$i'), text: wort, art: MKnopfArt.zweit, onPressed: () => _oeffneLose(i + 1)),
      if (lose > 0) stand(l.peil_lose_stand(lose)),
    ]);
    final fuechse = da.keys.where((k) => k.startsWith('jagd.')).length;
    // Die Fuchsjagd ist ein ganzes Spiel für sich, darum mit eigenem Plakat.
    final jagd = MTafelGrund(
      child: InkWell(
        key: const ValueKey('zur-fuchsjagd'),
        borderRadius: BorderRadius.circular(MMass.r14),
        onTap: () => context.go(Routes.fuchsjagd),
        child: Padding(
          padding: EdgeInsets.fromLTRB(breit ? 10 : 4, breit ? 8 : 4, breit ? 24 : 12, breit ? 8 : 4),
          child: Row(
            children: [
              ExcludeSemantics(child: Image.asset('assets/plakate/fuchsjagd.webp', height: breit ? 190 : 96, errorBuilder: (_, _, _) => const SizedBox(width: 20))),
              SizedBox(width: breit ? 24 : 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.jagd_titel, style: s.ueberschrift.copyWith(fontSize: breit ? 40 : 23, height: 1.08)),
                    const SizedBox(height: 3),
                    Text(l.jagd_unter, style: s.text.copyWith(fontSize: breit ? 21 : 15.5, height: 1.25)),
                    if (fuechse > 0) Padding(padding: const EdgeInsets.only(top: 6), child: stand(l.jagd_stand(fuechse))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: breit ? 44 : 28, color: f.akzentHell),
            ],
          ),
        ),
      ),
    );
    return breit
        ? Column(
            children: [
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: tag), const SizedBox(width: 28), Expanded(child: los)])),
              const SizedBox(height: 28),
              jagd,
            ],
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [tag, const SizedBox(height: 12), los, const SizedBox(height: 12), jagd]);
  }
}

/// Der Stadtplan über dem Schreibtisch: Wen man gefunden hat, der hängt dort als Bild.
class _Wohnkarte extends StatelessWidget {
  const _Wohnkarte({required this.stadt, required this.leute, required this.wer, required this.onTap, required this.breit});
  final Stadt stadt;
  final List<(Nacht, Sender)> leute;
  final String Function(Nacht, Sender) wer;
  final void Function(Nacht, Sender) onTap;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 18 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.peil_wohnen, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1))),
            const SizedBox(height: 3),
            Text(leute.isEmpty ? l.peil_wohnen_leer : l.peil_wohnen_text, style: s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.28)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(MMass.r14),
              child: AspectRatio(
                aspectRatio: breit ? 2.1 : 1.5,
                child: LayoutBuilder(
                  builder: (context, box) {
                    // Am PC zeigt der Plan einen breiten Ausschnitt.
                    final u = box.maxWidth / Stadt.breite, hoch = Stadt.hoehe * u, ueber = (hoch - box.maxHeight) * 0.45, d = (breit ? 6.4 : 9.4) * u;
                    return Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: -ueber,
                          height: hoch,
                          child: ExcludeSemantics(
                            child: AlsBild(
                              child: RepaintBoundary(
                                child: CustomPaint(painter: StadtMaler(stadt, namen: breit, schrift: s.marke.copyWith(fontSize: (1.5 * u).clamp(9.0, 17.0), height: 1, color: const Color(0xFFD9CDB2)), richtung: Directionality.of(context))),
                              ),
                            ),
                          ),
                        ),
                        for (final (n, x) in leute)
                          if (stadt.haeuser[x.spur.last.haus]!.ort * u case final o)
                            Positioned(
                              left: (o.dx - d / 2).clamp(2.0, box.maxWidth - d - 2),
                              top: (o.dy - ueber - d / 2).clamp(2.0, box.maxHeight - d - 2),
                              child: Semantics(
                                button: true,
                                label: l.peil_nachhoeren(n.name.text),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    key: ValueKey('nachhoeren-${x.id}'),
                                    customBorder: const CircleBorder(),
                                    onTap: () => onTap(n, x),
                                    child: Container(
                                      width: d,
                                      height: d,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF223038), border: Border.all(color: f.akzentHell, width: breit ? 3 : 2)),
                                      child: Portrait(look: aussehen(wer(n, x)), size: d, circle: true),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Nachtkarte extends StatelessWidget {
  const _Nachtkarte({required this.nacht, required this.sterne, required this.urteil, required this.offen, required this.dran, required this.breit, required this.onTap});
  final Nacht nacht;
  final int? sterne;
  final String? urteil;
  final bool offen, dran, breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final stempel = switch (urteil) { 'anzeige' => l.peil_anzeige, 'warnung' => l.peil_warnung, 'genehmigt' => l.peil_genehmigt, _ => null };
    return MTafelGrund(
      rand: dran ? f.akzent.withValues(alpha: 0.7) : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('peilnacht-${nacht.nr}'),
          onTap: offen ? onTap : null,
          child: Padding(
            padding: EdgeInsets.all(breit ? 16 : 12),
            child: Row(
              children: [
                SizedBox(
                  width: breit ? 58 : 46,
                  child: offen
                      ? Text('${nacht.nr}', textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: breit ? 44 : 34, height: 1, color: dran ? f.akzentHell : f.papier))
                      : Icon(Icons.lock_outline_rounded, color: f.papierLeise, size: breit ? 32 : 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nacht.datum.text, style: s.marke.copyWith(fontSize: breit ? 15.5 : 14, color: f.papierLeise)),
                      Text(offen ? nacht.name.text : l.peil_zu(nacht.nr - 1), style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 21, height: 1.12, color: offen ? null : f.papierLeise)),
                      if (offen) Text(nacht.unter.text, style: s.text.copyWith(fontSize: breit ? 17 : 15.5, height: 1.25)),
                      if (sterne case final n?)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Row(
                            children: [
                              Semantics(label: l.peil_sterne(math.min(3, n)), child: Sterne(math.min(3, n), groesse: 22)),
                              if (n == 4) Padding(padding: const EdgeInsets.only(left: 6), child: Icon(Icons.headphones_rounded, size: 20, color: f.akzentHell)),
                              if (stempel != null) ...[const SizedBox(width: 12), Flexible(child: Text(stempel, style: s.marke.copyWith(fontSize: 14.5, color: f.akzentHell)))],
                            ],
                          ),
                        ),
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

/// Einen gefundenen Sender in Ruhe hören: der ganze Text, die laufende Zeile hell.
class _Nachhoeren extends StatefulWidget {
  const _Nachhoeren({required this.buch, required this.nacht, required this.sender, required this.wer});
  final Peilbuch buch;
  final Nacht nacht;
  final Sender sender;
  final String wer;

  @override
  State<_Nachhoeren> createState() => _NachhoerenState();
}

class _NachhoerenState extends State<_Nachhoeren> {
  late final Funk _funk = Funk(widget.nacht)..beginne();
  late final Timer _takt = Timer.periodic(const Duration(milliseconds: 250), (_) {
    final z = _funk.stelle(widget.sender).$1;
    if (z != _zeile && mounted) setState(() => _zeile = z);
  });
  int _zeile = 0;

  @override
  void initState() {
    super.initState();
    _takt.isActive;
    Klang.instanz.musikWeichen(0, const Duration(milliseconds: 500));
    Klang.instanz.dauertoene({
      for (final s in widget.nacht.sender)
        if (_funk.zeiten[s.id]!.hoerbar) Funkzeiten.klang(s): (laut: s == widget.sender ? 1 : 0.35, tonhoehe: 1),
      'quelle_rauschen': (laut: 0.06, tonhoehe: 1),
    });
  }

  @override
  void dispose() {
    _takt.cancel();
    _funk.still();
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 900));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), stimme = widget.buch.stimmen[widget.wer];
    return Dialog(
      backgroundColor: f.flaeche,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: EdgeInsets.all(breit ? 26 : 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Portrait(look: aussehen(widget.wer), size: breit ? 110 : 78, circle: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.nacht.name.text, style: s.marke.copyWith(fontSize: breit ? 17 : 14.5, color: f.akzentHell)),
                        Semantics(header: true, child: Text(stimme?.name.text ?? '', style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 24, height: 1.08))),
                        Text(stimme?.was.text ?? '', style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, z) in widget.sender.zeilen.indexed)
                        if (z.text.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              z.text.text,
                              style: (z.wer == null ? s.kursiv : s.text).copyWith(fontSize: breit ? 20 : 17, height: 1.3, color: i == _zeile ? f.akzentHell : f.papier),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              MKnopf(text: l.common_close, onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}
