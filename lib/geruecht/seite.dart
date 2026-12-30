import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Bedenkzeit, Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/weiterreichen.dart';
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte, tischsterne;
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../grosse_buehne/handblick.dart';
import '../kabinett/siegerehrung.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stammrunde/melden.dart';
import '../stammrunde/stand.dart' show Glanz;
import '../stil/stil.dart';
import 'gross.dart';
import 'kritzelei.dart';
import 'teile.dart';
import 'tisch.dart';
import 'titelseite.dart';
import 'vorrat.dart';

/// „Das Gerücht“ mit einem Gerät für jeden (Route `/geruecht/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class GeruechtrundeSeite extends StatefulWidget {
  const GeruechtrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Geruechtvorrat? vorrat;

  @override
  State<GeruechtrundeSeite> createState() => _GeruechtrundeSeiteState();
}

class _GeruechtrundeSeiteState extends State<GeruechtrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.geruecht;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'geruecht', child: GeruechtrundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.geruechtTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class GeruechtrundeTisch extends StatefulWidget {
  const GeruechtrundeTisch({super.key, required this.runde, this.vorrat, this.neben, this.start, this.onRaus});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Geruechtvorrat? vorrat;

  /// Runden und Sekunden, mit denen es an einem gemeinsamen Gerät sofort losgeht.
  final (int, int)? start;

  /// Wohin es hinausgeht, wenn nicht zur Runde.
  final VoidCallback? onRaus;

  @override
  State<GeruechtrundeTisch> createState() => GeruechtrundeTischState();
}

