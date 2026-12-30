import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import 'beistand.dart';
import 'bild/fundstuecke.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Tasten, die den Zeiger lenken, und Tasten, die wie ein Finger drücken.
final handgriffPfeile = {LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown};
final handgriffDruck = {LogicalKeyboardKey.keyE, LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.space, LogicalKeyboardKey.gameButtonA};

/// Ein Werkzeug in der Leiste am unteren Rand.
class HandgriffWerkzeug {
  const HandgriffWerkzeug(this.name, this.icon, {required this.gewaehlt, required this.onTap});

  final String name;
  final IconData icon;
  final bool gewaehlt;
  final VoidCallback onTap;
}

/// Der goldene Knopf rechts unten, sobald man aufhören oder sich festlegen darf.
class HandgriffFertig {
  const HandgriffFertig(this.text, this.onTap, {required this.schluessel});

  final String text;
  final VoidCallback onTap;
  final Key schluessel;
}

/// Der Rahmen aller Handgriffe: die Szene füllt den ganzen Bildschirm, oben
/// stehen Titel und Auftrag, unten die Werkzeuge. Escape geht zurück, die
/// Ziffern wählen ein Werkzeug, Bild auf und ab das vorige und nächste, T gibt
/// einen Tipp, F drückt den goldenen Knopf. Am Controller sind das B, LB und RB,
/// Y und X (er sendet dafür N und L).
class HandgriffRahmen extends StatefulWidget {
  const HandgriffRahmen({
    super.key,
    required this.titel,
    required this.auftrag,
    required this.szene,
    required this.onZurueck,
    this.stand,
    this.werkzeuge = const [],
    this.onTipp,
    this.fertig,
    this.meldung,
    this.meldungUnten,
    this.auflage,
    this.onTaste,
    this.onBlaettern,
    this.leiste,
    this.tasten,
  });

  final String titel, auftrag;

  /// Die spielbare Fläche hinter allem.
  final Widget szene;
  final VoidCallback onZurueck;

  /// Wie weit man ist („2 von 4“).
  final String? stand;
  final List<HandgriffWerkzeug> werkzeuge;
  final VoidCallback? onTipp;

  final HandgriffFertig? fertig;

  /// Eigene Zeile der Szene zwischen Meldung und Werkzeugen.
  final Widget? leiste;

  /// Was die Tasten hier tun, wenn es nicht „Pfeile bewegen, E drücken“ ist. Leer: nichts zu sagen.
  final List<HandgriffTaste>? tasten;

  /// Bild auf (-1) und Bild ab (1), wenn es etwas anderes tut als Werkzeuge wechseln.
  final ValueChanged<int>? onBlaettern;

  /// Kurzer Satz über den Werkzeugen (Tipp, Bemerkung).
  final String? meldung;

  /// Steht die Meldung unten in der Zeile neben dem Tipp statt darüber? Dann so breit wie dieser Teil des Bildschirms, von links.
  /// Für breite Bilder ohne Werkzeuge, in denen sie sonst etwas verdeckt.
  final double? meldungUnten;

  /// Karte über allem (Fund, Ende). Solange sie steht, ruht die Leiste.
  final Widget? auflage;

  /// Weitere Tasten der Szene. Wahr, wenn sie die Taste verbraucht hat.
  final bool Function(KeyEvent e)? onTaste;

  /// Höhe der Zeilen, die oben und unten über der Szene liegen.
  static const oben = 104.0, unten = 112.0;

  @override
  State<HandgriffRahmen> createState() => _HandgriffRahmenState();
}

class _HandgriffRahmenState extends State<HandgriffRahmen> {
  final _fokus = FocusNode(debugLabel: 'handgriff');

  /// Werkzeuge, Tipp und Fertig unten. Die Fernbedienung hat dafür keine eigenen Tasten: Zurück führt dorthin, hoch wieder
  /// zur Aufgabe.
  final _leiste = FocusNode(debugLabel: 'handgriff-leiste', canRequestFocus: false, skipTraversal: true);

  bool _zurLeiste() {
    if (widget.auflage != null || _bietet || _leiste.hasFocus) return false;
    final ziel = MFokus.hauptknopf(_leiste, szene: false) ?? MFokus.naechster(_leiste, _leiste.rect.center);
    if (ziel == null) return false;
    FokusRahmen.waehle(ziel);
    return true;
  }

