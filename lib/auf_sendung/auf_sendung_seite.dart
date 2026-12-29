import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../detektei/schreibtisch.dart' show GanzeWorte;
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'bandpost.dart';
import 'bausteine.dart';
import 'ding_bild.dart';
import 'kurzkrimi.dart';
import 'kurzplan.dart';
import 'regie.dart';
import 'runde.dart';
import 'schreib_seite.dart';
import 'sendung_seite.dart';
import 'stueck.dart';
import 'uebung.dart';
import 'uebung_seite.dart';

/// Auf Sendung (Route `/auf-sendung`): Live-Hörspiele, eines nach dem anderen.
class AufSendungSeite extends StatefulWidget {
  const AufSendungSeite({super.key, this.los = false, this.heute = false, this.fall, this.band, this.von, required this.zurueck});

  /// Gleich in die nächste Folge, die noch nicht gelaufen ist.
  final bool los;

  /// Gleich in den Kurzkrimi des Tages, sobald die erste Folge gelaufen ist.
  final bool heute;

  /// Ein Fall, den jemand geschrieben und geschickt hat ([Kurzplan.code]), und wer.
  final String? fall, von;

  /// Ein Mitschnitt, den jemand geschickt hat ([Bandpost.code]).
  final String? band;
  final String zurueck;

  @override
  State<AufSendungSeite> createState() => _AufSendungSeiteState();
}

class _AufSendungSeiteState extends State<AufSendungSeite> with Inhaltholer<AufSendungSeite> {
  Programm? _programm;
  Zettel? _zettel;
  Kurzbuch? _kurzbuch;

  /// Die kurze Folge, die gerade läuft.
  Folge? _kurz;
  int? _offen;

  /// Der geschickte Mitschnitt, der gerade läuft.
  (Folge, List<Tonstelle>)? _band;
  bool _uebt = false, _schreibt = false;

  /// Wie viele an diesem Gerät am Tisch stehen.
  int _leute = 1;

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  Future<void> _lade() async {
    final (p, z, k) = await (Programm.laden(), Zettel.laden(), Kurzbuch.laden()).wait;
    if (!mounted) return;
    setState(() {
      _programm = p;
      _zettel = z;
      _kurzbuch = k;
      if (widget.los) _offen = _naechste(p, context.read<MetaStore>().sendungen);
      if (widget.heute && context.read<MetaStore>().sendungen.isNotEmpty) _kurz = k.folge(Kurzbuch.desTages(Nachtkalender.heute));
      if (widget.fall case final code?) _spieleFall(Kurzplan.ausText(code, k), von: widget.von);
      if (widget.band case final code?) _spieleBand(code);
    });
    if (widget.band != null && _band == null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? unawaited(_bandFremd()) : null);
    if (widget.fall != null && _kurz == null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? unawaited(_frageCode(widget.fall)) : null);
  }

  /// Der Name kommt aus einem Link: kurz und in einer Zeile.
  static String _name(String? von) => (von ?? '').replaceAll(RegExp(r'\s+'), ' ').trim().characters.take(20).toString();

  void _spieleBand(String code) {
    final p = _programm!, nr = Bandpost.nummer(code);
    if (nr == null || nr < 1) return;
    try {
      final f = nr <= Programm.anzahl ? p.folgen[nr - 1] : _kurzbuch!.folge(nr);
      if (Bandpost.lies(code, f, p.fuer(f)) case final band?) _band = (f, band);
    } catch (_) {
      // Eine Nummer, zu der es keinen Fall gibt.
    }
  }

  Future<void> _bandFremd() => showDialog<void>(
        context: context,
        builder: (context) {
          final l = L.of(context);
          return MKarteikartenDialog(
            titel: l.send_band_fremd,
            text: l.send_band_fremd_text,
            aktionen: [MKnopf(text: l.send_weiter, onPressed: () => Navigator.of(context).pop())],
          );
        },
      );

