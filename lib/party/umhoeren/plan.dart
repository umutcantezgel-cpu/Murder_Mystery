import 'package:mordakte_core/runden.dart' show BotGespraech;

/// Zwei, die gerade zusammenstehen, oder jemand, der auf den Detektiv wartet.
class Getuschel {
  const Getuschel(this.gespraech, this.partner, {required this.pflicht});

  final BotGespraech gespraech;

  /// Wer dabeisteht. `null`: Der Satz gilt dem Detektiv oder jemandem, der nicht im Haus ist.
  final String? partner;

  /// Geht es um die Nacht? Das will vor der Ermittlung gehört sein.
  final bool pflicht;

  String get id => gespraech.id;
  String get wer => gespraech.rolle;

  /// Gehört [figur] dazu?
  bool mit(String figur) => figur == wer || figur == partner;
}

/// Wer jetzt mit wem zusammensteht. Jeder kann nur an einem Ort sein, also laufen nie alle Gespräche einer Runde
/// zugleich: Ist eines gehört, gehen die beiden auseinander, und jeder sucht sich den Nächsten.
///
/// Gespräche über die Nacht ([pflicht]) gehen vor. Was am Rande geredet wird ([amRande]), füllt nur auf: Es hält nie
/// jemanden fest, der noch etwas Wichtiges zu sagen hat. Wer schon beisammensteht ([bisher]), bleibt es.
List<Getuschel> werGeradeRedet({
  required List<BotGespraech> pflicht,
  required List<BotGespraech> amRande,
  required Set<String> gehoert,
  required Set<String> imHaus,
  Set<String> bisher = const {},
}) {
  final belegt = <String>{}, aus = <Getuschel>[];
  void fuelle(List<BotGespraech> liste, {required bool wichtig}) {
    for (final g in [...liste.where((g) => bisher.contains(g.id)), ...liste.where((g) => !bisher.contains(g.id))]) {
      if (gehoert.contains(g.id) || !imHaus.contains(g.rolle) || belegt.contains(g.rolle)) continue;
      final partner = g.anrede != g.rolle && imHaus.contains(g.anrede) ? g.anrede : null;
      if (belegt.contains(partner)) continue;
      belegt.addAll([g.rolle, ?partner]);
      aus.add(Getuschel(g, partner, pflicht: wichtig));
    }
  }

  fuelle(pflicht, wichtig: true);
  fuelle(amRande, wichtig: false);
  return aus;
}

/// Fetzen aus einem Satz, wie man sie im Vorbeigehen aufschnappt.
List<String> fetzen(String text) {
  final worte = text.replaceAll(RegExp(r'[„“”"»«]'), '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  return [
    for (var i = 0; i < worte.length; i += 7)
      if (worte.skip(i).take(4).toList() case final teil when teil.length > 1) '… ${teil.join(' ').replaceAll(RegExp(r'[.,;:!?]+$'), '')} …',
  ];
}
