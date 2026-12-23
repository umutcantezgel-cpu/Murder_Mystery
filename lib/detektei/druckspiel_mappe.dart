import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show Besetzung;
import 'package:provider/provider.dart';

import '../abend/einrichtung/abschnitte.dart' show EinrichtungsTafel, FesteLoesungHinweis;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/druck_tafel.dart';
import '../party/ermittler_wahl.dart';
import '../party/sitzung.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'schreibtisch.dart' show GanzeWorte;

/// Die Druckmappe einer Akte ohne Kammerspiel: Zahl der Rollen, Detektiv oder
/// Detektivin und der Fall, darunter die Dateien der [DruckTafel].
///
/// Anders als beim Kammerspiel ist der Fall nicht fest: Der Fall-Code bestimmt,
/// wer es war (außer in Akten mit fester Lösung). Er bleibt je Akte gemerkt ([MetaStore.druckCode]), damit ein
/// später nachgedrucktes Heft zu den übrigen passt; „Neuen Fall ziehen“ mischt
/// für den nächsten Abend neu. Die Gästeliste der Akte gibt Rollenzahl und Namen
/// vor. Es entsteht kein Abend.
class DruckspielMappe extends StatefulWidget {
  const DruckspielMappe({super.key, required this.akteId});

  final String akteId;

  @override
  State<DruckspielMappe> createState() => _DruckspielMappeState();
}

class _DruckspielMappeState extends State<DruckspielMappe> {
  /// Rollenzahl ohne Gästeliste, wie die Vorgabe des Kammerspiels (10 Personen).
  static const _vorgabe = 8;

  PartyDaten? _daten;
  bool _fehler = false;
  int _rollen = _vorgabe;
  String _detektiv = 'w';
  Map<String, String> _namen = const {};

  /// Der Druckauftrag zu den aktuellen Einstellungen; ändern sie sich, entsteht er neu.
  PartySitzung? _sitzung;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void dispose() {
    _sitzung?.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    if (_fehler) setState(() => _fehler = false);
    try {
      final d = await PartyDaten.laden(rootBundle, fall: widget.akteId);
      if (!mounted) return;
      final gaeste = context.read<MetaStore>().gaesteliste(widget.akteId);
      setState(() {
        _daten = d;
        _namen = gaeste.namenJeFigur;
        _rollen = _grenzen(gaeste.personen ?? _vorgabe);
        _auftrag();
      });
    } catch (e, st) {
      debugPrint('DRUCKSPIEL laden fehler $e\n$st');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Besetzung get _besetzung => Besetzung(_daten!.kanon);

  int _grenzen(int n) => n.clamp(_besetzung.minRollen, _besetzung.maxRollen).toInt();

  /// Setzt den Druckauftrag mit dem gemerkten Fall-Code neu auf.
  void _auftrag({bool neuerFall = false}) {
    final meta = context.read<MetaStore>();
    final sitzung = PartySitzung(_daten!)
      ..einrichten(
        rollen: _rollen,
        detektiv: _detektiv,
        code: neuerFall ? null : meta.druckCode(widget.akteId),
        druck: true,
        namen: _namen,
      );
    meta.setzeDruckCode(widget.akteId, sitzung.fallCode.code);
    _sitzung?.dispose();
    _sitzung = sitzung;
  }

  void _aendern(VoidCallback wahl) => setState(() {
        wahl();
        _auftrag();
      });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (_fehler) {
      return MBlatt(
        art: PapierArt.notiz,
        neigung: -0.006,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.abend_fehler, style: MPapierSchrift.text),
            const SizedBox(height: MMass.s12),
            Align(alignment: Alignment.centerLeft, child: MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: _laden)),
          ],
        ),
      );
    }
    final s = _sitzung;
    if (s == null) return Text(l.abend_laedt, style: MSchrift.von(context).leise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _personen(l, s),
        EinrichtungsTafel(
          ueberschrift: l.detektei_druck_detektiv,
          kinder: [
            MAnkreuzWahl<String>(
              optionen: ermittlerWahl(s.ui),
              gewaehlt: _detektiv,
              onWahl: (w) => _aendern(() => _detektiv = w),
            ),
          ],
        ),
        if (_daten!.kanon.festeLoesung) const FesteLoesungHinweis() else _fall(l, s),
        const SizedBox(height: MMass.s8),
        // Neue Einstellungen, neue Dateien: Kein Knopf bietet noch eine Datei des alten Falls an.
        DruckTafel(key: ValueKey('${s.fallCode.code}-$_rollen-$_detektiv'), sitzung: s),
      ],
    );
  }

  /// Der gezogene Fall und der Knopf für den nächsten.
  Widget _fall(L l, PartySitzung s) => EinrichtungsTafel(
        ueberschrift: l.druckspiel_fall,
        kinder: [
          const SizedBox(height: MMass.s8),
          GanzeWorte(l.druckspiel_fall_hinweis(s.fallCode.code), style: MPapierSchrift.text),
          const SizedBox(height: MMass.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(
              text: l.druckspiel_fall_neu,
              art: MKnopfArt.zweit,
              icon: Icons.shuffle_rounded,
              ganzeWorte: true,
              onPressed: () => setState(() => _auftrag(neuerFall: true)),
            ),
          ),
        ],
      );

  Widget _personen(L l, PartySitzung s) => EinrichtungsTafel(
        ueberschrift: l.detektei_druck_personen,
        kinder: [
          // Zu den Rollen kommen die Person, die ermittelt, und die Spielleitung.
          GanzeWorte(l.detektei_druck_personen_anzahl('${_rollen + 2}'), style: MPapierSchrift.ueberschrift, textAlign: TextAlign.center),
          const SizedBox(height: MMass.s4),
          Row(
            children: [
              _stellknopf(l.detektei_druck_personen_weniger, Icons.remove_circle_outline, _rollen > s.minRollen ? _rollen - 1 : null),
              Expanded(
                child: MPapierRegler(
                  child: Slider(
                    value: _rollen.toDouble(),
                    min: s.minRollen.toDouble(),
                    max: s.maxRollen.toDouble(),
                    divisions: s.maxRollen - s.minRollen,
                    onChanged: (v) {
                      if (v.round() != _rollen) _aendern(() => _rollen = v.round());
                    },
                  ),
                ),
              ),
              _stellknopf(l.detektei_druck_personen_mehr, Icons.add_circle_outline, _rollen < s.maxRollen ? _rollen + 1 : null),
            ],
          ),
          const SizedBox(height: MMass.s8),
          GanzeWorte(
            l.druckspiel_personen('$_rollen', s.ui('ui.allgemein.detektiv')),
            style: MPapierSchrift.leise,
            textAlign: TextAlign.center,
          ),
        ],
      );

  /// Eine Person weniger oder mehr; [ziel] `null` an den Grenzen.
  Widget _stellknopf(String tooltip, IconData icon, int? ziel) => IconButton(
        tooltip: tooltip,
        onPressed: ziel == null ? null : () => _aendern(() => _rollen = ziel),
        icon: Icon(icon),
        iconSize: 28,
        color: MRoh.tinte,
        disabledColor: MRoh.tinte.withValues(alpha: 0.25),
        highlightColor: MRoh.tinte.withValues(alpha: 0.08),
      );
}
