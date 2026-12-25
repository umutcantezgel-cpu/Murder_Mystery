import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../geschichte/abzeichen.dart' show Abzeichen, AbzeichenZeilen, neueAbzeichen;
import '../kabinett/verschicken.dart' show gibWeiter;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'bandpost.dart';
import 'ding_bild.dart';
import 'kurzkrimi.dart';
import 'post.dart';
import 'regie.dart';
import 'runde.dart';
import 'studio_bild.dart';
import 'stueck.dart';
import 'tisch.dart';
import 'tisch_bild.dart';

/// Eine Folge, live: oben das Studio, dann das Manuskript, unten der Tisch.
class SendungSeite extends StatefulWidget {
  const SendungSeite({super.key, required this.programm, required this.folge, this.geduld = false, this.onWeiter, this.weiter, required this.onZu, this.regie, this.plan, this.neu, this.stimmen, this.ende, this.marke});
  final Programm programm;
  final Folge folge;
  final bool geduld;
  final VoidCallback? onWeiter;

  /// Was auf dem Knopf nach dem Schluss steht; ohne Angabe die nächste Folge.
  final String? weiter;
  final VoidCallback onZu;

  /// Für Bilder und Proben: eine Regie, die schon läuft.
  final Regie? regie;

  /// Wer was macht, wenn mehrere am Tisch stehen.
  final Sitzplan? plan;

  /// Führt woanders jemand Regie, oder hören andere Geräte mit, kommt der Vorgang von dort (`runde_seite.dart`).
  final Vorgang Function()? neu;

  /// Wen die Leute an den anderen Geräten verdächtigen.
  final Map<String, String> Function()? stimmen;

  /// Was nach dem Schluss statt der Sterne kommt, wenn niemand hier selbst gesendet hat.
  final Widget Function(BuildContext context, VoidCallback nochmal)? ende;

  /// Steht über dem Titel statt Folge und Datum.
  final String? marke;

  @override
  State<SendungSeite> createState() => _SendungSeiteState();
}

const _papier = Color(0xFFF4ECD8), _tinte = Color(0xFF2A211B), _leise = Color(0xFF75675A), _rot = Color(0xFFB3261E), _hand = Color(0xFF233F7A);

class _SendungSeiteState extends State<SendungSeite> {
  late Vorgang _r;
  late final AppLifecycleListener _ruht;
  Wiedergabe? _band;
  List<Brief> _briefe = const [];
  Set<Abzeichen> _abzeichen = const {};
  bool _gemerkt = false;

  Folge get _f => widget.folge;

  @override
  void initState() {
    super.initState();
    _r = widget.regie ?? _neuerVorgang();
    _r.addListener(_neu);
    _ruht = AppLifecycleListener(onHide: () => _r.leitet ? _r.halte(true) : null);
    unawaited(_lade());
  }

  Vorgang _neuerVorgang() => widget.neu?.call() ?? Regie(_f, widget.programm.fuer(_f), Sprecher([_f.band, 'sendung_stegreif']), geduld: widget.geduld, dinge: widget.plan?.tisch);

  Future<void> _lade() async {
    Klang.instanz.musikSpielen(null);
    if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
    if (!mounted) return;
    unawaited(_r.tisch.laden());
    if (_r case final Regie r when widget.regie == null) unawaited(r.beginne());
    if (_r case final Bandsendung b) unawaited(b.beginne());
  }

  @override
  void dispose() {
    _ruht.dispose();
    _band?.dispose();
    _r
      ..removeListener(_neu)
      ..dispose();
    _r.sprecher.dispose();
    super.dispose();
  }

  void _neu() {
    if (!mounted) return;
    if (_r.akt == Akt.vor) _gemerkt = false;
    if ((_r.akt == Akt.nach || _r.akt == Akt.fertig) && !_gemerkt && widget.ende == null) {
      _gemerkt = true;
      _briefe = hoererpost(widget.programm.post, _r);
      final meta = context.read<MetaStore>();
      _abzeichen = neueAbzeichen(meta, () => _f.kurz ? meta.merkeKurzkrimi(_f.nr, Kurzbuch.tag(_f.nr), _r.sterne, gold: _r.gold, geloest: _r.richtig) : meta.merkeSendung(_f.id, _r.sterne, gold: _r.gold));
    }
    setState(() {});
  }

