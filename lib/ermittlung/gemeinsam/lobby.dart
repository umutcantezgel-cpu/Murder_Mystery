import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler, GruppenPlatz, RaumCode;
import 'package:provider/provider.dart';

import '../../abend/online/einladung.dart';
import '../../abend/online/nacht_seite.dart';
import '../../abend/online/online_teile.dart' show CodeFeld, raumCodeSchoen;
import '../../abend/online/qr_bild.dart';
import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../auf_sendung/kurzkrimi.dart';
import '../../auf_sendung/stueck.dart' show Folge, Programm;
import '../../detektei/dienstausweis.dart' show detektivAussehen;
import '../../detektei/name_dialog.dart' show ErsterAusweis, Gesichtskachel;
import '../../geraet/wach_bleiben.dart';
import '../../geschichte/geschichte.dart';
import '../../geschichte/verhandlung.dart' show Verhandlung, Vorladung;
import '../../klang/musik_hier.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../netz/relay_einstellung.dart';
import '../../party/kopieren.dart';
import '../../puppenhaus/tage.dart';
import '../../stil/stil.dart';
import '../../grosse_buehne/seite.dart';
import '../bausteine.dart' show WahlZeile;
import 'ablage.dart';
import 'partyspiel.dart';
import 'runde.dart';
import 'teile.dart';

/// Was die Runde aufschlagen kann: ein Kapitel, eine Verhandlung, eine Folge aus dem Funkhaus oder ein [Partyspiel].
typedef _Ziel = ({String id, String titel, String unter, IconData icon});

/// „Gemeinsam ermitteln“ (Route `/gemeinsam`): eine Runde eröffnen oder mit Code
/// dazukommen, danach ein Kapitel aufschlagen. Die Runde läuft weiter, auch wenn
/// man die Seite verlässt; hierher kommt man aus dem Kapitel zurück.
class GemeinsamSeite extends StatefulWidget {
  const GemeinsamSeite({super.key, this.raum, this.ziel});

  /// Raumcode aus der Einladung.
  final String? raum;

  /// Was zuerst zur Wahl steht ([RundenKapitel.id]), wenn man nicht aus der Geschichte kommt.
  final String? ziel;

  /// Dorthin geht es zurück, wenn man es sich anders überlegt.
  static String woher(String? ziel) => Partyspiel.von(ziel)?.woher ?? (RundenKapitel.sendungAus(ziel) != null ? Routes.aufSendung : Routes.geschichte);

  @override
  State<GemeinsamSeite> createState() => _GemeinsamSeiteState();
}

class _GemeinsamSeiteState extends State<GemeinsamSeite> with Inhaltholer<GemeinsamSeite>, WachBleiben {
  late final MetaStore _meta;
  late final _code = TextEditingController(text: raumCodeSchoen(widget.raum ?? ''));
  late final TextEditingController _name;
  final _nameFokus = FocusNode();

  /// Das ausgeloste Gesicht steht gleich im Bild, mit einem davor zum Weiterschieben.
  late final _gesichter = ScrollController(initialScrollOffset: math.max(0, ((_gesicht ?? 0) - 1) * 74));
  RundenAblage? _ablage;
  Geschichte? _geschichte;
  List<Vorladung> _vorladungen = const [];
  List<Folge> _folgen = const [];

  /// Der Kurzkrimi von heute.
  Folge? _kurz;
  bool _verbindet = false;
  String? _fehler;

  /// Das Kapitel, das der Gastgeber aufschlagen will, und ob die ganze Liste offen ist.
  late String? _wahl = widget.ziel;
  bool _alle = false;

  Ermittlungsrunde? get _runde => Ermittlungsrunde.laufend.value;

  /// Wer nur über eine Einladung hier ist, hat noch nie ein Gesicht gewählt, und dann sähen alle in der Runde gleich
  /// aus. Darum steht hier eines der acht zur Wahl, schon ausgelost; `null`, sobald es ein eigenes gibt.
  late int? _gesicht = _meta.loadout.gesicht.istVorgabe ? math.Random().nextInt(ErsterAusweis.gesichter.length) : null;

  LookDef get _look => detektivAussehen(_meta, gesicht: switch (_gesicht) { final i? => ErsterAusweis.gesichter[i], _ => null });