  /// Wer ein Band gehört hat, will es selbst versuchen: dieselbe Folge, wenn sie schon offen ist, sonst die nächste.
  void _nachBand(Folge f) {
    final p = _programm!, da = context.read<MetaStore>().sendungen, n = _naechste(p, da);
    Klang.instanz.spiele('bandtaste');
    setState(() {
      _band = null;
      if (f.kurz) {
        _kurz = f;
      } else {
        _offen = da.containsKey(f.id) || n == null ? f.nr - 1 : n;
      }
    });
  }

  void _spieleFall(Kurzplan? p, {String? von}) {
    if (p == null) return;
    final wer = _name(von);
    _kurz = _kurzbuch!.folge(p.nummer, unter: wer.isEmpty ? Satz.leer : Satz(lookupL(const Locale('de')).send_fall_von(wer), lookupL(const Locale('en')).send_fall_von(wer)));
  }

  /// Fragt nach dem Code eines geschickten Falls; [schon] war keiner.
  Future<void> _frageCode([String? schon]) async {
    final p = await showDialog<Object>(context: context, builder: (_) => _CodeDialog(buch: _kurzbuch!, schon: schon));
    if (p == null || !mounted) return;
    Klang.instanz.spiele('bandtaste');
    setState(() => p is Kurzplan ? _spieleFall(p) : _spieleBand('$p'));
    if (p is String && _band == null) await _bandFremd();
  }

  void _schreibe(bool an) {
    Klang.instanz.spiele('bandtaste');
    setState(() {
      _kurz = null;
      _schreibt = an;
    });
  }

  static int? _naechste(Programm p, Map<String, int> da) {
    final i = p.folgen.indexWhere((f) => !da.containsKey(f.id));
    return i < 0 ? null : i;
  }

  void _oeffne(int i) {
    Klang.instanz.spiele('bandtaste');
    setState(() => _offen = i);
  }

  void _oeffneKurz([int? nr]) {
    Klang.instanz.spiele('bandtaste');
    setState(() => _kurz = _kurzbuch!.folge(nr ?? Kurzbuch.lose(math.Random().nextInt(900000))));
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'auf_sendung', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final p = _programm;
    if (p == null) return wartebild(() => context.go(widget.zurueck));
    if (_band case (final f, final band)?) {
      final wer = _name(widget.von), l = L.of(context);
      return SendungSeite(
        key: const ValueKey('band'),
        programm: p,
        folge: f,
        marke: wer.isEmpty ? l.send_band : l.send_band_von(wer),
        neu: () => Bandsendung(f, p.fuer(f), Sprecher([f.band, 'sendung_stegreif']), band, dinge: p.dingeFuer(f)),
        ende: (context, nochmal) => _Bandende(folge: f, von: wer, onSelbst: () => _nachBand(f), onNochmal: nochmal, onZu: () => setState(() => _band = null)),
        onZu: () => setState(() => _band = null),
      );
    }
    if (_offen case final i?) {
      return SendungSeite(
        key: ValueKey(p.folgen[i].id),
        programm: p,
        folge: p.folgen[i],
        geduld: context.read<MetaStore>().sendungGeduldig,
        plan: _leute == 1 ? null : _plan(context, p.folgen[i]),
        onWeiter: i + 1 < p.folgen.length ? () => _oeffne(i + 1) : null,
        onZu: () => setState(() => _offen = null),
      );
    }
    if (_kurz case final f?) {
      return SendungSeite(
        key: ValueKey(f.id),
        programm: p,
        folge: f,
        geduld: context.read<MetaStore>().sendungGeduldig,
        plan: _leute == 1 ? null : _plan(context, f),
        // Wer einen Fall geschickt bekam, schreibt am besten gleich zurück.
        weiter: !Kurzbuch.istEigen(f.nr) ? null : (_schreibt ? L.of(context).send_schreib_weiter : L.of(context).send_fall_selbst),
        onWeiter: Kurzbuch.istEigen(f.nr) ? () => _schreibe(true) : _oeffneKurz,
        onZu: () => setState(() => _kurz = null),
      );
    }
    if (_schreibt) return SchreibSeite(programm: p, buch: _kurzbuch!, onProbe: (plan) => setState(() => _spieleFall(plan)), onZu: () => _schreibe(false));
    if (_uebt) return UebungSeite(programm: p, zettel: _zettel!, onZu: () => setState(() => _uebt = false));
    return _uebersicht(context, p);
  }