  void _nochmal() {
    _band?.dispose();
    _band = null;
    final alt = _r..removeListener(_neu);
    setState(() {
      _gemerkt = false;
      _r = _neuerVorgang()..addListener(_neu);
    });
    alt.dispose();
    alt.sprecher.dispose();
    unawaited(_lade());
  }

  bool get _spielbar => _r.spielbar && _r.akt != Akt.fertig && !_r.haelt;

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is KeyRepeatEvent) return KeyEventResult.ignored;
    final t = e.logicalKey;
    if (t == LogicalKeyboardKey.keyP && e is KeyDownEvent && _r.rot) {
      _r.halte(!_r.haelt);
      return KeyEventResult.handled;
    }
    return _spielbar && tischTaste(e, _r.tisch, widget.plan?.meine) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        autofocus: true,
        skipTraversal: true,
        onKeyEvent: _taste,
        child: MHintergrund(
          child: Padding(
            padding: EdgeInsets.fromLTRB(rand.left, rand.top, rand.right, rand.bottom),
            child: LayoutBuilder(
              builder: (context, box) {
                final weit = box.maxWidth > box.maxHeight * 1.15 && box.maxWidth > 640;
                if (_r.akt == Akt.fertig) return widget.ende?.call(context, _nochmal) ?? _ende(context, weit);
                return weit ? _weit(context, box) : _hoch(context, box);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _studio(bool gross) => Studiobild(folge: _f, ensemble: widget.programm.ensemble, spricht: switch (_r.spricht) { final s? => _f.stimme(s.rolle), null => null }, rot: _r.rot, gross: gross, poldiFehlt: _poldiFehlt);

  /// In Folge 19 kommt er erst mitten in der Sendung zur Tür herein.
  bool get _poldiFehlt => _f.nr == 19 && (_r.akt == Akt.vor || _r.akt == Akt.sendung && !_r.zeilen.take(_r.stelle + 1).any((z) => z is Einsatzzeile && z.vonAlleine));

  Widget _tisch(BuildContext context) {
    final e = _r.einsatz;
    return IgnorePointer(
      ignoring: !_spielbar,
      child: TischBild(
        tisch: _r.tisch,
        namen: widget.programm.dingeFuer(_f),
        zeige: e == null || e.ding.isEmpty || !(_f.nr == 1 || _r.frist < 0.5) ? null : e.ding,
        daempfe: e?.art == Einsatzart.aus ? e!.ding : null,
        ziffern: mitTastatur,
        erklaere: _r.akt == Akt.vor,
        plan: widget.plan?.ich == null ? widget.plan : null,
        nur: widget.plan?.meine,
      ),
    );
  }

  Widget _weit(BuildContext context, BoxConstraints box) {
    final niedrig = box.maxHeight < 520, p = niedrig ? 8.0 : 18.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(p, niedrig ? 4 : 10, p, p),
      child: Column(
        children: [
          _kopf(context, !niedrig),
          SizedBox(height: niedrig ? 4 : 10),
          Expanded(
            flex: 60,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: niedrig ? 46 : 56, child: _studio(true)),
                SizedBox(width: p),
                Expanded(flex: niedrig ? 54 : 44, child: _blatt(context, !niedrig)),
              ],
            ),
          ),
          SizedBox(height: niedrig ? 6 : 12),
          Expanded(flex: niedrig ? 44 : 34, child: _tisch(context)),
        ],
      ),
    );
  }

  Widget _hoch(BuildContext context, BoxConstraints box) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
        child: Column(
          children: [
            _kopf(context, false),
            const SizedBox(height: 4),
            SizedBox(height: math.min(box.maxHeight * 0.2, box.maxWidth * 0.44), child: _studio(false)),
            const SizedBox(height: 8),
            Expanded(flex: 52, child: _blatt(context, false)),
            const SizedBox(height: 8),
            Expanded(flex: 46, child: _tisch(context)),
          ],
        ),
      );

  Widget _kopf(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return Row(
      children: [
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.marke ?? (_f.kurz ? [_f.datum.text, if (_f.unter.text.isNotEmpty) _f.unter.text].join(', ') : '${l.send_folge(_f.nr)}, ${_f.datum.text}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: s.marke.copyWith(fontSize: breit ? 17 : 14)),
              Semantics(header: true, child: Text(_f.titel.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 22, height: 1.1))),
            ],
          ),
        ),
        if (_r.rot)
          IconButton(
            key: const ValueKey('send-pause'),
            onPressed: () => _r.halte(!_r.haelt),
            icon: Icon(_r.haelt ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 28),
            tooltip: _r.haelt ? l.send_fortsetzen : l.send_pause,
            style: IconButton.styleFrom(foregroundColor: f.papier, backgroundColor: f.grund.withValues(alpha: 0.6), minimumSize: const Size.square(MMass.tippflaeche)),
          ),
        const SizedBox(width: 6),
        ZuKnopf(onZu: widget.onZu),
      ],
    );
  }

  /// Das Blatt Papier: Manuskript, Täterfrage oder Pause.
  Widget _blatt(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    final innen = _r.haelt
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l.send_pause, style: s.ueberschrift.copyWith(fontSize: breit ? 40 : 28, color: _tinte)),
              const SizedBox(height: 6),
              Text(l.send_pause_text, textAlign: TextAlign.center, style: s.kursiv.copyWith(fontSize: breit ? 20 : 17, color: _leise)),
              const SizedBox(height: 16),
              MKnopf(key: const ValueKey('send-weiter'), text: l.send_fortsetzen, icon: Icons.play_arrow_rounded, onPressed: () => _r.halte(false)),
            ],
          )
        : _r.akt == Akt.frage
            ? _frage(context, breit)
            : _Manuskript(regie: _r, plan: widget.plan, folge: _f, ensemble: widget.programm.ensemble, dinge: widget.programm.dingeFuer(_f), breit: breit, tastatur: mitTastatur && _r.spielbar);
    return DecoratedBox(
      decoration: const BoxDecoration(color: _papier, borderRadius: BorderRadius.all(Radius.circular(MMass.r6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _r.haelt ? Center(child: SingleChildScrollView(padding: const EdgeInsets.all(12), child: innen)) : innen),
          if (_r.leitet && (_r.akt == Akt.vor || _r.akt == Akt.nach))
            Padding(
              padding: EdgeInsets.fromLTRB(breit ? 18 : 10, 0, breit ? 18 : 10, breit ? 14 : 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _r.akt == Akt.nach
                    ? MKnopf(key: const ValueKey('send-schluss'), text: l.send_weiter, art: MKnopfArt.zweit, icon: Icons.arrow_forward_rounded, onPressed: _r.ueberspringe)
                    : MKnopf(key: const ValueKey('send-licht'), text: _r.bereit ? l.send_licht : l.send_gerede, art: _r.bereit ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.radio_button_checked_rounded, onPressed: _r.aufSendung),
              ),
            ),
        ],
      ),
    );
  }

  Widget _frage(BuildContext context, bool breit) {
    final s = MSchrift.von(context), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.28, color: _tinte);
    final jetzt = _r.spricht;
    return SingleChildScrollView(
      padding: EdgeInsets.all(breit ? 18 : 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(_f.frage.text, style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 24, height: 1.1, color: _rot))),
          if (widget.plan case final p? when p.sitze.length > 1) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_r.leitet ? L.of(context).send_wahl_runde : L.of(context).send_wahl_gast, style: text.copyWith(color: _leise))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, name) in _f.verdacht)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MKnopf(key: ValueKey('wer-$id'), text: name.text, art: _r is Nebenstelle && (_r as Nebenstelle).meineStimme != id ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: () => _r.waehle(id)),
                    // Wen die anderen verdächtigen.
                    if (widget.plan case final p? when widget.stimmen != null || _r is Nebenstelle)
                      SizedBox(
                        height: 26,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (i, x) in p.sitze.indexed)
                              if ((_r is Nebenstelle ? (_r as Nebenstelle).stimmen : widget.stimmen!())[x.id] == id) Padding(padding: const EdgeInsets.all(2), child: SitzZeichen(i, groesse: 22)),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
          // Unter den Namen, damit sie nicht wegrutschen, während jemand spricht.
          if (jetzt != null) ...[
            const SizedBox(height: 14),
            _Sagt(rede: jetzt, name: widget.programm.ensemble.stimmen[_f.stimme(jetzt.rolle)]!.name.text, groesse: breit ? 19 : 16.5, farbe: _tinte),
          ],
          const SizedBox(height: 16),
          _gehoert(context, breit, text),
        ],
      ),
    );
  }

  /// Alle Einsätze der Reihe nach, so wie sie zu hören waren. Ein Tipp spielt sie noch einmal.
  Widget _gehoert(BuildContext context, bool breit, TextStyle text) {
    final l = L.of(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.send_gehoert, style: s.zwischentitel.copyWith(fontSize: breit ? 23 : 19, color: _tinte)),
        Text(l.send_gehoert_text, style: text.copyWith(fontSize: breit ? 16 : 14.5, color: _leise)),
        const SizedBox(height: 4),
        for (final w in _r.wertungen)
          if (w.zeile.art != Einsatzart.aus)
            InkWell(
              onTap: w.zeile.ding.isEmpty ? null : () => unawaited(_vorspielen(w)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox.square(dimension: breit ? 40 : 34, child: w.zeile.ding.isEmpty ? Icon(w.zeile.art == Einsatzart.still ? Icons.front_hand_outlined : Icons.shuffle_rounded, color: _leise) : DingBild(w.zeile.ding, groesse: breit ? 40 : 34)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(w.zeile.text.text, style: text)),
                    if (w.zeile.art == Einsatzart.mal && w.zeile.mal > 1) Text('×${w.zeile.mal}', style: s.marke.copyWith(fontSize: breit ? 18 : 16, color: _rot)),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  int _probe = 0;
  Future<void> _vorspielen(Wertung w) async {
    final meine = ++_probe, d = w.zeile.ding;
    if (Dinge.art(d) != Dingart.tipp) return _r.tisch.tippe(d);
    for (var i = 0; i < w.zeile.mal && meine == _probe && mounted; i++) {
      _r.tisch.klopf(d);
      await Future<void>.delayed(Duration(milliseconds: i < w.zeile.takt.length ? w.zeile.takt[i] * 100 : 420));
    }
  }

  // --- Danach ------------------------------------------------------------------------------------

  Widget _ende(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.32);
    final links = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Sterne(_r.sterne, groesse: breit ? 52 : 40),
        const SizedBox(height: 8),
        Text(_r.richtig ? l.send_richtig : l.send_falsch, style: text.copyWith(color: f.akzentHell)),
        const SizedBox(height: 4),
        Text(l.send_quote((_r.gelungen * 100).round()), style: text),
        if (_f.mitLeni) Text(l.send_lacher(_r.lacher), style: text),
        if (_r.gold) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.send_gold, style: text.copyWith(color: f.messing, fontWeight: FontWeight.w700))),
        if (_abzeichen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: AbzeichenZeilen(_abzeichen)),
        if (widget.plan case final p? when p.sitze.length > 1) _platzliste(context, p, breit, text),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (widget.onWeiter != null) MKnopf(key: const ValueKey('send-naechste'), text: widget.weiter ?? (_f.kurz ? l.send_kurz_noch : l.send_naechste), icon: Icons.arrow_forward_rounded, onPressed: widget.onWeiter),
            if (_r.leitet) MKnopf(key: const ValueKey('send-nochmal'), text: l.send_nochmal, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: _nochmal),
            MKnopf(text: l.send_alle, art: MKnopfArt.leise, onPressed: widget.onZu),
          ],
        ),
        if (_r.mitschnitt.isNotEmpty) ...[const SizedBox(height: 22), _mitschnitt(context, breit, text)],
      ],
    );
    final rechts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(l.send_post, style: s.zwischentitel.copyWith(fontSize: breit ? 30 : 23))),
        const SizedBox(height: 8),
        for (final (i, b) in _briefe.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Transform.rotate(
              angle: const [-0.008, 0.01, -0.005][i % 3],
              child: Container(
                padding: EdgeInsets.all(breit ? 20 : 14),
                decoration: const BoxDecoration(color: _papier, borderRadius: BorderRadius.all(Radius.circular(3))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.text.text, style: s.kursiv.copyWith(fontSize: breit ? 21 : 18, height: 1.35, color: _hand)),
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: Text(b.von.text, style: s.text.copyWith(fontSize: breit ? 17 : 15, color: _leise))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    return Column(
      children: [
        Padding(padding: EdgeInsets.fromLTRB(breit ? 28 : 10, breit ? 12 : 2, breit ? 20 : 6, 4), child: _kopf(context, breit)),
        Expanded(
          child: RollFlaeche(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(breit ? 34 : 14, 10, breit ? 34 : 14, 32),
                  child: breit
                      ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: links), const SizedBox(width: 40), Expanded(flex: 6, child: rechts)])
                      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [links, const SizedBox(height: 24), rechts]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Wer wie oft auf den Punkt da war.
  Widget _platzliste(BuildContext context, Sitzplan p, bool breit, TextStyle text) {
    final l = L.of(context), s = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, x) in p.sitze.indexed)
            if (p.ergebnis(i, _r.wertungen) case final e)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SitzZeichen(i, groesse: breit ? 34 : 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(x.id == p.ich ? l.gemeinsam_du : x.name, style: s.marke.copyWith(fontSize: breit ? 20 : 17)),
                          Text(e.daneben == 0 ? l.send_punktgenau(e.gut, e.von) : '${l.send_punktgenau(e.gut, e.von)} ${l.send_daneben(e.daneben)}', style: text.copyWith(fontSize: breit ? 18 : 16)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _mitschnitt(BuildContext context, bool breit, TextStyle text) {
    final l = L.of(context), b = _band ??= Wiedergabe(_r.mitschnitt, _r.sprecher, _r.tisch);
    return ListenableBuilder(
      listenable: b,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.send_mitschnitt_text, style: text.copyWith(fontSize: breit ? 18 : 16)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MKnopf(key: const ValueKey('send-mitschnitt'), text: b.laeuft ? l.send_mitschnitt_halt : l.send_mitschnitt, art: MKnopfArt.zweit, icon: b.laeuft ? Icons.stop_rounded : Icons.album_rounded, onPressed: b.laeuft ? b.halt : b.los),
              if (_r.leitet)
                Builder(
                  builder: (knopf) => MKnopf(
                    key: const ValueKey('send-band-schicken'),
                    text: l.send_band_schicken,
                    art: MKnopfArt.zweit,
                    icon: Icons.ios_share_rounded,
                    onPressed: () => unawaited(gibWeiter(knopf, '${l.send_band_gruss(_f.titel.text)}\n${bandAdresse(Bandpost.code(_f, _r.ensemble, _r.mitschnitt, _r.sprecher), von: context.read<MetaStore>().name)}', betreff: l.send_titel)),
                  ),
                ),
            ],
          ),
          if (b.rede case final r?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _Sagt(rede: r, name: (_f.rollen[r.rolle]?.name ?? widget.programm.ensemble.stimmen[_f.stimme(r.rolle)]!.name).text, groesse: breit ? 19 : 17, farbe: MFarben.von(context).papier),
            ),
        ],
      ),
    );
  }
}

