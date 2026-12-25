import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier, Offset;

import 'handgriff.dart';

/// Wie jemand zur Tür geht.
enum Gangart {
  gerade,

  /// Flink, aber mit etwas Großem, das in der Tür hängen bleibt.
  klemmt,

  /// Fast da, dreht um, und geht dann doch.
  zoegert,

  /// Leise, mit Pausen, und die Tür geht nur einen Spalt auf.
  schleicht,

  /// Tastet an der Wand entlang und geht wieder. Die Tür bleibt zu.
  sucht;

  static Gangart aus(String s) => values.asNameMap()[s] ?? gerade;
}

/// Jemand, der im Dunkeln vorbeikommt: wer es ist, wen er spielt und was auf dem Bild steht.
class Vorbeigang {
  Vorbeigang(Map<String, Object?> d)
    : wer = d.text('wer'),
      name = d.text('name'),
      traegt = d.text('traegt'),
      schuhe = d.text('gang', 'leder'),
      ruf = d.text('ruf'),
      text = d.text('text'),
      art = Gangart.aus(d.text('art')),
      zurueck = d.ja('zurueck'),
      uhr = [for (final u in (d['uhr'] as List?) ?? const []) (u as num).round()];

  final String wer, name, traegt, schuhe, ruf, text;
  final Gangart art;

  /// Kommt aus der Tür heraus, statt hineinzugehen.
  final bool zurueck;

  /// Stunde und Minute.
  final List<int> uhr;

  /// Nur wer durch die Tür geht, soll auf ein Bild.
  bool get zaehlt => art != Gangart.sucht;
}

/// Wo jemand in einem Augenblick ist: [weg] von null (ganz hinten im Raum) bis eins (vor der Tür), [durch] die Tür von null bis eins,
/// [tuer] offen von null bis eins, [blick] nach rechts oder links.
typedef Vorbeistand = ({double weg, double durch, double tuer, double blick, double tempo, bool gut, bool da});

/// Eine Stelle im Ablauf: so viele Sekunden nach der vorigen steht er da.
class _Punkt {
  const _Punkt(this.dauer, this.weg, {this.durch = 0, this.tuer = 0, this.gut = false});
  final double dauer, weg, durch, tuer;

  /// Auf dem Weg hierher gilt ein Bild.
  final bool gut;
}

/// Was auf einem Bild zu sehen ist.
enum Blitzbild { laedt, gut, frueh, stoerer, daneben, suppe, leer }

/// Ein Bild: von wem, in welchem Augenblick und wohin gehalten.
typedef Blitzfoto = ({int gang, double zeit, Offset ort});

/// Im Dunkeln fotografieren. Einer nach dem anderen geht durch dieselbe Tür, und zu sehen ist nur, was der Blitz zeigt. Nach jedem
/// Bild muss er erst wieder laden. Wer fehlt, geht in der nächsten Runde noch einmal, etwas langsamer.
class BlitzSpiel extends ChangeNotifier {
  BlitzSpiel(this.szene) {
    gaenge = [for (final d in szene.liste('gaenge')) Vorbeigang(d)];
    reihe = [for (var i = 0; i < gaenge.length; i++) i];
  }

  final Map<String, Object?> szene;
  late final List<Vorbeigang> gaenge;

  /// Wer in dieser Runde noch vorbeikommt, in der Reihenfolge des Abends.
  late List<int> reihe;

  /// Die gelungenen Bilder nach der Nummer des Gangs.
  final fotos = <int, Blitzfoto>{};
  int get gesucht => gaenge.where((g) => g.zaehlt).length;

  bool dunkel = false, geschafft = false;
  int runde = 0, fehler = 0, tipps = 0, blitze = 0;
  int _stelle = 0;

  /// Sekunden im laufenden Gang, seit dem letzten Blitz und seit alles fertig ist.
  double zeit = 0, seitBlitz = 99, vorbei = 0;

  /// So lange steht jemand geblendet da und reibt sich die Augen.
  double geblendet = 0;

  /// Wie voll der Blitz ist, null bis eins.
  double lade = 1;

  /// Die nächste Tür nimmt Azad selbst.
  bool selbst = false;

  /// Nach einem guten Bild bleibt Zeit zu lesen, was darauf ist.
  static const lesezeit = 1.9;

  static const ladezeit = 2.1, pause = 2.6, schluss = 4.6, gruppenblitz = 2.0;
  bool get fertig => geschafft && vorbei >= schluss;