  /// Jede Woche rückt man einen Platz weiter.
  Sitzplan _plan(BuildContext context, Folge f) {
    final l = L.of(context), namen = [l.send_blau, l.send_gelb, l.send_gruen, l.send_rosa];
    return Sitzplan.fuer(f, [for (var i = 0; i < _leute; i++) (id: '$i', name: namen[i])], ab: f.nr - 1);
  }

  Widget _uebersicht(BuildContext context, Programm p) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), meta = context.watch<MetaStore>();
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), da = meta.sendungen, naechste = _naechste(p, da);
    // Die zweite Staffel steht oben, sobald sie läuft; vorher verrät das Heft nur, dass es sie gibt.
    final zweite = da.containsKey(p.folgen[Programm.staffel - 1].id);
    Widget folgen(int ab, int bis) => LayoutBuilder(
          builder: (context, box) {
            final spalten = box.maxWidth >= 860 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 24) / spalten;
            return Wrap(
              spacing: 24,
              runSpacing: breit ? 20 : 12,
              children: [
                for (var i = ab; i < bis; i++)
                  SizedBox(
                    width: b,
                    child: _Folgenkarte(folge: p.folgen[i], dinge: p.dinge, sterne: da[p.folgen[i].id], breit: breit, dran: i == naechste, onTap: i == 0 || da.containsKey(p.folgen[i].id) || da.containsKey(p.folgen[i - 1].id) ? () => _oeffne(i) : null),
                  ),
              ],
            );
          },
        );
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.send_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        Text(l.send_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
        const SizedBox(height: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.send_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 14),
        if (naechste != null) MKnopf(key: const ValueKey('send-beginnen'), text: l.send_beginnen, icon: Icons.mic_rounded, onPressed: () => _oeffne(naechste)),
        const SizedBox(height: 10),
        SendeSchalter(key: const ValueKey('send-geduld'), titel: l.send_geduld, text: l.send_geduld_text, breit: breit, wert: meta.sendungGeduldig, onChanged: (v) => meta.sendungGeduldig = v),
      ],
    );
    final leute = _Leute(
      breit: breit,
      leute: _leute,
      onLeute: (n) {
        Klang.instanz.spiele('bandtaste');
        setState(() => _leute = n);
      },
      onGeraete: () => context.go(Routes.sendungsrundeTreffen(naechste == null ? 1 : naechste + 1)),
    );
    final kurz = _Kurzkarte(
      breit: breit,
      heute: meta.kurzkrimis[Nachtkalender.kennung(Nachtkalender.heute)],
      serie: Nachtkalender.serie(meta.kurzkrimis),
      geloest: meta.kurzkrimisGeloest,
      onHeute: da.isEmpty ? null : () => _oeffneKurz(Kurzbuch.desTages(Nachtkalender.heute)),
      onNoch: _oeffneKurz,
    );
    final uebung = _Karte(
      breit: breit,
      marke: meta.uebungRekord > 0 ? l.send_uebung_rekord(meta.uebungRekord) : '',
      titel: l.send_uebung,
      text: da.isEmpty ? l.send_uebung_zu : l.send_uebung_text,
      zu: da.isEmpty,
      knoepfe: [
        MKnopf(
          key: const ValueKey('send-uebung'),
          text: l.send_uebung_los,
          art: MKnopfArt.zweit,
          icon: Icons.back_hand_rounded,
          onPressed: () {
            Klang.instanz.spiele('bandtaste');
            setState(() => _uebt = true);
          },
        ),
      ],
    );
    final schreiben = _Karte(
      breit: breit,
      titel: l.send_schreib,
      text: l.send_schreib_karte,
      knoepfe: [
        MKnopf(key: const ValueKey('send-schreiben'), text: l.send_schreib_los, art: MKnopfArt.zweit, icon: Icons.edit_note_rounded, onPressed: () => _schreibe(true)),
        MKnopf(key: const ValueKey('send-code'), text: l.send_fall_oeffnen, art: MKnopfArt.leise, icon: Icons.password_rounded, onPressed: () => unawaited(_frageCode())),
      ],
    );
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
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
                        if (breit) ExcludeSemantics(child: Image.asset('assets/plakate/auf_sendung.webp', height: 300, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                        ZuKnopf(onZu: () => context.go(widget.zurueck)),
                      ],
                    ),
                    SizedBox(height: breit ? 26 : 16),
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 24, children: [Expanded(child: kurz), Expanded(child: leute)]))
                    else ...[leute, const SizedBox(height: 12), kurz],
                    SizedBox(height: breit ? 20 : 12),
                    if (breit)
                      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 24, children: [Expanded(child: uebung), Expanded(child: schreiben)]))
                    else ...[schreiben, const SizedBox(height: 12), uebung],
                    SizedBox(height: breit ? 20 : 12),
                    if (zweite) ...[_Staffelkopf(breit: breit, offen: true), SizedBox(height: breit ? 14 : 8), folgen(Programm.staffel, p.folgen.length), SizedBox(height: breit ? 34 : 22)],
                    if (zweite) Semantics(header: true, child: Text(l.send_staffel1, style: s.ueberschrift.copyWith(fontSize: breit ? 40 : 28, height: 1.1))),
                    if (zweite) SizedBox(height: breit ? 14 : 8),
                    folgen(0, Programm.staffel),
                    if (!zweite) ...[SizedBox(height: breit ? 34 : 22), _Staffelkopf(breit: breit, offen: false)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wie viele Leute an diesem Gerät am Tisch stehen, und der Weg zu eigenen Geräten.
class _Leute extends StatelessWidget {
  const _Leute({required this.breit, required this.leute, required this.onLeute, required this.onGeraete});
  final bool breit;
  final int leute;
  final ValueChanged<int> onLeute;
  final VoidCallback onGeraete;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.send_leute, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var n = 1; n <= 4; n++)
                  Semantics(
                    button: true,
                    selected: n == leute,
                    label: l.send_leute_zahl(n),
                    excludeSemantics: true,
                    onTap: () => onLeute(n),
                    child: MTipp(
                      key: ValueKey('send-leute-$n'),
                      onTap: () => onLeute(n),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: n == leute ? f.akzent.withValues(alpha: 0.3) : f.grund.withValues(alpha: 0.35), borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)), border: Border.all(color: n == leute ? f.akzentHell : f.linieStark, width: n == leute ? 2 : 1)),
                        child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [for (var i = 0; i < n; i++) SitzZeichen(i, groesse: breit ? 26 : 22)]),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(leute == 1 ? l.send_leute_allein : l.send_leute_text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28)),
            const SizedBox(height: 14),
            MKnopf(key: const ValueKey('send-geraete'), text: l.send_geraete, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: onGeraete),
            const SizedBox(height: 6),
            Text(l.send_geraete_text, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.28)),
          ],
        ),
      ),
    );
  }
}