class _Sagt extends StatelessWidget {
  const _Sagt({required this.rede, required this.name, required this.groesse, required this.farbe, this.kursiv = false});
  final Rede rede;
  final String name;
  final double groesse;
  final Color farbe;
  final bool kursiv;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$name  ', style: s.marke.copyWith(fontSize: groesse * 0.82, color: farbe.withValues(alpha: 0.72))),
          TextSpan(text: rede.text.text),
        ],
      ),
      style: (kursiv ? s.kursiv : s.text).copyWith(fontSize: groesse, height: 1.3, color: farbe),
    );
  }
}

/// Das Manuskript: eine Zeile zurück, die laufende groß, drei voraus. Rot ist, was der Tisch macht.
class _Manuskript extends StatelessWidget {
  const _Manuskript({required this.regie, this.plan, required this.folge, required this.ensemble, required this.dinge, required this.breit, required this.tastatur});
  final Vorgang regie;
  final Sitzplan? plan;
  final Folge folge;
  final Ensemble ensemble;
  final Map<String, Dingname> dinge;
  final bool breit, tastatur;

  String _name(String rolle) => (folge.rollen[rolle]?.name ?? ensemble.stimmen[folge.stimme(rolle)]?.name)?.text ?? rolle;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), r = regie, z = r.zeilen, g = breit ? 22.0 : 17.0;
    final leise = s.text.copyWith(fontSize: g * 0.88, height: 1.25, color: _leise);
    if (r.akt == Akt.vor || r.akt == Akt.nach) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(breit ? 18 : 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = math.max(0, r.stelle - 1); i <= r.stelle && i < z.length; i++)
              if (z[i] case final Rede x)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(child: _Rund(id: folge.stimme(x.rolle), d: breit ? 54 : 42)),
                      const SizedBox(width: 10),
                      Expanded(child: _Sagt(rede: x, name: _name(x.rolle), groesse: i == r.stelle ? g : g * 0.9, farbe: i == r.stelle ? _tinte : _leise)),
                    ],
                  ),
                ),
            if (r.akt == Akt.vor && (r.bereit || r.stelle < 0 || r.stelle >= 2)) ...[
              if (plan?.meine?.isEmpty ?? false) Text(l.send_plan_zu, style: s.kursiv.copyWith(fontSize: g * 0.92, height: 1.3, color: _rot)) else
              Text(l.send_probe, style: s.kursiv.copyWith(fontSize: g * 0.92, height: 1.3, color: _rot)),
              if (folge.tisch.any((d) => Dinge.art(d) == Dingart.lauf)) Text(l.send_lauf, style: leise),
              if (tastatur) Text(l.send_tasten, style: leise),
              if (!Klang.instanz.an.value) Text(l.send_kein_ton, style: leise),
            ],
          ],
        ),
      );
    }
    // Zurück bis zu dem, was zuletzt gesagt oder gemacht wurde; Lachen und Musik stehen nicht im Text.
    var ab = math.max(0, r.stelle - 1);
    while (ab > 0 && z[ab] is Einspiel) {
      ab--;
    }
    return SingleChildScrollView(
      padding: EdgeInsets.all(breit ? 16 : 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = ab; i < z.length && i <= r.stelle + 4; i++) ...[
            _zeile(context, z[i], i, g, leise),
            // Was nicht im Buch steht, schreibt jemand mit der Hand dazwischen.
            if (i == r.stelle && r.stegreif != null) Padding(padding: const EdgeInsets.fromLTRB(10, 2, 0, 8), child: _Sagt(rede: r.stegreif!, name: _name(r.stegreif!.rolle), groesse: g * 1.04, farbe: _hand, kursiv: true)),
          ],
        ],
      ),
    );
  }

  Widget _zeile(BuildContext context, Zeile z, int i, double g, TextStyle leise) {
    final jetzt = i == regie.stelle && regie.stegreif == null, vorbei = i < regie.stelle;
    switch (z) {
      case Rede():
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Opacity(opacity: vorbei ? 0.5 : 1, child: _Sagt(rede: z, name: _name(z.rolle), groesse: jetzt ? g : g * 0.86, farbe: jetzt ? _tinte : _leise)),
        );
      case Einspiel(:final musik):
        if (!musik) return const SizedBox.shrink();
        return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Icon(Icons.music_note_rounded, size: g * 1.2, color: jetzt ? _rot : _leise.withValues(alpha: 0.6)));
      case Einsatzzeile():
        return _Einsatzzeile(regie: regie, name: dinge[z.ding]?.ist.text, plan: plan, zeile: z, jetzt: jetzt, vorbei: vorbei, groesse: g, taste: tastatur ? (plan?.meine ?? regie.tisch.dinge).indexOf(z.ding) + 1 : 0);
    }
  }
}

