import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geraet/stimmlager.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'band.dart';

/// Poldi erzählt zu seinen Bändern. Was er sagt, liegt im Band `ohrenzeuge`
/// (`werkstatt/stimme.py ohrenzeuge`), Handys laden es nach. Bis dahin, und bei
/// abgeschaltetem Ton, liest man selbst.
class Poldi extends ChangeNotifier {
  Poldi() {
    Stimmlager.instanz
      ..addListener(_holen)
      ..holen('ohrenzeuge');
    unawaited(_holen());
  }

  static const look = LookDef(
    coat: '#3e7352',
    skin: '#eac3a6',
    hair: '#dcdcdc',
    hat: 'beret',
    build: 'small',
    gender: 'm',
    clothing: 'Tannengrüne Strickweste, Fliege, zwei verschiedene Schuhe',
    feature: 'Rundlich, kurze Beine, flinke Hände',
  );

  Kapitelstimme? _band;
  bool _holt = false, _weg = false;
  Timer? _gleich;

  /// Was er sagen wollte, als das Band noch unterwegs war, und wann.
  (List<Satz>, DateTime)? _wunsch;
  Satz? _sagt;

  Future<void> _holen() async {
    if (_holt || _weg || _band != null) return;
    _holt = true;
    final neu = await Kapitelstimme.laden('ohrenzeuge');
    _holt = false;
    if (_weg || !neu.gibtEs) return neu.dispose();
    _band = neu;
    notifyListeners();
    if (_wunsch case (final was, final wann) when DateTime.now().difference(wann) < const Duration(seconds: 6)) unawaited(_rede(was));
  }

  bool hat(Satz s) => _band != null && Satz.absaetze(s.text).every((a) => _band!.hat('poldi', a));
  bool get redet => _sagt != null;
  bool sagt(Satz s) => identical(_sagt, s);

  /// Sagt die Sätze der Reihe nach, sobald [warte] um ist.
  void sag(List<Satz> was, {Duration warte = Duration.zero}) {
    still();
    final alle = [for (final s in was) if (s.de.isNotEmpty) s];
    if (alle.isEmpty) return;
    late final Timer meiner;
    _gleich = meiner = Timer(warte, () async {
      // Im Browser startet die Tonausgabe erst mit dem ersten Tipp.
      if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
      if (identical(_gleich, meiner)) unawaited(_rede(alle));
    });
  }

  Future<void> _rede(List<Satz> was) async {
    still();
    if (_band == null) _wunsch = (was, DateTime.now());
    if (_weg || !was.every(hat) || !Klang.instanz.an.value) return;
    _sagt = was.first;
    notifyListeners();
    final teile = [for (final s in was) for (final a in Satz.absaetze(s.text)) (s, a)];
    await _band!.sprichAlle([for (final (_, a) in teile) ('poldi', a)], vor: (i) {
      if (_weg) return;
      _sagt = teile[i].$1;
      notifyListeners();
    });
    if (_weg || _sagt == null || !identical(_sagt, was.last)) return;
    _sagt = null;
    notifyListeners();
  }

  void still() {
    _gleich?.cancel();
    _gleich = null;
    _wunsch = null;
    if (_sagt == null) return;
    _sagt = null;
    _band?.stopp();
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    still();
    Stimmlager.instanz.removeListener(_holen);
    _band?.dispose();
    super.dispose();
  }
}

/// Poldi neben dem, was er sagt. Ein Tipp, und er sagt es noch einmal.
class PoldiSagt extends StatelessWidget {
  const PoldiSagt(this.poldi, this.saetze, {super.key, required this.groesse, this.farbe, this.kopf = 92, this.vorher});
  final Poldi? poldi;
  final List<Satz> saetze;
  final double groesse, kopf;

  /// Bevor er auf einen Tipp hin redet: Das Band hält an.
  final VoidCallback? vorher;

  /// Die Farbe des letzten Satzes, etwa für das Ende einer Kiste.
  final Color? farbe;

  @override
  Widget build(BuildContext context) => switch (poldi) {
        final p? => ListenableBuilder(listenable: p, builder: (context, _) => _bild(context, p)),
        null => _bild(context, null),
      };

  Widget _bild(BuildContext context, Poldi? p) {
    final s = MSchrift.von(context), f = MFarben.von(context), l = L.of(context);
    final redet = p != null && saetze.any(p.sagt), kann = p != null && saetze.every(p.hat);
    final bild = Container(
      width: kopf,
      height: kopf,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF24352B), border: Border.all(color: redet ? f.akzentHell : f.akzent.withValues(alpha: 0.5), width: redet ? 3 : 2)),
      // Still ist er ein Bild; nur wenn er redet, bewegt sich der Mund.
      child: OverflowBox(
        maxWidth: kopf * 1.16,
        maxHeight: kopf * 1.16,
        alignment: const Alignment(0, 0.1),
        child: redet ? LebendesPortrait(look: Poldi.look, size: kopf * 1.16, spricht: true, stimmung: PortraitStimmung.freundlich) : Portrait(look: Poldi.look, size: kopf * 1.16, background: false),
      ),
    );
    final zeile = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: bild),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, x) in saetze.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                Text(x.text, style: s.kursiv.copyWith(fontSize: groesse, height: 1.32, color: i == saetze.length - 1 ? farbe : null)),
              ],
            ],
          ),
        ),
      ],
    );
    if (!kann) return zeile;
    return Semantics(
      button: true,
      hint: redet ? null : l.ohr_nochmal,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)),
        onTap: () {
          if (redet) return p.still();
          vorher?.call();
          p.sag(saetze);
        },
        child: zeile,
      ),
    );
  }
}
