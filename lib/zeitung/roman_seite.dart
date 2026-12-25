import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../handgriffe/bild/fundstuecke.dart';
import '../kabinett/verschicken.dart';
import '../klang/klang.dart';
import '../klang/szenenstimmen.dart';
import '../klang/vorleser.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/nachgereicht.dart';
import 'krimi_seite.dart' show Personenfoto;
import 'papier.dart';
import 'roman.dart';
import 'stand.dart';
import 'uhrenwand.dart';

/// Der Fortsetzungsroman zum Mitschreiben: links der Teil, der gerade gedruckt wird, rechts die Post. Wer einen Brief abdruckt,
/// bestimmt, wie es weitergeht. Am Schluss steht, was dabei herausgekommen ist.
class RomanSeite extends StatefulWidget {
  const RomanSeite({super.key, required this.roman, required this.stand, required this.onZu});
  final Roman roman;
  final Zeitungsstand stand;
  final VoidCallback onZu;

  /// Ein Absatz, wie ihn der Erzähler liest: mit dem gewählten Wort, sonst nur bis zur Lücke.
  static String gelesen(String absatz, ({String name, List<String> worte})? luecke, int? wort) => switch (Roman.umLuecke(absatz)) {
    (final davor, final danach?) when luecke != null => wort == null ? '${davor.trimRight()} …' : '$davor${luecke.worte[wort]}$danach',
    _ => absatz,
  };

  @override
  State<RomanSeite> createState() => _RomanSeiteState();
}

class _RomanSeiteState extends State<RomanSeite> {
  Roman get _r => widget.roman;
  Romanlauf get _lauf => widget.stand.roman(_r.nr);
  late int _teil = _r.neuester(_lauf);

  /// Der Brief, auf den gerade der Stempel fällt.
  String? _frisch;

  late final _stimmen = Szenenstimmen(['zeitung_${Roman.name(_r.nr)}']);

  /// Wer beim Vorlesen an der Lücke ankam, hört nach dem Einsetzen gleich weiter.
  bool _hoertZu = false;

  @override
  void dispose() {
    _stimmen.dispose();
    super.dispose();
  }

  void _blaettere(int teil) {
    Klang.instanz.spiele('blatt', laut: 0.8);
    _stimmen.still();
    _hoertZu = false;
    setState(() => _teil = teil);
  }

  /// Was vorgelesen wird: Titel, Notiz und die Absätze bis zu einer offenen Lücke. [ab] ist der Absatz, mit dem es losgeht.
  List<(String?, String)> _vorlesen(int teil, {int? ab}) {
    final luecke = _r.luecke(teil), wort = _lauf.worte[luecke?.name], zeilen = <(String?, String)>[];
    if (ab == null) zeilen.addAll([(null, _r.teiltitel(teil)), (teil == 0 ? 'redaktion' : 'autorin', _r.notiz(teil, _lauf))]);
    for (final a in _r.absaetze(teil, _lauf).skip(ab ?? 0)) {
      zeilen.add((null, RomanSeite.gelesen(a, luecke, wort)));
      if (wort == null && luecke != null && Roman.umLuecke(a).$2 != null) break;
    }
    return zeilen;
  }

  void _hoere(int teil) {
    final zeilen = _vorlesen(teil);
    _hoertZu = !_stimmen.liest(zeilen);
    _hoertZu ? unawaited(_stimmen.lies(zeilen)) : _stimmen.still();
  }

  Future<void> _drucke(String leser) async {
    if (_frisch != null) return;
    Klang.instanz.spiele('stempel', laut: 0.9);
    _stimmen.still();
    setState(() => _frisch = leser);
    if (!MBewegung.ruhig(context)) await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    _frisch = null;
    widget.stand.druckeBrief(_r.nr, leser);
    if (_r.schluss(_lauf) case final s?) widget.stand.merkeSchluss(_r.nr, s);
    _blaettere(_r.neuester(_lauf));
  }

  void _setze(String luecke, int wort) {
    Klang.instanz.spiele('tippen', laut: 0.6);
    widget.stand.setzeWort(_r.nr, luecke, wort);
    if (!_hoertZu) return;
    final teil = _r.neuester(_lauf), ab = _r.absaetze(teil, _lauf).indexWhere((a) => Roman.umLuecke(a).$2 != null);
    if (ab >= 0) unawaited(_stimmen.lies(_vorlesen(teil, ab: ab)));
  }

