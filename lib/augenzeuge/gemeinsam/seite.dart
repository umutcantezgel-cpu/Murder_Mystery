import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../alibi/auftritt.dart' show Bedenkzeit, Kopf, Platz;
import '../../alibi/gemeinsam/am_tisch.dart';
import '../../alibi/gemeinsam/leiste.dart';
import '../../alibi/teile.dart' show Tischseite;
import '../../alibi/zeichen.dart' show stiftfarben;
import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../kabinett/siegerehrung.dart';
import '../../klang/durchsage.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../puppenhaus/knobel_seite.dart' show Sterne;
import '../../stammrunde/melden.dart';
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../augenzeuge_seite.dart' show Zeugenwahl;
import '../baukasten.dart';
import '../fahrt.dart';
import '../gesicht.dart';
import '../lauf.dart';
import '../tischrunde.dart' show Schritte, tischsterne;
import '../vorrat.dart';
import 'gross.dart';
import 'tisch.dart';

/// „Der Augenzeuge“ mit einem Gerät für jeden (Route `/augenzeuge/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class ZeugenrundeSeite extends StatefulWidget {
  const ZeugenrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Zeugenvorrat? vorrat;

  @override
  State<ZeugenrundeSeite> createState() => _ZeugenrundeSeiteState();
}

class _ZeugenrundeSeiteState extends State<ZeugenrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.augenzeuge;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'augenzeuge', child: ZeugenrundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.zeugenrundeTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class ZeugenrundeTisch extends StatefulWidget {
  const ZeugenrundeTisch({super.key, required this.runde, this.vorrat, this.neben});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Zeugenvorrat? vorrat;

  @override
  State<ZeugenrundeTisch> createState() => ZeugenrundeTischState();
}

/// Wie weit die Person am Fenster auf ihrem eigenen Gerät ist.
enum _Fenster { schranke, zug, regel }

