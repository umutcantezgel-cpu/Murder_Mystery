import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../abend/abend_halter.dart';
import '../abend/abend_speicher.dart';
import '../app/router.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';

/// Führt ohne Umweg in den abgelegten Abend zurück (Route `/weiter`): vom App-Symbol, nach dem Neuladen im Browser
/// und wenn das Handy die App im Hintergrund beendet hat. Liegt keiner bereit oder lässt er sich nicht laden, geht es
/// zum Start; dort steht „Abend fortsetzen“ samt Hinweis, wenn etwas nicht stimmt.
class WeiterSeite extends StatefulWidget {
  const WeiterSeite({super.key});

  @override
  State<WeiterSeite> createState() => _WeiterSeiteState();
}

class _WeiterSeiteState extends State<WeiterSeite> {
  /// Meist ist der Abend sofort da. Das Rad erscheint nur, wenn es dauert.
  bool _dauert = false;
  late final Timer _uhr;

  @override
  void initState() {
    super.initState();
    _uhr = Timer(const Duration(milliseconds: 500), () => setState(() => _dauert = true));
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_weiter()));
  }

  @override
  void dispose() {
    _uhr.cancel();
    super.dispose();
  }

  Future<void> _weiter() async {
    if (!mounted) return;
    final halter = context.read<AbendHalter>();
    if (!halter.laeuft) {
      try {
        final s = await AbendSpeicher.fortsetzen(context.read<MetaStore>());
        if (!mounted) return s?.dispose();
        if (s != null) halter.uebernehmen(s);
      } catch (e) {
        debugPrint('ABEND weiter fehler $e');
        if (!mounted) return;
      }
    }
    context.go(halter.laeuft ? Routes.abend : Routes.start);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: MFarben.von(context).grund,
    body: _dauert ? const Center(child: CircularProgressIndicator()) : null,
  );
}
