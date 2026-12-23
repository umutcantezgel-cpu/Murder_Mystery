import 'dart:async';

import 'package:flutter/widgets.dart';

import '../abend/abend_speicher.dart';
import '../app/router.dart';
import '../l10n/lookup.dart';
import 'schnellstart.dart';

/// Hält das Menü am App-Symbol passend: Liegt ein Abend bereit, steht „Abend fortsetzen“ mit seinem Titel ganz oben.
/// Sitzt einmal um die ganze App und zeichnet selbst nichts.
class SymbolMenue extends StatefulWidget {
  const SymbolMenue({super.key, required this.child});

  final Widget child;

  @override
  State<SymbolMenue> createState() => _SymbolMenueState();
}

class _SymbolMenueState extends State<SymbolMenue> {
  late L _l;

  @override
  void initState() {
    super.initState();
    AbendSpeicher.abgelegt.addListener(_schreiben);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l = L.of(context);
    _schreiben(); // Auch nach einem Wechsel der Sprache.
  }

  @override
  void dispose() {
    AbendSpeicher.abgelegt.removeListener(_schreiben);
    super.dispose();
  }

  void _schreiben() => unawaited(_lesenUndSchreiben());

  Future<void> _lesenUndSchreiben() async {
    // Solange noch niemand nachgesehen hat, sieht `lesen` nach und meldet sich danach selbst.
    if (AbendSpeicher.abgelegt.value == null) {
      await AbendSpeicher.lesen();
      return;
    }
    final titel = (await AbendSpeicher.lesen())?['titel'] as String?;
    if (!mounted) return;
    Schnellstart.instanz.setzen([
      if (AbendSpeicher.abgelegt.value == true) Sprung(SprungBild.weiter, _l.abend_fortsetzen, Routes.weiter, dazu: titel),
      Sprung(SprungBild.mitspielen, _l.sprung_mitspielen, Routes.beitreten, dazu: _l.sprung_mitspielen_dazu),
      Sprung(SprungBild.abend, _l.detektei_neuer_abend, Routes.abendNeu),
    ]);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