  void _vonVorn() {
    widget.stand.beginneRomanNeu(_r.nr);
    _blaettere(0);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), lauf = _lauf, neuester = _r.neuester(lauf);
    final teil = math.min(_teil, neuester), offen = teil == neuester;
    final luecke = _r.luecke(teil), fehlt = luecke != null && !lauf.worte.containsKey(luecke.name);
    final schluss = teil == _r.teile - 1 ? _r.schluss(lauf) : null;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlsBild(rand: 4, child: AspectRatio(aspectRatio: breit ? 4.8 : 2.05, child: Nachgereicht(nach: 3, child: CustomPaint(size: Size.infinite, painter: romanfoto(_r, teil, lauf, reihen: breit ? 1 : 2))))),
        SizedBox(height: breit ? 20 : 14),
        Semantics(header: true, child: Text(_r.teiltitel(teil), style: MDruckSchrift.text.copyWith(fontSize: breit ? 42 : 30, height: 1.12, fontWeight: FontWeight.w700, letterSpacing: -0.2))),
        const SizedBox(height: 14),
        Lesezeile(
          stimmen: _stimmen,
          wer: teil == 0 ? 'redaktion' : 'autorin',
          text: _r.notiz(teil, lauf),
          farbe: textmarker,
          child: _Notiz(titel: teil == 0 ? l.zeitung_roman_redaktion : l.zeitung_roman_notiz, text: _r.notiz(teil, lauf), breit: breit),
        ),
        const SizedBox(height: 18),
        for (final a in _r.absaetze(teil, lauf)) ...[_absatz(a, luecke, offen, breit), const SizedBox(height: 14)],
      ],
    );

    final Widget? daneben;
    if (schluss != null) {
      daneben = _Schluss(roman: _r, lauf: lauf, schluss: schluss, breit: breit, onNeu: _vonVorn);
    } else if (_r.hatBriefe(teil)) {
      daneben = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(l.zeitung_roman_post, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 26 : 23, height: 1.15))),
          const Druckstrich(luft: 6),
          Text(fehlt ? l.zeitung_roman_wort_erst : l.zeitung_roman_post_text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 18 : 16.5, height: 1.35, fontStyle: FontStyle.italic)),
          const SizedBox(height: 14),
          for (final (i, leser) in _r.leser.indexed)
            _Brief(
              key: ValueKey('${leser.kennung}-$teil'),
              leser: leser,
              text: _r.brief(teil, leser.kennung),
              nachsatz: _r.nachsatz(teil, leser.kennung, lauf),
              schief: const [-0.006, 0.008, -0.01][i % 3],
              gedruckt: offen ? _frisch == leser.kennung : lauf.briefe[teil] == leser.kennung,
              frisch: offen,
              zuHaben: offen,
              breit: breit,
              stimmen: _stimmen,
              onDrucken: fehlt || _frisch != null ? null : () => unawaited(_drucke(leser.kennung)),
            ),
        ],
      );
    } else {
      daneben = null;
    }

    final seite = RollFlaeche(
      key: ValueKey(teil),
      padding: EdgeInsets.fromLTRB(breit ? 8 : 4, 6, breit ? 18 : 4, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: breit
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 58, child: text),
                    const SizedBox(width: 52),
                    Expanded(flex: 42, child: daneben ?? const SizedBox.shrink()),
                  ],
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [text, const SizedBox(height: 12), ?daneben]),
        ),
      ),
    );
    return ListenableBuilder(
      listenable: Listenable.merge([_stimmen, Klang.instanz.an]),
      builder: (context, seite) {
        final zeilen = _vorlesen(teil), liest = _stimmen.liest(zeilen);
        return Zeitungsrahmen(
          titel: _r.titel,
          unter: '${l.zeitung_roman_teil(teil + 1, _r.teile)}  ·  ${l.zeitung_roman_von(_r.von)}',
          onZu: widget.onZu,
          knoepfe: [
            if (Klang.instanz.an.value && zeilen.any((z) => _stimmen.hat(z.$1, z.$2)))
              (liest ? Icons.stop_rounded : Icons.volume_up_rounded, liest ? l.aussage_halt : l.vorleser_titel, () => _hoere(teil), 'roman-hoeren'),
            if (teil > 0) (Icons.chevron_left_rounded, l.zeitung_roman_zurueck, () => _blaettere(teil - 1), 'roman-zurueck'),
            if (teil < neuester) (Icons.chevron_right_rounded, l.zeitung_roman_vor, () => _blaettere(teil + 1), 'roman-vor'),
          ],
          child: seite!,
        );
      },
      child: seite,
    );
  }

  Widget _absatz(String absatz, ({String name, List<String> worte})? luecke, bool offen, bool breit) {
    final stil = MDruckSchrift.text.copyWith(fontSize: breit ? 21 : 18.5, height: 1.5);
    final (davor, danach) = Roman.umLuecke(absatz);
    final gewaehlt = _lauf.worte[luecke?.name];
    Widget zeile(Widget kind) => Lesezeile(stimmen: _stimmen, text: RomanSeite.gelesen(absatz, luecke, gewaehlt), farbe: textmarker, child: kind);
    if (danach == null || luecke == null) return zeile(Text(absatz, style: stil));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        zeile(Text.rich(
          TextSpan(
            children: [
              TextSpan(text: davor),
              if (gewaehlt == null)
                WidgetSpan(alignment: PlaceholderAlignment.middle, child: Semantics(label: '…', child: Container(width: breit ? 150 : 110, height: breit ? 28 : 25, decoration: BoxDecoration(color: textmarker, border: Border.all(color: MDruck.tinte, width: 1.2)))))
              else
                TextSpan(text: luecke.worte[gewaehlt], style: const TextStyle(fontWeight: FontWeight.w700, backgroundColor: textmarker)),
              TextSpan(text: danach),
            ],
          ),
          style: stil,
        )),
        // Solange der Teil nicht weitergeschrieben ist, lässt sich das Wort noch tauschen.
        if (offen) ...[
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: const BoxDecoration(color: Color(0x14000000), border: Border(left: BorderSide(color: MDruck.tinte, width: 3))),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 12, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(L.of(context).zeitung_roman_wort, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15.5, height: 1.3, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      for (final (i, w) in luecke.worte.indexed) _Bleisatz(key: ValueKey('wort-$i'), text: w, gewaehlt: gewaehlt == i, breit: breit, onTap: () => _setze(luecke.name, i)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Eine Zeile aus Blei. Eingesetzt ist sie eingefärbt.
class _Bleisatz extends StatelessWidget {
  const _Bleisatz({super.key, required this.text, required this.gewaehlt, required this.breit, required this.onTap});
  final String text;
  final bool gewaehlt, breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: gewaehlt,
    label: text,
    excludeSemantics: true,
    child: MTipp(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: gewaehlt ? const [Color(0xFF3A3632), Color(0xFF1E1B18)] : const [Color(0xFFD2D3D2), Color(0xFFA3A6A8)]),
          border: Border.all(color: const Color(0xFF4A4A4A), width: 1.2),
          borderRadius: BorderRadius.circular(3),
          boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(1, 3), blurRadius: 3)],
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 18, height: 1.3, fontWeight: FontWeight.w700, color: gewaehlt ? const Color(0xFFFDF3DC) : const Color(0xFF22201D))),
        ),
      ),
    ),
  );
}

