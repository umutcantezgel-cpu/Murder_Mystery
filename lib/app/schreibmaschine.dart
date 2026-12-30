import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Die Schreibmaschine auf dem Bildschirm: Namen und Raumcode mit dem Controller tippen.
///
/// Sie schreibt in das Textfeld, das gerade den Fokus hat, und braucht dafür weder Steam noch eine
/// Tastatur. Das Feld behält den Fokus; das Kreuz bewegt nur die Wahl auf der Maschine. Alles, was
/// das Feld sonst mit Eingaben macht (Formate, Höchstlänge, `onChanged`, `onSubmitted`), gilt auch hier.
class Schreibmaschine extends ChangeNotifier {
  Schreibmaschine._();

  static final Schreibmaschine instanz = Schreibmaschine._();

  EditableTextState? _feld;
  String _platzhalter = '';
  bool _umschalten = false;
  int _zeile = 1, _spalte = 0;
  double _mitte = 0;

  bool get offen => _feld?.mounted ?? false;

  /// Das Textfeld mit dem Fokus, falls es eines gibt.
  static EditableTextState? get textfeld {
    final ort = FocusManager.instance.primaryFocus?.context;
    return ort != null && ort.mounted ? ort.findAncestorStateOfType<EditableTextState>() : null;
  }

  /// Raumcode und Fall-Code: nur Großbuchstaben und Ziffern.
  bool get _code => _feld?.widget.textCapitalization == TextCapitalization.characters;

  List<List<_Taste>> get _reihen => _code ? _codeReihen : _textReihen;
  _Taste get _gewaehlt => _reihen[_zeile][_spalte];

  /// Groß geschrieben wird von selbst am Anfang jedes Wortes, sonst nach der Umschalttaste.
  bool get _gross {
    if (_code) return true;
    final wert = _feld?.textEditingValue;
    if (wert == null) return false;
    final bis = wert.selection.isValid ? wert.selection.start : wert.text.length;
    final wortanfang = _feld!.widget.textCapitalization == TextCapitalization.words && (bis == 0 || ' -'.contains(wert.text[bis - 1]));
    return wortanfang != _umschalten;
  }

  /// Öffnet die Maschine für das Feld mit dem Fokus. `false`, wenn keines da ist.
  bool oeffne() {
    final feld = textfeld;
    if (feld == null || feld.widget.readOnly) return false;
    if (identical(feld, _feld)) return true;
    _feld = feld;
    _platzhalter = feld.context.findAncestorWidgetOfExactType<TextField>()?.decoration?.hintText ?? '';
    _umschalten = false;
    _waehle(1, 0);
    // Am Handy steht sonst dessen eigene Tastatur davor.
    if (!kIsWeb && !Eingabe.tastatur) unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
    return true;
  }

  void schliesse() {
    if (_feld == null) return;
    _feld = null;
    notifyListeners();
  }

  /// Das Feld ist weg oder hat den Fokus verloren.
  void pruefe() {
    if (_feld != null && !identical(textfeld, _feld)) schliesse();
  }

  void _waehle(int zeile, int spalte) {
    _zeile = zeile;
    _spalte = spalte;
    _mitte = _gewaehlt.mitte;
    notifyListeners();
  }

  void gehe(TraversalDirection r) {
    if (!offen) return;
    final reihen = _reihen;
    switch (r) {
      case TraversalDirection.left:
        _waehle(_zeile, (_spalte - 1) % reihen[_zeile].length);
      case TraversalDirection.right:
        _waehle(_zeile, (_spalte + 1) % reihen[_zeile].length);
      case TraversalDirection.up || TraversalDirection.down:
        // Die Reihen sind versetzt: Es zählt, was am nächsten darüber oder darunter liegt. Die
        // gemerkte Stelle bleibt, damit hoch und runter wieder zum selben Buchstaben führt.
        _zeile = (_zeile + (r == TraversalDirection.up ? -1 : 1)) % reihen.length;
        final reihe = reihen[_zeile];
        var naechste = 0;
        for (var i = 1; i < reihe.length; i++) {
          if ((reihe[i].mitte - _mitte).abs() < (reihe[naechste].mitte - _mitte).abs()) naechste = i;
        }
        _spalte = naechste;
        notifyListeners();
    }
  }

