import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../ermittlung/gemeinsam/runde.dart';
import 'klang_umgebung.dart';
import 'regie.dart';
import 'szenenstimmen.dart';

/// Liest einer ganzen Runde vor, was auf dem Tisch liegt, sobald es dasteht: So muss niemand dem
/// Bildschirm nahe sein. Ändert sich [zeilen], kommt das Neue, mit [danach] erst, wenn das Alte
/// zu Ende ist. Was es nicht als Aufnahme gibt (Band `tisch`, `werkstatt/stimme.py tisch`), bleibt
/// Text. Spielt jeder am eigenen Gerät, spricht nur das des Gastgebers.
///
/// Rollen, Orte und Begriffe gehören nicht hierher: Die darf nicht jeder hören.
class Durchsage extends StatefulWidget {
  const Durchsage({super.key, required this.zeilen, this.danach = false, required this.child});

  /// Wer was sagt: `protokoll`, `schaffner` oder `fahndung`.
  final List<(String, String)> zeilen;
  final bool danach;
  final Widget child;

  /// In Tests schweigen alle, damit keine Uhr übrig bleibt.
  @visibleForTesting
  static bool auchImTest = false;

  /// Ein Band für alle Seiten: Von Frage zu Frage soll niemand warten.
  static Szenenstimmen? _stimmen;
  static Szenenstimmen get stimmen => _stimmen ??= Szenenstimmen(const ['tisch']);

  @visibleForTesting
  static void vergiss() {
    _stimmen?.dispose();
    _stimmen = null;
  }

  @override
  State<Durchsage> createState() => _DurchsageState();
}

class _DurchsageState extends State<Durchsage> {
  static _DurchsageState? _amZug;
  Future<void> _vorher = Future<void>.value();

  static bool get _still => switch (Ermittlungsrunde.laufend.value) {
    _ when laeuftImTest && !Durchsage.auchImTest => true,
    final r? => !r.gastgeber && !Musikregie.instanz.gastHoert.value,
    null => false,
  };

  void _sag() {
    if (_still || widget.zeilen.isEmpty) return;
    _amZug = this;
    final zeilen = widget.zeilen;
    if (!widget.danach) {
      _vorher = Durchsage.stimmen.lies(zeilen);
      return;
    }
    _vorher = _vorher.then((_) async {
      if (mounted && identical(_amZug, this)) await Durchsage.stimmen.lies(zeilen);
    });
  }

  @override
  void initState() {
    super.initState();
    _sag();
  }

  @override
  void didUpdateWidget(Durchsage alt) {
    super.didUpdateWidget(alt);
    if (!listEquals(alt.zeilen, widget.zeilen)) _sag();
  }

  @override
  void dispose() {
    // Die nächste Seite hat vielleicht schon angefangen zu reden.
    if (identical(_amZug, this)) {
      _amZug = null;
      Durchsage._stimmen?.still();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
