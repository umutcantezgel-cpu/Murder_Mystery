import 'package:mordakte_core/mordakte_core.dart' show PropDef, RaumGraph, ScenarioDef, Tuning;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import 'scene/ding_oeffnung.dart';
import 'scene/regungen.dart';
import 'scene/sitze.dart';
import 'szenen_erweiterung.dart';
import 'welt_szene.dart';

/// Was man mit einem Ding im Vorbeigehen machen kann. Es ändert nichts am Fall und steht in keinem Notizbuch:
/// Die Welt antwortet nur, mit einem Geräusch und einem kleinen Bild.
class Nebenbei {
  const Nebenbei(this.wort, this.klang, [this.regung = Regungsart.staub, this.ruck = true]);

  /// Was auf dem Knopf steht.
  final String Function(L l) wort;

  /// Name eines Geräuschs, oder [klavier], [spieluhr], [allerlei].
  final String klang;
  final Regungsart regung;

  /// Das Ding wackelt dabei.
  final bool ruck;

  static const klavier = '*klavier', spieluhr = '*spieluhr', allerlei = '*allerlei';

  Zugriff get zugriff => wort == _springen
      ? Zugriff.springen
      : klang == klavier
          ? Zugriff.musizieren
          : ruck
              ? Zugriff.ruetteln
              : Zugriff.greifen;

  /// Was beim [mal]-ten Mal merkt, wer in der Nähe steht. Nach dem letzten Ton des Liedes wird gejubelt.
  Aufsehen? aufsehen(int mal) => klang == klavier
      ? (mal % _lied.length == _lied.length - 1 ? Aufsehen.jubeln : Aufsehen.zuhoeren)
      : switch (regung) { Regungsart.schall || Regungsart.noten || Regungsart.spritzer || Regungsart.funken => Aufsehen.hinsehen, _ => null };

  /// `null`: Das Ding ist nur da.
  static Nebenbei? von(PropDef p, {bool schnee = false}) {
    if (Sitzplatz.auf(p, east: false, rueck: false) != null) return hinsetzen;
    if (schnee && p.type == 'tree') return _verschneit;
    return _dinge['${p.type}/${p.gestalt}'] ?? _dinge[p.gestalt ?? p.type];
  }

  static const hinsetzen = Nebenbei(_hinsetzen, 'regung_stuhl', Regungsart.staub, false);
  static const klimpern = Nebenbei(_spielen, klavier, Regungsart.noten, false);

  /// Ein Bücherregal, in dem es nichts zu finden gibt.
  static const blaettern = Nebenbei(_blaettern, 'blatt', Regungsart.papier, false);
  static const _verschneit = Nebenbei(_schuetteln, 'schritt_schnee', Regungsart.schnee);

  static String _hinsetzen(L l) => l.buero_hinsetzen;
  static String _schuetteln(L l) => l.nebenbei_schuetteln;
  static String _rascheln(L l) => l.nebenbei_rascheln;
  static String _riechen(L l) => l.nebenbei_riechen;
  static String _klopfen(L l) => l.nebenbei_klopfen;
  static String _hupen(L l) => l.nebenbei_hupen;
  static String _aufdrehen(L l) => l.nebenbei_aufdrehen;
  static String _planschen(L l) => l.nebenbei_planschen;
  static String _springen(L l) => l.nebenbei_springen;
  static String _spuelen(L l) => l.nebenbei_spuelen;
  static String _spielen(L l) => l.nebenbei_spielen;
  static String _klingeln(L l) => l.nebenbei_klingeln;
  static String _abheben(L l) => l.buero_abheben;
  static String _stoebern(L l) => l.nebenbei_stoebern;
  static String _blaettern(L l) => l.buero_blaettern;
  static String _naschen(L l) => l.nebenbei_naschen;
  static String _abstauben(L l) => l.nebenbei_abstauben;
  static String _lauschen(L l) => l.nebenbei_lauschen;
  static String _umlegen(L l) => l.nebenbei_umlegen;
  static String _ausprobieren(L l) => l.nebenbei_ausprobieren;
  static String _zug(L l) => l.nebenbei_zug;
  static String _drehen(L l) => l.nebenbei_drehen;
  static String _sprechen(L l) => l.nebenbei_sprechen;
  static String _druecken(L l) => l.nebenbei_druecken;
  static String _spiegeln(L l) => l.nebenbei_spiegeln;
  static String _anstossen(L l) => l.nebenbei_anstossen;
  static String _aufschuetteln(L l) => l.nebenbei_aufschuetteln;
  static String _schneeball(L l) => l.nebenbei_schneeball;