class GeruechtrundeTischState extends State<GeruechtrundeTisch> with Inhaltholer<GeruechtrundeTisch>, AmTisch<GeruechtrundeTisch, Geruechttisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.geruecht;
  @override
  Geruechttisch neuerTisch() => Geruechttisch(_v!.fassung);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'schoen', text: l.geruecht_ruf_schoen),
    (id: 'pferd', text: l.geruecht_ruf_pferd),
    (id: 'hilfe', text: l.geruecht_ruf_hilfe),
    (id: 'nein', text: l.geruecht_ruf_nein),
    (id: 'klar', text: l.geruecht_ruf_klar),
    (id: 'was', text: l.alibi_ruf_was),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  /// Beim Zeichnen und Raten läuft eine Uhr; vorher drängt niemand.
  @override
  Duration get geduldsfaden => switch (tisch.phase) {
    Geruechtphase.zeichnen => Duration(seconds: tisch.sekunden + 8),
    Geruechtphase.raten => const Duration(seconds: ratezeit + 8),
    _ => super.geduldsfaden,
  };

  static const ratezeit = 60, zeiten = [40, 60, 90];

  Geruechtvorrat? _v;
  bool _stelltAuf = false;
  int _runden = 1, _sekunden = 60;

  /// Was auf dem eigenen Blatt steht, bevor es weitergeht.
  Kritzelei _blatt = Kritzelei([]);
  int _farbe = 0, _dick = 1;

  /// Was auf den Walzen eingestellt ist, und welche gerade offen ist.
  List<int?> _wahl = [null, null, null];
  int _walze = 0;
  Bildstelle? _stimme;

  /// Der Schritt, für den jemand das gemeinsame Gerät schon übernommen hat.
  int? _uebernommen;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _setz();
    } else {
      hole(() async {
        final v = await Geruechtvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        _setz();
      });
    }
  }

  void _setz() {
    setzDich();
    if (neben == null) {
      if (folge case final Reihumfolge f) f.fuerAlle = (was) => was.first == 'fertig';
      if (widget.start case (final int r, final int s) when !tisch.laeuft) {
        _runden = r;
        _sekunden = s;
        los();
      }
    }
  }

  @override
  void raus() => widget.onRaus == null ? super.raus() : widget.onRaus!();

  @override
  Object? stelle() => (tisch.phase, tisch.runde, tisch.offen, tisch.liest);

  @override
  void geaendert(Object? vorher) {
    if (vorher == stelle()) return;
    final klang = Klang.instanz, t = tisch;
    switch (t.phase) {
      case Geruechtphase.zeichnen:
        _stelltAuf = false;
        klang.spiele('zettel_weiter', varianten: 3, laut: 0.7);
      case Geruechtphase.raten:
        klang.spiele('zettel_weiter', varianten: 3, laut: 0.7);
      case Geruechtphase.lesen:
        final z = t.zettel[t.liest], st = z.stationen;
        if (t.offen == 0) return klang.spiele('blatt', laut: 0.7);
        final e = z.eintraege[st[t.offen - 1]];
        if (e.satz != null) klang.spiele(e.treffer == 3 ? 'geruecht_heil' : (e.treffer == 0 ? 'geruecht_verdreht' : 'geruecht_halb'), laut: 0.6, nach: const Duration(milliseconds: 350));
      case Geruechtphase.wahl:
        klang.spiele('glocke', laut: 0.5);
      case Geruechtphase.zeitung:
        klang.einmal('druckmaschine', laut: 0.7);
        if (_titelblatt case final b?) unawaited(Titelmappe.hefteAb(b));
      case Geruechtphase.ende:
        klang.spiele('erfolg', laut: 0.8);
        if (neben == null) meta.geruecht.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
        final rang = t.rangfolge, zusammen = t.einGeraet || t.leute.length == 2;
        insBuch(
          [for (final m in rang) (m.id, m.name)],
          sieger: zusammen ? const [] : spitze(rang, (m) => m.punkte).take(1),
          geschafft: zusammen ? tischsterne(t.heil, math.max(1, t.haette)) > 0 : null,
          glanz: {Glanz.feder: spitze(rang, (m) => m.gezeichnet), Glanz.auge: spitze(rang, (m) => m.geraten)},
        );
    }
  }

  @override
  void neuerSchritt() {
    _blatt = Kritzelei([]);
    _farbe = 0;
    _dick = 1;
    _wahl = [null, null, null];
    _walze = 0;
    _stimme = null;
  }

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _runden, _sekunden, runde.einGeraet ? 1 : 0, _v!.fassung]);

  void _gibBild() {
    final z = tisch.aufgabe(meineId);
    if (tisch.phase == Geruechtphase.zeichnen && z != null) zieh('bild', z, _blatt.alsJson());
  }

  /// Ist die Zeit um, bevor alles eingestellt ist, rät das Spiel den Rest.
  void _gibSatz() {
    final z = tisch.aufgabe(meineId);
    if (tisch.phase != Geruechtphase.raten || z == null) return;
    final a = _auswahl(z), w = math.Random();
    ziehFrei(['satz', tisch.schritt, z, for (var i = 0; i < 3; i++) _wahl[i] ?? a[i][w.nextInt(a[i].length)]]);
  }

  List<List<int>> _auswahl(int z) => _v!.auswahl(tisch.zettel[z].satzVor(tisch.station), tisch.saat + 7919 * (tisch.runde + 1) + 101 * z + tisch.station);

  Titelblatt? get _titelblatt => tisch.seiten.isEmpty ? null : _titel(tisch.seiten.last);
  Titelblatt _titel(({Zettelweg zettel, int station, int saat}) s) {
    final e = s.zettel.eintraege[s.station], wahr = _v!.satz(s.zettel.anfang), letzter = s.zettel.eintraege.lastWhere((e) => e.satz != null, orElse: () => e);
    return Titelblatt(
      schlagzeile: _v!.satz(s.zettel.schluss),
      wahrheit: '${wahr[0].toLowerCase()}${wahr.substring(1)}',
      unter: _v!.unter(s.saat, tisch.leute[letzter.wer].name),
      maler: tisch.leute[e.wer].name,
      bild: e.bild!,
    );
  }

  String _namen(Iterable<int> plaetze) => [for (final i in plaetze) tisch.leute[i].name].join(', ');
  // Für die große Bühne (`gross.dart`).
  Geruechtvorrat get vorrat => _v!;
  Titelblatt? get titelblatt => _titelblatt;
  Widget kopf(int i, double groesse) => Kopf(_platz(tisch.leute[i]), stiftVon(tisch.leute[i].id), groesse: groesse, name: false);

  /// Alles steht auf der Bühne. Hier bleibt das eigene Gesicht und, was dazukam.
  Widget _blick({int? dazu}) => switch (tisch.platz(meineId)) {
    final i? => Handblick(ich: _platz(tisch.leute[i]), farbe: stiftVon(meineId), dazu: dazu, punkte: neben == null && tisch.leute.length > 2 ? tisch.leute[i].punkte : null),
    null => const SizedBox.shrink(),
  };

  Platz _platz(Schwaetzer m) => (look: lookVon(m.id), name: m.name);

  // --- Seiten ----------------------------------------------------------------------

  /// Wem das gemeinsame Gerät erst noch in die Hand gegeben werden muss. Steckt das Spiel im bunten Abend, macht der das.
  int? get _verdeckt => runde.einGeraet && neben == null && (tisch.phase == Geruechtphase.zeichnen || tisch.phase == Geruechtphase.raten) && _uebernommen != tisch.schritt ? tisch.fehlen.firstOrNull : null;

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Geruechtsaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.geruecht_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.geruecht_ruht_text, zeichen: Icons.event_seat_rounded);
    if (_verdeckt case final i?) return _weiterreichen(context, i);
    return switch (t.phase) {
      Geruechtphase.zeichnen => t.aufgabe(meineId) == null ? _wartet(context) : _zeichnen(context),
      Geruechtphase.raten => t.aufgabe(meineId) == null ? _wartet(context) : _raten(context),
      Geruechtphase.lesen => _lesen(context),
      Geruechtphase.wahl => _waehlen(context),
      Geruechtphase.zeitung => _zeitung(context),
      Geruechtphase.ende => _ende(context),
    };
  }

  /// Ein kurzes Handy: Hier zählt jede Zeile.
  bool _eng(BuildContext context) => !MRahmen.doppelseite(context) && MediaQuery.sizeOf(context).height < 740;

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) {
    // Zum Zeichnen und Raten gehört am Handy der ganze Platz dem Blatt.
    final leiste = rollt || MRahmen.doppelseite(context), eng = !leiste && _eng(context);
    final l = L.of(context), t = tisch, fehlen = t.fehlen, ich = t.platz(meineId), hakt = t.phase == Geruechtphase.zeichnen || t.phase == Geruechtphase.raten || t.phase == Geruechtphase.wahl || t.phase == Geruechtphase.zeitung;
    return Tischseite(
      key: key,
      marke: marke ?? neben?.marke ?? l.kab_turnier_runde(t.runde + 1, t.runden),
      titel: titel,
      text: eng ? null : text,
      rollt: rollt,
      onZu: raus,
      kopf: !leiste ? null : tischkopf(
        context,
        Tischleiste(
          leute: [for (final m in t.leute) _platz(m)],
          da: [for (final m in t.leute) t.sitzt(m.id)],
          dran: t.phase == Geruechtphase.lesen && !t.einGeraet ? {t.vorleser} : const {},
          fertig: hakt && !t.einGeraet ? {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i} : const {},
          blase: leistenruf(context),
          rufe: runde.einGeraet ? const [] : zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich))
          MKnopf(key: const ValueKey('geruecht-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Geruechttisch.mindestens;
    return Tischseite(
      key: const ValueKey('geruecht-tisch'),
      marke: runde.einGeraet ? l.reihum_titel : '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.geruecht_titel,
      text: fuehrt ? l.geruecht_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('geruecht-los'), text: l.geruecht_hin, icon: Icons.campaign_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: s.text.copyWith(fontSize: breit ? 20 : 17, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          Schritte([l.geruecht_1, l.geruecht_2, l.geruecht_3]),
          const SizedBox(height: MMass.s8),
          Text(l.geruecht_punkte, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.3)),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s20),
            Geruechtwahl(runden: _runden, sekunden: _sekunden, onRunden: (n) => setState(() => _runden = n), onSekunden: (n) => setState(() => _sekunden = n)),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _weiterreichen(BuildContext context, int platz) {
    final l = L.of(context), t = tisch, wer = t.leute[platz];
    return _seite(
      context,
      key: ValueKey('geruecht-reihum-${t.schritt}'),
      titel: l.reihum_dran(wer.name),
      text: l.alibi_weg(wer.name),
      knoepfe: [
        MKnopf(
          key: const ValueKey('reihum-ich'),
          text: l.alibi_bin_ich(wer.name),
          icon: Icons.person_rounded,
          gross: true,
          onPressed: () {
            Klang.instanz.spiele('zettel_weiter', varianten: 3, laut: 0.6);
            _uebernommen = t.schritt;
            (runde as Reihumrunde).gibWeiter(wer.id);
            setState(() {});
          },
        ),
      ],
      child: Weiterreichen(leute: [for (final p in t.leute) _platz(p)], zu: platz, ausser: null),
    );
  }

  Widget _wartet(BuildContext context) {
    final l = L.of(context), t = tisch, meins = t.abgegeben(meineId), breite = math.min(300.0, MediaQuery.sizeOf(context).height * 0.38);
    return _seite(
      context,
      key: ValueKey('geruecht-wartet-${t.schritt}'),
      titel: meins == null ? l.geruecht_titel : l.geruecht_unterwegs,
      text: l.gemeinsam_fehlt(_namen(t.fehlen)),
      knoepfe: const [],
      child: Center(
        child: switch (meins) {
          Eintrag(:final bild?) => CustomPaint(size: Size.square(breite), painter: Blockmaler(bild)),
          Eintrag(:final satz?) => Satzzettel(satz, _v!, gross: true),
          _ => const SizedBox(height: 40),
        },
      ),
    );
  }

  Widget _uhr(BuildContext context, int sekunden, VoidCallback onUm) => Bedenkzeit(key: ValueKey('geruecht-uhr-${tisch.schritt}-$meineId'), sekunden: sekunden, groesse: MRahmen.doppelseite(context) ? 78 : 56, haelt: false, onUm: onUm);

  Widget _zeichnen(BuildContext context) {
    final l = L.of(context), t = tisch, satz = t.zettel[t.aufgabe(meineId)!].satzVor(t.station), eng = _eng(context);
    return _seite(
      context,
      key: ValueKey('geruecht-zeichnen-${t.schritt}-$meineId'),
      marke: eng ? neben?.marke : (neben == null ? l.geruecht_zeichne : '${neben!.marke}: ${l.geruecht_zeichne}'),
      titel: eng ? l.geruecht_zeichne : _v!.satz(satz),
      rollt: false,
      knoepfe: [MKnopf(key: const ValueKey('geruecht-gezeichnet'), text: l.geruecht_ab_bild, icon: Icons.check_rounded, onPressed: _blatt.istLeer ? null : _gibBild)],
      child: Column(
        children: [
          if (eng) ...[Satzzettel(satz, _v!), const SizedBox(height: 14)],
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Center(
                child: Kritzelblatt(
                  key: const ValueKey('kritzelblatt'),
                  bild: _blatt,
                  breite: math.max(80, math.min(box.maxWidth, box.maxHeight)),
                  farbe: _farbe,
                  dick: _dick,
                  onStrich: (s) {
                    if (_blatt.striche.length < Kritzelei.meisteStriche) setState(() => _blatt = Kritzelei([..._blatt.striche, s]));
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Stiftbecher(
            farbe: _farbe,
            dick: _dick,
            leer: _blatt.istLeer,
            onFarbe: (i) => setState(() => _farbe = i),
            onDick: (i) => setState(() => _dick = i),
            onZurueck: () => setState(() => _blatt = Kritzelei([..._blatt.striche.take(_blatt.striche.length - 1)])),
            onNeu: () => setState(() => _blatt = Kritzelei([])),
            uhr: _uhr(context, t.sekunden, _gibBild),
          ),
        ],
      ),
    );
  }

  Widget _raten(BuildContext context) {
    final l = L.of(context), t = tisch, z = t.aufgabe(meineId)!, breit = MRahmen.doppelseite(context), bild = t.bildFuer(z), maler = t.leute[t.zettel[z].eintraege.last.wer].name;
    final walzen = Walzen(
      vorrat: _v!,
      auswahl: _auswahl(z),
      wahl: _wahl,
      walze: _walze,
      onWalze: (i) => setState(() => _walze = i),
      onTeil: (i, teil) {
        Klang.instanz.spiele('walze_sitzt', varianten: 2, laut: 0.5);
        setState(() {
          _wahl = [..._wahl]..[i] = teil;
          // Weiter zur nächsten Walze, auf der noch nichts steht.
          for (var k = 1; k < 3; k++) {
            if (_wahl[(i + k) % 3] == null) {
              _walze = (i + k) % 3;
              break;
            }
          }
        });
      },
    );
    Widget blatt(BoxConstraints box) => Kritzelfilm(bild, key: ValueKey('geruecht-bild-${t.schritt}'), breite: math.max(80, math.min(box.maxWidth, box.maxHeight)));
    return _seite(
      context,
      key: ValueKey('geruecht-raten-${t.schritt}-$meineId'),
      marke: neben?.marke,
      titel: l.geruecht_rate,
      text: l.geruecht_rate_text(maler),
      rollt: false,
      knoepfe: [MKnopf(key: const ValueKey('geruecht-geraten'), text: l.geruecht_ab, icon: Icons.campaign_rounded, onPressed: _wahl.contains(null) ? null : _gibSatz)],
      child: breit
          ? Row(
              children: [
                Expanded(flex: 5, child: LayoutBuilder(builder: (context, box) => Center(child: blatt(box)))),
                const SizedBox(width: 28),
                Expanded(
                  flex: 5,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [_uhr(context, ratezeit, _gibSatz), const SizedBox(height: 18), walzen],
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: LayoutBuilder(builder: (context, box) => Center(child: blatt(box)))),
                      Positioned(right: 0, top: 0, child: _uhr(context, ratezeit, _gibSatz)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                walzen,
              ],
            ),
    );
  }

  /// Der Zettel wird aufgedeckt, eine Station nach der anderen.
  Widget _lesen(BuildContext context) {
    final l = L.of(context), t = tisch, z = t.zettel[t.liest], st = z.stationen, breit = MRahmen.doppelseite(context), ichLese = t.einGeraet || t.platz(meineId) == t.vorleser;
    final k = t.offen == 0 ? null : st[t.offen - 1], e = k == null ? null : z.eintraege[k], letzte = t.offen >= st.length, name = e == null ? '' : t.leute[e.wer].name;
    final hoch = MediaQuery.sizeOf(context).height, vorher = k == null ? z.anfang : z.satzVor(k);
    final text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17, height: 1.3);
    return _seite(
      context,
      key: ValueKey('geruecht-lesen-${t.liest}-${t.offen}'),
      marke: neben != null || t.zettel.length == 1 ? null : l.geruecht_zettel(t.liest + 1, t.zettel.length),
      titel: e == null ? l.geruecht_anfang : (e.bild != null ? l.geruecht_malte(name) : l.geruecht_sah(name)),
      text: !ichLese ? l.geruecht_liest(t.leute[t.vorleser].name) : (t.offen == 0 || !_eng(context) ? l.geruecht_lies : null),
      knoepfe: [if (ichLese) MKnopf(key: const ValueKey('geruecht-weiter'), text: l.abend_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => zieh('weiter'))],
      child: schautHoch && !ichLese ? _blick() : Column(
        children: [
          if (t.offen > 0) ...[Zettelkette(tisch: t, zettel: z, bis: t.offen), const SizedBox(height: 14)],
          if (e == null) ...[
            const SizedBox(height: 20),
            Satzzettel(z.anfang, _v!, gross: true),
            const SizedBox(height: 26),
            Kopf(_platz(t.leute[z.weg.first]), stiftfarben[z.weg.first % stiftfarben.length], groesse: breit ? 130 : 88),
          ] else if (e.bild case final b?) ...[
            Satzzettel(vorher, _v!),
            const SizedBox(height: 16),
            Kritzelfilm(b, key: ValueKey('geruecht-film-${t.liest}-${t.offen}'), breite: math.min(breit ? 560 : 420, math.min(MediaQuery.sizeOf(context).width - 32, hoch * (breit ? 0.6 : 0.36)))),
          ] else if (e.satz case final s?) ...[
            CustomPaint(size: Size.square(math.min(breit ? 340 : 230, hoch * (breit ? 0.28 : (_eng(context) ? 0.15 : 0.2)))), painter: Blockmaler(z.eintraege[k! - 1].bild!)),
            const SizedBox(height: 18),
            Satzzettel(s, _v!, gross: true, gegen: vorher, dreh: 0.01),
            if (letzte) ...[
              const SizedBox(height: 22),
              Text(l.geruecht_anfang, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.1)),
              const SizedBox(height: 10),
              Satzzettel(z.anfang, _v!),
              const SizedBox(height: 14),
              Text([l.geruecht_uebrig_0, l.geruecht_uebrig_1, l.geruecht_uebrig_2, l.geruecht_uebrig_3][z.uebrig], textAlign: TextAlign.center, style: text.copyWith(color: MFarben.von(context).akzentHell)),
            ],
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _waehlen(BuildContext context) {
    final l = L.of(context), t = tisch, f = MFarben.von(context), breit = MRahmen.doppelseite(context), ab = t.stimmen.containsKey(meineId), darf = t.bilderFuer(meineId);
    return _seite(
      context,
      key: ValueKey('geruecht-wahl-${t.runde}'),
      titel: l.geruecht_wahl,
      text: ab || t.platz(meineId) == null ? l.gemeinsam_fehlt(_namen(t.fehlen)) : l.geruecht_wahl_text,
      knoepfe: [
        if (!ab && t.platz(meineId) != null)
          MKnopf(key: const ValueKey('geruecht-drucken'), text: l.geruecht_drucken, icon: Icons.newspaper_rounded, onPressed: _stimme == null ? null : () => zieh('wahl', _stimme!.zettel, _stimme!.station)),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final spalten = breit ? (box.maxWidth > 1000 ? 4 : 3) : 2, b = (box.maxWidth - (spalten - 1) * 14) / spalten, stimme = _stimme ?? t.stimmen[meineId];
          return Wrap(
            spacing: 14,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              for (final s in darf)
                Semantics(
                  button: true,
                  selected: s == stimme,
                  label: '${l.geruecht_zeichnung(t.leute[t.zettel[s.zettel].eintraege[s.station].wer].name)}. ${_v!.satz(t.zettel[s.zettel].satzVor(s.station))}',
                  excludeSemantics: true,
                  onTap: ab ? null : () => setState(() => _stimme = s),
                  child: MTipp(
                    key: ValueKey('bild-${s.zettel}-${s.station}'),
                    onTap: ab ? null : () => setState(() => _stimme = s),
                    child: Container(
                      width: b,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: s == stimme ? f.akzent : const Color(0x22FFFFFF), borderRadius: BorderRadius.circular(MMass.r6)),
                      child: Column(
                        children: [
                          CustomPaint(size: Size.square(b - 12), painter: Blockmaler(t.zettel[s.zettel].eintraege[s.station].bild!)),
                          const SizedBox(height: 8),
                          Text(t.leute[t.zettel[s.zettel].eintraege[s.station].wer].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16, height: 1.2, fontWeight: FontWeight.w700, color: s == stimme ? MDruck.tinte : null)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _zeitung(BuildContext context) {
    final l = L.of(context), t = tisch, b = _titelblatt, breit = MRahmen.doppelseite(context), bereit = t.fertig(meineId), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.25), hoch = MediaQuery.sizeOf(context).height;
    return _seite(
      context,
      key: ValueKey('geruecht-zeitung-${t.runde}'),
      titel: b == null ? l.geruecht_titel : l.geruecht_zeitung,
      text: bereit && !t.einGeraet ? l.gemeinsam_fehlt(_namen(t.fehlen)) : (b == null ? l.geruecht_nichts : null),
      knoepfe: [
        if (t.platz(meineId) != null && !bereit)
          MKnopf(
            key: const ValueKey('geruecht-fertig'),
            text: neben != null ? l.abend_weiter : (t.letzteRunde ? (t.einGeraet || t.leute.length == 2 ? l.abend_weiter : l.kab_turnier_zum_ende) : l.geruecht_naechste),
            icon: neben != null || !t.letzteRunde ? Icons.arrow_forward_rounded : Icons.emoji_events_rounded,
            onPressed: () => zieh('fertig'),
          ),
      ],
      child: schautHoch ? _blick(dazu: t.leute.length > 2 ? t.leute.elementAtOrNull(t.platz(meineId) ?? -1)?.dazu ?? 0 : null) : Column(
        children: [
          if (b != null) Titelbild(b, breite: math.min(breit ? 520 : 380, math.min(MediaQuery.sizeOf(context).width - 36, hoch * 0.8 * (breit ? 0.95 : 0.8))), dreh: -0.01),
          const SizedBox(height: MMass.s24),
          if (t.einGeraet || t.leute.length == 2)
            Text(l.geruecht_heil(t.heil, t.haette), textAlign: TextAlign.center, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 28 : 22, color: MFarben.von(context).akzentHell))
          else ...[
            Punkteschienen(leute: [for (final m in t.leute) (look: lookVon(m.id), name: m.name, punkte: m.punkte, dazu: m.dazu ?? 0, zusatz: null)], hoechstens: math.max(6, t.runden * 3 * t.zettel.first.weg.length), schrift: text),
            const SizedBox(height: MMass.s12),
            Text(l.geruecht_punkte, style: text.copyWith(fontSize: breit ? 18 : 15.5)),
          ],
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Wer am Ende noch einen Satz bekommt.
  ({Schwaetzer? hand, Schwaetzer? auge, Schwaetzer? titel}) get ehren {
    Schwaetzer? spitze(int Function(Schwaetzer) wert) => tisch.rangfolge.where((m) => wert(m) > 0).fold<Schwaetzer?>(null, (a, m) => a == null || wert(m) > wert(a) ? m : a);
    return (hand: spitze((m) => m.gezeichnet), auge: spitze((m) => m.geraten), titel: spitze((m) => m.stimmen));
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), zusammen = t.einGeraet || t.leute.length == 2;
    final text = s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25), sterne = tischsterne(t.heil, math.max(1, t.haette));
    final (:hand, :auge, :titel) = ehren;
    return _seite(
      context,
      key: const ValueKey('geruecht-ende'),
      marke: l.geruecht_titel,
      titel: zusammen ? l.geruecht_ende : l.kab_turnier_sieg(rang.first.name),
      text: zusammen ? [l.geruecht_ende_0, l.geruecht_ende_1, l.geruecht_ende_2, l.geruecht_ende_3][sterne] : null,
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('geruecht-nochmal'), text: zusammen ? l.geruecht_naechste : l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Geruechttisch.mindestens ? null : los),
          if (!t.einGeraet) MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(key: const ValueKey('geruecht-raus'), text: t.einGeraet ? l.reihum_andere_leute : l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          if (zusammen) ...[
            Sterne(sterne, groesse: breit ? 84 : 62),
            const SizedBox(height: 6),
            Text(l.geruecht_heil(t.heil, t.haette), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, color: f.akzentHell)),
          ] else ...[
            LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final m in rang.take(3)) (lookVon(m.id), m.name)], breite: math.min(box.maxWidth, 720))),
            const SizedBox(height: MMass.s20),
            for (final (i, m) in rang.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                          for (final (wer, wofuer) in [(hand, l.geruecht_ehre_hand), (auge, l.geruecht_ehre_auge), (titel, l.geruecht_ehre_titel)])
                            if (m == wer) Text(wofuer, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(l.kab_turnier_punkte(m.punkte), style: text),
                  ],
                ),
              ),
          ],
          pokalzeile,
          const SizedBox(height: MMass.s24),
          LayoutBuilder(
            builder: (context, box) {
              final b = math.min(t.seiten.length == 1 ? 340.0 : 240.0, t.seiten.length == 1 ? box.maxWidth : (box.maxWidth - 20) / 2);
              return Wrap(
                spacing: 20,
                runSpacing: 22,
                alignment: WrapAlignment.center,
                children: [for (final (i, x) in t.seiten.indexed) Titelbild(_titel(x), breite: b, dreh: i.isEven ? -0.015 : 0.02)],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Wie viele Runden und wie lange man zeichnen darf.
class Geruechtwahl extends StatelessWidget {
  const Geruechtwahl({super.key, required this.runden, required this.sekunden, required this.onRunden, required this.onSekunden});
  final int runden, sekunden;
  final ValueChanged<int> onRunden, onSekunden;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), ueber = MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
    List<Widget> reihe(String titel, String kennung, List<int> was, int jetzt, String Function(int) wort, ValueChanged<int> onTap) => [
      Text(titel, style: ueber),
      const SizedBox(height: MMass.s8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in was)
            Semantics(
              selected: n == jetzt,
              child: MKnopf(key: ValueKey('geruecht-$kennung-$n'), text: wort(n), art: n == jetzt ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => onTap(n)),
            ),
        ],
      ),
      const SizedBox(height: MMass.s16),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...reihe(l.kab_turnier_runden, 'runden', const [1, 2, 3], runden, (n) => '$n', onRunden),
        ...reihe(l.geruecht_zeit, 'zeit', GeruechtrundeTischState.zeiten, sekunden, l.geruecht_sekunden, onSekunden),
      ],
    );
  }
}

/// Durch wessen Hände der Zettel schon ging, mit allem, was dabei entstand, ganz klein.
class Zettelkette extends StatelessWidget {
  const Zettelkette({super.key, required this.tisch, required this.zettel, required this.bis, this.groesse});
  final double? groesse;
  final Geruechttisch tisch;
  final Zettelweg zettel;
  final int bis;

  @override
  Widget build(BuildContext context) {
    final st = zettel.stationen, f = MFarben.von(context), g = groesse ?? (MRahmen.doppelseite(context) ? 58.0 : 40.0);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < st.length; i++) ...[
            if (i > 0) Icon(Icons.chevron_right_rounded, size: g * 0.5, color: f.papier.withValues(alpha: i < bis ? 0.9 : 0.35)),
            Container(
              width: g,
              height: g,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < bis ? const Color(0xFFFBF7EC) : const Color(0x22FFFFFF),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: i == bis - 1 ? f.akzent : Colors.transparent, width: 2.5),
              ),
              child: i >= bis
                  ? null
                  : switch (zettel.eintraege[st[i]]) {
                      Eintrag(:final bild?) => CustomPaint(size: Size.square(g - 5), painter: Blockmaler(bild, loecher: false)),
                      final e => Text('${e.treffer}/3', style: MDruckSchrift.maschine.copyWith(fontSize: g * 0.34, height: 1, fontWeight: FontWeight.w700)),
                    },
            ),
          ],
        ],
      ),
    );
  }
}