  void druecke() {
    if (offen) _tippe(_gewaehlt);
  }

  void _tippe(_Taste t) {
    switch (t.art) {
      case _Art.zeichen:
        schreibe(_gross ? _grossbuchstabe(t.zeichen) : t.zeichen);
      case _Art.leer:
        schreibe(' ');
      case _Art.loeschen:
        loesche();
      case _Art.umschalten:
        umschalten();
      case _Art.fertig:
        fertig();
    }
  }

  void umschalten() {
    if (!offen || _code) return;
    _umschalten = !_umschalten;
    Klang.instanz.spiele('tippen', laut: 0.5);
    notifyListeners();
  }

  void schreibe(String zeichen) {
    if (!offen || (_code && zeichen == ' ')) return;
    _umschalten = false;
    _ersetze((wert, von, bis) => (von, bis, zeichen));
  }

  void loesche() => _ersetze((wert, von, bis) => (von == bis ? math.max(0, von - 1) : von, bis, ''));

  void _ersetze((int, int, String) Function(TextEditingValue wert, int von, int bis) wie) {
    final feld = _feld;
    if (feld == null || !feld.mounted) return;
    final wert = feld.textEditingValue;
    final wahl = wert.selection.isValid ? wert.selection : TextSelection.collapsed(offset: wert.text.length);
    final (von, bis, neu) = wie(wert, wahl.start, wahl.end);
    if (von == bis && neu.isEmpty) return;
    feld.userUpdateTextEditingValue(
      TextEditingValue(text: wert.text.replaceRange(von, bis, neu), selection: TextSelection.collapsed(offset: von + neu.length)),
      SelectionChangedCause.keyboard,
    );
    Klang.instanz.spiele('tippen', laut: 0.8);
    notifyListeners();
  }

  /// Schreibmarke ein Zeichen nach links oder rechts.
  void ruecke(int um) {
    final feld = _feld;
    if (feld == null || !feld.mounted) return;
    final wert = feld.textEditingValue;
    final ort = ((wert.selection.isValid ? wert.selection.extentOffset : wert.text.length) + um).clamp(0, wert.text.length);
    feld.userUpdateTextEditingValue(wert.copyWith(selection: TextSelection.collapsed(offset: ort)), SelectionChangedCause.keyboard);
    notifyListeners();
  }

  /// „Fertig“ wirkt wie die Eingabetaste im Feld: weiter zum nächsten Feld oder absenden. Folgt ein
  /// weiteres Textfeld, bleibt die Maschine stehen, sonst geht die Wahl zum Hauptknopf.
  void fertig() {
    final feld = _feld;
    if (feld == null) return;
    final bereich = feld.widget.focusNode.enclosingScope;
    schliesse();
    Klang.instanz.spiele('glocke', laut: 0.4);
    if (!feld.mounted) return;
    feld.performAction(feld.widget.textInputAction ?? TextInputAction.done);
    scheduleMicrotask(() {
      if (oeffne()) return;
      final jetzt = FocusManager.instance.primaryFocus;
      if (bereich == null || (jetzt != null && jetzt != bereich)) return;
      final knopf = MFokus.hauptknopf(bereich);
      if (knopf != null && MFokus.istHaupt(knopf)) knopf.requestFocus();
    });
  }
}

String _grossbuchstabe(String z) => z == 'ß' ? z : z.toUpperCase();

enum _Art { zeichen, leer, loeschen, umschalten, fertig }

class _Taste {
  const _Taste(this.art, this.mitte, {this.zeichen = '', this.breite = 1});

  final _Art art;
  final String zeichen;

  /// Mitte und Breite auf der Maschine, gemessen in Tasten.
  final double mitte, breite;
}

