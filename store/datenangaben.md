# Datenangaben für die Stores

Antworten für die Formulare der Stores, abgeleitet aus dem Code (Stand 23. Dezember 2026). Ändert
sich der Code, ändern sich diese Antworten mit.

## Google Play · Datensicherheit
- **Erhebt die App Nutzerdaten?** Nein.
- **Werden Daten an Dritte weitergegeben?** Nein.
- **Hinweis zum Online-Abend:** Spielnachrichten laufen Ende-zu-Ende verschlüsselt über einen
  Weiterleitungsdienst; weder der Dienst noch der Entwickler kann sie lesen. Nach den Regeln
  von Google gelten Ende-zu-Ende verschlüsselte Daten, die der Entwickler nicht lesen kann, nicht
  als erhoben.
- **Verschlüsselung bei der Übertragung:** Ja (TLS zum Weiterleitungsdienst, zusätzlich Ende-zu-Ende).
- **Kann man das Löschen der Daten beantragen?** Entfällt (keine Daten beim Entwickler).
- **Werbe-ID:** wird nicht verwendet.
- **Zielgruppe und Altersfreigabe:** siehe `store/altersfreigabe.md`.
- **Datensicherung:** Spielstände kommen nur in die eigene Google-Sicherung der Person und nur, wenn das Gerät sie
  selbst verschlüsselt (`res/xml/daten_uebertragen.xml`). Der Entwickler hat darauf keinen Zugriff.
- **Spielstand übertragen:** Der Spielstand läuft Ende-zu-Ende verschlüsselt über denselben Weiterleitungsdienst und
  wird dort nicht gespeichert.
- **Bewertung:** Die Zeile im Profil öffnet nur die Seite der App im Play Store. Die App selbst bindet dafür nichts von
  Google ein.

## Apple App Store · App-Datenschutz
- **Datenerfassung:** „Keine Daten erfasst“ (Data Not Collected).
- **Tracking:** nein; kein App Tracking Transparency nötig.
- **Privacy Manifest:** `ios/Runner/PrivacyInfo.xcprivacy` (kein Tracking, keine erfassten Daten, drei
  begründete Systemzugriffe).
- **Bewertung:** Das Fenster von Apple (`requestReview`) erscheint selten nach einem gelösten Kapitel. Was dort steht, geht
  an Apple, nicht an uns.
- **Exportangabe Verschlüsselung (`ITSAppUsesNonExemptEncryption`):** offen, Entscheidung des
  Besitzers. App Store Connect fragt danach bei jedem Build, solange der Schlüssel in `Info.plist` fehlt.
  Fakten dafür: Der Online-Abend verschlüsselt Spielnachrichten Ende-zu-Ende mit Standardverfahren
  (X25519, HKDF-SHA256 und ein Standardverfahren für die Nachrichten, Paket `cryptography`), also nicht
  nur mit der Verschlüsselung des Betriebssystems. Die passende Antwort im Dialog ist deshalb „Standard
  encryption algorithms instead of, or in addition to, using or accessing the encryption within Apple's
  operating system“. Apple fragt dann, ob die App in Frankreich erscheint; dort kann eine Erklärung nötig sein.

## Berechtigungen
- Android: Internet (Online-Abend, Spielstand übertragen, Stimmen zum Nachladen) und Vibration (Rückmeldung beim Tippen). Keine Kamera, kein
  Mikrofon, kein Standort, keine Kontakte.
- Android, nur für die tägliche Zeitung: Meldungen zeigen (`POST_NOTIFICATIONS`; gefragt wird erst, wenn jemand auf der
  Zeitungsseite eine Uhrzeit antippt) und nach einem Neustart des Geräts den Wecker wieder stellen (`RECEIVE_BOOT_COMPLETED`). Die
  Meldungen entstehen auf dem Gerät. Es gibt keinen Dienst dahinter, darum ändern sich die Datenangaben nicht.
- iOS: nur beim Sichern einer geteilten Karte in „Fotos“ fragt iOS nach (`NSPhotoLibraryAddUsageDescription`, nur Hinzufügen, kein Lesen der Mediathek); dazu die Frage nach Mitteilungen, wenn jemand die Zeitung anklopfen lässt; sonst keine Berechtigungsabfragen.
