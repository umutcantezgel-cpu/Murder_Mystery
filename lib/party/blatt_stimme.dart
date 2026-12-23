import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/aufnahmen.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'stimme.dart';

/// Hörknopf unter einem Blatt, das außerhalb des Abends liegt (Nachspiel):
/// Es wird vorgelesen, vom Erzähler oder von dem, der es geschrieben hat. Wer
/// das Blatt weglegt, bricht ab. Ohne Aufnahme gibt es keinen Knopf.
class BlattStimme extends StatefulWidget {
  const BlattStimme({super.key, required this.akte, required this.kennung, required this.text});

  /// Das Nachspiel zum Täter-Pfad [pfad]: Überschrift, Absätze und
  /// Schlusssatz am Stück, so wie die Werkstatt sie einspricht.
  BlattStimme.nachspiel({super.key, required this.akte, required String pfad, required String titel, required List<String> zeilen, required String satz})
      : kennung = 'nachspiel_$pfad',
        text = [RegExp(r'[.!?…]$').hasMatch(titel) ? titel : '$titel.', ...zeilen, satz].join(' ');

  final String akte, kennung, text;

  @override
  State<BlattStimme> createState() => _BlattStimmeState();
}

class _BlattStimmeState extends State<BlattStimme> {
  late final Stimme _stimme = Stimme.erzeugen();
  bool _spricht = false;

  Future<void> _sprich() async {
    setState(() => _spricht = true);
    Klang.instanz.trotzStumm(this, true);
    await _stimme.sprichAussage(widget.akte, widget.kennung, widget.text);
    Klang.instanz.trotzStumm(this, false);
    if (mounted) setState(() => _spricht = false);
  }

  @override
  void dispose() {
    if (_spricht) _stimme.stopp();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Aufnahmen.instanz.datei(widget.akte, widget.kennung, widget.text) == null) return const SizedBox.shrink();
    final l = L.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _spricht ? _stimme.stopp : () => unawaited(_sprich()),
        style: TextButton.styleFrom(foregroundColor: MRoh.stempelRot, padding: const EdgeInsets.symmetric(horizontal: MMass.s8), minimumSize: const Size(48, 48)),
        icon: Icon(_spricht ? Icons.stop_rounded : Icons.volume_up_rounded),
        label: Text(_spricht ? l.aussage_halt : l.vorleser_titel, style: MPapierSchrift.maschine.copyWith(color: MRoh.stempelRot)),
      ),
    );
  }
}