/// Breite der Maschine in Tasten.
const _spalten = 12.5;

List<_Taste> _reihe(String zeichen, double einzug, {_Taste? vorn, _Taste? hinten}) => [
      ?vorn,
      for (var i = 0; i < zeichen.length; i++) _Taste(_Art.zeichen, einzug + i + 0.5, zeichen: zeichen[i]),
      ?hinten,
    ];

final _textReihen = [
  _reihe('1234567890', 0.5, hinten: const _Taste(_Art.loeschen, 11.5, breite: 2)),
  _reihe('qwertzuiopü', 0.9),
  _reihe('asdfghjklöä', 1.2),
  _reihe('yxcvbnmß-.', 1.9, vorn: const _Taste(_Art.umschalten, 1, breite: 1.7)),
  const [_Taste(_Art.leer, 5.2, breite: 6), _Taste(_Art.fertig, 10.6, breite: 3)],
];

final _codeReihen = [
  _reihe('1234567890', 0.5, hinten: const _Taste(_Art.loeschen, 11.5, breite: 2)),
  _reihe('QWERTZUIOP', 0.9),
  _reihe('ASDFGHJKL', 1.2),
  _reihe('YXCVBNM', 1.6, hinten: const _Taste(_Art.fertig, 10.6, breite: 3)),
];

/// Zeigt die Schreibmaschine über [child], solange sie offen ist.
class SchreibmaschinenTisch extends StatefulWidget {
  const SchreibmaschinenTisch({super.key, required this.child});

  final Widget child;

  @override
  State<SchreibmaschinenTisch> createState() => _SchreibmaschinenTischState();
}

class _SchreibmaschinenTischState extends State<SchreibmaschinenTisch> with SingleTickerProviderStateMixin {
  late final _auf = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  final _m = Schreibmaschine.instanz;
  bool _geplant = false;

  @override
  void initState() {
    super.initState();
    _m.addListener(_neu);
    FocusManager.instance.addListener(_fokus);
    HardwareKeyboard.instance.addHandler(_taste);
  }

  @override
  void dispose() {
    _m.removeListener(_neu);
    FocusManager.instance.removeListener(_fokus);
    HardwareKeyboard.instance.removeHandler(_taste);
    _m._feld = null;
    _auf.dispose();
    super.dispose();
  }

  /// Wer eine echte Tastatur benutzt, braucht die Maschine nicht.
  bool _taste(KeyEvent e) {
    if (e is KeyDownEvent && !e.synthesized) _m.schliesse();
    return false;
  }

  void _fokus() {
    if (_m._feld == null || _geplant) return;
    _geplant = true;
    scheduleMicrotask(() {
      _geplant = false;
      _m.pruefe();
    });
  }

  void _neu() {
    if (!mounted) return;
    if (_m.offen) {
      MediaQuery.disableAnimationsOf(context) ? _auf.value = 1 : _auf.forward();
    } else {
      _auf.value = 0;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_m.offen)
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: _auf, curve: Curves.easeOutCubic)),
                // Tipper auf die Maschine zählen zum Textfeld, sonst nähme es sich den Fokus.
                child: TextFieldTapRegion(child: _Maschine(m: _m)),
              ),
            ),
        ],
      );
}

class _Maschine extends StatelessWidget {
  const _Maschine({required this.m});

