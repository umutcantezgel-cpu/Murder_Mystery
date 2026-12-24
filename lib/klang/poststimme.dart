import 'dart:async';

import 'package:flutter/material.dart';

import '../geraet/stimmlager.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'kapitelstimme.dart';
import 'klang.dart';

/// Was es zu einer Zustellung zu hören gibt.
enum Poststelle {
  /// Der Erzähler: woher der Zettel kommt und was auf der Hälfte steht.
  zettel,

  /// Das ganze Blatt, zum ersten Mal in der Stimme dessen, der es geschrieben hat.
  ganz,

  /// Die Antwort, gelesen von denen, die sie schicken.
  antwort,
}

/// Liest eine Zustellung vor, immer nur eine Stelle. Je Akte gibt es ein Band
/// (`post_<akte>`, aufgenommen mit `werkstatt/stimme.py post`); Handys laden es nach.
/// Ohne Band bleibt alles beim Lesen.
class Poststimme extends ChangeNotifier {
  Poststimme({required String id, required this.nach, required List<String> text, required List<String> halb, required List<String> ganz, required List<String> antwort})
      : _zeilen = {
          Poststelle.zettel: [for (final t in text) ('$id.zettel', t), ('$id.halb', amStueck(halb))],
          Poststelle.ganz: [('$id.ganz', amStueck(ganz))],
          Poststelle.antwort: [for (final t in antwort) ('$id.antwort', t)],
        } {
    Stimmlager.instanz.addListener(_holen);
    unawaited(_holen());
  }

  /// Der Teil der Geschichte, zu dem die Zustellung gehört.
  final String nach;
  final Map<Poststelle, List<(String, String)>> _zeilen;

  Kapitelstimme? _band;
  Poststelle? _liest;
  Timer? _gleich;

  /// Was gelesen werden sollte, als das Band noch unterwegs war, und wann.
  (Poststelle, DateTime)? _wunsch;
  bool _holt = false, _weg = false;

  /// Die Zeilen eines Blatts als ein Text. Nur wo ein neuer Satz beginnt, kommt ein Punkt
  /// dazwischen (`am_stueck` in der Werkstatt macht es genauso).
  static String amStueck(List<String> zeilen) => zeilen.skip(1).fold(zeilen.first, (text, z) {
        final neu = RegExp(r'[\p{L}\p{N}]$', unicode: true).hasMatch(text) && RegExp(r'^\p{Lu}', unicode: true).hasMatch(z);
        return '$text${neu ? '. ' : ' '}$z';
      });

  Future<void> _holen() async {
    if (_holt || _weg || _band != null) return;
    _holt = true;
    final neu = await Kapitelstimme.laden('post_$nach');
    _holt = false;
    if (_weg || !neu.gibtEs) return neu.dispose();
    _band = neu;
    notifyListeners();
    if (_wunsch case (final s, final wann) when DateTime.now().difference(wann) < const Duration(seconds: 8)) unawaited(_lies(s));
  }

  /// Ist diese Stelle eingesprochen?
  bool hat(Poststelle s) => _band != null && _zeilen[s]!.every((z) => _band!.hat(z.$1, z.$2));
  bool liest(Poststelle s) => _liest == s;

  /// Liest [s] von selbst vor, sobald [warte] um ist: Erst klingt der Einsatz aus.
  void gleich(Poststelle s, Duration warte) {
    halt();
    _gleich = Timer(warte, () => unawaited(_lies(s)));
  }

  /// Der Knopf: vorlesen oder aufhören.
  void umschalten(Poststelle s) => _liest == s ? halt() : unawaited(_lies(s, trotzStumm: true));

  Future<void> _lies(Poststelle s, {bool trotzStumm = false}) async {
    halt();
    if (_band == null) _wunsch = (s, DateTime.now());
    if (_weg || !hat(s) || !Klang.instanz.an.value) return;
    _liest = s;
    notifyListeners();
    if (trotzStumm) Klang.instanz.trotzStumm(this, true);
    await _band!.sprichAlle(_zeilen[s]!);
    if (trotzStumm) Klang.instanz.trotzStumm(this, false);
    if (_weg || _liest != s) return;
    _liest = null;
    notifyListeners();
  }

  void halt() {
    _gleich?.cancel();
    _wunsch = null;
    if (_liest == null) return;
    _liest = null;
    _band?.stopp();
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    halt();
    Stimmlager.instanz.removeListener(_holen);
    _band?.dispose();
    super.dispose();
  }
}

/// Hörknopf zu einer Stelle der Zustellung. Ohne Aufnahme oder bei abgeschaltetem Ton gibt es keinen.
class PostVorlesen extends StatelessWidget {
  const PostVorlesen({super.key, required this.stimme, required this.stelle});

  final Poststimme? stimme;
  final Poststelle stelle;

  @override
  Widget build(BuildContext context) {
    final s = stimme;
    if (s == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([s, Klang.instanz.an]),
      builder: (context, _) {
        if (!s.hat(stelle) || !Klang.instanz.an.value) return const SizedBox.shrink();
        final l = L.of(context), liest = s.liest(stelle);
        return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: MMass.s4),
            child: MKnopf(text: liest ? l.aussage_halt : l.vorleser_titel, art: MKnopfArt.leise, icon: liest ? Icons.stop_rounded : Icons.volume_up_rounded, onPressed: () => s.umschalten(stelle)),
          ),
        );
      },
    );
  }
}