  @override
  void initState() {
    super.initState();
    // Wer aus einem Spiel hierher zurückkommt, sieht den Eingang nie. Beim Aufräumen wäre es zum Nachsehen zu spät.
    _meta = context.read<MetaStore>();
    _name = TextEditingController(text: _meta.name ?? '');
    hole(() async {
      final (a, g, v, p, b) = await (RundenAblage.laden(), Geschichte.laden(), Verhandlung.vorladungen(), Programm.laden(), Kurzbuch.laden()).wait;
      if (!mounted) return;
      setState(() {
        _ablage = a;
        _geschichte = g;
        _vorladungen = v;
        _folgen = p.folgen;
        _kurz = b.folge(Kurzbuch.desTages(Nachtkalender.heute));
        if (_code.text.isEmpty) _code.text = raumCodeSchoen(a.code ?? '');
      });
      // Wer über eine Einladung kommt und schon einen Namen hat, klopft gleich an.
      if (widget.raum != null && _runde == null && _name.text.trim().isNotEmpty) unawaited(_beitreten());
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _nameFokus.dispose();
    _gesichter.dispose();
    super.dispose();
  }

  Future<void> _verbinde(Future<Ermittlungsrunde> Function(RundenAblage a, String name) los) async {
    final l = L.of(context);
    final name = String.fromCharCodes(_name.text.trim().runes.take(24));
    final a = _ablage;
    if (gescheitert) return nochmalHolen();
    if (_verbindet || a == null) return;
    if (name.isEmpty) {
      setState(() => _fehler = l.online_fehler_name);
      return _nameFokus.requestFocus();
    }
    // Erst die Tastatur weg, dann das Feld sperren: Andersherum rückt der Browser ein Feld
    // zurecht, das es nicht mehr gibt.
    MFokus.loslassen();
    setState(() {
      _verbindet = true;
      _fehler = null;
    });
    final weg = GoRouter.of(context);
    _meta.name ??= name;
    if (_gesicht case final i?) {
      _meta.loadout = _meta.loadout.mit(gesicht: ErsterAusweis.gesichter[i]);
      _gesicht = null;
    }
    try {
      final r = await los(a, name);
      // Wer beim Verbinden zurückgegangen ist, sitzt nicht heimlich mit im Raum: Sonst risse einen das erste Kapitel der
      // anderen mitten aus dem, was er inzwischen tut.
      if (!mounted) return await r.verlassen();
      r.beiKapitel = (k) => weg.go(Routes.rundeIn(k.id));
    } on AbendFehler {
      if (mounted) setState(() => _fehler = l.online_fehler_relay);
    } finally {
      if (mounted) setState(() => _verbindet = false);
    }
  }

  Future<void> _oeffnen() => _verbinde((a, name) => a.oeffnen(name, _look));

  Future<void> _beitreten() async {
    final code = RaumCode.lesen(_code.text);
    if (code == null) return setState(() => _fehler = L.of(context).online_fehler_code);
    await _verbinde((a, name) => a.anklopfen(code, name, _look));
  }

  /// Schlägt [id] für alle auf: Hat die Runde das Kapitel schon begonnen, geht es dort
  /// weiter, sonst mit dem, was der Gastgeber allein schon gefunden hat.
  void _aufschlagen(String id) {
    if (Partyspiel.von(id) != null) return _spiel(id);
    if (RundenKapitel.sendungAus(id) case final nr?) return _runde!.beginne(RundenKapitel.sendung(nr));
    final alt = _runde!.kapitel ?? _ablage?.zuletzt;
    if (alt != null && alt.id == id && _meta.ermittlungsStand(rundenPlatz(id)) != null) return _runde!.beginne(alt);
    final k = RundenKapitel(id: id, lauf: Ermittlungsrunde.neuerLauf(), mitgenommen: _meta.mitgenommen, merker: _meta.merker);
    final allein = _meta.ermittlungsStand(id);
    // Eine Verhandlung fängt zusammen immer von vorn an.
    _meta.merkeErmittlung(rundenPlatz(id), allein == null ? null : {...allein, 'runde': {'lauf': k.lauf}});
    _runde!.beginne(k);
  }

  /// Ein Spiel ohne Kapitel: weiter, wo die Runde aufgehört hat, sonst von vorn.
  void _spiel(String id) {
    final alt = _runde!.kapitel ?? _ablage?.zuletzt;
    _runde!.beginne(alt != null && alt.id == id && _meta.ermittlungsStand(rundenPlatz(id)) != null ? alt : RundenKapitel.spiel(id));
  }

  Future<void> _verlassen() async {
    await _runde?.verlassen();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Ermittlungsrunde.laufend,
        // Eine Bühne hat ihr eigenes Foyer.
        builder: (context, runde, _) => runde != null && runde.buehne ? const BuehneSeite() : ListenableBuilder(
          listenable: Listenable.merge([runde]),
          builder: (context, _) {
            final spiel = _spielHier(runde);
            // Jedes Partyspiel empfängt seine Leute im eigenen Raum, alles andere in der Bibliothek.
            return AkteThema(
              akte: spiel?.akte ?? '',
              child: MKulisse(
                bild: spiel == null ? 4 : 1,
                offen: 0.6,
                child: Builder(
                  builder: (context) => Scaffold(
                    backgroundColor: MFarben.von(context).grund,
                    body: runde == null ? _eingang(context) : (runde.gastgeber ? _gastgeber(context, runde) : _gast(context, runde)),
                  ),
                ),
              ),
            );
          },
        ),
      );

  /// Das Partyspiel, um das es gerade geht: was man vorhat, was der Gastgeber aufschlägt, oder was schon läuft.
  Partyspiel? _spielHier(Ermittlungsrunde? r) => Partyspiel.von(switch (r) { null => widget.ziel, _ when r.wirtIstBuehne => r.wunsch, _ when r.gastgeber => _wahl ?? (r.kapitel ?? _ablage?.zuletzt)?.id, _ => r.vorhaben ?? r.kapitel?.id ?? widget.ziel });

  Widget _hinweis(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s20),
        child: Semantics(liveRegion: true, child: RundenZettel(text: text, icon: Icons.error_outline_rounded)),
      );

  // --- Noch keine Runde ----------------------------------------------------------

  Widget _eingang(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final frueher = _ablage?.leute ?? const [];
    // Mit einer Einladung in der Hand ist Beitreten der Hauptweg.
    // Wer aus einem Spiel für die Runde kommt, liest hier, worum es darin geht.
    final party = Partyspiel.von(widget.ziel), spiel = party?.text(l) == null ? null : party;
    final eingeladen = widget.raum != null || (_ablage?.code != null && _ablage?.schluessel == null);
    final beitreten = MKnopf(text: l.gemeinsam_beitreten, icon: Icons.login_rounded, art: eingeladen ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: _verbindet ? null : _beitreten);
    final oeffnen = MKnopf(
      text: _ablage?.schluessel == null ? l.gemeinsam_oeffnen : l.gemeinsam_wieder_oeffnen,
      icon: Icons.group_add_rounded,
      art: eingeladen ? MKnopfArt.zweit : MKnopfArt.haupt,
      onPressed: _verbindet || _ablage == null ? null : _oeffnen,
    );
    return NachtSeite(
      figur: spiel == null ? Buesten([_look, for (final p in frueher.take(2)) Mitspieler.profil(p).$2], tiefe: true) : Spielmotiv(spiel),
      hoehe: spiel == null ? 0.4 : 0.36,
      marke: spiel != null ? l.alibi_jeder : (RundenKapitel.sendungAus(widget.ziel) != null ? l.send_titel : _geschichte?.titel),
      titel: spiel?.titel(l) ?? l.gemeinsam_titel,
      untertitel: spiel?.text(l) ?? l.gemeinsam_text,
      aktionen: [
        MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: () => context.go(GemeinsamSeite.woher(widget.ziel))),
        eingeladen ? beitreten : oeffnen,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_fehler ?? (gescheitert ? l.warte_fehler : null) case final e?) _hinweis(context, e),
          if (Partyspiel.von(widget.ziel) case final p? when !eingeladen && (p.einGeraet != null || p.aufBuehne))
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s20),
              child: Wrap(
                spacing: MMass.s12,
                runSpacing: MMass.s12,
                children: [
                  if (p.einGeraet case final weg?) MKnopf(key: const ValueKey('ein-geraet'), text: l.reihum_titel, icon: Icons.table_restaurant_rounded, art: MKnopfArt.zweit, onPressed: () => context.go(weg)),
                  if (p.aufBuehne) MKnopf(key: const ValueKey('auf-die-buehne'), text: l.saal_zeigen, icon: Icons.tv_rounded, art: MKnopfArt.zweit, onPressed: () => unawaited(context.push(Routes.grosseBuehne))),
                ],
              ),
            ),
          if (_verbindet) Padding(padding: const EdgeInsets.only(bottom: MMass.s20), child: LinearProgressIndicator(color: f.akzent, backgroundColor: f.flaeche)),
          ExcludeSemantics(child: Text(l.online_name_feld, style: s.marke)),
          if (spiel != null) const SizedBox(height: MMass.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Vor dem Motiv des Spiels steht niemand, darum sieht man sich hier.
              if (spiel != null) ...[RundenBild(key: const ValueKey('mein-bild'), look: _look, farbe: 0, groesse: 58), const SizedBox(width: MMass.s12)],
              Expanded(child: TextField(
            key: const ValueKey('gemeinsam-name'),
            controller: _name,
            focusNode: _nameFokus,
            enabled: !_verbindet,
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            style: s.text.copyWith(fontSize: 24),
            cursorColor: f.akzent,
            decoration: InputDecoration(
              counterText: '',
              hintText: l.online_name_platzhalter,
              hintStyle: s.leise.copyWith(fontSize: 22),
              filled: true,
              fillColor: f.flaeche.withValues(alpha: 0.8),
              border: _linie(f.linieStark, 2),
              enabledBorder: _linie(f.linieStark, 2),
              focusedBorder: _linie(f.akzent, 3),
            ),
          )),
            ],
          ),
          if (_gesicht case final gewaehlt?) ...[
            const SizedBox(height: MMass.s16),
            SizedBox(
              height: 74,
              child: ListView.separated(
                controller: _gesichter,
                scrollDirection: Axis.horizontal,
                itemCount: ErsterAusweis.gesichter.length,
                separatorBuilder: (_, _) => const SizedBox(width: MMass.s8),
                itemBuilder: (_, i) => Gesichtskachel(
                  key: ValueKey('gesicht-$i'),
                  look: detektivAussehen(_meta, gesicht: ErsterAusweis.gesichter[i]),
                  name: l.name_prompt_gesicht(i + 1),
                  breite: 66,
                  gewaehlt: i == gewaehlt,
                  onTap: () => setState(() => _gesicht = i),
                ),
              ),
            ),
          ],
          const SizedBox(height: MMass.s24),
          ExcludeSemantics(child: Text(l.gemeinsam_beitreten, style: s.marke)),
          const SizedBox(height: MMass.s8),
          CodeFeld(feldKey: const ValueKey('gemeinsam-code'), controller: _code, enabled: !_verbindet, semantik: l.online_code_feld, onVoll: () => _name.text.trim().isEmpty ? _nameFokus.requestFocus() : unawaited(_beitreten())),
          const SizedBox(height: MMass.s16),
          Align(alignment: Alignment.centerLeft, child: eingeladen ? oeffnen : beitreten),
        ],
      ),
    );
  }

  static UnderlineInputBorder _linie(Color farbe, double breite) => UnderlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: farbe, width: breite));

  // --- Gastgeber -----------------------------------------------------------------

  Widget _leute(BuildContext context, Ermittlungsrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final gross = MRahmen.doppelseite(context) ? 164.0 : 92.0;
    Widget wer(String name, LookDef look, int farbe, {bool da = true}) => SizedBox(
          width: gross + 12,
          child: Column(
            children: [
              RundenBild(look: look, farbe: farbe, groesse: gross, da: da),
              const SizedBox(height: 6),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: s.marke.copyWith(color: rundenFarbe(farbe), fontSize: gross > 100 ? 24 : 18)),
              if (!da) Text(l.gemeinsam_weg, textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 14, height: 1.1)),
            ],
          ),
        );
    return Wrap(
      spacing: MMass.s12,
      runSpacing: MMass.s16,
      children: [
        wer(l.gemeinsam_du, r.ichLook, r.farbe),
        for (final m in r.mitspieler) wer(m.name, m.look, m.farbe, da: m.da),
      ],
    );
  }

  Widget _gastgeber(BuildContext context, Ermittlungsrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final code = r.codeSchoen;
    final link = rundenLink(r.gruppe.code, ziel: _spielHier(r)?.id);
    final text = l.gemeinsam_einladung(link ?? '', code);
    final g = _geschichte;
    final offen = [
      if (g != null)
        for (final k in g.kapitel)
          if (g.offen(_meta, k.id)) _kapitel(k),
    ];
    final saele = [for (final v in _vorladungen) if (_meta.ermittlungFertig(v.nach) != null) _saal(v)];
    final zuletzt = r.kapitel ?? _ablage?.zuletzt;
    final vor = zuletzt != null && _meta.ermittlungsStand(rundenPlatz(zuletzt.id)) != null ? zuletzt.id : null;
    final id = _wahl ?? vor ?? g?.naechstes(_meta)?.id ?? offen.lastOrNull?.id;
    final gesendet = _meta.sendungen;
    final funk = [for (final (i, f) in _folgen.indexed) if (i == 0 || gesendet.containsKey(f.id) || gesendet.containsKey(_folgen[i - 1].id)) _folge(f), if (_kurz case final f? when gesendet.isNotEmpty) _folge(f)];
    final spiele = [for (final p in Partyspiel.values) (id: p.id, titel: p.titel(l), unter: p.unter(l), icon: p.zeichen)];
    final k = [...offen, ...saele, ...funk, ...spiele].where((k) => k.id == id).firstOrNull ?? g?.kapitel.where((k) => k.id == id).map(_kapitel).firstOrNull;
    // So viele dürfen noch anklopfen. Wer schon da ist, bleibt, auch wenn dann nur noch der Tisch passt.
    final plaetze = r.gruppe.maxLeute = RundenKapitel.plaetze(k?.id), zuViele = r.anwesend.length + 1 > plaetze;
    // Die anderen sehen schon hier, was gleich kommt.
    if (r.vorhaben != k?.id) scheduleMicrotask(() => r.plane(k?.id));
    final wuensche = r.wunschliste..removeWhere((id, _) => id == k?.id || Partyspiel.von(id) == null);
    return NachtSeite(
      figurAmPc: false,
      marke: l.gemeinsam_titel,
      titel: l.gemeinsam_runde,
      linkeSpalte: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.gemeinsam_code, style: s.marke),
          Semantics(label: code.split('').join(' '), excludeSemantics: true, child: FittedBox(child: Text(code, style: s.titel.copyWith(fontSize: 72, letterSpacing: 5, height: 1.1)))),
          Text(l.gemeinsam_code_hinweis, style: s.leise),
          const SizedBox(height: MMass.s16),
          Wrap(spacing: MMass.s16, runSpacing: MMass.s16, crossAxisAlignment: WrapCrossAlignment.center, children: [
          QrBild(daten: link ?? r.gruppe.code, semantik: l.gemeinsam_code, groesse: MRahmen.doppelseite(context) ? 200 : 112),
          Builder(
            builder: (knopf) => MKnopf(
              text: einladungTeilbar ? l.online_einladung_teilen : l.online_link_kopieren,
              art: MKnopfArt.zweit,
              icon: einladungTeilbar ? Icons.ios_share_rounded : Icons.copy_rounded,
              onPressed: () async {
                if (einladungTeilbar) return unawaited(einladungTeilen(knopf, link ?? '', code, text: text));
                await kopiereMitMeldung(knopf, text, l.online_kopiert);
              },
            ),
          ),
          ]),
        ],
      ),
      aktionen: [
        MKnopf(text: l.gemeinsam_verlassen, art: MKnopfArt.leise, onPressed: _verlassen),
        switch (k?.id) {
          _ when zuViele => MKnopf(text: l.gemeinsam_aufschlagen, icon: Icons.auto_stories_rounded, onPressed: null),
          final id? when Partyspiel.von(id) != null => () {
            final p = Partyspiel.von(id)!;
            return MKnopf(key: ValueKey(p.knopf), text: p.hin(l), icon: p.zeichen, onPressed: () => _aufschlagen(id));
          }(),
          final id? when RundenKapitel.sendungAus(id) != null => MKnopf(key: const ValueKey('ins-studio'), text: l.send_beginnen, icon: Icons.mic_rounded, onPressed: () => _aufschlagen(id)),
          final id? when RundenKapitel.gerichtAus(id) != null => MKnopf(text: l.gericht_betreten, icon: Icons.balance_rounded, onPressed: () => _aufschlagen(id)),
          final id => MKnopf(text: l.gemeinsam_aufschlagen, icon: Icons.auto_stories_rounded, onPressed: id == null ? null : () => _aufschlagen(id)),
        },
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final gast in r.gruppe.klopfendeJetzt) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: KlopfZettel(runde: r, gast: gast)),
          if (!r.verbunden) _hinweis(context, l.online_fehler_relay),
          if (r.hatBuehne) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: RundenZettel(text: l.saal_haengt, icon: Icons.tv_rounded)),
          _leute(context, r),
          if (r.mitspieler.isEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(l.gemeinsam_allein, style: s.text)),
          if (buehnenAdresse() case final adresse? when !r.hatBuehne) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(l.saal_dazuholen(adresse), style: s.leise)),
          const SizedBox(height: MMass.s32),
          Text(l.gemeinsam_kapitel, style: s.marke),
          const SizedBox(height: MMass.s8),
          if (k != null && !_alle) ...[
            _zeile(k, true, onTap: () => setState(() => _alle = true)),
            if (zuViele) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.gemeinsam_zu_viele, style: s.text)),
            if (k.id == vor) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.gemeinsam_wieder, style: s.leise)),
            if (wuensche.isNotEmpty) ...[
              const SizedBox(height: MMass.s24),
              Text(l.treff_wuensche, style: s.marke),
              const SizedBox(height: MMass.s12),
              Wunschtafel(
                key: const ValueKey('wuensche'),
                spiele: [for (final id in wuensche.keys) Partyspiel.von(id)!],
                leute: {for (final MapEntry(:key, :value) in wuensche.entries) key: [for (final m in value) (m.look, m.farbe, m.name)]},
                da: r.anwesend.length + 1,
                onTap: (p) => _nimm(spiele.firstWhere((x) => x.id == p.id)),
              ),
            ],
          ] else ...[
            // Das neueste Kapitel zuerst: Dort geht es meistens weiter.
            for (final x in offen.reversed) _zeile(x, x.id == id, onTap: () => _nimm(x)),
            if (saele.isNotEmpty) ...[
              const SizedBox(height: MMass.s24),
              Text(l.gemeinsam_gericht, style: s.marke),
              Text(l.gemeinsam_gericht_text, style: s.leise),
              const SizedBox(height: MMass.s12),
              for (final x in saele) _zeile(x, x.id == id, onTap: () => _nimm(x)),
            ],
            for (final (marke, von, bis) in [(l.phaus_titel, 0, 1), (l.alibi_marke, 1, spiele.length)]) ...[
              const SizedBox(height: MMass.s24),
              Text(marke, style: s.marke),
              const SizedBox(height: MMass.s8),
              for (final x in spiele.sublist(von, bis)) _zeile(x, x.id == id, onTap: () => _nimm(x)),
            ],
            const SizedBox(height: MMass.s24),
            Text(l.send_titel, style: s.marke),
            const SizedBox(height: MMass.s8),
            for (final x in funk) _zeile(x, x.id == id, onTap: () => _nimm(x)),
          ],
        ],
      ),
    );
  }

  _Ziel _kapitel(GeschichteKapitel k) => (
        id: k.id,
        titel: k.titel,
        unter: '${k.untertitel} ${L.of(context).geschichte_minuten(k.minuten)}',
        icon: _meta.ermittlungFertig(k.id) != null ? Icons.check_rounded : Icons.auto_stories_rounded,
      );
  _Ziel _folge(Folge f) => (
        id: RundenKapitel.sendungId(f.nr),
        titel: f.titel.text,
        unter: f.kurz ? L.of(context).send_kurz_runde : L.of(context).send_runde_unter(f.nr),
        icon: (f.kurz ? _meta.kurzkrimis.containsKey(Kurzbuch.tag(f.nr)) : _meta.sendungen.containsKey(f.id)) ? Icons.check_rounded : Icons.mic_rounded,
      );
  _Ziel _saal(Vorladung v) => (id: RundenKapitel.gerichtId(v.akte), titel: v.titel, unter: v.untertitel, icon: Icons.balance_rounded);

  void _nimm(_Ziel z) {
    _runde?.plane(z.id);
    setState(() {
      _wahl = z.id;
      _alle = false;
    });
  }

  Widget _zeile(_Ziel z, bool gewaehlt, {required VoidCallback onTap}) =>
      WahlZeile(z.titel, key: ValueKey('ziel-${z.id}'), unter: z.unter, icon: z.icon, vorn: switch (Partyspiel.von(z.id)) { final p? => Image.asset(p.motiv, width: 66, height: 44, cacheWidth: 198, excludeFromSemantics: true), _ => null }, gewaehlt: gewaehlt, hinten: _alle ? null : const Icon(Icons.expand_more_rounded), onTap: onTap);

  // --- Gast ----------------------------------------------------------------------

  /// Worauf man Lust hat. Der Gastgeber sieht die Wünsche neben seiner Auswahl, alle anderen auch.
  List<Widget> _wunschzettel(BuildContext context, Ermittlungsrunde r) {
    final l = L.of(context), s = MSchrift.von(context);
    final leute = <String, List<(LookDef, int, String)>>{};
    if (r.wunsch case final w?) (leute[w] ??= []).add((r.ichLook, r.farbe, l.gemeinsam_du));
    for (final MapEntry(:key, :value) in r.wunschliste.entries) {
      (leute[key] ??= []).addAll([for (final m in value) (m.look, m.farbe, m.name)]);
    }
    final mein = Partyspiel.von(r.wunsch);
    return [
      Text(l.treff_lust, style: s.marke),
      const SizedBox(height: MMass.s4),
      Text(mein == null ? l.treff_lust_text : '${mein.titel(l)}: ${mein.unter(l)}', style: s.leise),
      const SizedBox(height: MMass.s12),
      Wunschtafel(spiele: r.wirtIstBuehne ? [for (final p in Partyspiel.values) if (p.aufBuehne) p] : Partyspiel.values, leute: leute, da: r.anwesend.length + 1, meins: r.wunsch, onTap: (p) => r.wuensche(r.wunsch == p.id ? null : p.id)),
    ];
  }

  Widget _gast(BuildContext context, Ermittlungsrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final platz = r.gruppe.platzJetzt;
    final k = r.kapitel;
    final drin = platz == GruppenPlatz.drin;
    String? name(String? id) =>
        _geschichte?.kapitel.where((x) => x.id == id).firstOrNull?.titel ??
        _vorladungen.where((v) => id != null && v.akte == RundenKapitel.gerichtAus(id)).firstOrNull?.titel ??
        [..._folgen, ?_kurz].where((f) => RundenKapitel.sendungId(f.nr) == id).firstOrNull?.titel.text ??
        Partyspiel.von(id)?.titel(l);
    final wirt = r.gastgeberName.isEmpty ? r.mitspieler.firstOrNull?.name ?? '' : r.gastgeberName;
    // Bis der Gastgeber aufschlägt, steht hier, was er in der Hand hat.
    final saal = drin && r.wirtIstBuehne;
    final gleich = saal ? null : drin && k?.id != r.vorhaben ? name(r.vorhaben) : null, spiel = drin ? _spielHier(r) : Partyspiel.von(widget.ziel);
    final (titel, text) = switch (platz) {
      GruppenPlatz.klopft => (l.gemeinsam_klopft, l.gemeinsam_klopft_text),
      GruppenPlatz.wartet => (l.gemeinsam_wartet, l.gemeinsam_wartet_text),
      GruppenPlatz.abgelehnt => (l.gemeinsam_titel, l.gemeinsam_abgelehnt),
      GruppenPlatz.voll => (l.gemeinsam_titel, l.gemeinsam_voll),
      GruppenPlatz.drin when saal => (l.saal_titel, l.saal_gast_text),
      GruppenPlatz.drin when gleich != null => (gleich, l.treff_gleich(wirt, spiel?.unter(l) ?? '').trim()),
      GruppenPlatz.drin => (l.gemeinsam_runde, k != null ? l.gemeinsam_wieder : l.gemeinsam_warte_kapitel(wirt)),
    };
    return NachtSeite(
      figur: spiel != null ? Spielmotiv(spiel) : Buesten([if (drin) for (final m in r.anwesend.take(1)) m.look, r.ichLook, if (drin) for (final m in r.anwesend.skip(1).take(1)) m.look], tiefe: true),
      hoehe: spiel == null ? 0.4 : 0.32,
      // Am PC steht das Plakat unter dem Titel, damit die Wunschtafel den Platz daneben bekommt.
      figurAmPc: spiel == null,
      linkeSpalte: spiel != null && MRahmen.doppelseite(context) ? AspectRatio(aspectRatio: 1.35, child: Image.asset(spiel.motiv, fit: BoxFit.contain)) : null,
      marke: gleich != null ? l.treff_marke : r.codeSchoen,
      titel: titel,
      untertitel: text,
      aktionen: [
        MKnopf(text: drin ? l.gemeinsam_verlassen : l.common_back, art: MKnopfArt.leise, onPressed: _verlassen),
        if (saal && spiel != null) MKnopf(key: const ValueKey('vorhang-auf'), text: l.saal_vorhang_auf, icon: spiel.zeichen, onPressed: () => r.schlageAuf(spiel.id))
        else if (drin && k != null) MKnopf(text: l.gemeinsam_weiter_kapitel(name(k.id) ?? ''), icon: Icons.play_arrow_rounded, onPressed: () => context.go(Routes.rundeIn(k.id))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!r.verbunden) _hinweis(context, l.online_fehler_relay),
          if (platz == GruppenPlatz.klopft || platz == GruppenPlatz.wartet) LinearProgressIndicator(color: MFarben.von(context).akzent, backgroundColor: MFarben.von(context).flaeche),
          if (drin) ...[Text(l.gemeinsam_runde, style: s.marke), const SizedBox(height: MMass.s12), _leute(context, r), const SizedBox(height: MMass.s32), ..._wunschzettel(context, r), const SizedBox(height: MMass.s24), const Align(alignment: Alignment.centerLeft, child: MusikHierKnopf())],
        ],
      ),
    );
  }
}