/// „Nebel in drei Minuten“: der Fall von heute, und danach so viele, wie man will.
class _Kurzkarte extends StatelessWidget {
  const _Kurzkarte({required this.breit, required this.heute, required this.serie, required this.geloest, required this.onHeute, required this.onNoch});
  final bool breit;

  /// Die Sterne von heute.
  final int? heute;
  final int serie, geloest;
  final VoidCallback? onHeute;
  final VoidCallback onNoch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onHeute == null;
    final stand = [if (geloest > 0) l.send_kurz_stand(geloest), if (serie > 1) l.ohr_serie(serie)].join(', ');
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stand.isNotEmpty) Text(stand, style: s.marke.copyWith(fontSize: breit ? 17.5 : 15)),
            Row(
              children: [
                Expanded(child: Semantics(header: true, child: Text(l.send_kurz, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null)))),
                if (heute == 4) Icon(Icons.mic_rounded, color: const Color(0xFFF0C24B), size: breit ? 26 : 22),
                if (heute case final n?) Sterne(math.min(3, n), groesse: breit ? 26 : 22),
              ],
            ),
            const SizedBox(height: 3),
            Text(zu ? l.send_kurz_zu : l.send_kurz_text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
            if (!zu) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MKnopf(key: const ValueKey('send-kurz-heute'), text: l.send_kurz_heute, art: heute == null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.today_rounded, onPressed: onHeute),
                  MKnopf(key: const ValueKey('send-kurz-noch'), text: l.send_kurz_noch, art: heute == null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.shuffle_rounded, onPressed: onNoch),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Was es zwischen den Sendungen zu tun gibt: die Fingerübung, der eigene Fall.
class _Karte extends StatelessWidget {
  const _Karte({required this.breit, this.marke = '', required this.titel, required this.text, this.zu = false, required this.knoepfe});
  final bool breit, zu;
  final String marke, titel, text;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (marke.isNotEmpty) Text(marke, style: s.marke.copyWith(fontSize: breit ? 17.5 : 15)),
            Semantics(header: true, child: Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null))),
            const SizedBox(height: 3),
            Text(text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
            if (!zu) Padding(padding: const EdgeInsets.only(top: 12), child: Wrap(spacing: 8, runSpacing: 8, children: knoepfe)),
          ],
        ),
      ),
    );
  }
}

