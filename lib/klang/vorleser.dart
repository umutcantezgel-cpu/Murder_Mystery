import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'klang.dart';
import 'szenenstimmen.dart';

/// Ein Knopf, der einen Text vorlesen lässt und das Vorlesen anhält. Ohne Aufnahme oder bei ausgeschaltetem Ton ist er nicht da.
class Hoerknopf extends StatelessWidget {
  const Hoerknopf({super.key, required this.stimmen, required this.zeilen, this.farbe, this.farbeAn});
  final Szenenstimmen stimmen;

  /// Wer was sagt. `null` oder `''` ist der Erzähler.
  final List<(String?, String)> zeilen;
  final Color? farbe, farbeAn;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([stimmen, Klang.instanz.an]),
    builder: (context, _) {
      if (!Klang.instanz.an.value || !zeilen.any((z) => stimmen.hat(z.$1, z.$2))) return const SizedBox.shrink();
      final l = L.of(context), f = MFarben.von(context), an = stimmen.liest(zeilen);
      // Die Eingabetaste springt zum nächsten Schritt, nicht hierher.
      return MNebensache(
        child: IconButton(
          onPressed: an ? stimmen.still : () => unawaited(stimmen.lies(zeilen)),
          tooltip: an ? l.aussage_halt : l.vorleser_titel,
          icon: Icon(an ? Icons.stop_rounded : Icons.volume_up_rounded, size: 26),
          style: IconButton.styleFrom(foregroundColor: an ? farbeAn ?? f.akzentHell : farbe ?? f.papier, minimumSize: const Size.square(48)),
        ),
      );
    },
  );
}

/// Ein Absatz, der hinterlegt ist, solange er vorgelesen wird, und dabei in Sicht rückt.
class Lesezeile extends StatefulWidget {
  const Lesezeile({super.key, required this.stimmen, this.wer, required this.text, required this.farbe, required this.child});
  final Szenenstimmen stimmen;
  final String? wer;
  final String text;
  final Color farbe;
  final Widget child;

  @override
  State<Lesezeile> createState() => _LesezeileState();
}

class _LesezeileState extends State<Lesezeile> {
  bool _dran = false;

  @override
  void initState() {
    super.initState();
    widget.stimmen.addListener(_hoere);
    _dran = widget.stimmen.klingt(widget.wer, widget.text);
  }

  @override
  void didUpdateWidget(Lesezeile alt) {
    super.didUpdateWidget(alt);
    if (alt.stimmen != widget.stimmen) {
      alt.stimmen.removeListener(_hoere);
      widget.stimmen.addListener(_hoere);
    }
    _dran = widget.stimmen.klingt(widget.wer, widget.text);
  }

  @override
  void dispose() {
    widget.stimmen.removeListener(_hoere);
    super.dispose();
  }

  void _hoere() {
    final dran = widget.stimmen.klingt(widget.wer, widget.text);
    if (dran == _dran || !mounted) return;
    setState(() => _dran = dran);
    if (!dran) return;
    final dauer = MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 420);
    // Erst das Ende, dann der Anfang: Bei langen Absätzen zählt der Anfang.
    unawaited(() async {
      await Scrollable.ensureVisible(context, duration: dauer, curve: Curves.easeInOut, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      if (mounted) await Scrollable.ensureVisible(context, duration: dauer, curve: Curves.easeInOut, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
    }());
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // Ragt ein wenig über den Text hinaus, ohne ihn zu verschieben.
    decoration: BoxDecoration(boxShadow: _dran ? [BoxShadow(color: widget.farbe, spreadRadius: 6)] : null),
    child: widget.child,
  );
}
