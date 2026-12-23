/// Sagt [aussage] schon, was [zusatz] noch einmal festhält? Viele Gespräche beginnen wörtlich mit
/// der Behauptung, die darunter als eigene Zeile stünde. Sie gilt als gesagt, wenn fast alle ihre
/// Wörter in derselben Reihenfolge vorkommen und keine Verneinung fehlt.
bool schonGesagt(String aussage, String zusatz) {
  final a = _woerter(aussage), z = _woerter(zusatz);
  if (z.isEmpty) return true;
  // Längste gemeinsame Folge; `gemeinsam[i][j]` gilt für die Reste ab i und j.
  final gemeinsam = [for (var i = 0; i <= z.length; i++) List.filled(a.length + 1, 0)];
  for (var i = z.length - 1; i >= 0; i--) {
    for (var j = a.length - 1; j >= 0; j--) {
      final weiter = gemeinsam[i + 1][j] > gemeinsam[i][j + 1] ? gemeinsam[i + 1][j] : gemeinsam[i][j + 1];
      gemeinsam[i][j] = z[i] == a[j] ? gemeinsam[i + 1][j + 1] + 1 : weiter;
    }
  }
  if (gemeinsam[0][0] < z.length * 0.85) return false;
  return z.where(_verneint).every(a.contains) && a.where(_verneint).every(z.contains);
}

final _trenner = RegExp(r"[^\p{L}\p{N}'’]+", unicode: true);

List<String> _woerter(String s) => [
      for (final w in s.toLowerCase().split(_trenner))
        if (w.isNotEmpty) w,
    ];

bool _verneint(String w) =>
    const {'nicht', 'nichts', 'nie', 'niemals', 'niemand', 'not', 'no', 'never', 'nobody', 'nothing'}.contains(w) || w.startsWith('kein') || w.endsWith("n't") || w.endsWith('n’t');
