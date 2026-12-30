import 'dart:async';

import 'package:flutter/material.dart';

import '../geraet/stimmlager.dart';
import '../handgriffe/vorleser.dart';
import 'kapitelstimme.dart';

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

  /// Nur für Tests: lädt das Band nicht aus dem Bündel.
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
    if (_holt) return;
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
