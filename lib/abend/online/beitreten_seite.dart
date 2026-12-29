import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MaxLengthEnforcement;
import 'package:go_router/go_router.dart';
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler, RaumCode;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../detektei/dienstausweis.dart' show detektivAussehen;
import '../../geraet/in_der_app.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../stil/stil.dart';
import 'gast_dienst.dart';
import 'nacht_seite.dart';
import 'online_fehler.dart';
import 'online_halter.dart';
import 'online_teile.dart';

/// Einem Online-Abend beitreten (Route `/beitreten`, auch als Link
/// `#/beitreten?raum=ABC-DEF` aus dem QR-Code): Raumcode und Name eingeben,
/// „Beitreten“ tritt dem Raum bei und führt zur Gastseite (`/gast`).
class BeitretenSeite extends StatefulWidget {
  const BeitretenSeite({super.key, this.raum, this.beitritt = GastDienst.beitreten});

  /// Vorgegebener Raumcode (aus dem Link), in beliebiger Schreibweise.
  final String? raum;

  /// Der Weg in den Raum; Tests geben einen eigenen, ohne Netz.
  final Future<GastDienst> Function({required String code, required String name}) beitritt;

  @override
  State<BeitretenSeite> createState() => _BeitretenSeiteState();
}

class _BeitretenSeiteState extends State<BeitretenSeite> {
  late final OnlineHalter _halter = context.read<OnlineHalter>();
  late final TextEditingController _code = TextEditingController(
    text: raumCodeSchoen(widget.raum ?? ''),
  );
  late final TextEditingController _name = TextEditingController(
    text: context.read<MetaStore>().name ?? '',
  );
  final _nameFokus = FocusNode();
  bool _laeuft = false;
  String? _fehler;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _nameFokus.dispose();
    super.dispose();
  }

  Future<void> _beitreten() async {
    if (_laeuft) return;
    final l = L.of(context);
    final code = RaumCode.lesen(_code.text);
    // Der Gastgeber nimmt höchstens 40 Zeichen (Runen) als Namen an.
    final name = String.fromCharCodes(_name.text.trim().runes.take(40));
    if (code == null) {
      setState(() => _fehler = l.online_fehler_code);
      return;
    }
    if (name.isEmpty) {
      setState(() => _fehler = l.online_fehler_name);
      return;
    }
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    try {
      final g = await widget.beitritt(code: code, name: name);
      if (!mounted) {
        // Inzwischen zurückgegangen: Niemand sitzt dann ungefragt mit am Tisch.
        unawaited(g.verlassen().whenComplete(g.dispose));
        return;
      }
      _halter.uebernehmeGast(g);
      context.go(Routes.gast);
    } on AbendFehler catch (e) {
      if (mounted) setState(() => _fehler = beitrittsFehlerText(l, e.key));
    } catch (e) {
      debugPrint('ONLINE beitreten fehler $e');
      if (mounted) setState(() => _fehler = beitrittsFehlerText(l, 'relay'));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final fehler = _fehler;
    final marke = MPapierSchrift.marke.copyWith(color: f.akzentHell);
    // Solange niemand die Akte kennt, steht der eigene Detektiv in einem stillen Raum.
    return MKulisse(
      bild: 4,
      offen: 0.6,
      child: Scaffold(
        backgroundColor: f.grund,
        body: NachtSeite(
          figur: Buesten([detektivAussehen(context.watch<MetaStore>())], tiefe: true),
          marke: l.online_beitreten_marke,
          titel: l.online_beitreten_titel,
          untertitel: l.online_beitreten_untertitel,
          aktionen: [
            MKnopf(
              text: l.common_back,
              art: MKnopfArt.zweit,
              // Auch beim Verbinden: Ohne Netz dauert es bis zu 25 Sekunden.
              onPressed: () => context.go(Routes.start),
            ),
            MKnopf(
              text: l.online_beitreten_los,
              icon: Icons.login_rounded,
              onPressed: _laeuft ? null : _beitreten,
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(child: Text(l.online_code_feld, style: marke)),
              const SizedBox(height: MMass.s8),
              CodeFeld(feldKey: const ValueKey('beitreten-code'), controller: _code, enabled: !_laeuft, semantik: l.online_code_feld, onVoll: () => _name.text.trim().isEmpty ? _nameFokus.requestFocus() : MFokus.loslassen()),
              const SizedBox(height: MMass.s24),
              ExcludeSemantics(child: Text(l.online_name_feld, style: marke)),
              const SizedBox(height: MMass.s8),
              Semantics(
                label: l.online_name_feld,
                child: TextField(
                  key: const ValueKey('beitreten-name'),
                  controller: _name,
                  focusNode: _nameFokus,
                  enabled: !_laeuft,
                  maxLength: 40,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _beitreten(),
                  style: _nameStil(f.papier),
                  cursorColor: f.akzent,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: l.online_name_platzhalter,
                    hintStyle: _nameStil(f.papierLeise.withValues(alpha: 0.6)),
                    filled: true,
                    fillColor: f.flaeche.withValues(alpha: 0.8),
                    contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    border: _linie(f.linieStark, 2),
                    enabledBorder: _linie(f.linieStark, 2),
                    disabledBorder: _linie(f.linie, 2),
                    focusedBorder: _linie(f.akzent, 3),
                  ),
                ),
              ),
              const SizedBox(height: MMass.s24),
              InDerAppOeffnen(route: widget.raum == null ? Routes.beitreten : Routes.beitretenMit(widget.raum!)),
              if (_laeuft)
                OnlineWarteNotiz(
                  text: l.online_beitreten_laeuft,
                  textKey: const ValueKey('beitreten-laeuft'),
                ),
              if (fehler != null)
                Semantics(
                  liveRegion: true,
                  child: OnlineHinweisKarte(
                    key: const ValueKey('beitreten-fehler'),
                    icon: Icons.error_outline,
                    text: fehler,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static TextStyle _nameStil(Color farbe) => MPapierSchrift.text.copyWith(fontSize: 24, height: 1.3, color: farbe);

  static UnderlineInputBorder _linie(Color farbe, double breite) =>
      UnderlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: farbe, width: breite));
}
