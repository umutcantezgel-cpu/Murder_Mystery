import 'dart:ui';

import 'handgriff.dart';

/// Eine Bedingung am Tisch. [art]: `neben`, `nicht`, `gegenueber`, `zwischen`,
/// `bei`, `nichtbei`. Bei den letzten beiden ist das zweite Wort eine Marke.
class Tischregel {
  Tischregel(Map<String, Object?> j) : art = j.text('art'), wer = j.worte('wer'), text = j.text('text');

  final String art, text;
  final List<String> wer;
}

/// Ein Ort am Tisch, der etwas ausmacht: die Tür, der Ofen, das Klavier.
class Tischmarke {
  Tischmarke(Map<String, Object?> j) : id = j.text('id'), name = j.text('name'), stellen = [for (final s in (j['bei'] as List?) ?? const []) (s as num).toInt()];

  final String id, name;
  final List<int> stellen;
}

/// Regeln der Sitzordnung. Die Stühle zählen im Uhrzeigersinn: oben von links
/// nach rechts, rechtes Kopfende, unten von rechts nach links, linkes Kopfende.
/// Ein Kopfende ohne Stuhl trennt die beiden Ecken.
class TischordnungSpiel {
  TischordnungSpiel(this.szene)
    : oben = szene.ganz('oben', 4),
      unten = szene.ganz('unten', 4),
      links = szene.ganz('links').clamp(0, 1),
      rechts = szene.ganz('rechts').clamp(0, 1),
      gaeste = [for (final g in szene.liste('gaeste')) g.text('id')],
      marken = [for (final m in szene.liste('marken')) Tischmarke(m)],
      regeln = [for (final r in szene.liste('regeln')) Tischregel(r)];

  final Map<String, Object?> szene;
  final int oben, unten, links, rechts;
  final List<String> gaeste;
  final List<Tischmarke> marken;
  final List<Tischregel> regeln;

  /// Auf welchem Stuhl jeder Gast sitzt, `null`, solange er noch steht.
  late final List<int?> sitz = List.filled(gaeste.length, null);

  int get stuehle => oben + rechts + unten + links;

  int? stuhlVon(String gast) {
    final i = gaeste.indexOf(gast);
    return i < 0 ? null : sitz[i];
  }

  int? gastAuf(int stuhl) {
    final i = sitz.indexOf(stuhl);
    return i < 0 ? null : i;
  }

  bool nebeneinander(int a, int b) {
    if (a == b) return false;
    final (k, g) = a < b ? (a, b) : (b, a);
    if (g == k + 1) return rechts == 1 || k != oben - 1;
    return links == 1 && k == 0 && g == stuehle - 1;
  }

  int? gegenueber(int s) {
    if (s < oben) return oben == unten ? stuehle - 1 - links - s : null;
    if (rechts == 1 && s == oben) return links == 1 ? stuehle - 1 : null;
    if (links == 1 && s == stuehle - 1) return rechts == 1 ? oben : null;
    return oben == unten ? stuehle - 1 - links - s : null;
  }

  /// Ob eine Regel stimmt. `null`, solange nicht alle sitzen, die sie nennt.
  bool? stimmt(Tischregel r) {
    final marke = marken.where((m) => m.id == r.wer.last).firstOrNull;
    final plaetze = [for (final w in marke == null ? r.wer : r.wer.take(r.wer.length - 1)) stuhlVon(w)];
    if (plaetze.contains(null)) return null;
    final p = plaetze.cast<int>();
    return switch (r.art) {
      'neben' => nebeneinander(p[0], p[1]),
      'nicht' => !nebeneinander(p[0], p[1]),
      'gegenueber' => gegenueber(p[0]) == p[1],
      'zwischen' => nebeneinander(p[0], p[1]) && nebeneinander(p[0], p[2]),
      'bei' => marke!.stellen.contains(p[0]),
      _ => !marke!.stellen.contains(p[0]),
    };
  }

  bool get alleSitzen => !sitz.contains(null);
  bool get geloest => alleSitzen && regeln.every((r) => stimmt(r) ?? false);

  /// Setzt [gast] auf [stuhl]. Wer dort saß, tauscht mit ihm oder steht auf.
  void setze(int gast, int? stuhl) {
    final vorher = sitz[gast];
    if (stuhl != null) {
      if (gastAuf(stuhl) case final da? when da != gast) sitz[da] = vorher;
    }
    sitz[gast] = stuhl;
  }

  /// Setzt den ersten, der falsch sitzt, an seinen Platz. Liefert ihn.
  int? hilf() {
    final loesung = szene['loesung'];
    if (loesung is! Map) return null;
    for (final (i, g) in gaeste.indexed) {
      final soll = loesung[g];
      if (soll is num && sitz[i] != soll.toInt()) {
        setze(i, soll.toInt());
        return i;
      }
    }
    return null;
  }

  List<int> get stand => [for (final s in sitz) s ?? -1];
  void uebernimm(Object? v) {
    if (v is! List || v.length != sitz.length) return;
    final neu = [for (final s in v) s is num && s >= 0 && s < stuehle ? s.toInt() : null];
    if (neu.nonNulls.toSet().length != neu.nonNulls.length) return;
    sitz.setAll(0, neu);
  }

  /// Mitte eines Stuhls bei einem Tisch [t]; [ab] ist der Abstand zur Tischkante.
  Offset ort(int s, Rect t, double ab) {
    if (s < oben) return Offset(t.left + t.width * (s + 0.5) / oben, t.top - ab);
    var i = s - oben;
    if (rechts == 1) {
      if (i == 0) return Offset(t.right + ab, t.center.dy);
      i--;
    }
    if (i < unten) return Offset(t.right - t.width * (i + 0.5) / unten, t.bottom + ab);
    return Offset(t.left - ab, t.center.dy);
  }
}
