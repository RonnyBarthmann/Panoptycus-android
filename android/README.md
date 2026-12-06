# Panoptycus für Android

Der Android-Port nutzt denselben C-Code (SDL2 läuft auch unter Android). Gebaut wird
`panoptycus.apk` entweder automatisch per GitHub Actions oder lokal:

```
./android/build.sh          # -> android/build/panoptycus.apk
```

Voraussetzungen lokal: git, JDK 17, Android SDK + NDK (`ANDROID_HOME`). SDL2 (release-2.32.x)
und SDL2_image (release-2.8.x, mit stb_image, ohne weitere Abhängigkeiten) werden von GitHub geladen.
Die APK ist mit dem Debug-Schlüssel signiert und direkt installierbar (unbekannte Quellen erlauben).

## GitHub Actions
`.github/workflows/android.yml` baut bei jedem Push (oder manuell unter *Actions → Android APK → Run workflow*)
und legt `panoptycus-apk` als Artifact ab.

## Bedienung per Touch
- 1 Finger = linke Maustaste (Antippen = Klick, Halten = weiterlaufen)
- 2 Finger = die **gesamte Ansicht** zoomen und verschieben (bis 6x). Es kann nur hineingezoomt werden; die
  Ränder wandern nie in den Bildschirm. Ganz herauszoomen = wieder das normale Vollbild.
- Helden-Reiter: Buttons **Ablegen** (gewählter Ausrüstungsplatz) und **Alles ablegen** ersetzen den Rechtsklick;
  damit lassen sich Helden auch ohne Maus entlassen.
- Zurück-Taste = `Esc`; die Bildschirmtastatur erscheint nur, wenn ein Eingabefeld aktiv ist.
- Beim Wechsel in den Hintergrund wird sofort gespeichert.
- Einstellungen und Spielstand liegen im App-Speicher (`panoptycus.conf`, `panoptycus.dat`).

## Savegame-Editor
App-Symbol lange drücken -> **Savegame-Editor** (App Shortcut; lässt sich von dort auch auf den Startbildschirm ziehen).
Der Editor läuft als eigene Activity in einem eigenen Prozess (`EditorActivity`, entspricht `--editor`).
Spiel und Editor teilen sich den Spielstand; beim Start des einen wird der andere beendet (das Spiel speichert
beim Wechsel in den Hintergrund selbst). Ungespeicherte Editor-Änderungen gehen dabei verloren.

Bedienung ohne Rechtsklick: Item/Slot antippen markiert ihn nur. Im Editor-Slot-Panel unten:
- **Überschreiben (set)**: Inhalt des Editor-Slots -> markierter Slot
- **Übernehmen (get)**: Inhalt des markierten Slots -> Editor-Slot

Zwei-Finger-Zoom und Bildschirmtastatur für Zahlen-/Textfelder funktionieren auch im Editor.

## Architekturen
`arm64-v8a`, `armeabi-v7a`, `x86_64`, `x86` (in `app/build.gradle` und `app/jni/Application.mk`).
Die Kill-Zähler sind `long long`, damit sie auch auf 32-Bit-Geräten nicht überlaufen (auf 64 Bit unverändert,
bestehende Spielstände bleiben gültig; Spielstände sind zwischen unterschiedlichen ABIs nicht austauschbar).

## Was gegenüber dem Desktop anders ist
- Overlay-Ebenen (`*Top.png`) werden nicht geladen/gezeichnet (`-DPANOPTYCUS_NO_OVERLAY`, nicht im APK).
- Karten werden nur als Textur gehalten (keine 256-MB-CPU-Kopie), die Kollisionskarte nur als Grün-Kanal.
  Unterstützt die GPU keine 8192x8192-Textur, wird die Karte automatisch verkleinert.
- Tastenkürzel ohne Gegenstück auf dem Touchscreen (Rechtsklick = Grundangriff/Anlegen, `a`, `n`, Debug-Tasten)
  fehlen; Skills, Tränke, Autopilot und Menüs sind per Antippen bedienbar.
