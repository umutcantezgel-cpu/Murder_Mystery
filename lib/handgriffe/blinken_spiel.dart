import 'funk_spiel.dart' show morseTafel;
import 'handgriff.dart';

/// Ein Schritt: Entweder blinkt man selbst ([sende]), oder drüben blinkt jemand ([lies]).
class BlinkSchritt {
  BlinkSchritt(Map<String, Object?> d) : sende = d.text('sende').toUpperCase(), lies = d.text('lies').toUpperCase(), text = d.text('text');

  final String sende, lies;

  /// Was danach geschieht.
  final String text;
  bool get eigen => sende.isNotEmpty;
  String get wort => eigen ? sende : lies;
}

enum BlinkPhase { senden, sehen, lesen, fertig }

/// Mit Licht reden. Kurz und lang entscheidet, wie lange man den Knopf hält.
class BlinkenSpiel {
  BlinkenSpiel(Map<String, Object?> szene) : schritte = [for (final s in szene.liste('schritte')) BlinkSchritt(s)] {
    _beginne();
  }

  /// Ab so vielen Sekunden ist ein Licht lang.
  static const lang = 0.42;

  final List<BlinkSchritt> schritte;
  int schritt = 0;
  BlinkPhase phase = BlinkPhase.fertig;

  /// Fertige Buchstaben des laufenden Wortes und Lichter des laufenden Buchstabens.
  int weit = 0, lichter = 0;

  BlinkSchritt? get jetzt => schritt < schritte.length ? schritte[schritt] : null;
  String get wort => jetzt?.wort ?? '';
  String get buchstabe => weit < wort.length ? wort[weit] : '';

  /// Punkte und Striche des laufenden Buchstabens.
  String get code => zeichen(buchstabe);
  String codeVon(String b) => zeichen(b);
  static String zeichen(String b) => morseTafel[b] ?? '';
  bool get ganz => wort.isNotEmpty && weit >= wort.length;

  void _beginne() {
    weit = lichter = 0;
    phase = switch (jetzt) { null => BlinkPhase.fertig, final s => s.eigen ? BlinkPhase.senden : BlinkPhase.sehen };
  }

  /// Ein Licht ist wieder aus. `null`: weiter so, wahr: Der Buchstabe steht,
  /// falsch: Das passte nicht, und der Buchstabe beginnt von vorn.
  bool? licht({required bool lang}) {
    if (phase != BlinkPhase.senden || ganz) return null;
    if ((code[lichter] == '-') != lang) {
      lichter = 0;
      return false;
    }
    if (++lichter < code.length) return null;
    lichter = 0;
    weit++;
    return true;
  }

  void gesehen() => phase = BlinkPhase.lesen;

  bool lies(String b) {
    if (phase != BlinkPhase.lesen || b != buchstabe) return false;
    weit++;
    return true;
  }

  void weiter() {
    schritt++;
    _beginne();
  }

  /// Zwölf Buchstaben zur Wahl: die des Wortes und die, die ihnen am ähnlichsten sehen.
  List<String> get tafel {
    final gut = {...wort.split('')}, rest = [for (final b in morseTafel.keys) if (b.length == 1 && RegExp('[A-Z]').hasMatch(b) && !gut.contains(b)) b];
    int fremd(String b) => [for (final g in gut) _abstand(morseTafel[b]!, morseTafel[g]!)].fold(9, (a, x) => x < a ? x : a);
    rest.sort((a, b) => fremd(a) != fremd(b) ? fremd(a).compareTo(fremd(b)) : a.compareTo(b));
    return [...gut, ...rest.take(12 - gut.length)]..sort();
  }

  static int _abstand(String a, String b) {
    var n = (a.length - b.length).abs() * 2;
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] != b[i]) n++;
    }
    return n;
  }

  /// Nach einer Pause fängt der Schritt von vorn an.
  List<int> get stand => [schritt];
  void uebernimm(Object? v) {
    if (v is! List || v.length != 1 || v.first is! num) return;
    final s = (v.first as num).toInt();
    if (s < 0 || s > schritte.length || s == schritt) return;
    schritt = s;
    _beginne();
  }
}
