import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/aufnahmen.dart';
import '../l10n/gen/app_localizations_de.dart';
import '../stil/stil.dart';
import 'sitzung.dart';
import 'stimme.dart';

/// Wie die übrigen Partybildschirme deutsch, auch ohne Lokalisierung im Baum.
final _de = LDe();

/// Hörknopf zu einer Aussage: Die Figur spricht sie mit ihrer eigenen Stimme.
/// Mit [vonSelbst] beginnt sie, sobald die Aussage zu sehen ist und die
/// Erzählerstimme an ist. Ohne Aufnahme gibt es keinen Knopf.
class AussageStimme extends StatefulWidget {
  const AussageStimme({super.key, required this.sitzung, required this.kennung, required this.text, this.vonSelbst = false});

  final PartySitzung sitzung;
  final String kennung, text;
  final bool vonSelbst;

  @override
  State<AussageStimme> createState() => _AussageStimmeState();
}

class _AussageStimmeState extends State<AussageStimme> {
  late final Stimme _stimme = Stimme.erzeugen();
  late bool _an = s.stimmeAn;
  bool _spricht = false;

  PartySitzung get s => widget.sitzung;
  bool get _da => Aufnahmen.instanz.datei(s.daten.fall, widget.kennung, widget.text) != null;

  @override
  void initState() {
    super.initState();
    s.addListener(_geaendert);
    if (_an) _vonSelbst();
  }

  /// Nach dem Aufbau: Der Erzähler auf demselben Bildschirm hat das erste Wort.
  void _vonSelbst() {
    if (!widget.vonSelbst || !_da) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && s.stimmeAn && !_spricht) unawaited(_sprich());
    });
  }

  void _geaendert() {
    if (_an == s.stimmeAn) return;
    _an = s.stimmeAn;
    _an ? _vonSelbst() : _halt();
  }

  Future<void> _sprich() async {
    setState(() => _spricht = true);
    await _stimme.sprichAussage(s.daten.fall, widget.kennung, widget.text);
    if (mounted) setState(() => _spricht = false);
  }

  void _halt() {
    if (_spricht) _stimme.stopp();
  }

  @override
  void dispose() {
    s.removeListener(_geaendert);
    _halt();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_da) return const SizedBox.shrink();
    return IconButton(
      onPressed: _spricht ? _halt : () => unawaited(_sprich()),
      tooltip: _spricht ? _de.aussage_halt : _de.aussage_hoeren,
      icon: Icon(_spricht ? Icons.stop_rounded : Icons.volume_up_rounded),
      color: _spricht ? MRoh.stempelRot : MRoh.tinte,
    );
  }
}
