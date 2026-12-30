import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'm_fokus_fang.dart';
import 'm_rahmen.dart' show RahmenKnopf;

/// Um den einen Hauptknopf einer Seite am PC: Er zeigt die Taste E, und sie gilt gleich beim ersten Druck, auch wer bis
/// eben die Maus in der Hand hatte. Die Taste verschwindet, solange E etwas anderes täte: in einem Textfeld, auf einem
/// anderen gewählten Knopf, unter einem Fenster oder wenn der Knopf noch gesperrt ist.
class MHaupttaste extends StatefulWidget {
  const MHaupttaste({super.key, required this.child});

  final Widget child;

  /// Zeigt der Hauptknopf an dieser Stelle seine Taste?
  static bool gilt(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Haupttaste>()?.gilt ?? false;

  /// Gehört [ort] zu so einem Hauptknopf?
  static bool um(BuildContext ort) => ort.findAncestorWidgetOfExactType<_Haupttaste>() != null;

  /// Legt sich um den Hauptknopf unter [knoepfe], wenn es genau einen gibt.
  static List<Widget> fuer(List<Widget> knoepfe) {
    bool haupt(Widget a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion;
    return knoepfe.where(haupt).length != 1 ? knoepfe : [for (final k in knoepfe) haupt(k) ? MHaupttaste(child: k) : k];
  }

  @override
  State<MHaupttaste> createState() => _MHaupttasteState();
}

class _MHaupttasteState extends State<MHaupttaste> {
  bool _gilt = true, _geplant = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_plane);
    _plane();
  }

  @override
  void didUpdateWidget(MHaupttaste alt) {
    super.didUpdateWidget(alt);
    _plane();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_plane);
    super.dispose();
  }

  /// Gefragt wird, wenn die Seite steht: Erst dann hat der Knopf seinen Platz unter den anderen.
  void _plane() {
    if (_geplant) return;
    _geplant = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _geplant = false;
      if (!mounted) return;
      final k = FocusManager.instance.primaryFocus, ziel = k is FocusScopeNode ? MFokus.hauptknopf(k) : k;
      final gilt = ziel?.context?.findAncestorStateOfType<_MHaupttasteState>() == this;
      if (gilt != _gilt) setState(() => _gilt = gilt);
    });
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => _Haupttaste(gilt: _gilt, child: widget.child);
}

class _Haupttaste extends InheritedWidget {
  const _Haupttaste({required this.gilt, required super.child});

  final bool gilt;

  @override
  bool updateShouldNotify(_Haupttaste alt) => alt.gilt != gilt;
}