/// Nimmt den Code eines geschickten Falls oder gleich den ganzen Link.
/// Nach einem geschickten Mitschnitt: Jetzt du.
class _Bandende extends StatelessWidget {
  const _Bandende({required this.folge, required this.von, required this.onSelbst, required this.onNochmal, required this.onZu});
  final Folge folge;
  final String von;
  final VoidCallback onSelbst, onNochmal, onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(breit ? 32 : 18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(spacing: 10, children: [for (final d in folge.tisch.take(breit ? 7 : 5)) DingBild(d, groesse: breit ? 76 : 52)]),
              const SizedBox(height: 16),
              Text(von.isEmpty ? folge.titel.text : '${folge.titel.text}, ${l.send_band_von(von)}', style: s.marke.copyWith(fontSize: breit ? 19 : 16, color: f.akzentHell)),
              Semantics(header: true, child: GanzeWorte(l.send_band_ende, style: s.ueberschrift.copyWith(fontSize: breit ? 60 : 38, height: 1.05))),
              const SizedBox(height: 10),
              Text(l.send_band_ende_text, style: s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.34)),
              const SizedBox(height: 22),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MKnopf(key: const ValueKey('band-selbst'), text: l.send_band_selbst, icon: Icons.mic_rounded, onPressed: onSelbst),
                  MKnopf(key: const ValueKey('band-nochmal'), text: l.send_band_nochmal, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: onNochmal),
                  MKnopf(text: l.send_alle, art: MKnopfArt.leise, onPressed: onZu),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog({required this.buch, this.schon});
  final Kurzbuch buch;
  final String? schon;

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  late final _feld = TextEditingController(text: widget.schon);
  late bool _falsch = widget.schon != null;

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  void _los() {
    // Auch der Link zu einem Mitschnitt darf hier hinein.
    final Object? p = Bandpost.ausText(_feld.text) ?? Kurzplan.ausText(_feld.text, widget.buch);
    p == null ? setState(() => _falsch = true) : Navigator.of(context).pop(p);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MKarteikartenDialog(
      titel: l.send_fall_oeffnen,
      text: _falsch ? l.send_fall_falsch : l.send_fall_frage,
      inhalt: Semantics(
        label: l.send_fall_feld,
        child: TextField(
          key: const ValueKey('fall-code'),
          controller: _feld,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          style: s.text.copyWith(fontSize: 21, letterSpacing: 1.5),
          cursorColor: f.akzent,
          decoration: InputDecoration(hintText: l.send_fall_feld, hintStyle: s.text.copyWith(fontSize: 19, color: f.papierLeise.withValues(alpha: 0.7)), filled: true, fillColor: f.flaeche.withValues(alpha: 0.8), contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12)),
          onSubmitted: (_) => _los(),
        ),
      ),
      aktionen: [
        MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: () => Navigator.of(context).pop()),
        MKnopf(key: const ValueKey('fall-los'), text: l.send_fall_los, icon: Icons.mic_rounded, onPressed: _los),
      ],
    );
  }
}

