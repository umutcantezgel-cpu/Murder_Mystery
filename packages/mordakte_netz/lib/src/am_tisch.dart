import 'dart:typed_data';

import 'gruppe.dart';

/// Eine Gruppe, die vor einem einzigen Gerät sitzt: kein Netz, kein Code, niemand klopft an.
class GruppeAmTisch implements Gruppe {
  GruppeAmTisch({required this.ich, this.maxLeute = 8});

  @override
  final String ich;
  @override
  int maxLeute;
  @override
  Map<String, Object?> Function()? pulsInhalt;

  @override
  String get code => '';
  @override
  bool get gastgeber => true;
  @override
  String get gastgeberId => ich;
  @override
  Uint8List? get schluessel => null;
  @override
  Stream<GruppenPost> get post => const Stream.empty();
  @override
  Stream<GruppenPost> get pulse => const Stream.empty();
  @override
  Stream<GruppenPlatz> get platz => const Stream.empty();
  @override
  GruppenPlatz get platzJetzt => GruppenPlatz.drin;
  @override
  Stream<bool> get verbunden => const Stream.empty();
  @override
  Stream<List<GruppenMitglied>> get leute => const Stream.empty();
  @override
  List<GruppenMitglied> get leuteJetzt => const [];
  @override
  Stream<List<GruppenMitglied>> get klopfende => const Stream.empty();
  @override
  List<GruppenMitglied> get klopfendeJetzt => const [];
  @override
  Set<String> get bekannt => const {};

  @override
  void sende(Map<String, Object?> inhalt) {}
  @override
  void melde() {}
  @override
  void setzeProfil(Map<String, Object?> profil) {}
  @override
  void aufnehmen(String id) {}
  @override
  void ablehnen(String id) {}
  @override
  Future<void> schliessen() async {}
}
