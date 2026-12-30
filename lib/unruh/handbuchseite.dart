import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../geraet/wach_bleiben.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'druck.dart';
import 'handbuch.dart';
import 'handbuchblatt.dart';
import 'vorrat.dart';
import 'werk.dart';

/// Das Handbuch allein (Route `/unruh/handbuch`), für ein zweites Gerät. Es braucht kein Netz: Die Nummer der Auflage
/// sagt, welche Regeln darin stehen, und die zeigt der Schrank an.
class HandbuchSeite extends StatefulWidget {
  /// Mehr Stellen hat keine Auflage.
  static const hoechste = 9999;

  const HandbuchSeite({super.key, this.auflage, this.papagei, this.vorrat});
  final int? auflage;

  /// Die Sprache des Schranks, wenn sie eine andere ist.
  final String? papagei;
  final Unruhvorrat? vorrat;

  @override
  State<HandbuchSeite> createState() => _HandbuchSeiteState();
}

class _HandbuchSeiteState extends State<HandbuchSeite> with Inhaltholer<HandbuchSeite>, WachBleiben {
  Unruhvorrat? _v;
  late int? _auflage = widget.auflage;
  late Handbuch _buch = Handbuch(_auflage ?? 1);
  Werk _seite = Werk.schnuere;
  final _feld = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
    } else {
      hole(() async {
        final v = await Unruhvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
      });
    }
  }

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  void _auf() {
    final n = int.tryParse(_feld.text);
    if (n == null || n < 1 || n > HandbuchSeite.hoechste) return;
    Klang.instanz.spiele('ding_buch');
    MFokus.loslassen();
    setState(() {
      _auflage = n;
      _buch = Handbuch(n);
    });
  }

  void _zu() => _auflage == null || widget.auflage != null ? context.go(Routes.unruh) : setState(() => _auflage = null);

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zu,
    child: AkteThema(akte: 'unruh', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final v = _v, l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    if (v == null) return wartebild(() => context.go(Routes.unruh));
    if (_auflage != null) {
      return Scaffold(
        body: Handbuchblatt(
          buch: _buch,
          vorrat: v,
          papagei: v.papagei(widget.papagei ?? v.sprache),
          // Hebel und Rohrpost gibt es nur, wenn beide Geräte verbunden sind.
          seiten: [for (final w in Werk.values) if (!w.zuZweit) w],
          seite: _seite,
          onSeite: (w) {
            if (w != _seite) Klang.instanz.spiele('blatt', laut: 0.6);
            setState(() => _seite = w);
          },
          onZu: _zu,
        ),
      );
    }
    final gueltig = switch (int.tryParse(_feld.text)) { final n? => n >= 1 && n <= HandbuchSeite.hoechste, _ => false };
    return Tischseite(
      key: const ValueKey('unruh-auflage-seite'),
      titel: l.unruh_handbuch,
      text: l.unruh_buch_text,
      onZu: _zu,
      knoepfe: [MKnopf(key: const ValueKey('unruh-aufschlagen'), text: l.unruh_buch_auf, icon: Icons.menu_book_rounded, gross: true, onPressed: gueltig ? _auf : null)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.unruh_auflage, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23)),
          const SizedBox(height: 8),
          MergeSemantics(
            child: Semantics(
              label: l.unruh_auflage,
              child: TextField(
                key: const ValueKey('unruh-auflage-feld'),
                controller: _feld,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                textAlign: TextAlign.center,
                style: MRohSchrift.titel.copyWith(fontSize: 60, height: 1.1),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _auf(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.unruh_buch_hinweis, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.35)),
          if (gueltig) ...[const SizedBox(height: 18), Druckknopf(auflage: int.parse(_feld.text), vorrat: v, papagei: widget.papagei)],
        ],
      ),
    );
  }
}