  /// Nach Gestalt, sonst nach Art. `art/gestalt` geht vor, wo dieselbe Gestalt zweierlei ist.
  static const _dinge = <String, Nebenbei>{
    // Garten und Straße
    'tree': Nebenbei(_schuetteln, 'schritt_gras', Regungsart.blaetter),
    'palme': Nebenbei(_schuetteln, 'schritt_gras', Regungsart.blaetter),
    'akazie': Nebenbei(_schuetteln, 'schritt_gras', Regungsart.bluetenblaetter),
    'bush': Nebenbei(_rascheln, 'schritt_gras', Regungsart.falter),
    'buchs': Nebenbei(_rascheln, 'schritt_gras', Regungsart.blaetter),
    'party_hecke': Nebenbei(_rascheln, 'schritt_gras', Regungsart.blaetter),
    'nesseln': Nebenbei(_rascheln, 'hand_zisch', Regungsart.blaetter),
    'plant': Nebenbei(_rascheln, 'regung_stoff', Regungsart.blaetter),
    'plant/palme': Nebenbei(_rascheln, 'regung_stoff', Regungsart.blaetter),
    'rosen': Nebenbei(_riechen, 'eigen_seufzt', Regungsart.bluetenblaetter),
    'party_beet': Nebenbei(_riechen, 'eigen_seufzt', Regungsart.falter),
    'tomaten': Nebenbei(_naschen, 'eigen_bonbon', Regungsart.blaetter),
    'gurken': Nebenbei(_naschen, 'eigen_bonbon', Regungsart.blaetter),
    'pflanztisch': Nebenbei(_stoebern, 'hand_koerner', Regungsart.kruemel),
    'puddle': Nebenbei(_springen, 'hand_platsch', Regungsart.spritzer, false),
    'wasserlauf': Nebenbei(_planschen, 'hand_platsch', Regungsart.spritzer, false),
    'becken': Nebenbei(_planschen, 'hand_platsch', Regungsart.spritzer, false),
    'regentonne': Nebenbei(_planschen, 'hand_platsch', Regungsart.spritzer),
    'ziehbrunnen': Nebenbei(_drehen, 'tisch_kette', Regungsart.tropfen),
    'schneehaufen': Nebenbei(_schneeball, 'schritt_schnee', Regungsart.schnee, false),
    'bienenkasten': Nebenbei(_lauschen, 'regung_summen', Regungsart.bienen),
    'car': Nebenbei(_hupen, 'tisch_hupe', Regungsart.schall),
    'uebertragungswagen': Nebenbei(_hupen, 'tisch_hupe', Regungsart.schall),
    'party_laterne': Nebenbei(_anstossen, 'regung_glas', Regungsart.licht),
    'lampionmast': Nebenbei(_anstossen, 'regung_glas', Regungsart.licht),
    'wegweiser': Nebenbei(_drehen, 'hand_rad'),
    'waeschemast': Nebenbei(_anstossen, 'hand_tuch', Regungsart.falter),
    'neon_sign': Nebenbei(_klopfen, 'regung_glas', Regungsart.licht),
    'party_tor': Nebenbei(_klopfen, 'tuer_eisen', Regungsart.schall),
    'schubkarre': Nebenbei(_anstossen, 'hand_rad'),
    'rasenmaeher': Nebenbei(_anstossen, 'hand_rad', Regungsart.blaetter),
    'hafenpoller': Nebenbei(_klopfen, 'tisch_blech', Regungsart.schall),
    'haengematte': Nebenbei(_anstossen, 'regung_stoff', Regungsart.blaetter),
    'sonnenliege': Nebenbei(_aufschuetteln, 'hand_tuch'),
    // Bad und Küche
    'sink': Nebenbei(_aufdrehen, 'ding_hahn', Regungsart.tropfen, false),
    'bathtub': Nebenbei(_aufdrehen, 'ding_hahn', Regungsart.tropfen, false),
    'toilet': Nebenbei(_spuelen, 'tisch_wanne', Regungsart.spritzer),
    'topfregal': Nebenbei(_anstossen, 'hand_topfdeckel', Regungsart.schall),
    'party_herd': Nebenbei(_anstossen, 'hand_topfdeckel', Regungsart.funken),
    'punschkessel': Nebenbei(_naschen, 'hand_topfdeckel'),
    'vorratsregal': Nebenbei(_naschen, 'eigen_bonbon', Regungsart.kruemel),
    'tortenregal': Nebenbei(_naschen, 'ding_tasse', Regungsart.kruemel),
    'kuchentisch': Nebenbei(_naschen, 'ding_tasse', Regungsart.kruemel),
    'imbiss': Nebenbei(_naschen, 'eigen_bonbon', Regungsart.kruemel),
    'dinertheke': Nebenbei(_naschen, 'ding_tasse', Regungsart.kruemel),
    'party_tafel': Nebenbei(_naschen, 'ding_tasse', Regungsart.kruemel),
    'kartoffelkiste': Nebenbei(_stoebern, 'hand_kiste'),
    'getraenkekisten': Nebenbei(_anstossen, 'regung_glas', Regungsart.schall),
    // Musik und Technik
    'piano': klimpern,
    'klavier_rekorder': klimpern,
    'grammophon': Nebenbei(_drehen, spieluhr, Regungsart.noten, false),
    'jukebox': Nebenbei(_druecken, spieluhr, Regungsart.noten),
    'geraeuschtisch': Nebenbei(_ausprobieren, allerlei, Regungsart.schall),
    'tonband': Nebenbei(_drehen, 'spule', Regungsart.noten, false),
    'schneidetisch': Nebenbei(_drehen, 'spule', Regungsart.glitzer, false),
    'vending': Nebenbei(_druecken, 'muenze', Regungsart.licht),
    'faxtheke': Nebenbei(_druecken, 'knopf', Regungsart.papier),
    'telefonzelle': Nebenbei(_abheben, 'telefon', Regungsart.schall),
    'vermittlung': Nebenbei(_abheben, 'telefon', Regungsart.schall),
    'feldtelefon': Nebenbei(_abheben, 'telefon', Regungsart.schall),
    'funkgeraet': Nebenbei(_druecken, 'morse_lang', Regungsart.schall, false),
    'mikrofonpult': Nebenbei(_sprechen, 'eigen_raeusper', Regungsart.schall, false),
    'sicherungskasten': Nebenbei(_umlegen, 'schalter', Regungsart.funken),
    'hebelbank': Nebenbei(_umlegen, 'schalter', Regungsart.funken),
    'messgeraet': Nebenbei(_umlegen, 'schalter', Regungsart.licht),
    'generator': Nebenbei(_klopfen, 'tisch_blech', Regungsart.funken),
    'empfang': Nebenbei(_klingeln, 'tisch_glocke', Regungsart.schall, false),
    // Kleider, Papier, Regale
    'schminktisch': Nebenbei(_spiegeln, 'regung_seide', Regungsart.glitzer, false),
    'kleiderschrank_offen': Nebenbei(_stoebern, 'hand_tuch'),
    'kleiderstange': Nebenbei(_stoebern, 'hand_tuch'),
    'party_jackenstaender': Nebenbei(_stoebern, 'hand_tuch'),
    'waeschekorb': Nebenbei(_stoebern, 'hand_tuch'),
    'waescheregal': Nebenbei(_stoebern, 'hand_tuch'),
    'tuchkasten': Nebenbei(_stoebern, 'hand_tuch'),
    'theatervorhang': Nebenbei(_anstossen, 'vorhang'),
    'filmregal': Nebenbei(_stoebern, 'hand_band'),
    'kassettenregal': Nebenbei(_stoebern, 'hand_band'),
    'pinnwand': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'zeitungen': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'papers': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'pult': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'lesepult': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'zeichentisch': Nebenbei(_blaettern, 'blatt', Regungsart.papier),
    'sortierpult': Nebenbei(_blaettern, 'stempel', Regungsart.papier),
    'briefkaesten': Nebenbei(_klopfen, 'tisch_blech', Regungsart.schall),
    'briefkasten_gelb': Nebenbei(_klopfen, 'tisch_blech', Regungsart.schall),
    'schaukasten': Nebenbei(_klopfen, 'regung_glas', Regungsart.glitzer),
    'schluesselbrett': Nebenbei(_anstossen, 'eigen_schluessel', Regungsart.glitzer),
    'schachtisch': Nebenbei(_zug, 'figur', Regungsart.glitzer, false),
    'feldbett': Nebenbei(_aufschuetteln, 'hand_tuch'),
    'schlaflager': Nebenbei(_aufschuetteln, 'hand_tuch'),
    'samtkissen': Nebenbei(_aufschuetteln, 'hand_tuch'),
    'sitzkissen': Nebenbei(_aufschuetteln, 'hand_tuch'),
    // Was herumsteht
    'statue': Nebenbei(_abstauben, 'hand_tuch'),
    'steinwaechter': Nebenbei(_abstauben, 'hand_tuch'),
    'puppe': Nebenbei(_abstauben, 'hand_tuch', Regungsart.glitzer),
    'zwergenregal': Nebenbei(_abstauben, 'hand_tuch', Regungsart.glitzer),
    'party_kamin': Nebenbei(_abstauben, 'hand_tuch'),
    'party_ruestung': Nebenbei(_klopfen, 'hand_ruestung', Regungsart.schall),
    'barrel': Nebenbei(_klopfen, 'tisch_kuebel', Regungsart.schall),
    'blechtonne': Nebenbei(_klopfen, 'tisch_blech', Regungsart.schall),
    'eimer': Nebenbei(_anstossen, 'tisch_kuebel', Regungsart.schall),
    'muellcontainer': Nebenbei(_klopfen, 'tisch_blech', Regungsart.schall),
    'wasserkanister': Nebenbei(_anstossen, 'hand_platsch', Regungsart.tropfen),
    'saecke': Nebenbei(_klopfen, 'hand_koerner'),
    'kieskiste': Nebenbei(_stoebern, 'hand_koerner', Regungsart.kruemel),
    'sandsieb': Nebenbei(_schuetteln, 'hand_koerner'),
    'packstroh': Nebenbei(_stoebern, 'hand_spaene'),
    'schuttwagen': Nebenbei(_klopfen, 'felsklopf'),
    'kabeltrommel': Nebenbei(_drehen, 'hand_rad'),
    'rollenbahn': Nebenbei(_drehen, 'hand_rad'),
    'teppichrolle': Nebenbei(_klopfen, 'hand_tuch'),
    'stuhlstapel': Nebenbei(_anstossen, 'regung_stuhl'),
    'geraetestaender': Nebenbei(_anstossen, 'tisch_kette', Regungsart.schall),
    'werkzeugschrank': Nebenbei(_stoebern, 'tisch_kette', Regungsart.glitzer),
    'werkbank': Nebenbei(_klopfen, 'tisch_knoechel'),
    'klapptisch': Nebenbei(_klopfen, 'tisch_knoechel'),
    'schul_tisch': Nebenbei(_klopfen, 'tisch_knoechel'),
  };