  void _zurAufgabe() {
    if (_leiste.hasFocus && widget.auflage == null) FokusRahmen.waehle(_fokus);
  }

  /// Nach vielen Tipps fragt jemand, ob er das übernehmen soll ([Beistand]).
  bool _bietet = false;

  /// Zuletzt kam eine Taste, keine Maus: Dann stehen die Tasten dabei.
  bool _tasten = Eingabe.pad.value;

  void _tippe() {
    if (widget.onTipp == null || _bietet) return;
    if (Beistand.von(context)?.zaehle(widget.stand) ?? false) return setState(() => _bietet = true);
    widget.onTipp!();
  }

  void _abgeben(bool ja) {
    setState(() => _bietet = false);
    _fokus.requestFocus();
    if (ja) Beistand.von(context)?.uebernimmt?.call();
  }

  void _maus() => _tasten ? setState(() => _tasten = false) : null;

  @override
  void initState() {
    super.initState();
    MFokus.beiZurueck(_fokus, _zurLeiste);
    // Löst die Szene ein Fenster ab, hat das im selben Bild noch den Fokus, und `autofocus` ginge leer aus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.auflage == null && !_fokus.hasFocus) _fokus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(HandgriffRahmen alt) {
    super.didUpdateWidget(alt);
    if (alt.auflage != null && widget.auflage == null && !_bietet) _fokus.requestFocus();
  }

