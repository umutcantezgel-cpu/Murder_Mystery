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
///
/// Unter einem [Sprechbaender] redet nicht der Spieltisch, sondern das Spiel, das sie ausleiht.
class Durchsage extends StatefulWidget {
  const Durchsage({super.key, required this.zeilen, this.danach = false, this.nach = Duration.zero, this.ruhe = Duration.zero, required this.child});

  /// Wer was sagt, etwa `protokoll`, `schaffner` oder `fahndung`. Ohne Namen spricht der Erzähler.
  final List<(String?, String)> zeilen;
  final bool danach;
  final Widget child;

  /// Erst nach dieser Zeit anfangen, solange etwas anderes klingt.
  final Duration nach;

  /// So lange wird dasselbe nicht noch einmal gesagt, auch wenn man die Seite wieder aufschlägt.
  final Duration ruhe;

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
  static final _gesagt = <String, DateTime>{};
  Future<void> _vorher = Future<void>.value();
  Szenenstimmen? _stimmen;
  Timer? _gleich;

  static bool get _still => switch (Ermittlungsrunde.laufend.value) {
    _ when laeuftImTest && !Durchsage.auchImTest => true,
    final r? => !r.fuehrtKlang && !Musikregie.instanz.gastHoert.value,
    null => false,
  };

  void _sag() {
    _gleich?.cancel();
    if (_still || widget.zeilen.isEmpty) return;
    final jetzt = DateTime.now();
    if (widget.ruhe > Duration.zero) {
      final was = '${widget.zeilen}';
      if (_gesagt[was] case final wann? when jetzt.difference(wann) < widget.ruhe) return;
      _gesagt[was] = jetzt;
    }
    widget.nach > Duration.zero ? _gleich = Timer(widget.nach, _rede) : _rede();
  }

  void _rede() {
    final stimmen = _stimmen ??= context.getInheritedWidgetOfExactType<_Geliehen>()?.stimmen ?? Durchsage.stimmen;
    _amZug = this;
    final zeilen = widget.zeilen;
    if (!widget.danach) {
      _vorher = stimmen.lies(zeilen);
      return;
    }
    _vorher = _vorher.then((_) async {
      if (mounted && identical(_amZug, this)) await stimmen.lies(zeilen);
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
    _gleich?.cancel();
    // Die nächste Seite hat vielleicht schon angefangen zu reden.
    if (identical(_amZug, this)) {
      _amZug = null;
      _stimmen?.still();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Leiht allen [Durchsage]n darunter eigene Bänder, solange ein Spiel offen ist. Danach ist ihr Platz wieder frei.
class Sprechbaender extends StatefulWidget {
  const Sprechbaender({super.key, required this.namen, required this.child});

  final List<String> namen;
  final Widget child;

  /// Die Stimmen des Spiels, in dem [context] steckt, für alles, was nicht einfach vorgelesen wird.
  static Szenenstimmen? von(BuildContext context) => context.getInheritedWidgetOfExactType<_Geliehen>()?.stimmen;

  @override
  State<Sprechbaender> createState() => _SprechbaenderState();
}

class _SprechbaenderState extends State<Sprechbaender> {
  late final Szenenstimmen? _stimmen = laeuftImTest && !Durchsage.auchImTest ? null : Szenenstimmen(widget.namen);

  @override
  void initState() {
    super.initState();
    // Schon beim Öffnen holen, nicht erst beim ersten Satz.
    _stimmen;
  }

  @override
  void dispose() {
    _stimmen?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Geliehen(stimmen: _stimmen, child: widget.child);
}

class _Geliehen extends InheritedWidget {
  const _Geliehen({required this.stimmen, required super.child});
  final Szenenstimmen? stimmen;

  @override
  bool updateShouldNotify(_Geliehen alt) => alt.stimmen != stimmen;
}