  /// Spielt das Geräusch. [mal] zählt, wie oft man es an diesem Ding schon getan hat: Am Klavier wird daraus ein Lied.
  void klingt(int mal) {
    final k = Klang.instanz;
    switch (klang) {
      case klavier:
        final (ton, tiefer) = _lied[mal % _lied.length];
        k.taste(ton, laut: 0.9);
        if (tiefer != null) k.taste(tiefer, laut: 0.55);
      case spieluhr:
        for (final (i, ton) in const [72, 76, 79, 84, 79, 76, 72].indexed) {
          k.taste(ton, art: 'spieluhr', laut: 0.6, nach: Duration(milliseconds: 150 * i));
        }
      case allerlei:
        k.spiele(_kiste[mal % _kiste.length], laut: 0.9);
      default:
        k.spiele(klang, laut: 0.8);
    }
  }

  static const _kiste = ['tisch_kokos', 'tisch_hupe', 'tisch_blech', 'tisch_ballon', 'tisch_glocke', 'tisch_sellerie', 'tisch_wanne', 'tisch_lineal', 'tisch_kette'];

  /// „Für Elise“, Ton für Ton: Jeder Druck auf die Taste ist einer.
  static const _lied = <(int, int?)>[
    (76, null), (75, null), (76, null), (75, null), (76, null), (71, null), (74, null), (72, null), (69, 45), //
    (60, 52), (64, 57), (69, null), (71, 40), (64, 52), (68, 56), (71, null), (72, 45), (64, 52),
    (76, 57), (75, null), (76, null), (75, null), (76, null), (71, null), (74, null), (72, null), (69, 45),
    (60, 52), (64, 57), (69, null), (71, 40), (64, 52), (72, 56), (71, null), (69, 45),
  ];
}