  @override
  void dispose() {
    _fokus.dispose();
    _leiste.dispose();
    super.dispose();
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (widget.auflage != null || _bietet) return KeyEventResult.ignored;
    if (Eingabe.fernbedienung.value && _leiste.hasFocus) {
      if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.arrowUp) return KeyEventResult.ignored;
      _zurAufgabe();
      return KeyEventResult.handled;
    }
    if (!_tasten && e is KeyDownEvent && Eingabe.tastatur) setState(() => _tasten = true);
    if (widget.onTaste?.call(e) ?? false) return KeyEventResult.handled;
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      widget.onZurueck();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.keyT || e.logicalKey == LogicalKeyboardKey.keyN) {
      _tippe();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.keyF || e.logicalKey == LogicalKeyboardKey.keyL) {
      widget.fertig?.onTap();
      return KeyEventResult.handled;
    }
    final seite = e.logicalKey == LogicalKeyboardKey.pageUp ? -1 : (e.logicalKey == LogicalKeyboardKey.pageDown ? 1 : 0);
    if (seite != 0) {
      final w = widget.werkzeuge, i = w.indexWhere((x) => x.gewaehlt);
      if (widget.onBlaettern != null) {
        widget.onBlaettern!(seite);
      } else if (w.isNotEmpty) {
        w[(i + seite) % w.length].onTap();
      }
      return KeyEventResult.handled;
    }
    final n = e.logicalKey.keyId - LogicalKeyboardKey.digit1.keyId;
    if (n >= 0 && n < widget.werkzeuge.length) {
      widget.werkzeuge[n].onTap();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final schrift = MSchrift.von(context), f = MFarben.von(context), l = L.of(context), breit = MediaQuery.sizeOf(context).width >= 1000, pad = Eingabe.pad.value;
    const schatten = [Shadow(color: Color(0xCC000000), blurRadius: 8), Shadow(color: Color(0x99000000), blurRadius: 2, offset: Offset(0, 1))];
    final kopf = IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(widget.titel, maxLines: 1, style: schrift.ueberschrift.copyWith(shadows: schatten)),
          ),
          const SizedBox(height: MMass.s4),
          _Auftrag(
            widget.auftrag,
            stil: schrift.leise.copyWith(color: f.papier, shadows: schatten),
          ),
        ],
      ),
    );
    final sagt = IgnorePointer(
      child: AnimatedSwitcher(
        layoutBuilder: mBlendstapel,
        duration: MBewegung.schnell(context),
        child: widget.meldung == null
            ? const SizedBox(height: 30)
            : Padding(
                key: ValueKey(widget.meldung),
                padding: const EdgeInsets.symmetric(horizontal: MMass.s16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 30, maxWidth: 560),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Color(0xA607060A), borderRadius: BorderRadius.all(Radius.circular(12))),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: 5),
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        child: Text(
                          widget.meldung!,
                          textAlign: TextAlign.center,
                          style: schrift.text.copyWith(shadows: schatten),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
    return Actions(
      actions: {MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => widget.auflage == null && !_bietet ? widget.onZurueck() : null)},
      child: Focus(
        focusNode: _fokus,
        autofocus: true,
        onKeyEvent: _taste,
        child: Listener(
          onPointerHover: (_) => _maus(),
          onPointerDown: (_) => _maus(),
          child: ColoredBox(
            color: MRoh.schwarz,
            child: Stack(
              fit: StackFit.expand,
              children: [
                widget.szene,
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xD907060A), Color(0x0007060A), Color(0x0007060A), Color(0xE607060A)],
                        stops: [0, 0.2, 0.76, 1],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(MMass.s8, MMass.s8, MMass.s16, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mit den Tasten beginnt man bei der Aufgabe, nicht beim Weggehen und nicht beim Tipp.
                            MNebensache(
                              child: IconButton(
                                key: const Key('handgriff-zurueck'),
                                onPressed: widget.auflage == null ? widget.onZurueck : null,
                                tooltip: l.handgriff_zurueck,
                                icon: Icon(Icons.arrow_back_rounded, color: f.papier, shadows: schatten),
                              ),
                            ),
                            const SizedBox(width: MMass.s4),
                            Expanded(
                              child: Padding(padding: const EdgeInsets.only(top: 9), child: kopf),
                            ),
                            if (widget.stand != null)
                              Padding(
                                padding: const EdgeInsets.only(left: MMass.s12, top: 12),
                                child: Text(
                                  widget.stand!,
                                  style: schrift.marke.copyWith(fontSize: 15, color: f.akzentHell, shadows: schatten),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Was unter der Meldung liegt, bleibt greifbar.
                      if (widget.meldungUnten == null) sagt,
                      const SizedBox(height: MMass.s8),
                      ?widget.leiste,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(MMass.s8, 0, MMass.s8, MMass.s12),
                        child: Focus(
                          focusNode: _leiste,
                          child: Row(
                          children: [
                            if (Eingabe.fernbedienung.value && (widget.werkzeuge.length > 1 || widget.onTipp != null || widget.fertig != null)) const Padding(padding: EdgeInsets.only(left: MMass.s8, right: MMass.s4), child: MTaste('Esc', pad: 'B', hell: true)),
                            Expanded(
                              child: widget.meldungUnten == null
                                  ? SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          if (_tasten && pad && widget.werkzeuge.length > 1) const MTaste('LB', hell: true),
                                          for (final (i, w) in widget.werkzeuge.indexed) _Werkzeug(w, danach: Eingabe.fernbedienung.value ? _zurAufgabe : null, taste: _tasten && !pad && i < 9 ? MTaste('${i + 1}', hell: true) : null),
                                          if (_tasten && pad && widget.werkzeuge.length > 1) const MTaste('RB', hell: true),
                                        ],
                                      ),
                                    )
                                  : Align(
                                      alignment: Alignment.bottomLeft,
                                      child: SizedBox(
                                        width: MediaQuery.sizeOf(context).width * widget.meldungUnten!,
                                        child: Center(heightFactor: 1, child: sagt),
                                      ),
                                    ),
                            ),
                            // Wie man ohne Maus etwas anfasst und zieht, sagt sonst niemand.
                            if (_tasten && breit && widget.auflage == null) _Tastenhilfe(zieht: context.findAncestorStateOfType<HandgriffZustand>()?.zeigerSichtbar ?? false, eigene: widget.tasten),
                            if (widget.onTipp != null)
                              MNebensache(
                                child: _Werkzeug(
                                  HandgriffWerkzeug(l.handgriff_tipp, Icons.lightbulb_outline_rounded, gewaehlt: false, onTap: _tippe),
                                  key: const Key('handgriff-tipp'),
                                  danach: Eingabe.fernbedienung.value ? _zurAufgabe : null,
                                  taste: _tasten ? const MTaste('T', pad: 'Y', hell: true) : null,
                                ),
                              ),
                            if (_tasten && widget.fertig != null) const Padding(padding: EdgeInsets.only(left: MMass.s8), child: MTaste('F', pad: 'X', hell: true)),
                            if (widget.fertig case final f?)
                              Padding(
                                padding: const EdgeInsets.only(left: MMass.s8, right: MMass.s4),
                                child: MKnopf(key: f.schluessel, text: f.text, onPressed: widget.auflage == null ? f.onTap : null),
                              ),
                          ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.auflage != null)
                  Positioned.fill(child: widget.auflage!)
                else if (_bietet)
                  Positioned.fill(
                    child: HandgriffAuflage(
                      titel: l.handgriff_abgeben_titel,
                      text: l.handgriff_abgeben_text,
                      knopf: l.handgriff_abgeben_ja,
                      onKnopf: () => _abgeben(true),
                      lieber: l.handgriff_abgeben_nein,
                      onLieber: () => _abgeben(false),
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

/// Was eine Taste in dieser Aufgabe tut, für die Tastenhilfe unten. Ohne [taste] sind die Pfeile gemeint.
class HandgriffTaste {
  const HandgriffTaste(this.tut, {this.taste, this.pad});

  /// Mit E (am Controller A).
  const HandgriffTaste.druck(this.tut) : taste = 'E', pad = 'A';

  /// Die Pfeile springen von einem Ding zum nächsten, E nimmt es.
  static List<HandgriffTaste> waehlen(L l) => [HandgriffTaste(l.handgriff_tasten_waehlen), HandgriffTaste.druck(l.handgriff_tasten_druecken('').trim())];

  final String tut;
  final String? taste, pad;
}

/// Wie man mit den Tasten spielt. Steht leise in der untersten Zeile, solange keine Maus im Spiel ist.
class _Tastenhilfe extends StatelessWidget {
  const _Tastenhilfe({required this.zieht, this.eigene});

  /// Die Pfeile lenken ein Fadenkreuz: Damit fasst man an und zieht.
  final bool zieht;
  final List<HandgriffTaste>? eigene;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), pfeile = MTaste(l.rechner_taste_pfeile, pad: 'Stick', hell: true);
    const e = MTaste('E', pad: 'A', hell: true);
    // In den Sätzen steht 1 für die Pfeile und 2 für die Taste zum Drücken.
    final saetze = [
      if (eigene case final t?)
        for (final x in t) (satz: '\u0002 ${x.tut}', taste: x.taste == null ? pfeile : MTaste(x.taste!, pad: x.pad, hell: true))
      else ...[
        (satz: l.handgriff_tasten_bewegen('\u0001'), taste: e),
        (satz: zieht ? l.handgriff_tasten_anfassen('\u0002') : l.handgriff_tasten_druecken('\u0002'), taste: e),
        if (zieht) (satz: l.handgriff_tasten_ziehen('\u0002', '\u0001'), taste: e),
      ],
    ];
    if (saetze.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0x8007060A), borderRadius: BorderRadius.all(Radius.circular(8))),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final (i, s) in saetze.indexed)
                      for (final teil in '${i == 0 ? '' : '     '}${s.satz}'.splitMapJoin(RegExp('[\u0001\u0002]'), onMatch: (m) => '\n${m[0]}\n').split('\n'))
                        switch (teil) {
                          '\u0001' => WidgetSpan(alignment: PlaceholderAlignment.middle, child: pfeile),
                          '\u0002' => WidgetSpan(alignment: PlaceholderAlignment.middle, child: s.taste),
                          _ => TextSpan(text: teil),
                        },
                  ],
                ),
                maxLines: 1,
                style: MSchrift.von(context).leise.copyWith(fontSize: 13, color: MFarben.von(context).papier),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Werkzeug extends StatelessWidget {
  const _Werkzeug(this.w, {super.key, this.taste, this.danach});

  final HandgriffWerkzeug w;
  final Widget? taste;
  final VoidCallback? danach;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), farbe = w.gewaehlt ? f.akzentHell : f.papier;
    void tippe() {
      Klang.instanz.spiele('knopf', laut: 0.5);
      w.onTap();
      danach?.call();
    }

    return Semantics(
      container: true,
      button: true,
      selected: w.gewaehlt,
      label: w.name,
      onTap: tippe,
      excludeSemantics: true,
      child: InkResponse(
        onTap: tippe,
        radius: 38,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 62, minHeight: 58),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (taste case final t?)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(w.icon, size: 27, color: farbe),
                    Positioned(left: 24, top: -7, child: t),
                  ],
                )
              else
                Icon(w.icon, size: 27, color: farbe),
              const SizedBox(height: 3),
              Text(
                w.name,
                maxLines: 1,
                style: MSchrift.von(context).leise.copyWith(fontSize: 12, color: farbe, fontWeight: w.gewaehlt ? FontWeight.w600 : null),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(duration: MBewegung.schnell(context), height: 2.5, width: w.gewaehlt ? 26 : 0, color: f.akzent),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eine Karte über der Szene: ein Bild im Lichtkegel, Überschrift, Text, Knopf.
class HandgriffAuflage extends StatefulWidget {
  const HandgriffAuflage({
    super.key,
    required this.titel,
    required this.knopf,
    required this.onKnopf,
    this.text = '',
    this.wer,
    this.bild,
    this.bildHoehe = 220,
    this.zettel = const [],
    this.lieber,
    this.onLieber,
  });

  final String titel, text, knopf;

  /// Wer [text] sagt; ohne Angabe liest ihn der Erzähler.
  final String? wer;
  final VoidCallback onKnopf;

  /// Ein zweiter Knopf, der alles lässt, wie es ist. Auch „Zurück“ führt dann dorthin.
  final String? lieber;
  final VoidCallback? onLieber;
  final Widget? bild;
  final double bildHoehe;

  /// Einzelne Sätze untereinander, etwa Zeugenaussagen.
  final List<String> zettel;

  @override
  State<HandgriffAuflage> createState() => _HandgriffAuflageState();
}

class _HandgriffAuflageState extends State<HandgriffAuflage> {
  // Die Szene darunter hält den Tastenfokus schon, `autofocus` griffe nicht.
  late final _fokus = FocusScopeNode(debugLabel: 'handgriff-karte');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fokus.requestFocus();
      if (widget.onLieber != null) _fokus.nextFocus();
      Vorleser.lies(context, widget.text, wer: widget.wer);
    });
  }

  void _zu() {
    Vorleser.still(context);
    widget.onKnopf();
  }

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final schrift = MSchrift.von(context);
    final inhalt = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Auf einem quer gehaltenen Handy bleibt so unter dem Bild Platz für Text und Knopf.
        if (widget.bild != null) SizedBox(height: math.min(widget.bildHoehe, MediaQuery.sizeOf(context).height * 0.36), width: double.infinity, child: widget.bild),
        const SizedBox(height: MMass.s16),
        Text(widget.titel, textAlign: TextAlign.center, style: schrift.titel),
        if (widget.text.isNotEmpty) ...[const SizedBox(height: MMass.s12), Text(widget.text, textAlign: TextAlign.center, style: schrift.text)],
        for (final z in widget.zettel)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9, right: MMass.s12),
                  child: SizedBox(width: 14, height: 2.5, child: ColoredBox(color: MFarben.von(context).akzent)),
                ),
                Expanded(child: Text(z, style: schrift.text)),
              ],
            ),
          ),
        const SizedBox(height: MMass.s24),
        MKnopf(key: const Key('handgriff-knopf'), text: widget.knopf, onPressed: _zu, gross: true, taste: widget.onLieber == null ? 'E' : null),
        if (widget.onLieber case final l?) ...[
          const SizedBox(height: MMass.s12),
          MKnopf(key: const Key('handgriff-lieber'), text: widget.lieber!, art: MKnopfArt.zweit, onPressed: l),
        ],
      ],
    );
    return CallbackShortcuts(
      bindings: {
        // Bei zwei Knöpfen gilt der gewählte.
        if (widget.onLieber case final l?) const SingleActivator(LogicalKeyboardKey.escape): l else for (final t in handgriffDruck) SingleActivator(t): _zu,
      },
      child: Actions(
        actions: {MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => (widget.onLieber ?? _zu)())},
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MBewegung.normal(context),
          curve: Curves.easeOutCubic,
          builder: (context, t, kind) => ColoredBox(
            color: Color.fromRGBO(7, 6, 10, 0.84 * t),
            child: Opacity(
              opacity: t,
              child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: kind),
            ),
          ),
          child: FocusScope(
            node: _fokus,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(MMass.s24),
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: inhalt),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Spur lässt sich nicht mitnehmen: Die Detektei fotografiert sie.
void maleSpurfoto(Canvas c, Offset m, double h, String was, int samen, {Color? farbe}) {
  final f = fundstuecke[was]!;
  final karte = Rect.fromCenter(center: Offset.zero, width: h * 0.9, height: h);
  final bild = Rect.fromLTRB(karte.left + h * 0.05, karte.top + h * 0.05, karte.right - h * 0.05, karte.bottom - h * 0.15);
  RRect rund(Rect r) => RRect.fromRectAndRadius(r, Radius.circular(h * 0.012));
  c
    ..save()
    ..translate(m.dx, m.dy)
    ..rotate(-0.05)
    ..drawRRect(rund(karte.shift(Offset(h * 0.02, h * 0.03))), Paint()..color = const Color(0x73000000))
    ..drawRRect(rund(karte), Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF7F3E9), Color(0xFFE2DACA)]).createShader(karte))
    ..drawRect(bild, Paint()..shader = const RadialGradient(center: Alignment(-0.3, -0.35), radius: 1.1, colors: [Color(0xFFC9B797), Color(0xFF8E7B60), Color(0xFF4E4233)], stops: [0, 0.6, 1]).createShader(bild))
    ..clipRect(bild)
    ..translate(bild.center.dx, bild.center.dy)
    ..rotate(-0.09)
    ..scale(math.min(math.min(bild.width * 0.86 / f.breite, bild.height * 0.88 / f.hoehe), 46));
  if (!f.eben) {
    // Das Blitzlicht kam von links oben: eine helle Kante auf der anderen Seite.
    c
      ..save()
      ..translate(0.22, 0.26)
      ..saveLayer(Rect.fromCenter(center: Offset.zero, width: f.breite * 2, height: f.hoehe * 2), Paint()..colorFilter = const ColorFilter.mode(Color(0x99FFF1D2), BlendMode.srcIn));
    maleFundstueck(c, was, samen, farbe: farbe);
    c
      ..restore()
      ..restore();
  }
  maleFundstueck(c, was, samen, farbe: farbe);
  c.restore();
}