  final Schreibmaschine m;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final platz = MediaQuery.sizeOf(context);
    final reihen = m._reihen;
    // Auf niedrigen Fenstern schrumpft die Maschine, damit das Feld darüber sichtbar bleibt.
    final t = math.min(52.0, math.min((platz.width - 80) / _spalten, platz.height * 0.42 / reihen.length));
    final breite = t * _spalten;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Bogen(wert: m._feld!.textEditingValue, platzhalter: m._platzhalter, code: m._code, breite: breite * 0.78),
          CustomPaint(
            painter: const _GehaeuseMaler(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 34, 28, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: breite,
                    height: t * reihen.length,
                    child: Stack(
                      children: [
                        for (final (z, reihe) in reihen.indexed)
                          for (final taste in reihe)
                            Positioned(
                              left: (taste.mitte - taste.breite / 2) * t,
                              top: z * t,
                              width: taste.breite * t,
                              height: t,
                              child: _TastenKnopf(
                                taste: taste,
                                text: switch (taste.art) {
                                  _Art.zeichen => m._gross ? _grossbuchstabe(taste.zeichen) : taste.zeichen,
                                  _Art.leer => l.schreibmaschine_leer,
                                  _Art.fertig => l.schreibmaschine_fertig,
                                  _Art.loeschen => l.schreibmaschine_loeschen,
                                  _Art.umschalten => l.schreibmaschine_umschalten,
                                },
                                gewaehlt: identical(taste, m._gewaehlt),
                                an: taste.art == _Art.umschalten && m._umschalten,
                                onTap: () => m._tippe(taste),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Hilfe(code: m._code),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Belegung des Controllers unter den Tasten.
class _Hilfe extends StatelessWidget {
  const _Hilfe({required this.code});

  final bool code;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final stil = MRohSchrift.schreibmaschine.copyWith(fontSize: 12, height: 1.2, color: MRoh.messingHell.withValues(alpha: 0.85));
    return ExcludeSemantics(
      child: Wrap(
        spacing: 18,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          for (final (taste, text) in [
            ('A', l.schreibmaschine_tippen),
            ('X', l.schreibmaschine_loeschen),
            if (!code) ('Y', l.schreibmaschine_leer),
            ('Start', l.schreibmaschine_fertig),
            ('B', l.common_close),
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [MTaste(taste, hell: true), const SizedBox(width: 6), Text(text, style: stil)]),
        ],
      ),
    );
  }
}

/// Der eingespannte Papierbogen zeigt, was im Feld steht, samt Schreibmarke.
class _Bogen extends StatelessWidget {
  const _Bogen({required this.wert, required this.platzhalter, required this.code, required this.breite});

  final TextEditingValue wert;
  final String platzhalter;
  final bool code;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final stil = MPapierSchrift.maschine.copyWith(fontSize: code ? 34 : 26, height: 1.2, letterSpacing: code ? 6 : 0.5, color: MRoh.tinte);
    final ort = wert.selection.isValid ? wert.selection.extentOffset.clamp(0, wert.text.length) : wert.text.length;
    final wahl = wert.selection.isValid && !wert.selection.isCollapsed ? wert.selection : null;
    final marke = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(width: 2.5, height: stil.fontSize! * 1.1, color: MRoh.stempelRot),
    );
    return Container(
      width: breite,
      height: 74,
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      decoration: const BoxDecoration(
        color: MRoh.blatt,
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, 0.72, 1], colors: [MRoh.karteikarte, MRoh.blatt, MRoh.blattSchatten]),
        boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, -2))],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          TextSpan(style: stil, children: [
            if (wahl != null) ...[
              TextSpan(text: wahl.textBefore(wert.text)),
              TextSpan(text: wahl.textInside(wert.text), style: TextStyle(backgroundColor: MRoh.akzent.withValues(alpha: 0.35))),
              TextSpan(text: wahl.textAfter(wert.text)),
            ] else ...[
              TextSpan(text: wert.text.substring(0, ort)),
              marke,
              TextSpan(text: wert.text.substring(ort)),
            ],
            if (wert.text.isEmpty) TextSpan(text: ' $platzhalter', style: TextStyle(color: MRoh.tinteLeise.withValues(alpha: 0.5))),
          ]),
          maxLines: 1,
        ),
      ),
    );
  }
}

/// Runde Taste mit Messingring; die breiten sind Stege.
class _TastenKnopf extends StatelessWidget {
  const _TastenKnopf({required this.taste, required this.text, required this.gewaehlt, required this.an, required this.onTap});

