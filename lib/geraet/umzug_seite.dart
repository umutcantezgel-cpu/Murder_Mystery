import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';

import '../abend/online/nacht_seite.dart';
import '../abend/online/online_teile.dart' show CodeFeld, CodeKacheln;
import '../detektei/dienstausweis.dart' show ausruestungAussehen, detektivAussehen;
import '../detektei/schreibtisch.dart' show TintenBalken;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../netz/relay_einstellung.dart';
import '../stil/stil.dart';
import 'spielstand.dart';
import 'umzug_bild.dart';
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

  LookDef _aussehen(String text) => ausruestungAussehen(Spielstand.info(text).ausruestung);

  /// Links das alte, rechts das neue Gerät, so weit wie der Umzug ist.
  Widget _bild() {
    final ich = detektivAussehen(context.read<MetaStore>());
    final kommt = _angekommen == null ? null : _aussehen(_angekommen!);
    return switch (_schritt) {
      _Schritt.wahl => UmzugBild(alt: ich, neu: null),
      _Schritt.warten || _Schritt.vergleichen => UmzugBild(alt: ich, neu: ich, unterwegs: true),
      _Schritt.senden => UmzugBild(alt: ich, neu: ich, anteil: _fortschritt, unterwegs: true),
      _Schritt.gesendet => UmzugBild(alt: ich, neu: ich, anteil: 1),
      _Schritt.code => const UmzugBild(alt: null, neu: null),
      _Schritt.holen => UmzugBild(alt: null, neu: null, anteil: _fortschritt, unterwegs: true),
      _Schritt.uebernehmen => UmzugBild(alt: kommt, neu: kommt, anteil: 1),
      _Schritt.uebernommen => UmzugBild(alt: ich, neu: ich, anteil: 1),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fertig = _schritt == _Schritt.gesendet || _schritt == _Schritt.uebernommen;
    return MKulisse(
      bild: 3,
      offen: 0.25,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: NachtSeite(
          titel: l.umzug_titel,
          hoehe: 0.36,
          figur: KeyedSubtree(key: const ValueKey('geraete'), child: _bild()),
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
                  padding: const EdgeInsets.only(bottom: MMass.s24),
                  child: Semantics(
                    liveRegion: true,
                    child: MBlatt(randFarbe: MFarben.von(context).signal, padding: const EdgeInsets.all(MMass.s16), child: _text(fehler)),
                  ),
                ),
              ..._inhalt(l),
            ],
          ),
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

  List<Widget> _inhalt(L l) => switch (_schritt) {
        _Schritt.wahl => [
            _weg(l.umzug_senden_titel, l.umzug_senden_hinweis, MKnopf(text: l.umzug_senden_knopf, icon: Icons.upload_rounded, onPressed: _anbieten)),
            const SizedBox(height: MMass.s32),
            _weg(
              l.umzug_holen_titel,
              l.umzug_holen_hinweis,
              MKnopf(
                text: l.umzug_holen_knopf,
                art: MKnopfArt.zweit,
                icon: Icons.download_rounded,
                onPressed: () => setState(() {
                  _schritt = _Schritt.code;
                  _fehler = null;
                }),
              ),
            ),
            if (_vorheriger case final v?) ...[
              const SizedBox(height: MMass.s32),
              _weg(l.umzug_vorher_titel, _info(l, v), MKnopf(text: l.umzug_vorher_knopf, art: MKnopfArt.zweit, icon: Icons.history_rounded, onPressed: () => _uebernimm(v))),
            ],
          ],
        _Schritt.warten => _sender == null
            ? [_laedt(l.umzug_verbinde)]
            : [
                _text(l.umzug_code_zeigen),
                _kacheln(raumCodeAnzeige(_sender!.code)),
                _text(l.umzug_code_wartet, leise: true),
              ],
        _Schritt.vergleichen => [
            _ueberschrift(l.umzug_zahl_frage),
            _kacheln(_gegenueber!.pruefzahl),
            _text(l.umzug_zahl_hinweis),
          ],
        _Schritt.senden => [_laedt(l.umzug_sendet, _fortschritt)],
        _Schritt.gesendet => [_ueberschrift(l.umzug_gesendet_titel), _text(l.umzug_gesendet)],
        _Schritt.code => [
            _ueberschrift(l.umzug_code_eingeben),
            const SizedBox(height: MMass.s8),
            CodeFeld(feldKey: const ValueKey('umzug-code'), controller: _eingabe, semantik: l.umzug_code_eingeben, autofocus: true, onVoll: _hole),
          ],
        _Schritt.holen => _empfaenger == null
            ? [_laedt(l.umzug_verbinde)]
            : _fortschritt > 0
                ? [_laedt(l.umzug_holt, _fortschritt)]
                : [_text(l.umzug_zahl_zeigen), _kacheln(_empfaenger!.pruefzahl)],
        _Schritt.uebernehmen => [
            _ueberschrift(l.umzug_angekommen),
            _text(_info(l, _angekommen!)),
            ..._eigener(l),
          ],
        _Schritt.uebernommen => [_ueberschrift(l.umzug_uebernommen_titel), _text(l.umzug_uebernommen)],
      };

  /// Warnung vor dem Ersetzen, wenn auf diesem Gerät schon gespielt wurde.
  List<Widget> _eigener(L l) {
    final m = context.read<MetaStore>();
    final eigen = (name: m.name, rang: m.rank, abende: m.akten.values.fold(0, (a, s) => a + s.gespielt), ausruestung: m.loadout);
    if (!Spielstand.belegt(eigen)) return const [];
    return [
      const SizedBox(height: MMass.s20),
      MBlatt(
        randFarbe: MFarben.von(context).signal,
        padding: const EdgeInsets.all(MMass.s16),
        child: _text(l.umzug_ersetzt(l.umzug_info(eigen.name ?? l.umzug_ohne_name, l.rankName(eigen.rang), eigen.abende))),
      ),
    ];
  }

  String _info(L l, String text) {
    final i = Spielstand.info(text);
    return l.umzug_info(i.name ?? l.umzug_ohne_name, l.rankName(i.rang), i.abende);
  }

  Widget _ueberschrift(String text) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s8),
        child: Semantics(header: true, child: MGanzeWorte(text, stil: MSchrift.von(context).ueberschrift, minimum: 18)),
      );

  Widget _text(String text, {bool leise = false}) => Text(text, style: leise ? MSchrift.von(context).leise : MSchrift.von(context).text);

  Widget _weg(String titel, String text, Widget knopf) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ueberschrift(titel),
          _text(text),
          const SizedBox(height: MMass.s16),
          Align(alignment: Alignment.centerLeft, child: knopf),
        ],
      );

  /// Code oder Prüfzahl als große Kacheln, zum Ablesen über den Tisch.
  Widget _kacheln(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: MMass.s20),
        child: Semantics(
          label: text,
          child: CodeKacheln(zeichen: text.replaceAll('-', ''), anzahl: text.contains('-') ? 6 : text.length),
        ),
      );

  Widget _laedt(String text, [double? wert]) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(liveRegion: true, child: _ueberschrift(text)),
          if (wert != null) TintenBalken(wert: wert, hoehe: 12),
        ],
      );
}
