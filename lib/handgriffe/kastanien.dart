import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kastanien.dart';
import 'handgriff.dart';
import 'kastanien_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Figuren aus Kastanien hochheben, anstupsen, anleuchten und losschicken, bis man weiß, von wem die Sätze reden ([KastanienSpiel]).
class Kastanien extends StatefulWidget {
  const Kastanien({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kastanien> createState() => _KastanienState();
}

class _KastanienState extends HandgriffZustand<Kastanien> {
  late final _spiel = KastanienSpiel(widget.szene);

  /// Für Tests.
  KastanienSpiel get spiel => _spiel;
  Kastanienplan get plan => _plan!;

  Kastanienplan? _plan;
  Kastanienmaler? _maler;
  Size? _groesse;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Woran man gerade zieht.
  Kastanienprobe? _hand;
  int? _fach, _haufen;
  bool _zettel = false;
  double _gehoben = 0, _hut = 0, _schritte = 0;
  Offset _griff = Offset.zero;

  /// Die Laterne schwingt dorthin, wo sie hinsoll.
  Offset? _laterne;

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    final p = _plan = Kastanienplan(frei, flaeche, _spiel), l = L.of(context);
    _maler = Kastanienmaler(
      p,
      _spiel,
      dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide),
      links: widget.szene.text('links', l.handgriff_kastanien_links),
      rechts: widget.szene.text('rechts', l.handgriff_kastanien_rechts),
    );
    _laterne = p.laterne;
    if (!_begonnen) _zeiger = _spiel.sortiert ? p.welt(p.mitte, -8) : p.faecher.first.center;
  }

  String _wie(Kastanienprobe p) {
    final l = L.of(context);
    return switch (p) {
      Kastanienprobe.kopf => l.handgriff_kastanien_wiekopf,
      Kastanienprobe.kippen => l.handgriff_kastanien_wiekippen,
      Kastanienprobe.licht => l.handgriff_kastanien_wielicht,
      Kastanienprobe.rufen => l.handgriff_kastanien_wierufen,
      Kastanienprobe.streichen => l.handgriff_kastanien_wiestreichen,
      Kastanienprobe.bahn => l.handgriff_kastanien_wiebahn,
      Kastanienprobe.hut => l.handgriff_kastanien_wiehut,
    };
  }

  /// Wo man für [q] anfassen muss, auf der Bühne.
  Offset _ort(Kastanienprobe q) {
    final p = _plan!, a = _spiel.da?.art ?? Kastanienart.mann;
    final (_, hoehe, kopf, _) = Kastanienmaler.masse(a);
    return switch (q) {
      Kastanienprobe.kopf => kopf + Offset(p.mitte, 0),
      Kastanienprobe.kippen => Offset(p.mitte - (a == Kastanienart.mann || a == Kastanienart.zwerg || a == Kastanienart.kuerbis ? 0 : 3), -hoehe * 0.42),
      Kastanienprobe.licht => p.laterne,
      Kastanienprobe.rufen => Offset(p.tuer - 3, -9),
      Kastanienprobe.streichen => Offset(p.eimer - 3.6, -2.5),
      Kastanienprobe.bahn => Offset(p.schild, -15.6),
      Kastanienprobe.hut => kopf + Offset(p.mitte, -3.4),
    };
  }