  /// Zwischen zwei Runden stöhnen alle und gehen zurück an ihren Platz.
  double _zwischen = 0;
  bool get zwischen => _zwischen > 0;

  int? get jetzt => dunkel && !geschafft && !zwischen && _stelle < reihe.length ? reihe[_stelle] : null;

  /// Mit jeder Runde gehen sie langsamer.
  double get tempo => math.max(0.62, 1 - 0.13 * runde);

  static final _ablauf = <(Gangart, bool), List<_Punkt>>{};

  static List<_Punkt> _punkte(Vorbeigang g) => _ablauf[(g.art, g.zurueck)] ??= () {
    final hin = switch (g.art) {
      Gangart.gerade => const [
        _Punkt(1.1, 0),
        _Punkt(2.6, 1),
        _Punkt(0.35, 1, tuer: 1),
        _Punkt(1.15, 1, tuer: 1, gut: true),
        _Punkt(0.5, 1, tuer: 1, durch: 0.6, gut: true),
        _Punkt(0.3, 1, tuer: 1, durch: 1),
        _Punkt(0.4, 1, durch: 1),
      ],
      Gangart.klemmt => const [
        _Punkt(0.8, 0),
        _Punkt(1.9, 1),
        _Punkt(0.2, 1, tuer: 1),
        _Punkt(0.35, 1, tuer: 1, durch: 0.4, gut: true),
        _Punkt(0.25, 1, tuer: 0.5, durch: 0.4, gut: true),
        _Punkt(1.2, 1, tuer: 0.55, durch: 0.42, gut: true),
        _Punkt(0.25, 1, tuer: 1, durch: 0.6, gut: true),
        _Punkt(0.25, 1, tuer: 1, durch: 1),
        _Punkt(0.25, 1, durch: 1),
      ],
      Gangart.zoegert => const [
        _Punkt(0.9, 0),
        _Punkt(2.2, 0.92),
        _Punkt(0.7, 0.92),
        _Punkt(1.2, 0.42),
        _Punkt(0.8, 0.42),
        _Punkt(1.5, 1),
        _Punkt(0.35, 1, tuer: 1),
        _Punkt(1.0, 1, tuer: 1, gut: true),
        _Punkt(0.45, 1, tuer: 1, durch: 0.6, gut: true),
        _Punkt(0.3, 1, tuer: 1, durch: 1),
        _Punkt(0.35, 1, durch: 1),
      ],
      Gangart.schleicht => const [
        _Punkt(1.0, 0),
        _Punkt(1.7, 0.38),
        _Punkt(0.9, 0.38),
        _Punkt(1.6, 0.8),
        _Punkt(0.8, 0.8),
        _Punkt(0.8, 1),
        _Punkt(0.7, 1, tuer: 0.6),
        _Punkt(0.8, 1, tuer: 0.62, gut: true),
        _Punkt(0.6, 1, tuer: 0.62, durch: 0.6, gut: true),
        _Punkt(0.3, 1, tuer: 0.6, durch: 1),
        _Punkt(0.6, 1, durch: 1),
      ],
      Gangart.sucht => const [_Punkt(0.8, 0), _Punkt(1.4, 0.55), _Punkt(0.8, 0.55), _Punkt(1.0, 0.96), _Punkt(1.5, 0.96), _Punkt(2.1, 0)],
    };
    if (!g.zurueck) return hin;
    // Heraus: Tür auf, kurz auf der Schwelle stehen, Tür leise zu und ab.
    return const [
      _Punkt(0.9, 1, durch: 1),
      _Punkt(0.35, 1, durch: 1, tuer: 1),
      _Punkt(0.45, 1, durch: 0.5, tuer: 1),
      _Punkt(0.35, 1, tuer: 1, gut: true),
      _Punkt(1.2, 1, tuer: 1, gut: true),
      _Punkt(0.4, 1),
      _Punkt(2.4, 0),
    ];
  }();

  double dauer(int gang) => _punkte(gaenge[gang]).fold(0, (s, p) => s + p.dauer);