/// Ein Fund groß im Lichtkegel.
class FundBild extends StatelessWidget {
  const FundBild(this.was, this.samen, {super.key, this.farbe});

  final String was;
  final int samen;
  final Color? farbe;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _FundMaler(was, samen, farbe));
}

class _FundMaler extends CustomPainter {
  _FundMaler(this.was, this.samen, this.farbe);

  final String was;
  final int samen;
  final Color? farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.height * 0.62;
    if (fundstuecke[was] case final f? when f.spur) return maleSpurfoto(canvas, m, math.min(size.height, size.width) * 0.92, was, samen, farbe: farbe);
    canvas.drawCircle(
      m,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF8A7355), Color(0xFF4A3B2C), Color(0x00201812)],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: m, radius: r)),
    );
    final s = fundstuecke[was] ?? fundstuecke['knopf']!;
    final k = math.min(size.width * 0.8 / s.breite, size.height * 0.74 / s.hoehe);
    canvas
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(-0.09)
      ..scale(math.min(k, 46));
    maleFundstueck(canvas, was, samen, farbe: farbe);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FundMaler alt) => alt.was != was || alt.samen != samen || alt.farbe != farbe;
}

/// Was zu tun ist: zwei Zeilen, am Handy notfalls drei bis fünf kleinere, die kaum höher sind.
class _Auftrag extends StatelessWidget {
  const _Auftrag(this.text, {required this.stil});
  final String text;
  final TextStyle stil;

  static const _stufen = [(groesse: 1.0, zeilen: 2), (groesse: 0.82, zeilen: 3), (groesse: 0.76, zeilen: 4), (groesse: 0.7, zeilen: 5)];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final probe = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context));
      TextStyle klein(double groesse) => groesse == 1 ? stil : stil.copyWith(fontSize: (stil.fontSize ?? 16) * groesse, height: 1.18);
      final stufe = _stufen.firstWhere((x) {
        probe
          ..text = TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(klein(x.groesse)))
          ..maxLines = x.zeilen
          ..layout(maxWidth: box.maxWidth);
        return !probe.didExceedMaxLines;
      }, orElse: () => _stufen.last);
      probe.dispose();
      return Text(text, maxLines: stufe.zeilen, overflow: TextOverflow.ellipsis, style: klein(stufe.groesse));
    },
  );
}
