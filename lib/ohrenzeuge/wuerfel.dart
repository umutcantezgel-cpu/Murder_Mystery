import 'dart:math' as math;

import '../puppenhaus/tage.dart' show Nachtkalender;
import 'band.dart';
import 'figur.dart' show Gestalt;

/// Zufall, der überall gleich fällt: auf dem Handy, im Browser und am PC.
class Glueck {
  Glueck(int saat) : _s = saat % 2147483646 + 1 {
    for (var i = 0; i < 5; i++) {
      _wurf();
    }
  }
  int _s;

  int _wurf() => _s = _s * 48271 % 2147483647;
  int bis(int n) => _wurf() ~/ 7 % n;
  bool chance(int prozent) => bis(100) < prozent;
  T eins<T>(List<T> l) => l[bis(l.length)];
  List<T> misch<T>(Iterable<T> l) {
    final a = [...l];
    for (var i = a.length - 1; i > 0; i--) {
      final j = bis(i + 1), t = a[i];
      a[i] = a[j];
      a[j] = t;
    }
    return a;
  }
}

/// Lose Bänder: aus einer Zahl wird immer dasselbe Band, gewürfelt in einem Raum aus den Kisten.
abstract final class LoseBaender {
  /// Nur die ersten sechs Räume. In den letzten beiden Kisten steckt die Auflösung.
  static const raeume = 6;