/// Die Überschrift der zweiten Staffel im Programmheft: Fräulein Fips mit Hut und Koffern.
class _Staffelkopf extends StatelessWidget {
  const _Staffelkopf({required this.breit, required this.offen});
  final bool breit, offen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 22 : 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text(l.send_staffel2, style: s.ueberschrift.copyWith(fontSize: breit ? 40 : 28, height: 1.1))),
                  const SizedBox(height: 2),
                  Text(l.send_staffel2_unter, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.25, color: f.akzentHell)),
                  const SizedBox(height: 8),
                  ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.send_staffel2_text, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.32))),
                  if (!offen) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.send_staffel2_zu, style: s.leise.copyWith(fontSize: breit ? 18 : 15.5, height: 1.28))),
                ],
              ),
            ),
            if (breit) ...[
              const SizedBox(width: 18),
              for (final d in const ['kokos', 'blech', 'saege']) Padding(padding: const EdgeInsets.only(left: 6), child: DingBild(d, groesse: 84)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ein Eintrag im Programmheft: wann, was, und was dabei auf dem Tisch liegt.
class _Folgenkarte extends StatelessWidget {
  const _Folgenkarte({required this.folge, required this.dinge, required this.sterne, required this.breit, required this.dran, required this.onTap});
  final Folge folge;
  final Map<String, Dingname> dinge;
  final int? sterne;
  final bool breit, dran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onTap == null, g = breit ? 48.0 : 38.0;
    final stand = switch (sterne) { null => '', 4 => ', ${l.send_gold}', final n => ', $n' };
    return Semantics(
      button: true,
      enabled: !zu,
      excludeSemantics: true,
      onTap: onTap,
      label: '${l.send_folge(folge.nr)}, ${folge.datum.text}. ${folge.titel.text}. ${zu ? l.send_zu(folge.nr - 1) : folge.unter.text}$stand',
      child: MTipp(
        key: ValueKey('folge-${folge.nr}'),
        onTap: onTap,
        child: MTafelGrund(
          rand: dran ? f.akzent : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: breit ? 176 : 0),
            child: Padding(
              padding: EdgeInsets.all(breit ? 20 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('${l.send_folge(folge.nr)}, ${folge.datum.text}', style: s.marke.copyWith(fontSize: breit ? 17.5 : 15))),
                      if (sterne == 4) Icon(Icons.mic_rounded, color: const Color(0xFFF0C24B), size: breit ? 26 : 22),
                      if (sterne case final n?) Sterne(math.min(3, n), groesse: breit ? 24 : 20),
                    ],
                  ),
                  Text(folge.titel.text, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.1, color: zu ? f.papierLeise : null)),
                  const SizedBox(height: 3),
                  Text(zu ? l.send_zu(folge.nr - 1) : folge.unter.text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
                  if (!zu) ...[
                    const SizedBox(height: 10),
                    Wrap(spacing: 4, runSpacing: 4, children: [for (final d in folge.tisch) DingBild(d, groesse: g)]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