/// Eine Szene, deren Dinge antworten. Wer sie benutzt, fragt nach dem, was die Szene selbst zu einem Ding weiß,
/// erst [nebenbei] und gibt dann [nebenbeiAktion] und [tueNebenbei] weiter.
mixin NebenbeiSzene on WeltSzene implements SzenenRegungen {
  final List<Regung> _regungen = [];
  final Map<(int, int), int> _oft = {};
  int _nr = 0;
  (double, double)? _vorDemSitzen;

  @override
  List<Regung> get regungen => _regungen;

  /// Sitzt dort schon jemand?
  bool besetzt(int x, int y);

  /// Die Karte, auf der der Detektiv gerade steht: Mit mehreren Ebenen ist es die gezeigte.
  ScenarioDef get hier => daten.szenario;

  Nebenbei? nebenbei(PropDef p) => Nebenbei.von(p, schnee: daten.szenario.theme.verschneit);

  /// Der Detektiv sitzt auf dem Möbel dieser Kachel.
  bool sitztAuf(int x, int y) => detektivX.floor() == x && detektivY.floor() == y && !raster.canStand(x + 0.5, y + 0.5, 0.1);

  ({String name, String aktion})? nebenbeiAktion(Nebenbei n, String name, int x, int y) => n != Nebenbei.hinsetzen
      ? (name: name, aktion: n.wort(oberflaeche))
      : sitztAuf(x, y)
          ? (name: name, aktion: oberflaeche.buero_aufstehen)
          : besetzt(x, y)
              ? null
              : (name: name, aktion: n.wort(oberflaeche));

  void tueNebenbei(Nebenbei n, int x, int y) {
    if (n == Nebenbei.hinsetzen) return _setze(x, y);
    final mal = _oft.update((x, y), (m) => m + 1, ifAbsent: () => 0);
    n.klingt(mal);
    _regungen.add((nr: ++_nr, art: n.regung, x: x, y: y, ruck: n.ruck, zugriff: n.zugriff, aufsehen: n.aufsehen(mal)));
    if (_regungen.length > 5) _regungen.removeAt(0);
  }

  /// Wer sitzt, steht auf: bevor ein geführter Weg beginnt, denn vom Möbel aus führt keiner los.
  void stehAuf() {
    final x = detektivX.floor(), y = detektivY.floor();
    if (sitztAuf(x, y)) _setze(x, y);
  }

  void _setze(int x, int y) {
    if (sitztAuf(x, y)) {
      final o = _daneben(x, y);
      if (o == null) return;
      Nebenbei.hinsetzen.klingt(0);
      stelleDetektiv(o.$1, o.$2, facing: detektivBlick);
    } else if (!besetzt(x, y)) {
      _vorDemSitzen = (detektivX, detektivY);
      Nebenbei.hinsetzen.klingt(0);
      stelleDetektiv(x + 0.5, y + 0.5, facing: detektivBlick);
    }
  }

  /// Man steht dort auf, wo man sich hingesetzt hat, sonst auf der nächsten freien Kachel im selben Raum.
  (double, double)? _daneben(int x, int y) {
    bool frei((double, double) o) => raster.canStand(o.$1, o.$2, Tuning.playerRadius);
    final vorher = _vorDemSitzen;
    if (vorher != null && (vorher.$1 - x - 0.5).abs() < 2 && (vorher.$2 - y - 0.5).abs() < 2 && frei(vorher)) return vorher;
    final raum = hier.map.roomAt(x, y)?.id;
    for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)]) {
      if (hier.map.roomAt(x + dx, y + dy)?.id == raum && frei((x + dx + 0.5, y + dy + 0.5))) return (x + dx + 0.5, y + dy + 0.5);
    }
    final p = raster.nearestWalkable(x, y);
    return p == null ? null : (p.x + 0.5, p.y + 0.5);
  }
}