  /// Das Band des Tages, für alle dasselbe: montags leicht, sonntags schwer.
  static (Kiste, Band) desTages(List<Kiste> kisten, DateTime tag) {
    final n = DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026, 1, 5)).inDays;
    final k = kisten[n * 5 % raeume];
    return (k, wuerfle(k, 7919 * n + 13, n % 7 + 1, id: Nachtkalender.kennung(tag)));
  }

  /// So viele lose Bänder liegen je Stufe im Karton.
  static const funde = 99999;

  /// Woran man ein loses Band wiederfindet, wenn man es verschickt.
  static String fund(int saat, int schwer) => '$saat.$schwer';

  static (int saat, int schwer)? ausFund(String? text) {
    final m = RegExp(r'^(\d{1,5})\.([1-7])$').firstMatch(text ?? '');
    final saat = int.parse(m?[1] ?? '0');
    return saat == 0 ? null : (saat, int.parse(m![2]!));
  }

  /// Ein loses Band, [schwer] von 1 bis 7.
  static (Kiste, Band) lose(List<Kiste> kisten, int saat, int schwer) {
    final k = kisten[Glueck(saat * 31 + schwer).bis(raeume)];
    return (k, wuerfle(k, saat, schwer, id: 'lose.$saat.$schwer'));
  }

  static Band wuerfle(Kiste k, int saat, int schwer, {required String id}) {
    for (var versuch = 0; versuch < 60; versuch++) {
      final b = _versuch(k, Glueck(saat * 97 + versuch * 1009 + schwer), schwer, id);
      if (b != null) return b;
    }
    throw StateError('$id: kein Band gefunden');
  }

  static Band? _versuch(Kiste k, Glueck w, int schwer, String id) {
    final alle = w.misch(k.leute.values).take(math.min(k.leute.length, 3 + (schwer + 1) ~/ 3)).toList();
    final tueren = [for (final o in k.orte.values) if (o.tuer) o], dinge = [for (final o in k.orte.values) if (!o.tuer) o];
    final wo = <String, String>{}, war = <String>{}, zeilen = <String>[];
    final kamen = <String>[], gingen = <String, String>{}, benutzt = <String, Set<String>>{}, vonAnfang = <String>{};

    bool tier(Person p) => p.gestalt == Gestalt.hund || p.gestalt == Gestalt.gans;
    String platz() {
      final frei = [for (final d in dinge) if (!wo.containsValue(d.id)) d.id];
      if (frei.isNotEmpty && !w.chance(12)) return w.eins(frei);
      // Sonst irgendwo im freien Raum, aber niemand auf den Füßen eines anderen.
      return w.misch(const ['-0.25,0.55', '0.05,0.45', '0.3,0.58', '-0.1,0.68']).firstWhere((s) => !wo.containsValue(s), orElse: () => '0.18,0.36');
    }

    // Wer trägt fremde Schuhe? Nur Menschen tauschen, und nur mit jemandem, der anders klingt.
    final verkleidet = <String>{};
    if (schwer >= 3) {
      final m = [for (final p in alle) if (!tier(p)) p];
      if (m.length > 1 && m[0].schuh.klang != m[1].schuh.klang) {
        zeilen.add('${m[0].id} traegt ${m[1].id}');
        verkleidet.add(m[0].id);
        if (schwer >= 6) {
          zeilen.add('${m[1].id} traegt ${m[0].id}');
          verkleidet.add(m[1].id);
        }
      }
    }
    final offen = <String>{};
    for (final p in alle.take(w.bis(2) + (schwer > 4 ? 1 : 0))) {
      wo[p.id] = platz();
      vonAnfang.add(p.id);
      war.add(p.id);
      zeilen.add('${p.id} da ${wo[p.id]}');
    }

    var zuletzt = '';
    final schritte = 4 + schwer;
    final schnitt = schwer >= 4 && w.chance(45) ? 2 + w.bis(schritte - 2) : -1;
    for (var i = 0; i < schritte; i++) {
      if (i == schnitt) {
        zeilen
          ..add('still 0.5')
          ..add('schnitt')
          ..add('still 0.4');
      }
      final wartet = [for (final p in alle) if (!wo.containsKey(p.id) && !gingen.containsKey(p.id)) p], da = [for (final p in alle) if (wo.containsKey(p.id) && p.id != zuletzt) p];
      // Manchmal gehen zwei zugleich.
      final auch = i > 0 && schwer >= 2 && w.chance(8 + schwer * 6) ? '+0.${3 + w.bis(5)} ' : '';
      final wurf = w.bis(100);
      if (wartet.isNotEmpty && (da.isEmpty || wurf < 42)) {
        final p = wartet.first, t = w.eins(tueren), z = platz();
        zeilen.add('$auch${p.id} kommt ${t.id} $z');
        wo[p.id] = z;
        war.add(p.id);
        kamen.add(p.id);
        offen.add(p.id);
        zuletzt = p.id;
        continue;
      }
      if (da.isEmpty) continue;
      final p = w.eins(da);
      if (wurf < 60 || offen.contains(p.id) && wurf < 75) {
        zeilen.add('${p.id} eigen');
        offen.remove(p.id);
      } else if (wurf < 72 && !tier(p) && k.orte[wo[p.id]]?.klang != null) {
        zeilen.add('${p.id} macht ${wo[p.id]}');
        (benutzt[wo[p.id]!] ??= {}).add(p.id);
      } else if (wurf < 86 || wo.length < 2) {
        final z = platz();
        if (z == wo[p.id]) continue;
        zeilen.add('$auch${p.id} zu $z');
        wo[p.id] = z;
        offen.add(p.id);
      } else {
        final t = w.eins(tueren);
        zeilen.add('$auch${p.id} geht ${t.id}');
        wo.remove(p.id);
        gingen[p.id] = t.id;
        offen.add(p.id);
      }
      zuletzt = p.id;
    }
    // Wer sich nur am Takt verrät, verrät sich noch einmal deutlicher: Auf Teppich und in fremden Schuhen muss man ihn hören.
    for (final p in alle) {
      final heimlich = verkleidet.contains(p.id) || k.leute.values.where((q) => q.schuh.klang == p.schuh.klang).length > 1;
      if (heimlich && war.contains(p.id) && !zeilen.any((z) => z == '${p.id} eigen')) {
        if (!wo.containsKey(p.id)) return null;
        zeilen.add('${p.id} eigen');
      }
    }

    final roh = Band(id: id, titel: Satz.leer, vor: Satz.leer, zeilen: zeilen, fragen: const []);
    final ton = Tonband(k, roh);
    if (ton.spuren.length < 2 || ton.spuren.length > 6 || ton.dauer > 62000 || ton.dauer < 10000) return null;
    if (ton.spuren.map((s) => s.person).toSet().length < math.min(3, 1 + schwer)) return null;

    // Fragen, deren Antwort feststeht.
    Antwort wer(String p) => Antwort(k.leute[p]!.name, person: p);
    final leute = [for (final p in k.leute.values) p.id];
    Frage? wahl(Satz text, String richtig, Iterable<String> andere, Antwort Function(String) antwort) {
      final r = w.misch({for (final a in andere) if (a != richtig) a}).take(3).toList();
      return r.isEmpty ? null : Frage(art: Frageart.wahl, text: text, antworten: [antwort(richtig), for (final a in r) antwort(a)]);
    }

    Antwort ort(String o) => Antwort(k.orte[o]!.name);
    final ende = ton.drin(ton.dauer);
    // Von jeder Sorte höchstens eine, damit Poldi nicht dreimal dasselbe fragt.
    final moeglich = <(String, Frage? Function())>[
      if (ende.length == 1)
        ('wer', () => wahl(const Satz('Wer ist am Ende allein im Raum?', 'Who is alone in the room at the end?'), ende.first, war.length > 2 ? war : leute, wer))
      else
        ('zahl', () => Frage(art: Frageart.zahl, text: const Satz('Wie viele sind am Ende noch da?', 'How many are still there at the end?'), richtig: ende.length)),
      if (kamen.length >= 3) ('reihe', () => Frage(art: Frageart.reihe, text: const Satz('In welcher Reihenfolge sind sie gekommen?', 'In which order did they arrive?'), antworten: [for (final p in kamen) wer(p)])),
      if (vonAnfang.length == 1 && war.length > 2) ('wer', () => wahl(const Satz('Wer war von Anfang an da?', 'Who was there from the start?'), vonAnfang.first, war, wer)),
      for (final MapEntry(key: ding, value: wers) in benutzt.entries)
        if (wers.length == 1) ('ding', () => wahl(Satz('Wer war hier zugange: ${k.orte[ding]!.name.de}?', 'Who was busy here: ${k.orte[ding]!.name.en}?'), wers.first, war.length > 2 ? war : leute, wer)),
      for (final MapEntry(key: p, value: t) in gingen.entries)
        ('tuer', () => wahl(Satz('${k.leute[p]!.name.de} ist gegangen. Durch welche Tür?', '${k.leute[p]!.name.en} has left. Through which door?'), t, [for (final o in tueren) o.id], ort)),
      for (final p in ende)
        if (k.orte.containsKey(wo[p]) && ton.spuren.any((s) => s.person == p)) ('wo', () => wahl(Satz('${k.leute[p]!.name.de} ist noch da. Wo?', '${k.leute[p]!.name.en} is still there. Where?'), wo[p]!, [for (final o in dinge) o.id], ort)),
      for (final t in tueren)
        if (t.klang case final kl?)
          if (tueren.where((o) => o.klang == kl).length == 1 && ton.schall.any((s) => s.datei.startsWith(kl)))
            ('zahl', () => Frage(art: Frageart.zahl, text: Satz('Wie oft war diese Tür zu hören: ${t.name.de}?', 'How many times did you hear this door: ${t.name.en}?'), richtig: ton.schall.where((s) => s.art == Schallart.tuer && s.datei.replaceFirst(RegExp(r'\d+$'), '') == kl).length)),
    ];
    final fragen = <Frage>[], sorten = <String>{};
    for (final (sorte, f) in w.misch(moeglich)) {
      if (fragen.length == (schwer < 3 ? 2 : 3)) break;
      if (sorten.contains(sorte)) continue;
      if (f() case final q?) {
        fragen.add(q);
        sorten.add(sorte);
      }
    }
    if (schnitt >= 0 && ton.schnitte.isNotEmpty) {
      if (fragen.length > 2) fragen.removeLast();
      fragen.add(Frage(art: Frageart.stelle, text: const Satz('Einmal knackt es: Da ist das Band geklebt. Wo?', 'There is one click: the tape was spliced there. Where?'), richtig: ton.schnitte.first, spiel: 1500));
    }
    if (fragen.length < 2) return null;

    final falsch = schwer >= 5 && w.chance(55);
    return Band(
      id: id,
      titel: w.eins(_titel),
      vor: w.eins(_vor),
      zeilen: zeilen,
      fragen: fragen,
      tipp: verkleidet.isEmpty ? w.eins(_tipp) : const Satz('Jemand trägt fremde Schuhe. Vergleichen Sie den Takt mit dem Regal, nicht den Klang.', 'Somebody is wearing borrowed shoes. Compare the beat with the shelf, not the sound.'),
      nach: w.eins(_nach),
      tempo: falsch ? w.eins(const [0.7, 1.3]) : 1,
      pendel: falsch || k.id == 'uhren' ? 1 : 0,
    );
  }

  static const _titel = [
    Satz('Ohne Datum', 'No Date'),
    Satz('Zwischen zwei Nummern', 'Between Two Numbers'),
    Satz('Vergessen auszuschalten', 'Forgot to Switch It Off'),
    Satz('Ein gewöhnlicher Dienstag', 'An Ordinary Tuesday'),
    Satz('Rest von der Spule', 'The End of the Reel'),
    Satz('Nach Dienstschluss', 'After Hours'),
    Satz('Wer war das?', 'Who Was That?'),
    Satz('Halb sieben oder halb acht', 'Half Past Six or Half Past Seven'),
    Satz('Der Zettel ist abgefallen', 'The Label Came Off'),
    Satz('Probe eins, zwei', 'Testing, One, Two'),
    Satz('Da war noch was', 'There Was Something Else'),
    Satz('Vor dem Regen', 'Before the Rain'),
  ];
  static const _vor = [
    Satz('Das ist zwischen zwei andere Bänder gerutscht. Ich weiß nicht mehr, wer das ist. Sie finden es heraus.', 'This one slipped in between two others. I can\'t remember who that is. You will find out.'),
    Satz('Ich hab das Gerät laufen lassen und bin Kaffee holen gegangen. Danach hat mir keiner sagen wollen, was war.', 'I left the machine running and went to get coffee. Afterwards nobody would tell me what had happened.'),
    Satz('Auf der Schachtel steht „wichtig“. Meine Schrift. Mehr steht da nicht.', 'The box says “important”. My handwriting. That is all it says.'),
    Satz('Kopfhörer auf, Augen zu. Ich sag nichts, sonst beeinfluss ich Sie.', 'Headphones on, eyes closed. I won\'t say a word, or I\'ll influence you.'),
    Satz('Das hab ich nur aufgehoben, weil die Schritte so schön sind.', 'I only kept this one because the steps are so beautiful.'),
    Satz('Da ist ein Wirbel drin, passen Sie auf. Einer kommt, einer geht, und einer tut nur so.', 'There is a muddle in this one, careful. One comes, one goes, and one is only pretending.'),
    Satz('Ein Band aus der Lade, in der auch die Gummiringe liegen.', 'A tape from the drawer where I keep the rubber bands.'),
    Satz('Hören Sie es zweimal. Beim ersten Mal hört man die Leute, beim zweiten, was sie tun.', 'Listen to it twice. The first time you hear the people, the second time what they do.'),
    Satz('Das wollte ich längst beschriften. Also machen wir es jetzt.', 'I have been meaning to label this for ages. So let\'s do it now.'),
    Satz('Fragen Sie mich nicht, warum das Mikrofon dort gestanden ist.', 'Don\'t ask me why the microphone was standing there.'),
  ];
  static const _tipp = [
    Satz('Hören Sie einmal nur links und einmal nur rechts.', 'Listen once to the left only and once to the right only.'),
    Satz('Halbes Tempo. Dann hat jeder Schritt Platz.', 'Half speed. Then every step has room.'),
    Satz('Zählen Sie zuerst die Türen und dann die Leute.', 'Count the doors first and the people afterwards.'),
    Satz('Laut heißt nah. Leise heißt hinten an der Wand.', 'Loud means close. Quiet means at the back by the wall.'),
    Satz('Lassen Sie die Schuhe im Regal ein paar Schritte gehen und vergleichen Sie.', 'Let the shoes on the shelf take a few steps and compare.'),
  ];
  static const _nach = [
    Satz('Genau so war es. Ich hab es gewusst, aber ich wollte es von Ihnen hören.', 'That is exactly how it was. I knew, but I wanted to hear it from you.'),
    Satz('Wieder ein Zettel weniger. Oder einer mehr, je nachdem.', 'One label less. Or one more, depending on how you look at it.'),
    Satz('Sie haben Ohren wie ein Dackel. Das ist ein Kompliment.', 'You have ears like a dachshund. That is a compliment.'),
    Satz('Nichts passiert, sagen die Leute. Drei Paar Schuhe, zwei Türen, ein ganzes Leben.', 'Nothing happened, people say. Three pairs of shoes, two doors, an entire life.'),
    Satz('Und wissen Sie, was ich höre? Dass man die Dielen ölen sollt.', 'And you know what I hear? That the floorboards want oiling.'),
    Satz('Den Rest können wir uns denken. Muss man aber nicht.', 'We can imagine the rest. But we don\'t have to.'),
    Satz('Das kleb ich jetzt auf die Schachtel. Mit Datum, wenn ich eins find.', 'I\'ll stick that on the box now. With a date, if I can find one.'),
    Satz('Merken Sie, wie leise die sind, die etwas vorhaben?', 'Have you noticed how quiet people are when they are up to something?'),
    Satz('Schön. Und jetzt hören Sie einmal, wie still es danach ist.', 'Lovely. And now listen to how quiet it is afterwards.'),
    Satz('Genau dafür hab ich mir das Gerät gebaut. Also gut, gekauft.', 'This is exactly why I built that machine. All right, bought it.'),
  ];
}