  final _Taste taste;
  final String text;
  final bool gewaehlt, an;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hell = gewaehlt || an;
    final farbe = hell ? MRoh.akzentAuf : MRoh.papier;
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedScale(
            scale: gewaehlt ? 1.08 : 1,
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 90),
            child: CustomPaint(
              painter: _TastenMaler(hell: hell, rahmen: gewaehlt),
              child: Center(
                child: switch (taste.art) {
                  _Art.umschalten => Icon(Icons.keyboard_capslock_rounded, size: 19, color: farbe),
                  _Art.loeschen => Icon(Icons.backspace_outlined, size: 19, color: farbe),
                  _Art.leer => Icon(Icons.space_bar_rounded, size: 20, color: farbe),
                  _Art.fertig => Text(text, style: MRohSchrift.schreibmaschine.copyWith(fontSize: 16, height: 1, color: farbe)),
                  _Art.zeichen => Text(text, style: MRohSchrift.schreibmaschine.copyWith(fontSize: 20, height: 1, color: farbe)),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TastenMaler extends CustomPainter {
  const _TastenMaler({required this.hell, required this.rahmen});

  final bool hell, rahmen;

  @override
  void paint(Canvas canvas, Size size) {
    final feld = (Offset.zero & size).deflate(4);
    final form = RRect.fromRectAndRadius(feld, Radius.circular(feld.height / 2));
    canvas.drawRRect(form.shift(const Offset(0, 3)), Paint()..color = const Color(0xB3000000));
    if (rahmen) {
      canvas.drawRRect(
        form.inflate(1),
        Paint()
          ..color = MRoh.akzent.withValues(alpha: 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    canvas.drawRRect(
      form,
      Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [MRoh.messingHell, MRoh.messingMitte, MRoh.messingDunkel]).createShader(feld),
    );
    final innen = form.deflate(2.6);
    canvas.drawRRect(
      innen,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.5),
          radius: 1.1,
          colors: hell ? const [MRoh.akzentHell, MRoh.akzent] : const [Color(0xFF3A3540), Color(0xFF17141B)],
        ).createShader(innen.outerRect),
    );
  }

  @override
  bool shouldRepaint(_TastenMaler alt) => alt.hell != hell || alt.rahmen != rahmen;
}

/// Lackiertes Gehäuse mit Walze und Messingkante.
class _GehaeuseMaler extends CustomPainter {
  const _GehaeuseMaler();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final koerper = RRect.fromRectAndCorners(Rect.fromLTRB(0, 14, r.right, r.bottom + 20), topLeft: const Radius.circular(26), topRight: const Radius.circular(26));
    canvas.drawRRect(
      koerper.shift(const Offset(0, -4)),
      Paint()
        ..color = const Color(0x99000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawRRect(
      koerper,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [MRoh.lederHell, MRoh.leder, MRoh.grund]).createShader(r),
    );
    canvas.drawRRect(
      koerper.deflate(5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = MRoh.messingMitte.withValues(alpha: 0.55),
    );
    // Die Walze mit ihren Drehknöpfen, vor dem Papier.
    final walze = Rect.fromLTRB(20, 0, r.right - 20, 24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(walze, const Radius.circular(6)),
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, 0.3, 1], colors: [Color(0xFF2A272E), Color(0xFF5A5560), Color(0xFF0E0C11)]).createShader(walze),
    );
    for (final x in [6.0, r.right - 24]) {
      final knauf = Rect.fromLTWH(x, -3, 18, 30);
      canvas.drawRRect(
        RRect.fromRectAndRadius(knauf, const Radius.circular(5)),
        Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, 0.35, 1], colors: [MRoh.messingDunkel, MRoh.messingHell, MRoh.messingDunkel]).createShader(knauf),
      );
      for (var y = 1.0; y < 26; y += 4) {
        canvas.drawLine(Offset(x + 1, y), Offset(x + 17, y), Paint()..color = const Color(0x55000000));
      }
    }
  }

  @override
  bool shouldRepaint(_GehaeuseMaler alt) => false;
}