typedef _Griff = ({String name, PropDef moebel, bool oeffnet, Nebenbei? nebenbei});

/// Möbel auf Karten, die zu ihnen nichts erzählen (der Abend am Tisch): Schränke, Kisten und der Herd gehen auf und
/// wieder zu, alles andere antwortet wie in [NebenbeiSzene]. Woran in dieser Akte jemand sucht oder was jemandem
/// gehört, bleibt zu: Das ist Sache des Falls, und niemand soll hier nach Spuren suchen.
mixin MoebelgriffeSzene on NebenbeiSzene {
  /// Was offen steht, je Karte ([hier]).
  final Map<String, Set<(int, int)>> _offen = {};
  Set<(int, int)> get _auf => _offen[hier.id] ??= {};

  /// Der Plan zu [hier], in dem die Möbel ihre Namen haben.
  RaumGraph get plan => daten.kanon.graph;

  /// Darf der Detektiv gerade etwas anfassen?
  bool get haendeFrei;

  static const _haushalt = {'fridge', 'stove', 'counter', 'cabinet', 'crate', 'clock', 'wardrobe', 'party_anrichte', 'party_teekocher', 'party_kaffee', 'party_theke', 'party_buffet'};
  static const _persoenlich = {'tresor', 'gemaelde', 'sekretaer', 'aktenschrank', 'vitrine', 'schrankkoffer'};

  final Map<String, Map<(int, int), _Griff>> _griffeJe = {};
  Map<(int, int), _Griff> get _griffe => _griffeJe[hier.id] ??= _alleGriffe();

  Map<(int, int), _Griff> _alleGriffe() {
    final namen = {for (final e in plan.einrichtung.values) (e.x, e.y): e.name};
    final orte = hier.hotspotById.values;
    return {
      for (final p in hier.map.props)
        if (namen[(p.x, p.y)] case final name?)
          if ((nebenbei(p), DingOeffnung.kann(p) && _haushalt.contains(p.type) && !_persoenlich.contains(p.gestalt) && !orte.any((o) => (o.x - p.x).abs() + (o.y - p.y).abs() <= 1)) case (final n, final oeffnet) when n != null || oeffnet || p.type == 'bookshelf')
            (p.x, p.y): (name: name, moebel: p, oeffnet: oeffnet, nebenbei: n ?? (p.type == 'bookshelf' ? Nebenbei.blaettern : null)),
    };
  }

  /// Unter dem Deckel des Klaviers sind erst die Tasten.
  bool _istZu((int, int) ort, Nebenbei? n) => n == null || n == Nebenbei.klimpern && !_auf.contains(ort) && DingOeffnung.kann(_griffe[ort]!.moebel);

  @override
  Map<(int, int), DingStand> get dinge => {...super.dinge, for (final d in _auf) d: DingStand.offen};

  @override
  ({String name, String aktion})? dingAktion(int x, int y) {
    final g = haendeFrei ? _griffe[(x, y)] : null;
    if (g == null) return null;
    if (!_istZu((x, y), g.nebenbei)) return nebenbeiAktion(g.nebenbei!, g.name, x, y);
    return (name: g.name, aktion: _auf.contains((x, y)) ? oberflaeche.ermittlung_ding_schliessen : oberflaeche.ermittlung_ding_oeffnen);
  }

  @override
  void benutzeDing(int x, int y) {
    final g = haendeFrei ? _griffe[(x, y)] : null;
    if (g == null) return;
    if (!_istZu((x, y), g.nebenbei)) return tueNebenbei(g.nebenbei!, x, y);
    if (!_auf.remove((x, y))) _auf.add((x, y));
  }
}
