import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';

import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../netz/relay_einstellung.dart';
import '../stil/stil.dart';
import 'spielstand.dart';
import 'wach_bleiben.dart';

enum _Schritt { wahl, warten, vergleichen, senden, gesendet, code, holen, uebernehmen, uebernommen }

/// Bringt den Spielstand auf ein anderes Handy, Tablet oder einen PC: Das alte
/// Gerät zeigt einen Code, das neue tippt ihn ein. Beide vergleichen eine Zahl,
/// dann zieht der Spielstand verschlüsselt um (`packages/mordakte_netz`, umzug.dart).
class UmzugSeite extends StatefulWidget {
  const UmzugSeite({super.key, this.relay});

  /// Relais; Vorgabe ist das des Online-Abends.
  final RelayParameter? relay;

  /// Öffnet die Seite über der jetzigen; „Zurück“ führt wieder dorthin.
  static Future<void> oeffnen(BuildContext context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const UmzugSeite()));

  @override
  State<UmzugSeite> createState() => _UmzugSeiteState();
}

class _UmzugSeiteState extends State<UmzugSeite> with WachBleiben {
  final _eingabe = TextEditingController();
  late final RelayParameter _relay = widget.relay ?? relayFuerSeite();
  _Schritt _schritt = _Schritt.wahl;
  UmzugsSender? _sender;
  UmzugsGegenueber? _gegenueber;
  UmzugsEmpfaenger? _empfaenger;
  double _fortschritt = 0;
  String? _angekommen;
  String? _vorheriger;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_vorherigen());
  }

  @override
  void dispose() {
    _schliesse();
    _eingabe.dispose();
    super.dispose();
  }

  void _schliesse() {
    unawaited(_sender?.schliessen());
    unawaited(_empfaenger?.schliessen());
    _sender = null;
    _empfaenger = null;
    _gegenueber = null;
  }

  Future<void> _vorherigen() async {
    final v = await Spielstand.vorheriger();
    if (mounted) setState(() => _vorheriger = v);
  }

  void _zuruecksetzen([String? fehler]) {
    if (!mounted) return;
    _schliesse();
    setState(() {
      _schritt = _Schritt.wahl;
      _fehler = fehler;
      _fortschritt = 0;
    });
  }

  // --- Altes Gerät -------------------------------------------------------------

  Future<void> _anbieten() async {
    setState(() {
      _schritt = _Schritt.warten;
      _fehler = null;
    });
    final l = L.of(context);
    try {
      final s = await UmzugsSender.oeffnen(relay: _relay);
      if (!mounted || _schritt != _Schritt.warten) return unawaited(s.schliessen());
      setState(() => _sender = s);
      s.gegenueber.listen((g) {
        if (!mounted || _schritt != _Schritt.warten && _schritt != _Schritt.vergleichen) return;
        setState(() {
          _gegenueber = g;
          _schritt = g == null ? _Schritt.warten : _Schritt.vergleichen;
        });
      });
    } on AbendFehler {
      _zuruecksetzen(l.umzug_kein_netz);
    }
  }

  Future<void> _sende() async {
    final l = L.of(context);
    setState(() => _schritt = _Schritt.senden);
    try {
      await _sender!.senden(_gegenueber!, await Spielstand.packen(), fortschritt: (f) {
        if (mounted) setState(() => _fortschritt = f);
      });
      if (mounted) setState(() => _schritt = _Schritt.gesendet);
    } on AbendFehler {
      _zuruecksetzen(l.umzug_abgebrochen);
    }
  }

  // --- Neues Gerät -------------------------------------------------------------

  Future<void> _hole() async {
    final l = L.of(context);
    final code = RaumCode.lesen(_eingabe.text);
    if (code == null) return setState(() => _fehler = l.umzug_code_falsch);
    setState(() {
      _schritt = _Schritt.holen;
      _fehler = null;
    });
    try {
      final e = await UmzugsEmpfaenger.verbinden(code, relay: _relay);
      if (!mounted || _schritt != _Schritt.holen) return unawaited(e.schliessen());
      setState(() => _empfaenger = e);
      e.fortschritt.listen((f) {
        if (mounted) setState(() => _fortschritt = f);
      });
      final text = await e.text;
      Spielstand.info(text);
      if (mounted) {
        setState(() {
          _angekommen = text;
          _schritt = _Schritt.uebernehmen;
        });
      }
    } on AbendFehler catch (e) {
      if (e.key != 'geschlossen') _zuruecksetzen(e.key == 'kein_raum' ? l.umzug_niemand : l.umzug_kein_netz);
    } catch (_) {
      _zuruecksetzen(l.umzug_unlesbar);
    }
  }

  Future<void> _uebernimm(String text) async {
    await Spielstand.einsetzen(text, context.read<MetaStore>());
    await _vorherigen();
    if (mounted) setState(() => _schritt = _Schritt.uebernommen);
  }

  // --- Aussehen ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fertig = _schritt == _Schritt.gesendet || _schritt == _Schritt.uebernommen;
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: MRahmen(
        titel: l.umzug_titel,
        aktionen: [
          if (fertig)
            MKnopf(text: l.umzug_fertig, icon: Icons.check_rounded, onPressed: () => Navigator.of(context).pop())
          else
            MKnopf(
              text: _schritt == _Schritt.wahl ? l.common_back : l.common_cancel,
              art: MKnopfArt.zweit,
              icon: Icons.arrow_back_rounded,
              onPressed: () => _schritt == _Schritt.wahl ? Navigator.of(context).pop() : _zuruecksetzen(),
            ),
          ..._hauptknopf(l),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_fehler case final fehler?)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s16),
                child: Semantics(liveRegion: true, child: _tafel([_text(fehler)], akzent: MFarben.von(context).akzent)),
              ),
            ..._inhalt(l),
          ],
        ),
      ),
    );
  }

  List<Widget> _hauptknopf(L l) => switch (_schritt) {
        _Schritt.vergleichen => [
            MKnopf(text: l.umzug_zahl_falsch, art: MKnopfArt.zweit, onPressed: () => _sender?.ablehnen()),
            MKnopf(text: l.umzug_zahl_stimmt, icon: Icons.send_rounded, onPressed: _sende),
          ],
        _Schritt.code => [MKnopf(text: l.umzug_code_los, icon: Icons.download_rounded, onPressed: _hole)],
        _Schritt.uebernehmen => [MKnopf(text: l.umzug_uebernehmen, icon: Icons.check_rounded, onPressed: () => _uebernimm(_angekommen!))],
        _ => const [],
      };

  List<Widget> _inhalt(L l) {
    final s = MSchrift.von(context);
    return switch (_schritt) {
      _Schritt.wahl => [
          _tafel([
            Text(l.umzug_senden_titel, style: s.ueberschrift),
            _text(l.umzug_senden_hinweis),
            MKnopf(text: l.umzug_senden_knopf, icon: Icons.upload_rounded, breit: true, onPressed: _anbieten),
          ]),
          const SizedBox(height: MMass.s16),
          _tafel([
            Text(l.umzug_holen_titel, style: s.ueberschrift),
            _text(l.umzug_holen_hinweis),
            MKnopf(text: l.umzug_holen_knopf, icon: Icons.download_rounded, breit: true, onPressed: () => setState(() {
              _schritt = _Schritt.code;
              _fehler = null;
            })),
          ]),
          if (_vorheriger case final v?) ...[
            const SizedBox(height: MMass.s16),
            _tafel([
              Text(l.umzug_vorher_titel, style: s.ueberschrift),
              _text(_info(l, v)),
              MKnopf(text: l.umzug_vorher_knopf, art: MKnopfArt.zweit, icon: Icons.history_rounded, breit: true, onPressed: () => _uebernimm(v)),
            ]),
          ],
        ],
      _Schritt.warten => _sender == null
          ? [_laedt(l.umzug_verbinde)]
          : [
              _tafel([_text(l.umzug_code_zeigen), _gross(raumCodeAnzeige(_sender!.code)), _text(l.umzug_code_wartet)]),
            ],
      _Schritt.vergleichen => [
          _tafel([_text(l.umzug_zahl_frage), _gross(_gegenueber!.pruefzahl), _text(l.umzug_zahl_hinweis)]),
        ],
      _Schritt.senden => [_laedt(l.umzug_sendet, _fortschritt)],
      _Schritt.gesendet => [
          _tafel([Text(l.umzug_gesendet_titel, style: s.ueberschrift), _text(l.umzug_gesendet)]),
        ],
      _Schritt.code => [
          _tafel([
            _text(l.umzug_code_eingeben),
            TextField(
              key: const ValueKey('umzug-code'),
              controller: _eingabe,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _hole(),
              inputFormatters: [
                TextInputFormatter.withFunction((_, neu) {
                  final roh = neu.text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
                  final text = raumCodeAnzeige(roh.length > 6 ? roh.substring(0, 6) : roh);
                  return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
                }),
              ],
              style: s.aufmacher.copyWith(letterSpacing: 4),
              decoration: InputDecoration(hintText: l.online_code_platzhalter, hintStyle: s.aufmacher.copyWith(letterSpacing: 4, color: MFarben.von(context).papierLeise.withValues(alpha: 0.4))),
            ),
          ]),
        ],
      _Schritt.holen => _empfaenger == null
          ? [_laedt(l.umzug_verbinde)]
          : _fortschritt > 0
              ? [_laedt(l.umzug_holt, _fortschritt)]
              : [
                  _tafel([_text(l.umzug_zahl_zeigen), _gross(_empfaenger!.pruefzahl)]),
                ],
      _Schritt.uebernehmen => [
          _tafel([Text(l.umzug_angekommen, style: s.ueberschrift), _text(_info(l, _angekommen!))]),
          ..._eigener(l),
        ],
      _Schritt.uebernommen => [
          _tafel([Text(l.umzug_uebernommen_titel, style: s.ueberschrift), _text(l.umzug_uebernommen)]),
        ],
    };
  }

  /// Warnung vor dem Ersetzen, wenn auf diesem Gerät schon gespielt wurde.
  List<Widget> _eigener(L l) {
    final m = context.read<MetaStore>();
    final eigen = (name: m.name, rang: m.rank, abende: m.akten.values.fold(0, (a, s) => a + s.gespielt));
    if (!Spielstand.belegt(eigen)) return const [];
    return [
      const SizedBox(height: MMass.s16),
      _tafel([_text(l.umzug_ersetzt(l.umzug_info(eigen.name ?? l.umzug_ohne_name, l.rankName(eigen.rang), eigen.abende)))], akzent: MFarben.von(context).akzent),
    ];
  }

  String _info(L l, String text) {
    final i = Spielstand.info(text);
    return l.umzug_info(i.name ?? l.umzug_ohne_name, l.rankName(i.rang), i.abende);
  }

  Widget _tafel(List<Widget> teile, {Color? akzent}) => MTafel(
        akzent: akzent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, t) in teile.indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), t],
          ],
        ),
      );

  Widget _text(String text) => Text(text, style: MSchrift.von(context).text);

  /// Code oder Prüfzahl, groß genug zum Ablesen über den Tisch.
  Widget _gross(String text) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SelectableText(text, style: MSchrift.von(context).aufmacher.copyWith(fontSize: 56, letterSpacing: 6)),
      );

  Widget _laedt(String text, [double? wert]) => _tafel([
        Semantics(liveRegion: true, child: _text(text)),
        LinearProgressIndicator(value: wert, minHeight: 4, color: MFarben.von(context).akzent, backgroundColor: MFarben.von(context).papierLeise.withValues(alpha: 0.25)),
      ]);
}