  /// Wo der [gang] nach [t] Sekunden ist.
  Vorbeistand stand(int gang, double t) {
    final g = gaenge[gang], punkte = _punkte(g);
    var seit = t.clamp(0.0, dauer(gang) - 1e-6), vor = punkte.first;
    for (final p in punkte) {
      if (seit >= p.dauer) {
        seit -= p.dauer;
        vor = p;
        continue;
      }
      final k = seit / p.dauer, d = p.weg - vor.weg;
      double z(double a, double b) => a + (b - a) * k;
      final weg = z(vor.weg, p.weg), durch = z(vor.durch, p.durch);
      return (
        weg: weg,
        durch: durch,
        tuer: z(vor.tuer, p.tuer),
        blick: d < 0 ? -1.0 : 1.0,
        tempo: d != 0 || p.durch != vor.durch ? (d.abs() / p.dauer / 0.4).clamp(0.45, 1.0) : 0.0,
        gut: p.gut,
        da: weg > 0.001 && durch < 0.98,
      );
    }
    return (weg: g.zurueck ? 0.0 : 1.0, durch: g.zurueck ? 0.0 : 1.0, tuer: 0.0, blick: 1.0, tempo: 0.0, gut: false, da: false);
  }

  /// Wann die Tür für den [gang] ganz offen steht.
  double offen(int gang) {
    var s = 0.0;
    for (final p in _punkte(gaenge[gang])) {
      if (p.gut) return s;
      s += p.dauer;
    }
    return s;
  }

  void los() {
    dunkel = true;
    notifyListeners();
  }

  /// Der Auslöser. [trifft]: Der Lichtkreis reicht bis zu dem, der gerade vorbeikommt.
  Blitzbild loeseAus({required Offset ort, required bool trifft, bool suppe = false}) {
    if (lade < 1) return Blitzbild.laedt;
    blitze++;
    lade = 0;
    seitBlitz = 0;
    final i = jetzt, s = i == null ? null : stand(i, zeit);
    final bild = switch (s) {
      final s? when s.da && trifft && gaenge[i!].zaehlt && s.gut => Blitzbild.gut,
      final s? when s.da && trifft => gaenge[i!].zaehlt ? Blitzbild.frueh : Blitzbild.stoerer,
      _ when suppe => Blitzbild.suppe,
      final s? when s.da => Blitzbild.daneben,
      _ => Blitzbild.leer,
    };
    if (bild == Blitzbild.gut) {
      fotos[i!] = (gang: i, zeit: zeit, ort: ort);
      geblendet = 0.5;
      selbst = false;
    } else {
      fehler++;
      // Wer zu früh geblendet wird, bleibt stehen, bis er wieder etwas sieht. So lange lädt der Blitz.
      if (bild == Blitzbild.frueh || bild == Blitzbild.stoerer) geblendet = 1.7;
    }
    notifyListeners();
    return bild;
  }

  /// Der erste Tipp sagt, worauf es ankommt. Ab dem zweiten drückt bei der nächsten Tür jemand anders ab.
  bool tipp() {
    tipps++;
    if (tipps > 1) selbst = true;
    notifyListeners();
    return selbst;
  }

  /// Wahr, wenn [selbst] gerade abgedrückt werden soll.
  bool get jetztSelbst => selbst && lade >= 1 && jetzt != null && gaenge[jetzt!].zaehlt && !fotos.containsKey(jetzt) && stand(jetzt!, zeit).gut;

  /// Wie nah die Tür am Aufgehen ist: für den Ring, der nach dem ersten Tipp enger wird. Null, wenn nichts kommt.
  double? get naht {
    final i = jetzt;
    if (tipps == 0 || i == null || !gaenge[i].zaehlt || fotos.containsKey(i)) return null;
    final d = offen(i) - zeit;
    return d > 0 && d < 1.2 ? d / 1.2 : null;
  }

  /// Wahr, wenn eine neue Runde anfängt oder jemand Neues kommt.
  void schritt(double dt) {
    seitBlitz += dt;
    if (geschafft) {
      if (!fertig) vorbei += dt;
      return notifyListeners();
    }
    if (!dunkel) return;
    lade = math.min(1, lade + dt / ladezeit);
    if (_zwischen > 0) {
      _zwischen -= dt;
    } else if (geblendet > 0) {
      geblendet -= dt;
    } else {
      final i = reihe[_stelle];
      zeit += dt * tempo;
      if (zeit >= dauer(i) + (fotos.containsKey(i) ? lesezeit : 0.5)) {
        zeit = 0;
        _stelle++;
        if (_stelle >= reihe.length) {
          _stelle = 0;
          if (fotos.length == gesucht) {
            geschafft = true;
          } else {
            runde++;
            _zwischen = pause;
            reihe = [for (var k = 0; k < gaenge.length; k++) if (gaenge[k].zaehlt && !fotos.containsKey(k)) k];
          }
        }
      }
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps * 2 + math.max(0, fehler - 1) + runde;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