/// Die Partyspiele als kleine Plakate. Auf jedem stehen die, die es spielen möchten.
class Wunschtafel extends StatelessWidget {
  const Wunschtafel({super.key, required this.spiele, required this.leute, required this.da, this.meins, required this.onTap});
  final List<Partyspiel> spiele;

  /// Wer sich was wünscht: Aussehen, Farbnummer und Name.
  final Map<String, List<(LookDef, int, String)>> leute;

  /// So viele sitzen gerade am Tisch.
  final int da;

  /// Der eigene Wunsch.
  final String? meins;
  final void Function(Partyspiel p) onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, platz) {
          final breit = MRahmen.doppelseite(context);
          final spalten = (platz.maxWidth / (breit ? 160 : 104)).floor().clamp(2, 5);
          final b = (platz.maxWidth - (spalten - 1) * MMass.s8) / spalten;
          return Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [for (final p in spiele) SizedBox(width: b, child: AkteThema(akte: p.akte, child: Builder(builder: (context) => _karte(context, p, b))))]);
        },
      );

  Widget _karte(BuildContext context, Partyspiel p, double b) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    final wer = leute[p.id] ?? const [], an = meins == p.id;
    final passt = da <= RundenKapitel.plaetze(p.id), fehlen = p.ab - da;
    final hinweis = !passt ? l.treff_bis(RundenKapitel.plaetze(p.id)) : (fehlen > 0 ? l.treff_ab(p.ab) : null);
    final gesicht = b * 0.24;
    return Semantics(
      button: true,
      selected: an,
      label: [p.titel(l), ?hinweis, for (final w in wer) w.$3].join(', '),
      excludeSemantics: true,
      child: Material(
        color: an ? f.flaecheHoch : f.flaeche,
        shape: RoundedRectangleBorder(side: BorderSide(color: an ? f.papier : f.linie, width: an ? 3 : 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('wunsch-${p.id}'),
          onTap: () => onTap(p),
          child: Opacity(
            opacity: passt ? 1 : 0.45,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(6, 8, 6, 0), child: SizedBox(height: b * 0.52, child: Image.asset(p.motiv, cacheWidth: (b * 2.5).round(), fit: BoxFit.contain))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
                  child: SizedBox(height: b * 0.17, child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.titel(l), maxLines: 1, style: s.marke.copyWith(color: f.papier, fontSize: b * 0.15)))),
                ),
                SizedBox(
                  height: gesicht + 8,
                  child: wer.isEmpty
                      ? Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(hinweis ?? '', style: s.leise.copyWith(fontSize: 14, height: 1))))
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              for (final (look, farbe, name) in wer) Padding(padding: const EdgeInsets.symmetric(horizontal: 1.5), child: TweenAnimationBuilder<double>(
                                key: ValueKey('wer-$name-$farbe'),
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 380),
                                curve: Curves.easeOutBack,
                                builder: (context, t, child) => Transform.scale(scale: t, child: child),
                                child: RundenBild(look: look, farbe: farbe, groesse: gesicht),
                              )),
                            ]),
                          ),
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

/// Das Plakatmotiv eines Partyspiels über dem Titel. Am PC steht es neben dem Inhalt.
class Spielmotiv extends StatelessWidget {
  const Spielmotiv(this.spiel, {super.key});
  final Partyspiel spiel;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    return Align(
      alignment: Alignment.topCenter,
      child: FractionallySizedBox(
        // Darunter beginnt der Titel, und nach unten läuft das Bild ins Dunkel aus.
        heightFactor: breit ? 0.78 : 0.73,
        child: Padding(padding: EdgeInsets.fromLTRB(16, breit ? 0 : 16, 16, 0), child: Image.asset(spiel.motiv, fit: BoxFit.contain, alignment: breit ? Alignment.bottomCenter : Alignment.center)),
      ),
    );
  }
}
