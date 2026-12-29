import 'dart:async';

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/verschicken.dart' show gibWeiter;
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'eigenfilm.dart';
import 'noten.dart';
import 'orte.dart';
import 'vorstellung.dart';

const _hell = Color(0xFFF7E9CF), _leise = Color(0xFFDCC9A6);

/// Vor einem geschickten Film: wer ihn zeigt, wie er heißt und was zu tun ist.
class Filmansage extends StatelessWidget {
  const Filmansage({super.key, required this.film, required this.von, required this.onLos, required this.onZu});
  final Eigenfilm film;
  final String von;
  final VoidCallback onLos, onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: Ortsbild(Ort.strasse))),
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0.05, 0.75], colors: [f.grund.withValues(alpha: 0.15), f.grund.withValues(alpha: 0.97)]))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(breit ? 64 : 20, 70, breit ? 64 : 20, breit ? 56 : 28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(von.isEmpty ? l.kino_fremd_jemand : l.kino_fremd_zeigt(von), style: s.marke.copyWith(fontSize: breit ? 26 : 19, color: f.akzentHell)),
                            Semantics(header: true, child: MGanzeWorte(film.titel.isEmpty ? l.kino_kleben_ohne : film.titel, stil: s.titel.copyWith(fontSize: breit ? 76 : 46, height: 1.02, color: const Color(0xFFFFF3D6)))),
                            const SizedBox(height: 12),
                            Text(l.kino_fremd_text(film.stuecke.length), style: s.text.copyWith(fontSize: breit ? 22 : 18, height: 1.34)),
                            const SizedBox(height: 22),
                            MKnopf(key: const ValueKey('fremd-los'), text: l.kino_ans_klavier, icon: Icons.piano_rounded, gross: breit, onPressed: onLos),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: rand.top + 12, right: rand.right + 14, child: ZuKnopf(onZu: onZu)),
        ],
      ),
    );
  }
}

/// Nach einem geschickten Film: Welche Blätter waren gemeint, und wie viele sind erraten?
class Fremdende extends StatelessWidget {
  const Fremdende({super.key, required this.v, required this.film, required this.gemeint, required this.blaetter, required this.onNochmal, required this.selbst, required this.onWeiter});
  final Vorstellung v;
  final Eigenfilm film;
  final List<Blatt> gemeint;
  final Map<String, Blatt> blaetter;
  final VoidCallback onNochmal, onWeiter;

  /// Wer noch keinen Abend gespielt hat, kann nichts kleben und geht stattdessen ins Kino.
  final bool selbst;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    final richtig = [for (var i = 0; i < v.zeugnis.length; i++) v.zeugnis[i].$1 == gemeint[i].id], n = richtig.where((r) => r).length;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Semantics(label: l.kino_sterne(v.sterne), child: Sterne(v.sterne, groesse: 46))),
            const SizedBox(height: 6),
            Semantics(header: true, child: Text(l.kino_fremd_getroffen(n, richtig.length), textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: 34, height: 1.1, color: const Color(0xFFFFF3D6)))),
            const SizedBox(height: 8),
            for (final (i, r) in richtig.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 34, child: Icon(r ? Icons.check_rounded : Icons.close_rounded, size: 26, color: r ? const Color(0xFF7FB07A) : const Color(0xFFE0533F))),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(blaetter[v.zeugnis[i].$1]!.titel.text, style: s.text.copyWith(fontSize: 18, height: 1.15, fontWeight: FontWeight.w700, color: _hell)),
                          Text(r ? l.kino_fremd_genau : l.kino_fremd_gemeint(gemeint[i].titel.text), style: s.text.copyWith(fontSize: 16.5, height: 1.25, color: _leise)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Builder(
              builder: (knopf) => MKnopf(
                key: const ValueKey('fremd-zurueck'),
                text: l.kino_fremd_zurueck,
                icon: Icons.send_rounded,
                onPressed: () => unawaited(gibWeiter(knopf, l.kino_fremd_gruss(film.titel.isEmpty ? l.kino_kleben_ohne : film.titel, n, richtig.length, v.sterne), betreff: l.kino_titel)),
              ),
            ),
            const SizedBox(height: 8),
            MKnopf(key: const ValueKey('fremd-weiter'), text: selbst ? l.kino_fremd_selbst : l.kino_alle, art: MKnopfArt.zweit, icon: selbst ? Icons.content_cut_rounded : Icons.theaters_rounded, onPressed: onWeiter),
            const SizedBox(height: 8),
            MKnopf(key: const ValueKey('film-nochmal'), text: l.kino_nochmal, art: MKnopfArt.leise, icon: Icons.replay_rounded, onPressed: onNochmal),
          ],
        ),
      ),
    );
  }
}

/// Fragt nach dem Link zu einem Film und gibt zurück, was darin steckt.
class FilmcodeDialog extends StatefulWidget {
  const FilmcodeDialog({super.key, required this.pruefe, this.falsch = false});

  /// Liest den Film, `null`, wenn er gerissen ist.
  final Eigenfilm? Function(String code) pruefe;
  final bool falsch;

  @override
  State<FilmcodeDialog> createState() => _FilmcodeDialogState();
}

class _FilmcodeDialogState extends State<FilmcodeDialog> {
  final _feld = TextEditingController();
  late bool _falsch = widget.falsch;

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  void _los() {
    final t = Eigenfilm.ausText(_feld.text), film = t == null ? null : widget.pruefe(t.$1);
    film == null || !film.fertig ? setState(() => _falsch = true) : Navigator.of(context).pop((film, t!.$2));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    return MKarteikartenDialog(
      titel: l.kino_kleben_fremd,
      text: _falsch ? l.kino_fremd_falsch : l.kino_fremd_frage,
      inhalt: Semantics(
        label: l.kino_fremd_feld,
        child: TextField(
          key: const ValueKey('film-code'),
          controller: _feld,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          style: s.text.copyWith(fontSize: 19),
          cursorColor: f.akzent,
          decoration: InputDecoration(hintText: l.kino_fremd_feld, hintStyle: s.text.copyWith(fontSize: 19, color: f.papierLeise.withValues(alpha: 0.7)), filled: true, fillColor: f.flaeche.withValues(alpha: 0.8), contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12)),
          onSubmitted: (_) => _los(),
        ),
      ),
      aktionen: [
        MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: () => Navigator.of(context).pop()),
        MKnopf(key: const ValueKey('film-einlegen'), text: l.kino_fremd_los, icon: Icons.theaters_rounded, onPressed: _los),
      ],
    );
  }
}
