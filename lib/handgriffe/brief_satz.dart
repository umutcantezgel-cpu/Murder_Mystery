import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../stil/stil.dart';
import 'brief_spiel.dart';
import 'handgriff.dart';

/// Setzt den Text eines Briefs auf sein Blatt, so groß wie er hineinpasst, und
/// weiß, wo welche Worte stehen. Gesetzt wird zehnfach vergrößert, weil
/// Schriften in winzigen Graden ungenau laufen.
class BriefSatz {
  BriefSatz(this.szene, this.blatt) {
    final hand = szene.text('schrift', 'hand');
    _stil = switch (hand) {
      'maschine' => MDruckSchrift.maschine,
      'telegramm' => MDruckSchrift.telegramm,
      'druck' => MDruckSchrift.text,
      _ => MDruckSchrift.hand,
    };
    _zeile = hand == 'hand' ? 1.12 : 1.42;
    tinte = _farbe(szene.text('tinte')) ?? (hand == 'hand' ? const Color(0xFF1E2A55) : const Color(0xFF29241F));
    final breite = blatt.width * _k * 0.82, hoehe = blatt.height * _k * 0.86;
    var klein = 8.0, gross = blatt.shortestSide * _k * 0.13;
    for (var i = 0; i < 9; i++) {
      final g = (klein + gross) / 2;
      _setze(g, breite) <= hoehe ? klein = g : gross = g;
    }
    final h = _setze(klein, breite);
    _oben = -h / 2 - math.max(0, hoehe - h) * 0.12;
    _links = -breite / 2;
  }

  static const _k = 10.0;

  final Map<String, Object?> szene;
  final Rect blatt;
  late final TextStyle _stil;
  late final double _zeile, _oben, _links;
  late final Color tinte;
  TextPainter? _kopf, _gruss;
  late TextPainter _text;
  double _abstand = 0;

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;

  double _setze(double g, double breite) {
    TextPainter satz(String t, TextAlign a, double k) {
      final p = TextPainter(
        text: TextSpan(text: t, style: _stil.copyWith(fontSize: g * k, height: _zeile, color: tinte)),
        textAlign: a,
        textDirection: TextDirection.ltr,
      )..layout(minWidth: breite, maxWidth: breite);
      return p;
    }

    _kopf?.dispose();
    _gruss?.dispose();
    if (_abstand > 0) _text.dispose();
    _abstand = g * 0.7;
    final kopf = szene.text('kopf'), gruss = szene.text('gruss');
    _kopf = kopf.isEmpty ? null : satz(kopf, TextAlign.right, 0.86);
    _gruss = gruss.isEmpty ? null : satz(gruss, TextAlign.right, 1.12);
    _text = satz(szene.text('text'), TextAlign.left, 1);
    return _text.height + (_kopf == null ? 0 : _kopf!.height + _abstand) + (_gruss == null ? 0 : _gruss!.height + _abstand);
  }

  double get _textOben => _oben + (_kopf == null ? 0 : _kopf!.height + _abstand);

  void male(Canvas c) {
    c
      ..save()
      ..scale(1 / _k);
    _kopf?.paint(c, Offset(_links, _oben));
    _text.paint(c, Offset(_links, _textOben));
    _gruss?.paint(c, Offset(_links, _textOben + _text.height + _abstand));
    c.restore();
  }

  /// Die Zeilenstücke, auf denen die Worte von [s] stehen (Maße des Blatts).
  List<Rect> kaesten(Briefstelle s) {
    final von = szene.text('text').indexOf(s.worte);
    if (von < 0 || s.worte.isEmpty) return const [];
    return [
      for (final b in _text.getBoxesForSelection(TextSelection(baseOffset: von, extentOffset: von + s.worte.length)))
        Rect.fromLTRB((b.left + _links) / _k, (b.top + _textOben) / _k, (b.right + _links) / _k, (b.bottom + _textOben) / _k),
    ];
  }

  /// Wo geschrieben steht, ein Kasten je Zeile von oben nach unten (Maße des Blatts).
  List<Rect> get zeilen => [
    for (final (p, oben) in [if (_kopf case final k?) (k, _oben), (_text, _textOben), if (_gruss case final g?) (g, _textOben + _text.height + _abstand)])
      for (final m in p.computeLineMetrics())
        if (m.width > 0) Rect.fromLTWH(_links + m.left, oben + m.baseline - m.ascent, m.width, m.height).scale(1 / _k),
  ];

  /// Der Anfang des Worts bei [q] (Maße des Blatts), sonst `null`.
  int? wortBei(Offset q) {
    if (!aufText(q)) return null;
    final o = q * _k - Offset(_links, _textOben), w = _text.getWordBoundary(_text.getPositionForOffset(o));
    if (!w.isValid || w.isCollapsed || w.textInside(szene.text('text')).trim().isEmpty) return null;
    final da = _text.getBoxesForSelection(TextSelection(baseOffset: w.start, extentOffset: w.end)).any((b) => b.toRect().contains(o));
    return da ? w.start : null;
  }

  /// Ob an dieser Stelle überhaupt Text steht.
  bool aufText(Offset q) => Rect.fromLTWH(_links, _textOben, _text.width, _text.height).contains(q * _k);

  void dispose() {
    _kopf?.dispose();
    _gruss?.dispose();
    _text.dispose();
  }
}

extension on Rect {
  Rect scale(double k) => Rect.fromLTRB(left * k, top * k, right * k, bottom * k);
}