  /// Was liegt an der Stelle [o] der Bühne?
  Kastanienprobe? _trifft(Offset o) {
    final p = _plan!, s = _spiel, extra = 14 / einheit / p.k;
    bool darf(Kastanienprobe q) => s.proben.contains(q);
    if (darf(Kastanienprobe.licht) && (o - (_laterne ?? p.laterne)).distance < 3.4 + extra) return Kastanienprobe.licht;
    if (darf(Kastanienprobe.rufen) && Rect.fromLTRB(p.tuer - 7.4, -20, p.tuer + 5, 3).contains(o)) return Kastanienprobe.rufen;
    if (darf(Kastanienprobe.bahn) && Rect.fromLTRB(p.schild - 3.6, -19.6, p.schild + 3.6, 1).contains(o)) return Kastanienprobe.bahn;
    if (darf(Kastanienprobe.streichen) && Rect.fromLTRB(p.eimer - 5.6, -7, p.eimer + 7, 2).contains(o)) return Kastanienprobe.streichen;
    if (s.da == null) return null;
    final (breite, hoehe, kopf, _) = Kastanienmaler.masse(s.da!.art);
    final q = o - Offset(p.mitte, 0);
    if (darf(Kastanienprobe.hut) && (q - kopf - const Offset(0, -3.4)).distance < 2.4) return Kastanienprobe.hut;
    if (darf(Kastanienprobe.kopf) && (q - kopf).distance < 3 + extra * 0.4) return Kastanienprobe.kopf;
    if (darf(Kastanienprobe.kippen) && Rect.fromLTRB(-breite / 2 - extra * 0.5, -hoehe - 1, breite / 2 + extra * 0.5, 2.5).contains(q)) return Kastanienprobe.kippen;
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final plan = _plan!, s = _spiel;
    _hand = null;
    _fach = null;
    _haufen = null;
    _zettel = false;
    _gehoben = 0;
    _hut = 0;
    if (s.geschafft) return;
    if (s.rueckenlage) {
      if (plan.buehne.contains(p)) _hoere(s.dreheUm());
      return;
    }
    if (s.laeuft) return;
    if (plan.buehne.contains(p)) {
      final o = plan.lokal(p), q = _trifft(o);
      if (q == null) {
        if (s.da == null) melde(L.of(context).handgriff_kastanien_los);
        return;
      }
      _hand = q;
      _griff = o;
      if (q == Kastanienprobe.kippen) Haptics.selection();
      return;
    }
    final i = plan.faecher.indexWhere((f) => f.contains(p));
    if (i >= 0) {
      _fach = i;
      return;
    }
    if (s.sortiert) {
      final h = plan.haufen.indexWhere((f) => f.contains(p));
      if (h >= 0) _haufen = h;
      if (plan.zettel.first.contains(p)) _zettel = true;
      return;
    }
    final n = plan.zettel.indexWhere((z) => z.contains(p));
    if (n >= 0) melde(_wie(s.saetze[n].probe));
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    final plan = _plan!, o = plan.lokal(p);
    switch (_hand) {
      case Kastanienprobe.kippen:
        _gehoben = (_griff.dy - o.dy).clamp(0, 12);
      case Kastanienprobe.hut:
        _hut = ((_griff - o).distance / 6).clamp(0, 1);
      case Kastanienprobe.licht:
        _laterne = Offset(o.dx.clamp(3, plan.breit - 3), o.dy.clamp(-27, -5));
        final a = _spiel.da?.art;
        if (a != null && gezogen && (_laterne! - Kastanienmaler.masse(a).$4 - Offset(plan.mitte, 0)).distance < 9) {
          _hand = null;
          _versuche(Kastanienprobe.licht);
        }
      case _:
        break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, h = _hand, l = L.of(context);
    _hand = null;
    if (h != null) {
      if (s.da == null) {
        melde(l.handgriff_kastanien_los);
      } else if (h == Kastanienprobe.kippen && _gehoben < 3) {
        melde(_wie(h));
      } else if (h == Kastanienprobe.hut && _hut < 0.3 && !kurz) {
        melde(_wie(h));
      } else if (h != Kastanienprobe.licht || kurz) {
        _versuche(h);
      }
    } else if (_fach case final i?) {
      final hin = plan.buehne.contains(p) || plan.faecher[i].contains(p);
      if (hin && s.figuren[i] != s.da) _hoere(s.stelle(i));
    } else if (_haufen case final i?) {
      _lege(i);
    } else if (_zettel) {
      final i = plan.haufen.indexWhere((f) => f.inflate(2).contains(p));
      if (i >= 0) {
        _lege(i);
      } else if (s.jetzt case final j?) {
        melde(s.darfSortieren ? l.handgriff_kastanien_passt : _wie(j.probe));
      }
    }
    _gehoben = 0;
    _hut = 0;
    _fach = null;
    _haufen = null;
    _zettel = false;
    setState(() {});
  }

  @override
  void verwerfe() {
    _hand = null;
    _fach = null;
    _haufen = null;
    _zettel = false;
    _gehoben = 0;
    _hut = 0;
  }

  void _lege(int i) {
    final s = _spiel;
    if (s.jetzt == null || s.laeuft) return;
    if (!s.darfSortieren) {
      melde(_wie(s.jetzt!.probe));
      return;
    }
    _hoere(s.sortiere(i == 0));
  }

  void _versuche(Kastanienprobe p) {
    final s = _spiel;
    if (s.da == null) {
      melde(L.of(context).handgriff_kastanien_los);
      return;
    }
    _hoere(s.versuche(p));
  }

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  /// Was [f] bei [p] tut, in Worten: eigene Sätze zuerst, sonst die üblichen.
  String _sagt(Kastanienfigur f, Kastanienprobe p) {
    final l = L.of(context), eigen = f.sagt[p] ?? '', satz = _spiel.saetze.where((s) => s.probe == p).firstOrNull?.danach ?? '';
    if (eigen.isNotEmpty) return eigen;
    if (_spiel.sortiert && satz.isNotEmpty) return satz;
    return switch ((p, f.art.tut(p))) {
      (Kastanienprobe.kopf, 'ein') => l.handgriff_kastanien_kopfein,
      (Kastanienprobe.kopf, _) => l.handgriff_kastanien_kopfbleibt,
      (Kastanienprobe.kippen, 'selbst') => l.handgriff_kastanien_kippenselbst,
      (Kastanienprobe.kippen, 'hilfe') => l.handgriff_kastanien_kippenhilfe,
      (Kastanienprobe.kippen, _) => l.handgriff_kastanien_kippenliegt,
      (Kastanienprobe.licht, 'oben') => l.handgriff_kastanien_lichtoben,
      (Kastanienprobe.licht, 'unten') => l.handgriff_kastanien_lichtunten,
      (Kastanienprobe.licht, _) => l.handgriff_kastanien_lichtnie,
      (Kastanienprobe.rufen, 'blitz') => l.handgriff_kastanien_rufenblitz,
      (Kastanienprobe.rufen, 'flink') => l.handgriff_kastanien_rufenflink,
      (Kastanienprobe.rufen, 'halbe') => l.handgriff_kastanien_rufenhalbe,
      (Kastanienprobe.rufen, 'nacht') => l.handgriff_kastanien_rufennacht,
      (Kastanienprobe.rufen, _) => l.handgriff_kastanien_rufennie,
      _ => '',
    };
  }

  void _hoere(Kastaniending? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel, k = Klang.instanz;
    switch (was) {
      case Kastaniending.stellt:
        Haptics.selection();
        _klinge('hand_kastanie', 0.7, 1, 260);
        if (s.figuren.every((f) => f.versucht.isEmpty)) melde(_wie(s.saetze.first.probe));
      case Kastaniending.los:
        Haptics.selection();
        _schritte = 0.5;
        switch (s.probe!) {
          case Kastanienprobe.kopf:
            _klinge(s.da!.art.kopf == 'ein' ? 'hand_streichholzbein' : 'hand_kastanie', 0.8, 1.1, 60);
          case Kastanienprobe.kippen:
            _klinge('hand_tuch', 0.3, 1.5);
          case Kastanienprobe.licht:
            _klinge('regung_glas', 0.35, 0.9);
          case Kastanienprobe.rufen:
            _klinge('glocke', 0.5, 1.25);
          case Kastanienprobe.streichen:
            for (var i = 0; i < 6; i++) {
              _klinge('hand_pinsel', 0.6, 1, 700 + i * 330);
            }
          case Kastanienprobe.bahn:
            _klinge('glocke', 0.4, 1.6, 900);
            _klinge('glocke', 0.4, 1.6, 1120);
          case Kastanienprobe.hut:
            _klinge('regung_stoff', 0.4, 1.2);
        }
      case Kastaniending.landet:
        Haptics.light();
        _klinge('hand_kastanie', 0.8, 0.9);
        return;
      case Kastaniending.liegt:
        melde(l.handgriff_kastanien_umdrehen);
      case Kastaniending.ruecken:
        Haptics.selection();
        _schritte = 0.7;
        _klinge('hand_tuch', 0.35, 1.3);
      case Kastaniending.gesehen:
        Haptics.light();
        final f = s.da!, p = s.probe!, text = _sagt(f, p);
        if (text.isNotEmpty) melde(text);
        if (!s.sortiert) {
          final gut = s.saetze.where((x) => x.probe == p).every(f.passt);
          k.taste(gut ? 76 : 60, art: 'klavier', laut: 0.3);
        }
      case Kastaniending.sortiert || Kastaniending.alle:
        Haptics.light();
        _klinge('hand_blatt', 0.5, 1.2);
        if (was == Kastaniending.alle) {
          ruheTasten();
          _klinge('erfolg', 0.35, 1, 500);
          melde(widget.szene.text('ganz', l.handgriff_kastanien_ganz));
        }
      case Kastaniending.falsch:
        Haptics.light();
        _klinge('hand_blatt', 0.4, 0.8);
        zeigeEffekt(_zeiger);
        melde(l.handgriff_kastanien_falsch);
      case Kastaniending.gefunden:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.4);
        zeigeEffekt(_plan!.welt(_plan!.mitte, -8), funkeln: true);
        melde(widget.szene.text('ganz', l.handgriff_kastanien_ganz));
      case Kastaniending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, l = L.of(context), was = s.tipp();
    if (was != null) {
      _hoere(was);
    } else if (s.hilfe == 1) {
      melde(
        s.rueckenlage
            ? l.handgriff_kastanien_umdrehen
            : s.sortiert
            ? (s.darfSortieren ? l.handgriff_kastanien_passt : _wie(s.jetzt!.probe))
            : s.da == s.gesuchte
            ? _wie(s.saetze.firstWhere((x) => s.stand(s.da!, x) == null, orElse: () => s.saetze.first).probe)
            : l.handgriff_kastanien_tippfigur,
      );
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    // Trippeln, solange jemand unterwegs ist.
    if (s.laeuft) {
      final q = _maler!.haltung(zeit.value), vorher = _schritte;
      if (q.geht > 0.5) {
        _schritte += dt * switch (s.da!.art.rufen) {
          'blitz' => 11,
          'flink' => 5,
          _ => 2.4,
        };
        if (_schritte.floor() > vorher.floor()) _klinge('hand_streichholzbein', 0.6, 1 + 0.12 * (_schritte.floor() % 2));
      }
    }
    // Die Laterne geht dorthin, wo sie gebraucht wird, und wieder zurück.
    if (_hand != Kastanienprobe.licht) {
      final a = s.da?.art, ziel = s.probe == Kastanienprobe.licht && a != null && s.seit < 2.8 ? Kastanienmaler.masse(a).$4 + Offset(p.mitte + 1, -7.4) : p.laterne;
      _laterne = Offset.lerp(_laterne ?? ziel, ziel, 1 - math.exp(-dt * 7));
    }
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', s.sortiert ? _wie(s.jetzt!.probe) : l.handgriff_kastanien_los)
        : s.sortiert
        ? (s.laeuft ? '' : (s.darfSortieren ? l.handgriff_kastanien_passt : _wie(s.jetzt!.probe)))
        : s.da == null
        ? l.handgriff_kastanien_los
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kastanien_auftrag),
      stand: s.geschafft || !s.sortiert ? null : '${s.erledigt} / ${s.saetze.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Kastanienplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kastanien-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kastanien-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KastanienState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m.bank(c, t, z._laterne ?? p.laterne, gehoben: z._gehoben, hutHand: z._hut);
    if (s.sortiert) {
      m.haufen(c, t);
      final r = p.zettel.first;
      // Der erledigte Zettel fliegt auf seinen Haufen, der nächste kommt nach.
      if (s.jetzt case final j?) {
        final neu = Curves.easeOut.transform((s.seitSatz / 0.45).clamp(0, 1));
        final zieht = z._zettel && z.gedrueckt && z.gezogen ? z._zeiger - r.center : Offset.zero;
        m.zettel(c, r.shift(Offset((1 - neu) * -p.g.width, 0) + zieht), j.text, dreh: -0.008, an: !z._begonnen, zeit: t);
      }
      if (s.abgelegt case final a? when s.seitSatz < 0.4) {
        final q = Curves.easeIn.transform(s.seitSatz / 0.4), hin = p.haufen[s.abgelegtLinks ? 0 : 1].topCenter + Offset(0, 5 * p.m);
        c
          ..save()
          ..translate((hin.dx - r.center.dx) * q, (hin.dy - r.center.dy) * q)
          ..translate(r.center.dx, r.center.dy)
          ..scale(1 - 0.72 * q)
          ..translate(-r.center.dx, -r.center.dy);
        m.zettel(c, r, a.text);
        c.restore();
      }
    } else {
      m.regal(c, t);
      for (final x in s.saetze) {
        m.zettel(c, p.zettel[x.nr], x.text, stand: s.da == null ? null : s.stand(s.da!, x), dreh: 0.012 * math.sin(x.nr * 2.7 + 1), zeit: t);
      }
      if (z._fach case final i? when z.gezogen && z.gedrueckt) {
        final b = m.kleine[i], q = p.faecher[i].size;
        c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: z._zeiger, width: q.width * 1.5, height: q.height * 1.5), Paint()..filterQuality = FilterQuality.medium);
      }
    }
    if (!s.geschafft) {
      Offset ort(Kastanienprobe q) => p.welt(z._ort(q).dx, z._ort(q).dy);
      if (!z._begonnen) maleTippRing(c, s.sortiert ? ort(s.jetzt!.probe) : p.faecher.first.center, t, r: 6 * p.m);
      if (s.rueckenlage && s.seitHilfe >= 9) maleTippRing(c, p.welt(p.mitte, -5), t, r: 7 * p.m);
      if (s.hilfe == 1 && !s.laeuft) {
        if (s.sortiert) {
          s.darfSortieren ? maleTippRing(c, p.haufen[s.da!.passt(s.jetzt!) ? 0 : 1].center, t, r: 7 * p.m) : maleTippRing(c, ort(s.jetzt!.probe), t, r: 6 * p.m);
        } else if (s.da == s.gesuchte) {
          final x = s.saetze.where((x) => s.stand(s.da!, x) == null).firstOrNull;
          if (x != null) maleTippRing(c, ort(x.probe), t, r: 6 * p.m);
        } else if (s.gesuchte case final f?) {
          maleTippRing(c, p.faecher[f.nr].center, t, r: 6 * p.m);
        }
      }
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
