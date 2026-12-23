import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../party/datei_knopf.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'regie.dart';

/// Die gesprochene Einladung zu einer Akte: eine halbe Minute mit Stimme,
/// Geräusch und Musik, die der Gastgeber vor dem Abend an seine Gäste schickt
/// (`assets/klang/einladung/`, erzeugt mit werkstatt/einladung.py). Ein Tipp
/// klappt den Zettel auf: anhören, dann teilen. Gibt es in der Sprache der App
/// keine, fehlt der Knopf.
class EinladungKnopf extends StatefulWidget {
  const EinladungKnopf({super.key, required this.akte, required this.titel});

  final String akte;

  /// Titel der Akte, für den Dateinamen.
  final String titel;

  static String pfad(String akte) {
    final s = Aufnahmen.instanz.sprache;
    return 'assets/klang/einladung/${s == 'de' ? '' : '$s/'}$akte.mp3';
  }

  static Future<Set<String>>? _alle;

  /// Alle Einladungen, die in der App liegen.
  static Future<Set<String>> alle() => _alle ??= AssetManifest.loadFromAssetBundle(rootBundle).then((m) => {
        for (final a in m.listAssets())
          if (a.startsWith('assets/klang/einladung/')) a,
      });

  @override
  State<EinladungKnopf> createState() => _EinladungKnopfState();
}

class _EinladungKnopfState extends State<EinladungKnopf> {
  Set<String> _da = const {};
  bool _offen = false;
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    unawaited(EinladungKnopf.alle().then((a) {
      if (mounted) setState(() => _da = a);
    }));
  }

  @override
  void dispose() {
    if (_laeuft) Klang.instanz.aufnahmeStopp();
    Klang.instanz.trotzStumm(this, false);
    Musikregie.instanz.verlassen(this);
    super.dispose();
  }

  Future<void> _hoeren() async {
    final k = Klang.instanz, r = Musikregie.instanz;
    if (_laeuft) return k.aufnahmeStopp();
    setState(() => _laeuft = true);
    k.trotzStumm(this, true);
    // Die Einladung bringt ihre eigene Musik mit.
    r.pult(this, const Klangbild(musik: null, atmosphaere: null));
    if (await k.wirdBereit()) await k.sprichAufnahme(EinladungKnopf.pfad(widget.akte));
    if (!mounted) return;
    k.trotzStumm(this, false);
    r.blick(this, widget.akte);
    setState(() => _laeuft = false);
  }

  Future<FertigeDatei> _datei() async {
    final name = '${L.of(context).einladung_datei(widget.titel)}.mp3';
    final b = await rootBundle.load(EinladungKnopf.pfad(widget.akte));
    return (name: name, bytes: b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes));
  }

  @override
  Widget build(BuildContext context) {
    if (!_da.contains(EinladungKnopf.pfad(widget.akte))) return const SizedBox.shrink();
    final l = L.of(context);
    Widget knopf(IconData bild, String text, VoidCallback tun, {bool rahmen = true}) => TextButton.icon(
          onPressed: tun,
          style: TextButton.styleFrom(
            foregroundColor: MRoh.stempelRot,
            padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: rahmen ? const BorderSide(color: MRoh.stempelRot, width: 1.4) : BorderSide.none),
          ),
          icon: Icon(bild),
          label: Text(text, style: MPapierSchrift.maschine.copyWith(color: MRoh.stempelRot)),
        );
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          knopf(_offen ? Icons.drafts_outlined : Icons.mail_outline_rounded, l.einladung_titel, () => setState(() => _offen = !_offen)),
          if (_offen) ...[
            const SizedBox(height: MMass.s8),
            Text(l.einladung_text, style: MPapierSchrift.text),
            const SizedBox(height: MMass.s4),
            ValueListenableBuilder(
              valueListenable: Klang.instanz.an,
              builder: (context, an, _) => an
                  ? knopf(_laeuft ? Icons.stop_rounded : Icons.play_arrow_rounded, _laeuft ? l.aussage_halt : l.einladung_hoeren, () => unawaited(_hoeren()), rahmen: false)
                  : const SizedBox.shrink(),
            ),
            DateiKnopf(text: l.einladung_senden, datei: l.einladung_name, icon: Icons.send_rounded, typ: 'audio/mpeg', bauen: _datei),
          ],
        ],
      ),
    );
  }
}