class _Notiz extends StatelessWidget {
  const _Notiz({required this.titel, required this.text, required this.breit});
  final String titel, text;
  final bool breit;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.2), color: const Color(0x33FFFFFF)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titel, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 18 : 16.5, height: 1.2)),
          const SizedBox(height: 3),
          Text(text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 18.5 : 17, height: 1.38, fontStyle: FontStyle.italic)),
        ],
      ),
    ),
  );
}

/// Ein Leserbrief mit Foto und in eigener Schrift: Das Fundbüro tippt, der Bestatter lässt setzen, die anderen schreiben mit
/// der Hand.
class _Brief extends StatelessWidget {
  const _Brief({super.key, required this.leser, required this.text, required this.nachsatz, required this.schief, required this.gedruckt, required this.frisch, required this.zuHaben, required this.breit, required this.stimmen, required this.onDrucken});
  final Leser leser;
  final String text;
  final String? nachsatz;
  final double schief;
  final bool gedruckt, frisch, zuHaben, breit;
  final Szenenstimmen stimmen;
  final VoidCallback? onDrucken;

  static const _papier = {'k': Color(0xFFF7F4EC), 'r': Color(0xFFFBE9E6), 't': Color(0xFFE9F0F6), 'p': Color(0xFFF6F1E4), 'g': Color(0xFFFBF0B8), 'z': Color(0xFFE8F3E6)};

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), k = leser.kennung;
    final schrift = switch (k) {
      'k' => MDruckSchrift.maschine.copyWith(fontSize: breit ? 17 : 16, height: 1.45, color: MDruck.tinte),
      'r' => MDruckSchrift.hand.copyWith(fontSize: breit ? 25 : 23.5, height: 1.18, color: const Color(0xFF6B2340)),
      'p' => MDruckSchrift.text.copyWith(fontSize: breit ? 18.5 : 17, height: 1.42, fontStyle: FontStyle.italic, color: const Color(0xFF1E1B22)),
      'g' => MDruckSchrift.hand.copyWith(fontSize: breit ? 25.5 : 24, height: 1.16, fontWeight: FontWeight.w700, color: const Color(0xFF8A2A14)),
      'z' => MDruckSchrift.hand.copyWith(fontSize: breit ? 26 : 24.5, height: 1.18, color: const Color(0xFF5A3A86)),
      _ => MDruckSchrift.hand.copyWith(fontSize: breit ? 26 : 24.5, height: 1.18, fontWeight: FontWeight.w700, color: const Color(0xFF2B5C8A)),
    };
    final foto = breit ? 66.0 : 56.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Transform.rotate(
        angle: MediaQuery.textScalerOf(context).scale(10) > 13 ? 0 : schief,
        child: DecoratedBox(
          decoration: BoxDecoration(color: _papier[k] ?? _papier['k'], boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 7, offset: Offset(1, 3))]),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AlsBild(child: CustomPaint(size: Size(foto, foto * Personenfoto.hoehe), painter: Personenfoto(leser.look))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(leser.name, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 18, height: 1.2, fontWeight: FontWeight.w700)),
                          Text(leser.wer, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16 : 15, height: 1.25, color: MDruck.tinteLeiseKlar)),
                        ],
                      ),
                    ),
                    Hoerknopf(key: ValueKey('brief-hoeren-$k'), stimmen: stimmen, zeilen: [(k, text), if (nachsatz case final n?) (k, n)], farbe: MDruck.tinte, farbeAn: rotstift),
                  ],
                ),
                const SizedBox(height: 10),
                Text(text, style: schrift),
                if (nachsatz case final n?) ...[const SizedBox(height: 7), Text('PS: $n', style: schrift)],
                if (gedruckt)
                  Padding(padding: const EdgeInsets.only(top: 10), child: Center(child: MStempel(text: l.zeitung_roman_gedruckt, farbe: rotstift, groesse: breit ? 25 : 22, aufschlagen: frisch)))
                else if (zuHaben) ...[
                  const SizedBox(height: 11),
                  Align(alignment: Alignment.centerRight, child: Papierknopf(key: ValueKey('brief-$k'), text: l.zeitung_roman_drucken, icon: Icons.print_rounded, onTap: onDrucken)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nach dem letzten Teil: wie der Schluss heißt, welche noch fehlen, noch einmal von vorn.
class _Schluss extends StatelessWidget {
  const _Schluss({required this.roman, required this.lauf, required this.schluss, required this.breit, required this.onNeu});
  final Roman roman;
  final Romanlauf lauf;
  final String schluss;
  final bool breit;
  final VoidCallback onNeu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), alle = roman.schluesse.toList(), da = lauf.schluesse;
    final text = MDruckSchrift.text.copyWith(fontSize: breit ? 18.5 : 17, height: 1.38);
    return DecoratedBox(
      decoration: BoxDecoration(color: const Color(0x44FFFFFF), border: Border.all(color: MDruck.tinte, width: 2.4)),
      child: Padding(
        padding: EdgeInsets.all(breit ? 24 : 16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            FittedBox(fit: BoxFit.scaleDown, child: MStempel(text: roman.schlussname(schluss), farbe: rotstift, groesse: breit ? 27 : 22, winkel: -0.05, aufschlagen: true)),
            const SizedBox(height: 20),
            Text(l.zeitung_roman_schluesse(da.length, alle.length), style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 20, height: 1.2)),
            const SizedBox(height: 12),
            for (final s in alle)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: da.contains(s) ? _ruecken[alle.indexOf(s) % _ruecken.length] : const Color(0x14000000), border: Border.all(color: da.contains(s) ? const Color(0x00000000) : const Color(0x662A211B))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(da.contains(s) ? roman.schlussname(s) : l.zeitung_roman_offen, style: text.copyWith(height: 1.2, fontWeight: da.contains(s) ? FontWeight.w700 : null, fontStyle: da.contains(s) ? null : FontStyle.italic, color: da.contains(s) ? const Color(0xFFFBF3E1) : MDruck.tinteLeiseKlar)),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text(l.zeitung_roman_lohn(Zeitungsstand.romansterne(da.length)), textAlign: TextAlign.center, style: text.copyWith(fontWeight: FontWeight.w700)),
            if (da.length < alle.length) ...[const SizedBox(height: 10), Text(l.zeitung_roman_neu_text, textAlign: TextAlign.center, style: text.copyWith(fontStyle: FontStyle.italic))],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                Papierknopf(key: const ValueKey('roman-neu'), text: l.zeitung_roman_neu, icon: Icons.replay_rounded, gewaehlt: true, onTap: onNeu),
                Builder(
                  builder: (knopf) => Papierknopf(
                    key: const ValueKey('roman-teilen'),
                    text: l.kab_tag_teilen,
                    icon: Icons.ios_share_rounded,
                    onTap: () => unawaited(gibWeiter(knopf, '${l.zeitung_roman_teilen(roman.titel, roman.schlussname(schluss))}\n${spielAdresse('/zeitung?raetsel=${Roman.name(roman.nr)}')}')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _ruecken = [Color(0xFF28564A), Color(0xFF8A2D45), Color(0xFF2C4A70), Color(0xFF8A5A17)];
}

/// Das Foto über dem Teil, der gerade dran ist.
CustomPainter romanfoto(Roman roman, int teil, Romanlauf lauf, {required int reihen}) => roman.nr == 0
    ? Schluesselbrett(teil: teil, anhaenger: lauf.worte['anhaenger'], reihen: reihen)
    : Uhrenwand(teil: teil, schluss: teil == roman.teile - 1, tasse: lauf.worte['tasse'], reihen: reihen);

/// Das Foto über „Zimmer dreizehn“: das Schlüsselbrett im Hotel. Am dreizehnten Haken hängt der Anhänger, den man gewählt hat, später
/// steigt das Meer, und am letzten Abend hängt am vierzehnten Haken ein Schirm.
class Schluesselbrett extends CustomPainter {
  const Schluesselbrett({required this.teil, required this.anhaenger, required this.reihen});
  final int teil, reihen;
  final int? anhaenger;

  static const _anhaenger = ['schildkroete', 'muschel', 'loeffel'];

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(r)
      ..saveLayer(r, Paint()..colorFilter = Personenfoto.grau)
      ..drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB79A72), Color(0xFF8A6D4A)]).createShader(r));
    final haken = teil >= 7 ? 14 : 13, proReihe = (14 / reihen).round(), hoehe = size.height / reihen, breite = size.width / proReihe;
    // Bretter mit Fugen und ein paar Astlöchern.
    for (var i = 1; i < 7; i++) {
      canvas.drawLine(Offset(0, size.height * i / 7), Offset(size.width, size.height * i / 7), Paint()..color = const Color(0x33000000)..strokeWidth = 1.2);
    }
    final z = math.Random(13);
    for (var i = 0; i < 7; i++) {
      canvas.drawOval(Rect.fromCenter(center: Offset(z.nextDouble() * size.width, z.nextDouble() * size.height), width: 13, height: 5), Paint()..color = const Color(0x2A000000));
    }
    final cm = math.min(hoehe / 12.2, breite / 5);
    for (var i = 0; i < haken; i++) {
      final x = (i % proReihe + 0.5) * breite, y = (i ~/ proReihe) * hoehe + (hoehe - cm * 9) / 2 + cm;
      // Das Schild über dem Haken; das dreizehnte ist leer und heller, weil es neu ist.
      canvas
        ..drawRect(Rect.fromCenter(center: Offset(x, y - cm * 1.4), width: cm * 2.6, height: cm * 1.5), Paint()..color = i < 12 ? const Color(0xFF3A2C1E) : const Color(0xFFF1E6CC))
        ..drawCircle(Offset(x, y), cm * 0.42, Paint()..color = const Color(0xFF241A12));
      canvas
        ..save()
        ..translate(x, y);
      if (i == 13) {
        _schirm(canvas, cm);
      } else {
        // Der dreizehnte Schlüssel schaukelt noch.
        canvas
          ..rotate(i == 12 ? -0.2 : (z.nextDouble() - 0.5) * 0.09)
          ..translate(cm * 0.2, cm * 0.3);
        _schatten(canvas, cm);
        canvas
          ..save()
          ..scale(cm)
          ..rotate(math.pi / 2)
          ..translate(3.6, 0);
        maleFundstueck(canvas, 'schluessel', i, farbe: i == 12 ? const Color(0xFFE7C56A) : null);
        canvas.restore();
        if (i == 12 && anhaenger != null) {
          canvas
            ..drawLine(Offset(0, cm * 0.6), Offset(cm * 1.9, cm * 4), Paint()..color = const Color(0xFF2A1D12)..strokeWidth = cm * 0.16)
            ..translate(cm * 1.9, cm * 5)
            ..scale(cm * (anhaenger == 1 ? 0.62 : 0.4))
            ..rotate(anhaenger == 2 ? math.pi / 2 : 0.2);
          maleFundstueck(canvas, _anhaenger[anhaenger!], 3);
        }
      }
      canvas.restore();
    }
    // Erst die nassen Stufen, dann kommt das Meer herauf, danach zieht es sich zurück.
    final pegel = switch (teil) { 5 => 0.07, 6 => 0.3, 7 => 0.13, _ => 0.0 };
    if (pegel > 0) _meer(canvas, size, pegel);
    canvas.restore();
    maleRaster(canvas, r, farbe: const Color(0x2E1A1208), dicke: 1.5);
    canvas
      ..restore()
      ..drawRect(r.deflate(0.8), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = MDruck.tinte);
  }

  void _schatten(Canvas c, double cm) => c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cm * 0.1, cm * 0.6, cm * 0.9, cm * 7), Radius.circular(cm * 0.4)), Paint()..color = const Color(0x40000000));

  /// Zugeklappt am Griff aufgehängt, unten tropft es.
  void _schirm(Canvas c, double cm) {
    final stock = Paint()..color = const Color(0xFF1D1712)..style = PaintingStyle.stroke..strokeWidth = cm * 0.36..strokeCap = StrokeCap.round;
    c
      ..drawPath(Path()..moveTo(-cm * 1.1, cm * 0.9)..quadraticBezierTo(-cm * 1.1, -cm * 0.3, 0, -cm * 0.2)..quadraticBezierTo(cm * 0.5, 0, cm * 0.4, cm * 2), stock)
      ..drawPath(Path()..moveTo(cm * 0.4, cm * 1.8)..lineTo(cm * 1.35, cm * 3)..lineTo(cm * 0.75, cm * 8)..lineTo(cm * 0.4, cm * 8.9)..lineTo(cm * 0.05, cm * 8)..lineTo(-cm * 0.55, cm * 3)..close(), Paint()..color = const Color(0xFF3B4A5C))
      ..drawLine(Offset(cm * 0.1, cm * 2.4), Offset(cm * 0.35, cm * 8), Paint()..color = const Color(0x66FFFFFF)..strokeWidth = cm * 0.14)
      ..drawCircle(Offset(cm * 0.4, cm * 9.6), cm * 0.22, Paint()..color = const Color(0xFF20364A));
  }

  void _meer(Canvas c, Size s, double pegel) {
    for (final (tief, farbe) in const [(0.0, Color(0xAA5C7C8C)), (0.35, Color(0xBB3E5C6C)), (0.7, Color(0xCC274252))]) {
      final y = s.height * (1 - pegel * (1 - tief * 0.8));
      final p = Path()..moveTo(0, y);
      final welle = s.width / 9;
      for (var i = 0; i < 9; i++) {
        p.quadraticBezierTo(welle * (i + 0.5), y + (i.isEven ? -7 : 7) * (1 - tief * 0.5), welle * (i + 1), y);
      }
      c
        ..drawPath(Path.from(p)..lineTo(s.width, s.height)..lineTo(0, s.height)..close(), Paint()..color = farbe)
        ..drawPath(p, Paint()..color = const Color(0x99FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1.6);
    }
  }

  @override
  bool shouldRepaint(Schluesselbrett alt) => alt.teil != teil || alt.anhaenger != anhaenger || alt.reihen != reihen;
}