class ZeugenrundeTischState extends State<ZeugenrundeTisch> with Inhaltholer<ZeugenrundeTisch>, SingleTickerProviderStateMixin, AmTisch<ZeugenrundeTisch, Zeugentisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.augenzeuge;
  @override
  Zeugentisch neuerTisch() => Zeugentisch(vorrat: _vorrat!);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'langsam', text: l.zeuge_ruf_langsam),
    (id: 'farbe', text: l.zeuge_ruf_farbe),
    (id: 'hut', text: l.zeuge_ruf_hut),
    (id: 'haare', text: l.zeuge_ruf_haare),
    (id: 'nochmal', text: l.zeuge_ruf_nochmal),
    (id: 'klar', text: l.zeuge_ruf_klar),
    (id: 'was', text: l.alibi_ruf_was),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  Zeugenvorrat? _vorrat;
  _Fenster _fenster = _Fenster.schranke;
  Gesicht? _bild;
  bool _stelltAuf = false;
  int _male = 1, _sekunden = 90;

  /// Das echte Bild in der Galerie kommt langsam aus dem Weiß.
  late final _foto = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _vorrat = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Zeugenvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _vorrat = v);
        setzDich();
      });
    }
  }

  @override
  void dispose() {
    _foto.dispose();
    super.dispose();
  }

  @override
  Object? stelle() => tisch.phase;

  @override
  void geaendert(Object? vorher) {
    if (tisch.phase == vorher) return;
    final stand = meta.augenzeuge;
    switch (tisch.phase) {
      case Zeugenphase.zug:
        _stelltAuf = false;
        Klang.instanz.spiele(tisch.istZeuge(meineId) ? 'glocke' : 'pfiff', laut: 0.6);
      case Zeugenphase.bauen:
        Klang.instanz.spiele('blatt', laut: 0.7);
      case Zeugenphase.galerie:
        stand.merkeGehabt(tisch.gehabt);
        Klang.instanz.spiele('foto', laut: 0.8);
      case Zeugenphase.ende:
        Klang.instanz.spiele('erfolg', laut: 0.8);
        stand.merkeSpiel();
        final rang = tisch.rangfolge, zuZweit = tisch.zuZweit;
        insBuch(
          [for (final m in rang) (m.id, m.name)],
          sieger: zuZweit ? const [] : spitze(rang, (m) => m.punkte).take(1),
          geschafft: zuZweit ? tischsterne(_gemeinsam, math.max(1, tisch.album.length * Gesicht.hoechstens)) > 0 : null,
          glanz: {Glanz.auge: spitze(rang, (m) => m.gebaut), Glanz.zunge: spitze(rang, (m) => m.beschrieben)},
        );
    }
  }

  @override
  void neuerSchritt() {
    _fenster = _Fenster.schranke;
    _bild = null;
    if (tisch.phase == Zeugenphase.galerie) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? (MediaQuery.disableAnimationsOf(context) ? _foto.value = 1 : _foto.forward(from: 0)) : null);
  }

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _male, _sekunden, [...meta.augenzeuge.gehabt], Zeugentisch.fassung(_vorrat!)]);

  void _gib() {
    if (tisch.phase != Zeugenphase.bauen || tisch.bilder.containsKey(meineId) || tisch.istZeuge(meineId) || tisch.platz(meineId) == null) return;
    zieh('bild', (_bild ?? Gesicht.anfang(tisch.ziel)).kennung);
  }

  String _namen(Iterable<int> plaetze) => [for (final i in plaetze) tisch.leute[i].name].join(', ');
  String _name(String id) => tisch.leute[tisch.platz(id)!].name;
  // Für die große Bühne (`gross.dart`).
  Zeugenvorrat get vorrat => _vorrat!;
  Animation<double> get foto => _foto;
  int get gemeinsam => _gemeinsam;
  String nameVon(String id) => _name(id);
  Widget kopfVon(String id, double groesse) => Kopf((look: lookVon(id), name: _name(id)), stiftVon(id), groesse: groesse, name: false);

  /// Alle Bilder hängen auf der Bühne. Hier steht nur, wie gut das eigene getroffen ist.
  Widget _blick(Zeugenrunde r) => handblick(
    zeile: switch (r.bilder[meineId]) { null => null, final g => L.of(context).zeuge_treffer(g.treffer(r.ziel), Gesicht.hoechstens) },
    dazu: tisch.zuZweit ? null : tisch.leute.elementAtOrNull(tisch.platz(meineId) ?? -1)?.dazu ?? 0,
    punkte: neben == null && !tisch.zuZweit ? tisch.leute.elementAtOrNull(tisch.platz(meineId) ?? -1)?.punkte : null,
  );

  /// Weswegen jemand gesucht wurde, zu jedem Bild dasselbe.
  String gesuchtwegen(Zeugenrunde r) => _vorrat!.gesucht[(r.ziel.kennung.hashCode + tisch.runde).abs() % _vorrat!.gesucht.length];

  Platz _platz(Mitzeuge m) => (look: lookVon(m.id), name: m.name);

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_vorrat == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Zeugensaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), zeuge = tisch.istZeuge(meineId);
    if (tisch.andereFassung) return meldung(context, titel: l.zeuge_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (tisch.ruht) return meldung(context, titel: l.alibi_ruht, text: l.zeuge_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (tisch.phase) {
      Zeugenphase.zug => zeuge ? _amFenster(context) : _wartet(context),
      Zeugenphase.bauen => zeuge ? _beschreibt(context) : _baut(context),
      Zeugenphase.galerie => _galerie(context),
      Zeugenphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) {
    final l = L.of(context), t = tisch, fehlen = t.fehlen, ich = t.platz(meineId);
    return Tischseite(
      key: key,
      marke: neben?.marke ?? marke ?? l.kab_turnier_runde(t.runde + 1, t.reihe.length),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: [for (final m in t.leute) _platz(m)],
          da: [for (final m in t.leute) t.sitzt(m.id)],
          dran: t.laeuft && t.phase != Zeugenphase.galerie ? {?t.platz(t.zeuge)} : const {},
          fertig: t.phase == Zeugenphase.bauen || t.phase == Zeugenphase.galerie ? {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i) && !(t.phase == Zeugenphase.bauen && t.leute[i].id == t.zeuge)) i} : const {},
          blase: leistenruf(context),
          rufe: zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich) && (t.phase != Zeugenphase.bauen || !t.istZeuge(meineId)))
          MKnopf(key: const ValueKey('zeuge-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Zeugentisch.mindestens;
    return Tischseite(
      key: const ValueKey('zeuge-runde-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.zeuge_titel,
      text: fuehrt ? l.zeuge_jeder_text : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('zeuge-los'), text: l.zeuge_t_los, icon: Icons.train_rounded, gross: true, onPressed: fehlt ? null : los)],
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
          Schritte([l.zeuge_j_1, l.zeuge_j_2, l.zeuge_j_3]),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s16),
            Zeugenwahl(
              runden: _male,
              rundenzahlen: const [1, 2, 3],
              titel: l.zeuge_j_male,
              rundenname: l.zeuge_j_mal,
              sekunden: _sekunden,
              ueber: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15),
              onRunden: (n) => setState(() => _male = n),
              onSekunden: (n) => setState(() => _sekunden = n),
            ),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  String? _hinweis(L l) => tisch.gegangen == null ? null : l.zeuge_j_gegangen(tisch.gegangen!);

  Widget _wartet(BuildContext context) {
    final l = L.of(context), wer = _name(tisch.zeuge);
    return _seite(
      context,
      key: ValueKey('zeuge-wartet-${tisch.runde}'),
      titel: l.zeuge_j_sieht(wer),
      text: _hinweis(l) ?? l.zeuge_j_sieht_text,
      rollt: false,
      knoepfe: const [],
      child: Center(child: Kopf((look: lookVon(tisch.zeuge), name: wer), stiftVon(tisch.zeuge), groesse: MRahmen.doppelseite(context) ? 340 : 190, name: false)),
    );
  }

  Widget _amFenster(BuildContext context) {
    final l = L.of(context);
    if (_fenster == _Fenster.regel) {
      return _seite(
        context,
        key: ValueKey('zeuge-regel-${tisch.runde}'),
        titel: l.zeuge_j_regel,
        text: runde.einGeraet ? l.reihum_merken : l.zeuge_j_regel_text,
        knoepfe: [
          MKnopf(key: const ValueKey('zeuge-andere'), text: l.zeuge_t_andere, art: MKnopfArt.zweit, icon: Icons.cached_rounded, onPressed: () => zieh('andere')),
          MKnopf(key: const ValueKey('zeuge-gesehen'), text: runde.einGeraet ? l.zeuge_t_weiter : l.zeuge_j_anfangen, icon: Icons.timer_rounded, onPressed: () => zieh('gesehen')),
        ],
        child: _zettelUndBild(context),
      );
    }
    final wartet = _fenster == _Fenster.schranke;
    return _seite(
      context,
      key: ValueKey('zeuge-zug-${tisch.runde}'),
      titel: wartet ? l.zeuge_j_du : l.zeuge_schau,
      text: _hinweis(l) ?? l.zeuge_j_du_text,
      rollt: false,
      knoepfe: [MKnopf(key: const ValueKey('zeuge-ab'), text: wartet ? l.zeuge_los : l.zeuge_kommt, icon: Icons.train_rounded, gross: true, onPressed: wartet ? () => setState(() => _fenster = _Fenster.zug) : null)],
      child: Zugszene(zug: Zugart.bummel, fenster: [tisch.ziel], faehrt: !wartet, onVorbei: () => setState(() => _fenster = _Fenster.regel)),
    );
  }

  /// Wer beschreibt, muss sich nichts merken: Das Foto liegt auf dem eigenen Handy.
  Widget _zettelUndBild(BuildContext context, {Widget? uhr}) {
    final breit = MRahmen.doppelseite(context), hoch = MediaQuery.sizeOf(context).height;
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Row(
            children: [
              Expanded(child: Vorgabezettel(_vorrat!.vorgaben[tisch.vorgabe], gross: hoch >= 720)),
              if (uhr != null) ...[const SizedBox(width: 12), uhr],
            ],
          ),
        ),
        const SizedBox(height: MMass.s20),
        // Am gemeinsamen Gerät gibt es kein Foto zum Behalten: Da zählt das Gedächtnis.
        if (!runde.einGeraet) Abzug(tisch.ziel, breite: breit ? 420 : math.min(270, hoch * 0.34), dreh: 0.012),
      ],
    );
  }

  Widget _uhr(BuildContext context, {VoidCallback? onUm}) => Bedenkzeit(key: ValueKey('zeuge-uhr-${tisch.runde}'), sekunden: tisch.sekunden, groesse: MRahmen.doppelseite(context) ? 110 : 84, haelt: false, onUm: onUm);

  Widget _beschreibt(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: ValueKey('zeuge-beschreibt-${tisch.runde}'),
      titel: l.zeuge_j_beschreib,
      text: l.zeuge_j_beschreib_text,
      knoepfe: [if (ungeduldig && tisch.bilder.isNotEmpty) MKnopf(key: const ValueKey('zeuge-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne'))],
      child: _zettelUndBild(context, uhr: _uhr(context)),
    );
  }

  Widget _baut(BuildContext context) {
    final l = L.of(context), meins = tisch.bilder[meineId], wer = _name(tisch.zeuge);
    if (meins != null || tisch.platz(meineId) == null) {
      return _seite(
        context,
        key: ValueKey('zeuge-abgegeben-${tisch.runde}'),
        titel: meins == null ? l.zeuge_j_beschreibt(wer) : l.zeuge_j_abgegeben,
        text: l.gemeinsam_fehlt(_namen(tisch.fehlen)),
        knoepfe: const [],
        child: meins == null ? const SizedBox(height: 40) : Center(child: Abzug(meins, breite: math.min(300, MediaQuery.sizeOf(context).height * 0.4), dreh: -0.015, zeile: l.zeuge_deins)),
      );
    }
    final bild = _bild ??= Gesicht.anfang(tisch.ziel);
    return _seite(
      context,
      key: ValueKey('zeuge-bauen-${tisch.runde}'),
      titel: l.zeuge_j_beschreibt(wer),
      knoepfe: [MKnopf(key: const ValueKey('zeuge-fertig'), text: l.zeuge_so, icon: Icons.check_rounded, onPressed: _gib)],
      child: Baukasten(
        gesicht: bild,
        vorrat: _vorrat!,
        onGesicht: (g) => setState(() => _bild = g),
        kopf: Row(children: [Expanded(child: Vorgabezettel(_vorrat!.vorgaben[tisch.vorgabe])), const SizedBox(width: 12), _uhr(context, onUm: _gib)]),
      ),
    );
  }

  Widget _galerie(BuildContext context) {
    final l = L.of(context), t = tisch, r = t.album.last, breit = MRahmen.doppelseite(context), f = MFarben.von(context), bereit = t.fertig(meineId), letzte = t.runde + 1 >= t.reihe.length;
    final text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17, height: 1.25), grund = gesuchtwegen(r);
    final bilder = r.bilder.entries.toList()..sort((a, b) => b.value.treffer(r.ziel) - a.value.treffer(r.ziel)), beste = bilder.first.value.treffer(r.ziel), eins = runde.einGeraet;
    return _seite(
      context,
      key: ValueKey('zeuge-galerie-${t.runde}'),
      titel: l.zeuge_j_galerie,
      text: bereit ? l.gemeinsam_fehlt(_namen(t.fehlen)) : l.zeuge_j_beschrieb(_name(r.zeuge), _vorrat!.vorgaben[r.vorgabe]),
      knoepfe: [
        if (t.platz(meineId) != null && !bereit)
          MKnopf(key: const ValueKey('zeuge-weiter'), text: neben != null ? l.abend_weiter : letzte ? l.kab_turnier_zum_ende : l.zeuge_t_naechste, icon: neben != null ? Icons.arrow_forward_rounded : letzte ? Icons.emoji_events_rounded : Icons.train_rounded, onPressed: () => zieh('fertig')),
      ],
      child: schautHoch ? _blick(r) : LayoutBuilder(
        builder: (context, box) {
          final spalten = breit ? (bilder.length > 5 ? 4 : math.max(bilder.length, 2)) : (bilder.length > 4 ? 3 : 2), b = math.min((box.maxWidth - (spalten - 1) * 14) / spalten, 230.0);
          return Column(
            children: [
              Entwicklung(r.ziel, stand: _foto, breite: breit ? 280 : 200, zeile: l.zeuge_echt, dreh: -0.012),
              const SizedBox(height: MMass.s12),
              Durchsage(
                zeilen: [('schaffner', '${l.zeuge_gesucht}: $grund')],
                child: Text('${l.zeuge_gesucht}: $grund', textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell)),
              ),
              const SizedBox(height: MMass.s20),
              Wrap(
                spacing: 14,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, MapEntry(key: id, value: g)) in bilder.take(eins ? 1 : bilder.length).indexed)
                    Semantics(
                      label: '${eins ? l.zeuge_t_euer : _name(id)}. ${l.zeuge_treffer(g.treffer(r.ziel), Gesicht.hoechstens)}',
                      excludeSemantics: true,
                      child: Abzug(g, breite: b, zeile: '${eins ? l.zeuge_t_euer : _name(id)}  ${g.treffer(r.ziel)} / ${Gesicht.hoechstens}', dreh: i.isEven ? 0.014 : -0.018, akzent: g.treffer(r.ziel) == beste && beste > 0 && bilder.length > 1 ? const Color(0xFFFFD36E) : null),
                    ),
                ],
              ),
              const SizedBox(height: MMass.s24),
              if (t.zuZweit || eins)
                Text(l.zeuge_punkte(_gemeinsam, t.album.length * Gesicht.hoechstens), style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 30 : 24, color: f.akzentHell))
              else ...[
                Punkteschienen(leute: [for (final m in t.leute) (look: lookVon(m.id), name: m.name, punkte: m.punkte, dazu: m.dazu ?? 0, zusatz: null)], hoechstens: t.hoechstpunkte, schrift: text.copyWith(height: 1.2)),
                const SizedBox(height: MMass.s12),
                Text(l.zeuge_j_wertung, style: text.copyWith(fontSize: breit ? 18 : 15.5)),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Alle richtigen Teile zusammen, je Runde das beste Bild.
  int get _gemeinsam => tisch.album.fold(0, (n, r) => n + _beste(r).treffer(r.ziel));
  Gesicht _beste(Zeugenrunde r) => r.bilder.values.reduce((a, b) => b.treffer(r.ziel) > a.treffer(r.ziel) ? b : a);

  /// Wer im Schnitt am genauesten war; bei nur einer Runde sagt das wenig, ist aber trotzdem schön zu lesen.
  ({Mitzeuge? auge, Mitzeuge? zunge}) get ehren {
    Mitzeuge? spitze(double Function(Mitzeuge) wert) => tisch.rangfolge.where((m) => wert(m) > 0).fold<Mitzeuge?>(null, (a, m) => a == null || wert(m) > wert(a) ? m : a);
    return (auge: spitze((m) => m.gebautVon == 0 ? 0 : m.gebaut / m.gebautVon), zunge: spitze((m) => m.beschriebenVon == 0 ? 0 : m.beschrieben / m.beschriebenVon));
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), hoechstens = t.album.length * Gesicht.hoechstens, sterne = tischsterne(_gemeinsam, math.max(1, hoechstens));
    final text = s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    final (:auge, :zunge) = ehren;
    return _seite(
      context,
      key: const ValueKey('zeuge-ende'),
      marke: l.zeuge_titel,
      titel: t.zuZweit ? l.zeuge_t_ende : l.kab_turnier_sieg(rang.first.name),
      text: t.zuZweit ? switch (sterne) { 0 => l.zeuge_t_ende_0, 1 => l.zeuge_t_ende_1, 2 => l.zeuge_t_ende_2, _ => l.zeuge_t_ende_3 } : l.zeuge_ende_j,
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('zeuge-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Zeugentisch.mindestens ? null : los),
          MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          if (t.zuZweit) ...[
            Sterne(sterne, groesse: breit ? 84 : 62),
            const SizedBox(height: 4),
            Text(l.zeuge_punkte(_gemeinsam, hoechstens), style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 26, color: f.akzentHell)),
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
                          if (m == auge) Text(l.zeuge_ehre_auge, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                          if (m == zunge) Text(l.zeuge_ehre_zunge, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(l.kab_turnier_punkte(m.punkte), style: text),
                  ],
                ),
              ),
          ],
          const SizedBox(height: MMass.s24),
          pokalzeile,
          const SizedBox(height: MMass.s24),
          Album([for (final r in t.album) (ziel: r.ziel, gebaut: _beste(r), punkte: _beste(r).treffer(r.ziel), von: Gesicht.hoechstens)]),
        ],
      ),
    );
  }
}