class _Rund extends StatelessWidget {
  const _Rund({required this.id, required this.d});
  final String id;
  final double d;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Container(
          width: d,
          height: d,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2B4A44)),
          child: OverflowBox(maxWidth: d * 1.16, maxHeight: d * 1.16, alignment: const Alignment(0, 0.1), child: Portrait(look: Gesichter.von(id), size: d * 1.16, background: false)),
        ),
      );
}

class _Einsatzzeile extends StatelessWidget {
  const _Einsatzzeile({required this.regie, this.name, this.plan, required this.zeile, required this.jetzt, required this.vorbei, required this.groesse, required this.taste});

  /// Wie das Ding heißt, für Vorleseprogramme.
  final String? name;
  final Vorgang regie;
  final Sitzplan? plan;
  final Einsatzzeile zeile;
  final bool jetzt, vorbei;
  final double groesse;
  final int taste;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), z = zeile, vor = jetzt ? regie.vorgemacht : null, offen = jetzt && (regie.einsatz == z || vor != null);
    final wie = z.vonAlleine
        ? l.send_selbst
        : switch (z.art) {
            Einsatzart.still => l.send_still,
            Einsatzart.frei => l.send_frei,
            Einsatzart.halten => l.send_halten,
            Einsatzart.aus => l.send_festhalten,
            _ when z.takt.isNotEmpty => vor != null ? l.send_takt_hoer : l.send_takt_du,
            _ => null,
          };
    final zahl = regie.zahl;
    final platz = z.ding.isEmpty || z.vonAlleine ? null : plan?.wem(z.ding), fremd = plan?.meine != null && platz != null && platz != plan!.meinPlatz;
    final bild = z.ding.isEmpty
        ? SizedBox.square(dimension: groesse * 2.2, child: Icon(z.art == Einsatzart.still ? Icons.front_hand_outlined : Icons.shuffle_rounded, color: _rot, size: groesse * 1.6))
        : DingBild(z.ding, groesse: groesse * (offen ? 2.9 : 2));
    return Semantics(
      container: true,
      liveRegion: offen,
      // In einem Stück und mit dem Namen des Dings, damit man den Einsatz auch spielen kann, ohne ihn zu sehen.
      label: [if (platz != null && plan!.sitze.length > 1) platz == plan!.meinPlatz ? l.gemeinsam_du : plan!.sitze[platz].name, if (name != null) taste > 0 ? '$name, $taste' : name!, z.text.text, ?wie].join('. '),
      excludeSemantics: true,
      child: Opacity(
        opacity: vorbei ? 0.45 : (fremd ? 0.6 : 1),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          decoration: BoxDecoration(color: offen ? const Color(0xFFFFE2CF) : const Color(0x14B3261E), borderRadius: const BorderRadius.all(Radius.circular(4)), border: Border(left: BorderSide(color: _rot, width: offen ? 6 : 3))),
          child: Row(
            children: [
              bild,
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (platz != null && plan!.sitze.length > 1) SitzName(plan!, platz, groesse: groesse * 0.78, farbe: _tinte),
                    Text(z.text.text, style: s.text.copyWith(fontSize: offen ? groesse * 1.08 : groesse * 0.88, height: 1.22, fontWeight: FontWeight.w700, color: _rot)),
                    if (wie != null) Text(wie, style: s.text.copyWith(fontSize: groesse * 0.82, height: 1.2, color: _tinte)),
                    if (z.art == Einsatzart.mal && z.mal > 1 && (offen || !vorbei))
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < z.mal; i++)
                              Container(
                                width: groesse * 0.62,
                                height: groesse * 0.62,
                                // Bei einem Takt stehen die Punkte so weit auseinander, wie die Schläge liegen.
                                margin: EdgeInsets.only(right: i < z.takt.length ? groesse * 0.28 * z.takt[i] : 4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: !offen ? null : (vor != null ? (i < vor ? _tinte : null) : (i < zahl ? _rot : null)),
                                  border: Border.all(color: vor != null ? _tinte : _rot, width: 1.6),
                                ),
                              ),
                            if (offen && zahl > z.mal) Text('+${zahl - z.mal}', style: s.marke.copyWith(fontSize: groesse * 0.8, color: _rot)),
                          ],
                        ),
                      ),
                    if (offen && vor == null && regie.spielbar) Padding(padding: const EdgeInsets.only(top: 5), child: _Frist(regie)),
                  ],
                ),
              ),
              if (taste > 0 && !vorbei && !z.vonAlleine)
                Container(
                  width: groesse * 1.5,
                  height: groesse * 1.5,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), border: Border.all(color: _rot, width: 1.5)),
                  child: Text('$taste', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: groesse * 0.95, height: 1, color: _rot)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wie lange die Schauspieler noch warten, oder wie weit Druck und Stille schon sind.
class _Frist extends StatefulWidget {
  const _Frist(this.regie);
  final Vorgang regie;

  @override
  State<_Frist> createState() => _FristState();
}

class _FristState extends State<_Frist> {
  late final Timer _uhr = Timer.periodic(const Duration(milliseconds: 80), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _uhr;
  }

  @override
  void dispose() {
    _uhr.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ExcludeSemantics(
          child: Container(
            height: 7,
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(color: Color(0x33B3261E), borderRadius: BorderRadius.all(Radius.circular(4))),
            child: FractionallySizedBox(widthFactor: widget.regie.frist, child: const DecoratedBox(decoration: BoxDecoration(color: _rot, borderRadius: BorderRadius.all(Radius.circular(4))), child: SizedBox.expand())),
          ),
        ),
      );
}
