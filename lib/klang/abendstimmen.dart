import 'dart:async';

import 'package:flutter/material.dart';

import '../geraet/stimmlager.dart';
import '../handgriffe/vorleser.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import 'kapitelstimme.dart';
import 'klang_umgebung.dart';

/// Leiht allem, was man an einem Krimiabend selbst absucht und fragt, die
/// Stimmen der Akte: Wer befragt wird, antwortet mit derselben Stimme wie in
/// seinen Aussagen, und Fundstücke liest der Erzähler vor.
///
/// Die Aufnahmen stehen im Band `griff_<akte>` (`werkstatt/stimme.py
/// abendgriffe`). Fehlt es, etwa weil ein Handy es noch lädt, bleibt es still.
/// Mit [an] schweigt oder spricht es so, wie der Abend eingestellt ist.
class Abendstimmen extends StatefulWidget {
  const Abendstimmen({super.key, required this.akte, required this.an, required this.child});

  final String akte;
  final bool an;
  final Widget child;

  /// Nur für Tests: das Band statt dem aus dem Bündel. Ohne schweigen dort alle, damit keine Uhr übrig bleibt.
  @visibleForTesting
  static Future<Kapitelstimme> Function(String band)? testBand;

  @override
  State<Abendstimmen> createState() => _AbendstimmenState();
}

class _AbendstimmenState extends State<Abendstimmen> {
  Kapitelstimme? _band;
  bool _holt = false;

  @override
  void initState() {
    super.initState();
    Stimmlager.instanz.addListener(_neuesLager);
    unawaited(_hole());
  }

  /// Ein Handy hat vielleicht gerade das Band dieser Akte bekommen.
  void _neuesLager() {
    if (_band?.gibtEs != true) unawaited(_hole());
  }

  Future<void> _hole() async {
    if (_holt || laeuftImTest && Abendstimmen.testBand == null) return;
    _holt = true;
    final neu = await (Abendstimmen.testBand ?? Kapitelstimme.laden)('griff_${widget.akte}');
    _holt = false;
    if (!mounted || _band != null && !neu.gibtEs) return neu.dispose();
    _band?.dispose();
    setState(() => _band = neu);
  }

  @override
  void didUpdateWidget(Abendstimmen alt) {
    super.didUpdateWidget(alt);
    if (alt.an && !widget.an) _band?.stopp();
  }

  @override
  void dispose() {
    Stimmlager.instanz.removeListener(_neuesLager);
    _band?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Vorleser(stimme: widget.an ? _band : null, child: widget.child);
}

/// Überschrift über einem Fund: Der Erzähler liest [zeilen] vor, sobald sie dastehen, rechts daneben hält man ihn an
/// oder hört noch einmal zu. Ohne Aufnahme steht nur [child] da.
class Vorgelesen extends StatefulWidget {
  const Vorgelesen({super.key, required this.zeilen, required this.child, this.vonSelbst = true, this.nach = Duration.zero});

  final List<String> zeilen;
  final Widget child;
  final bool vonSelbst;

  /// Wie lange noch Würfel rollen, bevor etwas zu lesen ist.
  final Duration nach;

  @override
  State<Vorgelesen> createState() => _VorgelesenState();
}

class _VorgelesenState extends State<Vorgelesen> {
  Kapitelstimme? _band;
  Timer? _gleich;
  bool _liest = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final band = Vorleser.von(context);
      if (band == null || !widget.zeilen.any((z) => band.hat(null, z))) return;
      setState(() => _band = band);
      if (widget.vonSelbst) _gleich = Timer(widget.nach + const Duration(milliseconds: 260), _lies);
    });
  }

  Future<void> _lies() async {
    _gleich?.cancel();
    setState(() => _liest = true);
    await _band!.sprichAlle([for (final z in widget.zeilen) if (_band!.hat(null, z)) (null, z)]);
    if (mounted) setState(() => _liest = false);
  }

  @override
  void dispose() {
    _gleich?.cancel();
    if (_liest) _band?.stopp();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_band == null) return widget.child;
    final l = L.of(context);
    return Row(
      children: [
        Flexible(child: widget.child),
        // Die Eingabetaste schlägt den Fund zu, sie springt nicht hierher.
        MNebensache(
          child: IconButton(
            onPressed: _liest ? () => _band!.stopp() : () => unawaited(_lies()),
            tooltip: _liest ? l.aussage_halt : l.aussage_hoeren,
            visualDensity: VisualDensity.compact,
            icon: Icon(_liest ? Icons.stop_rounded : Icons.volume_up_rounded),
            color: _liest ? MRoh.stempelRot : MRoh.tinte,
          ),
        ),
      ],
    );
  }
}
