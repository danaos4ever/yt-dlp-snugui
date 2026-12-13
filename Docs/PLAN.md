# Roadmap: yt-dlp-snugui

Stand: 2026-12-13 · **UI-Prototyp erstellt & abgenommen** (eigenständige Datei
`UI-Prototype.ps1`, Layout nach Scribble); MVP abgeschlossen & abgenommen.

> **➡️ Nächster Schritt: Feature 1 — UI-Prototyp in `SnugUI.ps1` mergen &
> echte yt-dlp-Anbindung**, danach Feature 2 — Versions-Management, dann
> Feature 3 — Test-Infrastruktur (Fundament), dann Feature 4 — Config-Integration.
> (GitHub-Anbindung, Verzeichnis-Umbau und Abnahmetest sind erledigt.)

> **Projektname (FINAL, entschieden 2026-12-07): `yt-dlp-snugui`** ✅
> Verzeichnis/Repo-Name ist festgelegt und das Projektverzeichnis wurde
> entsprechend umbenannt (Struktur: Code im Root, Doku in `Docs/`).
> Grenzt sich sauber ab vom Rust-Projekt `kannagi0303/yt-dlp-gui-v2`
> (Browser-Extension, „große" Lösung) — dem fehlen unsere Kernfeatures:
> **Queue, Namensschemata und Clip-/Zeitbereich-Downloads** (Teiliste einer
> Datei). Sonst ist unsere GUI bewusst die „kleine, schnuggelige": eine Datei,
> kein Installer, keine Browser-Erweiterung, Doppelklick genügt.
>
> **Programm-Dateien (umbenannt 2026-12-08):** einheitliche Kurzbezeichnung
> `SnugUI` — `SnugUI.ps1`, `SnugUI.bat`, `SnugUI.json`, `SnugUI.log`.
> Repo-/Ordnername bleibt der längere `yt-dlp-snugui`. Der Fenstertitel im
> Prototyp lautet bereits „yt-dlp SnugUI" (später mit Versionsnummer); der
> Merge in `SnugUI.ps1` ist Feature 1.

> Architektur, Ist-Zustand und die Erkenntnisse aus der Umsetzung (inkl. der beiden
> Fehlerbilder SABR-Formatfehler und PS-5.1-Crash) stehen in **`ARCHITEKTUR.md`** —
> dort auch die Test-Methodik für Erweiterungen. Dieses Dokument enthält nur noch,
> was für die nächsten Schritte relevant ist.

## Inhaltsverzeichnis

**Dokument-Struktur:**
[Warum es dieses Projekt gibt (Lernziel)](#warum-es-dieses-projekt-gibt-lernziel) ·
[Geplante Features (v2+)](#geplante-features-v2) ·
[Architektur-Vorbereitung für v2](#architektur-vorbereitung-für-v2) ·
[Offene Punkte / Bekannte Einschränkungen](#offene-punkte--bekannte-einschränkungen)

**Geplante Features** (in der Reihenfolge der Nutzer-Priorität):

1. [UI-Prototyp mergen & echte yt-dlp-Anbindung](#1-ui-prototyp-mergen--echte-yt-dlp-anbindung-)
2. [Versions-Management (Schema, Speicherort & Update-Erkennung)](#2-versions-management-schema-speicherort--update-erkennung-)
3. [Test-Infrastruktur & Test-Richtlinien (Fundament)](#3-test-infrastruktur--test-richtlinien-fundament-)
4. [Config-Integration (Presets & Defaults aus SnugUI.json)](#4-config-integration-presets--defaults-aus-snuguijson-)
5. [Clipboard-Monitoring](#5-clipboard-monitoring-)
6. [Schnell-Download (Quick Download)](#6-schnell-download-quick-download-)
7. [Thumbnail-Optionen](#7-thumbnail-optionen-)
8. [Telegram-Import](#8-telegram-import-)
9. [Binary-Check & Auto-Download beim Start](#9-binary-check--auto-download-beim-start-)
10. [Kontextmenü (Rechtsklick auf Queue-Einträge)](#10-kontextmenü-rechtsklick-auf-queue-einträge-)
11. [Clips / Zeitbereiche](#11-clips--zeitbereiche-)
12. [Kapitel-Splitting](#12-kapitel-splitting-)
13. [Playlist-Modus](#13-playlist-modus-)
14. [yt-dlp Self-Update](#14-yt-dlp-self-update-)
15. [Besserer Fehlerdialog](#15-besserer-fehlerdialog-)
16. [Toast-Benachrichtigungen (Fertig-Meldung)](#16-toast-benachrichtigungen-fertig-meldung-)
17. [Drag & Drop (URLs ins GUI ziehen)](#17-drag--drop-urls-ins-gui-ziehen-)
18. [Weitere Audioformate](#18-weitere-audioformate-)
19. [Dark Mode / Theme](#19-dark-mode--theme-)
20. [Beispiel-Config-Datei (`SnugUI.example.json`)](#20-beispiel-config-datei-snuguiexamplejson-)
21. [Einstellungs-Dialog (GUI-Konfiguration)](#21-einstellungs-dialog-gui-konfiguration-)
22. [Mehrsprachigkeit (i18n)](#22-mehrsprachigkeit-i18n-)
23. [Parallele Downloads](#23-parallele-downloads--niedrigste-priorität)
24. [Erweiterter Metadaten-Export](#24-erweiterter-metadaten-export--use-case-unklar)
25. [Download-Verlauf / Archiv](#25-download-verlauf--archiv--nur-zur-übersicht)
26. [Filename-Template-Hilfetext](#26-filename-template-hilfetext--muss-noch-verfeinert-werden)

---

## Warum es dieses Projekt gibt (Lernziel)

Das Projekt ist bewusst auch ein **Lernprojekt**: Es soll zeigen, wie man sinnvoll
mit einem lokalen KI-Coding-Agenten arbeitet — was dabei ankommt und was nicht.
Das lernt man nur an einem echten, wachsenden Projekt, nicht bei Wegwerf-Prompts.

Die im MVP bereits gesammelten Erkenntnisse sind der Beleg (und stehen in
ARCHITEKTUR.md): Refinement vor Umsetzung, ARCHITEKTUR.md als Gedächtnis über
Session-Grenzen hinweg, Test-Methodik, zwei echte Fehlerbilder (SABR-Format,
PS-5.1-Crash) die man nur durch echte Arbeit kennt. **Genau das ist der
Lerneffekt** — nicht das Ergebnis-Ding an sich. Auch wenn es fertige Tools gibt
(yt-dlp-gui-v2 etc.): Wer mit KI-Agenten arbeiten will, braucht ein eigenes
Revier zum Üben — und yt-dlp-snugui ist klein genug, um es ganz durchdringen zu können.

## Geplante Features (v2+)

In der Reihenfolge der Nutzer-Priorität (wichtig → unwichtig). Jede Implementierung
soll sich an die **ARCHITEKTUR.md** halten — insbesondere an die GUI-Layout-Definitionen.

> **Wichtig bei der Planung:** Vor jeder Umsetzung muss geprüft werden, wie das Feature
> das **GUI-Aussehen** beeinflusst und ob neue Layout-Bereiche definiert werden müssen.
> Die ARCHITEKTUR.md ist dabei die maßgebliche Referenz.

---

### 1. UI-Prototyp mergen & echte yt-dlp-Anbindung ⭐⭐⭐⭐⭐

**Status:** Prototyp steht fertig in `UI-Prototype.ps1` (eigenständig, noch nicht
committet), Layout nach Scribble `Docs/snugUI-2026-12-13-1418.png`; in mehreren
Nutzer-Runden abgenommen. Nimmt das alte Feature „UI-Überarbeitung &
Layout-Definition" auf — das Layout ist nun durch den Prototyp definiert.

**Aufgabe:**
- `UI-Prototype.ps1` in `SnugUI.ps1` mergen (Umgang mit der Prototyp-Datei
  danach mit dem Nutzer absprechen)
- Timer-Simulation durch echte yt-dlp-Verarbeitung ersetzen: Queue-Worker
  arbeitet die Einträge der Reihe ab, holt sich nach jedem abgeschlossenen
  Job die Queue neu (sie kann also während des Laufs erweitert werden) und
  entfernt erfolgreiche Einträge (keine Doppel-Downloads)
- Pause/Play: Pause bricht den laufenden yt-dlp-Prozess an der Stelle ab
  (Prozess-Kill), der Auftrag bleibt in der Queue (Status „waiting") und die
  Queue ist wieder bearbeitbar; Fortsetzung arbeitet weiter. Abgebrochene
  Dateien liegen als `.part` vor und werden beim nächsten Lauf fortgesetzt.
- ✕ ohne Auswahl → Rückfrage-Dialog „Remove all entries from the queue?"

**Im Prototyp bereits umgesetzt (Akzeptanzkriterien für den Merge):**
- Menüzeile (Settings... / Check for Updates... / About — vorerst reine
  Optik; About-Dialog mit Name/Version/Repo-Link existiert schon), Tabs
  SINGLE/BATCH, URL-Eingabefeld bzw. URL-Liste mit Import („From File";
  „From Telegram" platziert, aber deaktiviert), Radio „Download as:
  Video and Audio / Only Audio" (blendet den VIDEO-Config-Bereich aus)
- Toggle SHOW CONFIG / HIDE CONFIG blendet den Konfigurationsbereich
  (VIDEO / AUDIO mit Preset+Format+Codec+Quality+Solution bzw. Preset+Format+
  Quality, SELECT SEGMENT, SAVE AS mit Directory/Naming/Filename + ?-Button
  für yt-dlp-Namens-Templates) ein/aus; Preset-Wahl füllt die Felder darunter,
  Nutzer kann danach individuell nachjustieren
- DOWNLOAD reiht nur ein und startet die Verarbeitung nur wenn keine läuft;
  Eingabefeld wird danach geleert; Button nur aktiv bei gefüllter Eingabe
- Fenster: Default 770×650, `MinimumSize` 455×650; Config-Felder skalieren
  nie über die Breite „Filename-Feld + ?-Button"; Fortschrittsbalken mit
  fester Höhe ganz unten
- Naming „Custom": Filename bleibt über Tab-/Moduswechsel hinweg unverändert,
  solange Naming nicht gewechselt wird

**Akzeptanzkriterium (gilt für ALLE künftigen UI-Änderungen):**
- **GUI-Elemente dürfen niemals beim Verkleinern, Maximieren/Wiederherstellen oder
  erneuten Anzeigen der GUI ausgeblendet, abgeschnitten oder überlagert werden**
- Test bei jeder UI-Änderung: Fenster auf **Mindestgröße** verkleinern, maximieren,
  wiederherstellen — alle Bedienelemente müssen sichtbar und erreichbar bleiben
- Vermeidung: Docking/Anchor/AutoSize statt fester Koordinaten; keine Überlappung
  von Panels; mindestens eine dokumentierte **Mindestfenstergröße** (`MinimumSize`)

**GUI-Labor (Erkenntnis aus Session 2026-12-09/10):** Für die UI-Auswahl existiert
`p2.ps1` im Projekt-Root — eine Element-Schau mit 7 Tabs (Basis, Listen+Werte,
Menüs+Tray, Layout, Sonstige, Browser, ImageList). Es wird **nicht committet**
(Ausschluss via `.git/info/exclude`). Der Nutzer will einzelne Tabs/Elemente daraus
später in die finale Anwendung übernehmen — die Auswahl steht noch aus.

---

### 2. Versions-Management (Schema, Speicherort & Update-Erkennung) ⭐⭐⭐⭐

**Status:** Kleiner Umfang — die Versions-Variable `$script:AppVersion` existiert
bereits oben im UI-Prototyp (Fenstertitel „yt-dlp SnugUI"). Umsetzung zusammen
mit dem Merge (Feature 1); Schema und Erkennung mit dem Nutzer verfeinern.

**Frage 1 — Wie kann von außen erkannt werden, ob es eine neuere Version gibt?**
- Vorschlag: Ein Release bleibt die Papier-Handlung aus `AGENTS.md`
  (`CHANGELOG.md`-Versionseintrag + Git-Tag). Für die automatische Erkennung
  gleicht das Skript seine eigene Version mit GitHub ab — z.B. über die
  Releases-API (`api.github.com/repos/danaos4ever/yt-dlp-snugui/releases/latest`)
  oder eine Versions-Datei im Repo. Das ist die Grundlage für den Menüpunkt
  „Check for Updates..." (Feature 14, yt-dlp Self-Update — gleiche Infrastruktur).
- Da die Auslieferung über das Repo läuft (kein Installer), lädt der Nutzer
  eine neuere `SnugUI.ps1` manuell aus dem Repo.

**Frage 2 — Wo wird die Version gehalten?**
- Vorschlag: **Single Source of Truth in `SnugUI.ps1`** (Variable ganz oben im
  Skript, im Prototyp bereits vorhanden). **Nicht** in `SnugUI.json`: die Config
  ist nutzereditierbar und wird nicht versioniert → Drift-Gefahr.
- Beim Release wird dieselbe Nummer als CHANGELOG-Eintrag und Git-Tag gespiegelt.

**Frage 3 — Schema (Vorschlag, konsistent zu SemVer in `AGENTS.md`):**
- Drei Stellen `MAJOR.MINOR.PATCH`:
  - **MAJOR** bleibt `0`, bis alle wichtigen Features aus `PLAN.md` erledigt sind
    → dann `1.0.0` („stabil")
  - **MINOR** pro ausgeliefertem größerem Feature hochgezählt
  - **PATCH** für Bugfixes und kleine Änderungen, die kleiner als ein Feature sind
- Release-Takt unverändert: Releases macht der Nutzer (`AGENTS.md`); bis dahin
  sammelt sich alles unter `[Unreleased]` im CHANGELOG.

**README.md & Definition of Done (halb-automatisierter Release-Schritt):**
- Im Repo gibt es bereits eine `README.md` (aktuell minimal: Titel +
  Ein-Zeiler-Beschreibung). Beim Release muss dort stehen:
  - die **aktuelle Versionsnummer**
  - eine **Zusammenfassung der letzten Änderungen** aus `Docs/CHANGELOG.md`
    (verdichtet aus dem jeweiligen Versionseintrag)
- Das **Hochziehen der Versionsnummer** (in `SnugUI.ps1`) **und** das Aktualisieren
  der README werden **Teil der Definition of Done** pro Release — als
  **halb-automatisierter Prozess**: Der Agent bereitet die Änderungen vor
  (Versions-Boost + README-/CHANGELOG-Text), **ausgelöst und freigegeben wird
  aber ausschließlich vom Nutzer — nie eigenständig durch den Agenten**
  (konsistent zur Release-Regel in `AGENTS.md`).

**Offen (Refinement):** Startwert (`0.1.0` vs. `0.0.1`); genauer Mechanismus der
Update-Prüfung (API vs. Versions-Datei) zusammen mit Feature 14; genauer Umfang
des README-Änderungs-Reviews (nur letzter Versionseintrag oder auch „Unreleased").

---

### 3. Test-Infrastruktur & Test-Richtlinien (Fundament) ⭐⭐⭐⭐⭐

**Status:** Direkt nach dem Merge (Feature 1) — Stabilitäts-Fundament für alle
weiteren Features. Die UI-Arbeit lief bewusst vorgelagert im separaten
Prototyp; die Tests kommen, bevor weitere Features auf `SnugUI.ps1` treffen.

**Warum zuerst:** Das Projekt wird über viele Sessions hinweg (teils KI-gestützt)
weiterentwickelt. Ohne Tests kann jede Änderung unabsichtlich kaputt machen, was
vorher lief — besonders kritisch, wenn die KI Code aus früheren Sessions nicht
mehr im Kontext hat. Die Tests sind damit nicht „nice to have", sondern die
Voraussetzung dafür, dass überhaupt sicher iteriert werden kann.

**Grundvoraussetzung — testbare Architektur:**
- Kernlogik von WinForms **entkoppeln**: reine Funktionen (Argument-Builder,
  Config-Lesen/Schreiben, URL-Erkennung, Namens-Templates) müssen ohne GUI testbar sein
- Aktueller Gegenpunkt: `New-YtDlpArguments` in `SnugUI.ps1` ist bereits eine
  gute Ausgangsbasis — sie ist nur noch auszulagern/entkoppeln

**Was getestet wird (Kandidaten, PS-5.1-kompatibel):**

| Bereich | Testidee |
|---|---|
| `New-YtDlpArguments` | Für jeden Modus (Audio/Video/später Playlist/Clips) die erwarteten Argumente prüfen |
| Config | Schreiben → Lesen → Round-Trip; fehlende Keys → Defaults |
| URL-Erkennung | Gültige/ungültige URLs (Basis für Clipboard-Monitoring + Drag&Drop) |
| Namens-Templates | Presets („einfach" etc.) → erwarteter Dateiname |
| Cookie-Warnung | Schwellwert `cookieWarnDays` → Warn-Stufen |
| yt-dlp-Integration (optional, Netzwerk) | `--simulate`-Dry-Run gegen bekannte URL — prüfen, dass der Aufruf durchgeht |

**Test-Framework — zwei Optionen (Entscheidung bei Umsetzung mit Nutzer):**
1. **Schlanker Eigen-Harness** (`tests\Run-All.ps1` + eigene `Assert`-Funktionen)
   — **Empfehlung:** keine externe Abhängigkeit (passt zur „Eine Datei, keine
   Abhängigkeiten"-Regel und zum Laien-Doppelklick-Anspruch), wenig Overhead
2. **Pester** (Standard für PowerShell-Tests, `Invoke-Pester`) — etabliert und
   mächtig, läuft offline, bringt aber eine Modul-Abhängigkeit mit

**Struktur:**
```
yt-dlp-snugui\
├── tests\
│   ├── Run-All.ps1              ← ein Befehl, alle Tests
│   ├── Test-YtDlpArguments.ps1
│   ├── Test-Config.ps1
│   └── ...
```

**Prozess-Regeln (in `../AGENTS.md` verankert):**
- **Nach jeder Code-Änderung:** `tests\Run-All.ps1` ausführen — muss grün sein,
  erst dann darf committet werden
- **Jedes neue Feature** bekommt Tests für seine Kernlogik mitgeliefert;
  bei Änderungen an Kernlogik werden die passenden Tests mitangepasst
- **UI-Verhalten** (Layout, keine verdeckten Elemente, Mindestgröße) ist in PS 5.1
  schwer zu automatisieren → **manuelle Checkliste** als Ergänzung:
  `tests\UI-Checkliste.md` (Fenster verkleinern/maximieren, alle Buttons sichtbar, …
  — inkl. Akzeptanzkriterium aus Feature 1)
- **GUI-Test-Szenario aus der Prototyp-Simulation** übernehmen: Die
  Queue-Verarbeitung im UI-Prototyp ist eine Timer-Simulation (Hinzufügen,
  Abarbeiten, Pause/Fortsetzen, Leeren). Dieses Simulations-Szenario soll
  fester Teil der GUI-Tests werden (Nutzer-Wunsch, 13.12.2026)
- Tests sind **Doku**: sie zeigen jeder künftigen Session (Mensch oder KI), welches
  Verhalten garantiert ist

**Aufwand:** XS–S für den Anfang (2–3 Testdateien + Runner); wächst mit den Features

---

### 4. Config-Integration (Presets & Defaults aus SnugUI.json) ⭐⭐⭐⭐⭐

**Status:** Nach der Test-Infrastruktur (Feature 3) — kommt nach dem Merge.

**Warum:** Der UI-Prototyp hat alle Auswahlfelder (Preset, Format, Codec,
Quality, Solution, Naming …), aber noch statische Inhalte. Die Werte sollen
aus `SnugUI.json` kommen, damit Nutzer/Preset-Definitionen ohne Code-Änderung
anpassbar sind.

**Aufgabe:**
- **Presets** definieren und aus der Config laden: pro Modus eine
  Vorkonfiguration — bei Video aus Format + Codec + Qualitätsstufe +
  maximaler Auflösung, bei Audio nur Format + Quality
- **Default-Preset:** wird immer gewählt, wenn ohne explizite Preset-Auswahl
  auf DOWNLOAD geklickt wird; auch dieses Default kann per Config definiert
  werden
- Preset-Wahl füllt die darunterliegenden Auswahlfelder automatisch; der
  Nutzer kann danach individuell nachjustieren (z.B. Preset „High" +
  niedrigere Auflösung, aber Quality 90)
- **Auswahllisten** (welche Formate/Codecs/Qualitäten/Auflösungen angeboten
  werden) mitdefinieren — konkrete Werte noch offen (Refinement mit Nutzer)
- Bestehende Config-Mechanik von `SnugUI.ps1` (Defaults beim ersten Start,
  vorwärtskompatibel) wiederverwenden

**Abhängigkeit:** UI-Prototyp gemerged (Feature 1); Test-Infrastruktur
(Feature 3) für die Config-Round-Trip-Tests

---

### 5. Clipboard-Monitoring ⭐⭐⭐⭐⭐

**Status:** Hohe Priorität — verbessert den Workflow erheblich

**Features:**
- GUI überwacht **im Hintergrund** die Windows-Zwischenablage (Timer-basiert, alle 500ms)
- Erkennt URLs bekannter Video/Audio-Sites (YouTube, Vimeo, Dailymotion, Twitch, Twitter/X, Instagram, TikTok, SoundCloud, etc.)
- **Modal-Dialog** erscheint: *"URL aus der Zwischenablage übernehmen"*
- Nutzer klickt **"Übernehmen"** → URL wird **oben im Eingabefeld** (Textfeld "Quellen") eingefügt
- Nutzer behält Kontrolle: kann Modus, Zielordner etc. anpassen, dann "Download starten"

**Erkannte Sites:**
- **Primär:** Alle HTTP(S)-URLs akzeptieren (yt-dlp unterstützt Tausende Sites)
- **Alternative:** Nur bekannte Video/Audio-Sites erkennen (Liste erweiterbar)
- **Empfehlung:** Liberal — yt-dlp meldet Fehler bei nicht unterstützten Sites selbst

**UI:**
- **Modal-Dialog** (blockiert GUI bis Entscheidung)
  ```
  ┌─────────────────────────────────────────┐
  │  URL aus der Zwischenablage übernehmen │
  ├─────────────────────────────────────────┤
  │                                         │
  │  Erkannte URL:                          │
  │  https://www.youtube.com/watch?v=...    │
  │                                         │
  │  [Übernehmen]  [Ignorieren]             │
  │                                         │
  └─────────────────────────────────────────┘
  ```
- Buttons: **"Übernehmen"** / **"Ignorieren"**
- URL wird als **erste Zeile** ins Textfeld "Quellen" eingefügt (vorhandene Inhalte bleiben erhalten)

**Technik:**
- **Timer-basiertes Polling** (alle 500ms) — einfach, PS 5.1-kompatibel
- PowerShell 5.1: `[System.Windows.Forms.Clipboard]::GetText()`
- **Keine externen Abhängigkeiten**
- CPU-Last minimal (Clipboard-Read ist schnell)

**Wichtige UX-Überlegungen:**
- ✅ **`?t=`-Parameter auswerten:** Enthält die Clipboard-URL eine YouTube-Zeitmarke
  (`?t=442`), wird sie beim Übernehmen automatisch als Clip-Startzeit („von")
  übernommen — Details in Feature 11 (Clips / Zeitbereiche)
- ✅ **Nicht automatisch zur Queue hinzufügen** — Nutzer behält Kontrolle
- ✅ URL landet **oben im Textfeld** — kann noch bearbeitet/gelöscht werden
- ✅ Dialog ist **modal** — Fokus auf die Entscheidung
- ⚠️ **Toggle-Button** in Einstellungen: "Clipboard-Überwachung: AN/AUS" (Standard: AN)
- ⚠️ **Nur einmal pro URL** — wenn Nutzer "Ignorieren" klickt, nicht erneut fragen (bis sich Clipboard ändert)

**Nutzen:**
- **Maximaler Komfort:** URL kopieren → GUI erkennt → Klick "Übernehmen" → fertig
- Funktioniert aus **jedem Programm** (Browser, Notepad, E-Mail, etc.)
- **Kein Browser-Plugin** oder Registry-Hack nötig
- Nutzer behält volle Kontrolle über den Download-Prozess

---

### 6. Schnell-Download (Quick Download) ⭐⭐⭐⭐⭐

**Status:** Essentiell für geschmeidiges Arbeiten mit dem Tool

**Problem:**
Aktueller Workflow für **eine einzelne Datei:**
1. URL ins Textfeld einfügen
2. "Zur Warteschlange hinzufügen" klicken
3. "Download starten" klicken
4. Warten...

→ **2 Klicks + Wartezeit** für eine einzige Datei

**Workflow-Idee:**
- **Einzelne Datei** → Schnell-Download (sofort, 1 Klick)
- **Mehrere Dateien** → Textdatei laden → Queue → alle nacheinander

**Features:**
- **Kontext-abhängiger Button:** GUI erkennt automatisch, was der Nutzer will
  - **Nur eine URL im Textfeld** → Button zeigt "▶ Download starten"
  - **Mehrere URLs im Textfeld** → Button zeigt "+ Zur Queue hinzufügen"
- **"Download starten"** ist nur **aktiv** (enabled), wenn:
  - Nur eine URL im Textfeld **oder** Queue ist leer
  - Kein Download läuft
- **"Zur Queue hinzufügen"** ist immer aktiv (für Multiple-URL-Workflow)

**UI:**
```
┌─────────────────────────────────────────┐
│ Quellen:                                │
│ [https://youtube.com/watch?v=...     ] │
│                                         │
│ [▶ Download starten]  ← nur 1 URL      │
│                                         │
│ ODER                                    │
│                                         │
│ [+ Zur Queue hinzufügen]  ← mehrere URLs │
└─────────────────────────────────────────┘
```

**Alternativ (beide Buttons nebeneinander):**
```
│ [Zur Queue hinzufügen] [▶ Download starten] │
```

**Technik:**
- **Keine yt-dlp-Änderung** — nur UI-Logik
- Button-Text ändert sich basierend auf:
  - Anzahl URLs im Textfeld (`$txtSources.Text.Split("`n").Count`)
  - Queue-Status (`$queueListView.Items.Count`)
  - Laufender Download (`$script:IsDownloading`)

**Aufwand:** **XS** — nur UI-Logik, ca. 20–30 Zeilen PowerShell

**Abhängigkeit:** Keine (kann nach dem UI-Merge, Feature 1, gebaut werden)

**Nutzen:**
- **Maximaler Komfort:** URL einfügen → 1 Klick → sofortiger Download
- Weniger Klicks für den häufigsten Fall (einzelne Datei)
- Queue bleibt für Batch-Downloads (Textdatei)

---

### 7. Thumbnail-Optionen ⭐⭐⭐⭐

**Features:**
- `--write-thumbnail` — Thumbnail als separate Bilddatei speichern
- `--embed-thumbnail` — Thumbnail in MP3/MP4 einbetten (Cover-Art)
- **Frage:** Ist das auch für MP3s möglich? → **Ja**, yt-dlp unterstützt das via `--embed-thumbnail`

**UI:**
- Checkbox "Thumbnail einbetten" / "Thumbnail speichern"
- Optional: Thumbnail-Format-Auswahl (jpg/png)

**Nutzen:** Professionellere Audiosammlung mit Album-Art; schöner in Musikplayern

---

### 8. Telegram-Import ⭐⭐⭐

**Status:** Idee / Recherche — der Nutzer recherchiert noch den Telegram-Zugang
aus PowerShell heraus („DLL-Magie"). Technische Details erst bei der
Umsetzung verfeinern (Refinement vor Umsetzung).
Im UI-Prototyp ist der Button „From Telegram" bereits platziert (deaktiviert)
— bei Umsetzung nur diesen vorhandenen Punkt erweitern, keinen neuen anlegen.

**Idee (vom Nutzer, 2026-12-10):** Unterwegs interessante YouTube-Videos über
Telegram sammeln — laut Recherche in einem **privaten Kanal** (z.B. „YouTube
Queue"; s. „Technischer Weg" unten). Beim Öffnen der
SnugUI-GUI werden alle gesammelten YouTube-URLs daraus importiert, gegen
bereits heruntergeladene Videos abgeglichen und dann konfiguriert + in
einem Rutsch in die Download-Queue übernommen.

**Motivation („Killer-Feature" + „Kanal = Queue"):** Unterwegs ist die
Telegram-App fast überall schneller offen als ein Browser oder Laptop — und
ein privater Kanal als Sammelstelle ist ein Muster, das viele Leute schon
natürlich nutzen. Wir erfinden keinen neuen Workflow, sondern hängen uns an
einen bestehenden an. Zugleich dient der Kanal **gleichzeitig als Queue**:
- **Reihenfolge** der Posts = Reihenfolge in der Queue (chronologisch)
- **Status** über den Kanalverlauf sichtbar — auch vom Handy aus
- Queue-Eingriffe wären unterwegs möglich (z.B. Post löschen = Eintrag aus der
  Queue nehmen)

**Workflow:**
1. **Unterwegs:** YouTube-Links per Telegram-App sammeln (Handy)
2. **Zuhause:** SnugUI öffnen → „Aus Telegram importieren"
3. URLs aus den Nachrichten extrahieren, **Dedupe** gegen den Verlauf
4. Importierte Einträge konfigurieren (Download-Typ, Größe, Qualität, …)
5. **In einem Rutsch** in die Queue übernehmen und Download starten

**Optionaler Ausbau — MP3 zurück in den Kanal (Audio-Modus only):**
- Nach erfolgreichem Download + Extraktion lädt die GUI die **MP3** in den
  Kanal (`SendFile` via WTelegramClient; User-Account erlaubt bis **2 GB** pro
  Upload — Bot-API wäre da mit 50 MB deutlich schlechter)
- Ein Post pro Datei, optional mit Caption (Titel/Künstler aus den yt-dlp-
  Metadaten) → der Kanal wird rückwirkend zur kleinen Mediathek
- **Nutzen:** bidirektionaler Sync — rein neue URLs, raus fertige Musik; die
  MP3s sind vom Handy aus überall verfügbar
- **Optional** pro Eintrag/als Config-Toggle „MP3 auch zu Telegram senden"
  (Default: AUS — Upload kostet Zeit + Datenvolumen)
- **Fehler entkoppeln:** Upload-Fehler erzeugen nur Warnung/Log — der
  lokale Download darf niemals dafür als fehlgeschlagen gelten
- **Nur Audio:** Video-Dateien werden nie hochgeladen
- MP3-Posts werden beim Aufräumen der Queue **nicht** mitgelöscht (das ist der
  Punkt); ein späteres „Kanal aufräumen", wenn lokal alles vorhanden ist, ist
  denkbar
- Hinweis: Die Dateien liegen dann auf Telegram-Servern (privater Kanal) —
  nicht nur auf der eigenen Platte

**Technischer Weg (recherchiert — Quelle: Google KI, Stand 2026-12-10;
vor der Umsetzung selbst verifizieren):** User-Account-Zugriff via
**WTelegramClient** (MTProto) auf einen **privaten Kanal** — nicht Bot API.
Das bringt DLL-Abhängigkeiten mit sich (Ausnahme bewusst: `libs\`-Unterordner
statt „Eine Datei"), dafür funktioniert der Zugriff auf die eigenen Inhalte.

**Einrichtung in Telegram (Nutzer-Seite):**
1. In der Telegram-App einen **neuen privaten Kanal** anlegen (z.B.
   „YouTube Queue") — zukünftig werden dort die Video-Links gepostet
2. `my.telegram.org` im Browser öffnen, Login mit der **Handynummer**
   (Login-Code kommt direkt als Telegram-Nachricht)
3. **„API development tools"** → neue App erstellen (Titel/Kurzname beliebig,
   z.B. PSQueue)
4. **`api_id`** (Zahl) und **`api_hash`** (Zeichenkette) notieren

**Einrichtung für PowerShell:**
1. Unterordner **`libs\`** erstellen
2. Dort **`WTelegramClient.dll`** (netstandard2.0) und die dazugehörigen
   .NET-Bibliotheken (`System.Text.Json.dll`, `System.Memory.dll` usw.) ablegen
3. Falls das Paket aus dem Internet geladen wurde, Dateien einmalig entsperren,
   damit Windows sie nicht blockiert:
   `Get-ChildItem -Path <Projektordner> -Recurse | Unblock-File`

**Konfiguration hinterlegen:**
- `api_id`, `api_hash`, Telefonnummer (Format `+49…`) und Kanalname in das
  Skript bzw. eine `config.json` eintragen
- Für `session_pathname` einen **festen Pfad** setzen
  (z.B. `$PSScriptRoot\WTelegram.session`)

**Erster manueller Login (Session erstellen):**
1. Das Skript **einmalig von Hand** in einer normalen PowerShell-Konsole
   starten (`powershell.exe`, nicht die ISE)
2. WTelegramClient fragt in der Konsole nach dem **Bestätigungscode** (kommt
   live per Telegram) und – falls aktiviert – dem **2FA-Passwort**
3. Nach erfolgreicher Eingabe wird **`WTelegram.session`** erstellt — ab dann
   läuft jeder weitere Start **komplett automatisch ohne erneuten Login**

**Komponenten-Übersicht:**

| Komponente | Zweck |
|---|---|
| `api_id` & `api_hash` | Identifiziert die eigene Anwendung gegenüber den Telegram-Servern |
| `libs\`-Ordner | Stellt die .NET-Bibliotheken bereit, die PowerShell 5.1 nicht mitbringt |
| `WTelegram.session` | Speichert den eingeloggten Zustand dauerhaft auf der Festplatte (**nicht weitergeben!**) |
| `process-queue.ps1` | Liest die Nachrichten aus dem Kanal, übergibt URLs an yt-dlp, löscht erledigte Posts |

> ⚠️ Hinweis: „process-queue.ps1" ist in der Google-KI-Beschreibung nur ein
> Beispiel-Name — in unserem Projekt übernimmt später das **GUI-Skript
> (`SnugUI.ps1`)** diese Rolle (bzw. der Telegram-Import-Teil davon).

**Secrets-Schutz (Pflicht):** `api_id`/`api_hash`, Telefonnummer und vor allem
`WTelegram.session` sind Zugangsdaten — Behandlung wie `cookies.txt`: nie
lesen, nie loggen, nie committen; Ausschluss über `.gitignore` aufnehmen.

**Offen (bei Umsetzung entscheiden):**
- **Setup-Komplexität** ist hoch → zwei Optionen:
  - Separates Setup-Script (`TelegramSetup.ps1`), oder
  - Eigener „Telegram"-Tab in der GUI mit geführten Setup-Schritten
- Erledigte Posts im Kanal löschen (wie in der KI-Beschreibung vorgeschlagen)
  oder stehen lassen? **Tendenz: löschen** („Kanal = Queue" — der Kanal soll
  von selbst klein bleiben); MP3-Posts bleiben bei Löschungen erhalten (s.o.)

**Dedupe / Verlauf:**
- Der Import muss bereits heruntergeladene Videos überspringen können
- Quelle noch offen: yt-dlp `--download-archive` (Dedupe ist für yt-dlp
  eigentlich schon dabei) vs. eigene Verlaufs-Datei (Nutzer-Wunsch: „Verlauf.log")
- Siehe auch **Feature 25** (Download-Verlauf / Archiv)

**Verknüpfungen:**
- Der Import fließt in die bestehende Queue-Infrastruktur
- Falls GUI-Tab fürs Setup: Passung zum gemergten UI (Feature 1) prüfen

**Aufwand:** Noch nicht bewertbar, solange der Telegram-Zugangsweg offen ist

---

### 9. Binary-Check & Auto-Download beim Start ⭐⭐⭐⭐

**Problem:** Das PowerShell-Skript ist nur die „Fassade" — die eigentliche Arbeit
macht `yt-dlp.exe` plus die Helper (`ffmpeg.exe`, `ffprobe.exe`, `deno.exe`).
Fehlt eine Datei, startet gar nichts — und für einen Laien ist „woher die Binaries
bekommen?" nicht selbsterklärend.

**Idee — Self-Explaining Setup ohne Extra-Dateien:**
1. **Beim Start** prüft die GUI, ob alle benötigten Dateien in `bin/` liegen
   (Ordner wird bei Bedarf angelegt):
   - `yt-dlp.exe` (Pflicht)
   - `ffmpeg.exe` + `ffprobe.exe` (Pflicht — für Audio-Konvertierung/MP3)
   - `deno.exe` (optional — yt-dlp nutzt es als JavaScript-Runtime für manche Sites)
2. **Fehlen Dateien** → Dialog: „Es fehlen folgende Dateien: … [Liste]" mit Buttons:
   - **„Jetzt herunterladen"** → GUI lädt die fehlenden Dateien selbst herunter
   - „Abbrechen" → GUI startet trotzdem (mit Warnung, was ohne die jeweiligen
   Binaries nicht geht)
3. **Download mit Fortschritt** — pro Datei: „Datei 2 von 3 wird heruntergeladen…"
   + Fortschrittsbalken + MB-Anzeige; bei fertig: nächster Download
4. **Danach:** erneuter Check → alles vorhanden → GUI normal starten

**Quellen der Binaries (offizielle, dokumentiert im Code):**
- `yt-dlp.exe` → GitHub-Releases (yt-dlp/yt-dlp), jeweils neueste Stable-Version
- `ffmpeg.exe` + `ffprobe.exe` → z.B. gyan.dev „ffmpeg essentials" (ein Bundle
  enthält beide) oder BtbN-Builds; Version + Download-URL als Konstante im Skript
- `deno.exe` → GitHub-Releases (denoland/deno), Windows x64-Zip

**Technik (PS 5.1-kompatibel):**
- **Download:** `Start-BitsTransfer` (nativ in 5.1, hat ProgressBar-Events) oder
  `System.Net.WebClient` + `DownloadProgressChanged`-Event
- **Prüfung:** `Test-Path` auf die 4 Dateien; optional `--version`-Aufruf von
  yt-dlp/ffmpeg als Integritäts-Check (fängt kaputte Downloads)
- **Fortschritt:** modaler Dialog mit `ProgressBar` + Label, Updates via
  `Invoke-ScriptBlock` im Download-Thread (keine UI-Blockade)
- **Zips entpacken** (ffmpeg/deno kommen als .zip): `Expand-Archive` (in 5.1 verfügbar)

**Verknüpfung zu anderen Features:**
- **Feature 14 (yt-dlp Self-Update):** gleiche Start-Prüfstelle und Infrastruktur
  (Download + Fortschritt) — einmal bauen, doppelt nutzen
- **Git-Qualitätsziel:** weil die Binaries nicht ins Repo gehören, ist genau dieser
  Auto-Download der „Setup"-Ersatz — kein separates `setup.ps1` nötig

**Aufwand:** M (Download-Logik + Dialog + Fortschritt + Zip-Entpacken; die
Fortschritts-Infrastruktur wird aber für Self-Update wiederverwendet)

**Nutzen:**
- **Laien können es sofort bedienen:** Programm doppelklicken → alles wird automatisch
  besorgt → funktioniert
- Selbstreparatur: wenn jemand eine Datei versehentlich löscht, merkt die GUI das
  beim nächsten Start und bietet den erneuten Download an
- Keine verwirrenden „Lade erst mal diese 4 Dateien"-Anleitungen in der README

---

### 10. Kontextmenü (Rechtsklick auf Queue-Einträge) ⭐⭐⭐⭐

**Features:**
- `URL kopieren`
- `Entfernen`
- `Nach oben verschieben` / `Nach unten verschieben`
- `Im Browser öffnen` (Standardbrowser)
- Optional: `Erneut versuchen` (bei fehlgeschlagenem Download)

**UI:**
- Rechtsklick auf ListView-Eintrag öffnet Kontextmenü
- `ListView.ContextMenuStrip` (WinForms)

**Nutzen:** Besseres Queue-Management, weniger Buttons

---

### 11. Clips / Zeitbereiche ⭐⭐⭐⭐

**Features:**
- Download von Zeitbereichen statt ganzer Dateien
- Parameter: `--download-sections "*HH:MM:SS-HH:MM:SS"` + `--force-keyframes-at-cuts`
- Funktioniert für **Audio UND Video**

**UI:**
- Checkbox "Nur Clip herunterladen"
- **Feld-Design:** `von` und `bis` als **NumericUpDown-Controls** (oder 3 Separate: Std | Min | Sek)
  - **Bessere Option:** 3 NumericUpDown (Stunden, Minuten, Sekunden) nebeneinander
  - **Alternative:** Ein Masked Input Feld `HH:MM:SS` mit Validierung

**Clipboard-Integration (`?t=`-Parameter aus YouTube-Clips):**
- YouTube-„Anteilen"-Links enthalten die Startzeit als Parameter `t`:
  - Kurz-Links: `https://youtu.be/XXXX?t=442`
  - Watch-URLs (auch als Teil einer Playlist): `...&t=442` — der `t`-Parameter
    steht immer, egal ob additional Parameters wie `list=` dabei sind
- **Regel:** Beim Einfügen einer Clipboard-URL (Feature 5) wird `t=<Sekunden>`
  geparst und **automatisch als Startzeit („von") besetzt**; die Clip-Checkbox
  **„Nur Clip herunterladen" wird immer schon aktiv gesetzt** — der Nutzer kann
  sie nur wieder abwählen, wenn er doch den ganzen Tag will
- Der `t`-Parameter bleibt in der Queue-Anzeige sichtbar (Transparenz), wird
  aber für den Download selbst über `--download-sections` gesetzt
- **Begründung:** „Von YouTube geteilter Clip mit Startzeit" ist der 90%-Use-Case;
  die „bis"-Zeit wird praktisch nie mitgeteilt und manuell ergänzt
- Parsing: einfach per Regex auf `[?&]t=(\d+)` (PS 5.1) — auch `t=7m32s`-Format
  von YouTube möglich → in Sekunden umrechnen

**Nutzen:** Podcast-Clips, Musik-Highlights, Video-Ausschnitte;
Copy-from-YouTube-Clip → GUI → Startzeit ist schon gesetzt

---

### 12. Kapitel-Splitting ⭐⭐⭐⭐

**Features:**
- `--split-chapters` — Video in einzelne Kapitel-Dateien aufteilen
- Optional: `--paths` für benutzerdefinierte Ordner (z.B. `%(chapter_title)s/`)

**UI:**
- Checkbox "Nach Kapiteln aufteilen"
- Optional: Ordner-Template-Feld (z.B. `%(title)s/%(chapter_title)s.%(ext)s`)

**Nutzen:** Lange Tutorial-Videos, Hörbücher, Courseware

---

### 13. Playlist-Modus ⭐⭐⭐

**Features:**
- Automatische Playlist-Erkennung
- Template: `%(playlist)s/%(playlist_index)02d - %(title)s.%(ext)s`
- Vorschau: Anzahl Items in Playlist (nach URL-Eingabe)

**UI:**
- Checkbox "Playlist erkennen"
- Label "Erkannte Playlist: X Videos" (dynamisch, nach URL-Eingabe via yt-dlp `--simulate`)

**Herausforderung:**
- PS 5.1 Regex für Playlist-URL-Erkennung (YouTube, Vimeo, etc.)
- yt-dlp hat keinen simplen "Ist das eine Playlist?"-Check →需用 `--print playlist_id` mit `--simulate`

**Nutzen:** Sammlungen automatisiert organisieren

---

### 14. yt-dlp Self-Update ⭐⭐⭐

**Features:**
- Button "yt-dlp aktualisieren" → `yt-dlp -U` ausführen
- **Start-Prüfung (gleiches Scan-Fenster wie Feature 9 Binary-Check):** Beim GUI-Start
  wird mitgeprüft, ob die `yt-dlp.exe` älter als X Tage ist (Config-Wert
  `ytDlpUpdateCheckDays`, Default 30) bzw. ob eine neuere Version verfügbar ist
- **Versionsabgleich gegen GitHub** (zuverlässiger als nur Dateialter):
  `Invoke-RestMethod https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest`
  → `tag_name` (funktioniert in PS 5.1; bei fehlendem Internet still ignorieren,
  kein Fehler-Dialog)
- **Update-Dialog mit 3 Buttons:**
  > „Sie verwenden yt-dlp in Version 2026.11.23. Zur Verfügung steht 2026.12.06.
  > Wollen Sie die Datei aktualisieren?"
  > **[Ja]** — Update sofort starten (mit Fortschrittsbalken)
  > **[Nein]** — bis zum nächsten Mal nicht fragen
  > **[Frag mich in 30 Tagen]** — Snooze
- **Snooze persistiert** in der Config-JSON: `ytDlpUpdateSnoozeUntil` (Datum) und
  `ytDlpLastKnownVersion` (damit „Nein" nicht jeden Tag denselben Dialog zeigt)
- Optional: Auto-Update (Checkbox in Einstellungen, Key `autoUpdateYtDlp`)

**UI:**
- Button in den Einstellungen oder Hauptfenster
- Statusmeldung "Aktuellste Version" / "Update verfügbar (v2026.11.23 → v2026.12.06)"

**Technik / Verknüpfungen:**
- Download + Fortschritts-Dialog: **Infrastruktur aus Feature 9 wiederverwenden**
  (gleiches Start-Prüffenster, gleicher Download-Mechanismus)
- YouTube bricht regelmäßig wegen yt-dlp-Altern → häufige Updates sind kein
  Nice-to-have, sondern erhalten die Funktionalität

**Aufwand:** S–M (GitHub-Abfrage + Dialog + Config-Keys sind klein; der aufwendige
Teil — Download mit Fortschritt — kommt aus Feature 9)

**Nutzen:** Immer aktuelle yt-dlp-Features + Bugfixes; funktioniert weiterhin,
auch wenn YouTube die alten Versionen aushebelt

---

### 15. Besserer Fehlerdialog ⭐⭐⭐

**Features:**
- yt-dlp-Fehlermeldungen parsen (statt nur Exit-Code)
- Intelligentere Fehlerklassifizierung:
  - "Cookies abgelaufen" → Button "Ordner öffnen" (für cookies.txt)
  - "Keine Formate verfügbar" → Hinweis auf SABR-Experiment
  - "Netzwerkfehler" → Retry-Button
- **Option:** Button "Mit Google KI öffnen" → Link generiert mit Fehlermeldung
  - URL: `https://gemini.google.com/app?q=<URL-encoded-Fehlermeldung>`
  - Jeder Nutzer kann dann selbst nachfragen (kein lokales LLM nötig)

**UI:**
- Dialog mit Fehlerbeschreibung + Maßnahmen-Vorschlägen
- Button "Details anzeigen" für komplette yt-dlp-Ausgabe

**Nutzen:** Weniger Frust, besseres Troubleshooting

---

### 16. Toast-Benachrichtigungen (Fertig-Meldung) ⭐⭐⭐

**Zweck:** Besondere Bedeutung bei **vielen/langerlaufenden Downloads** — User kann das GUI
minimieren oder auslenken und wird benachrichtigt, wenn alles fertig ist.

**Features:**
- Windows-Benachrichtigung bei **Erfolg** (Download fertig / Queue fertig)
- Windows-Benachrichtigung bei **Fehler** (Download abgebrochen/Fehlgeschlagen) —
  gleicher Typ, nur anderer Text + evtl. eigener Sound
- **Nur wenn GUI nicht im Fokus** (Window minimiert, anderswo hin geklickt o.ä.):
  - Check: `[System.Windows.Forms.Form].ActiveForm -ne $form` bzw. `$form.ContainsFocus`
  - Logik: *Fokus hat das GUI → keine Benachrichtigung* (Nutzer sieht das Ergebnis
    bereits selbst — Toast wäre störend)
- **Sound inklusive:** Windows-Toasts spielen den System-Sound automatisch ab
  (Profil „Notification.Default"); alternativ explizit via `NotifyIcon`/`SystemSounds`
- **Fertig-Text:** z.B. „✅ 1 Datei fertig" bzw. „✅ 5 Dateien fertig (12:34 Min.)"
  · Fehler: „❌ Download fehlgeschlagen: <Titel>"
- **Einstellbar (via Config-Datei, NICHT in der GUI — bewusst gegen GUI-Overload):**
  - `notifyOnCompletion`: `true` / `false` (Default: `true`)
  - `notifyOnError`: `true` / `false` (Default: `true`)
  - `soundEnabled`: `true` / `false` (Default: `true`)
  - `customSoundPath`: `"C:\Pfad\zu\sound.wav"` (optional, leer = Systemsound)
  - Alle Werte in `SnugUI.json` (wird beim ersten Start geschrieben)
  - Begründung: Der Nutzer soll sich nicht durch 20 Checkboxen hangeln müssen.
    Eine **GUI-Konfiguration** (Menüpunkt → klassischer Windows-Einstellungsdialog,
    alle Config-Werte gesammelt) ist als eigene Feature-Idee notiert → Feature 21

**Technik (Reihenfolge = Präferenz):**
1. **Echte Windows-Toasts via WinRT** (`Windows.UI.Notifications.ToastNotificationManager`,
   `ContentType=WindowsRuntime`) — funktioniert **tatsächlich auch in PS 5.1**, da
   Windows PowerShell WinRT-Klassen nutzt. Toast hat eingebautes Audioszenario +
   Erscheint in der Action Center/Notification-Heart.
   - ⚠️ **Voraussetzung:** registrierter **AppUserModelID (AUMID)** — sonst zeigt
     Windows 10/11 den Toast ggf. nicht korrekt an. Lösung: `Set-AppUserModelID`
     via Com-Clip, oder AUMID im Installations-Verzeichnis registrieren.
   - ✅ modern, ✅ Action-Center-Eintrag, ✅ Sleep/Screen-off-unabhängig
2. **Fallback: `NotifyIcon.BalloonTip`** (System.Windows.Forms) — älter, aber
   funktioniert überall ohne AUMID; Sound via `System.Media.SystemSounds.Asterisk.Play()`
3. **Nicht** `BurntToast` o.ä. — externe Modul-Abhängigkeit, vermeiden

**Umsetzungsidee:** Fallback-Kette: WinRT-Toast → bei Fehler BalloonTip → bei Fehler
kein Toast (nur Log-Eintrag). Nie crashen — Benachrichtigung ist nice-to-have.

**Aufwand:** S (WinRT-Toast inkl. AUMID-Handling) / XS (nur BalloonTip)

**Nutzen:** User kann Window minimieren und wird benachrichtigt — bei langen
Download-Sessions unverzichtbar

---

### 17. Drag & Drop (URLs ins GUI ziehen) ⭐⭐

**Features:**
- URLs direkt aus Browser in GUI-Fenster ziehen
- Automatisch in Textfeld einfügen

**Technik:**
- `AllowDrop = $true` auf Textfeld
- `DragEnter` / `DragDrop` Events
- `e.Data.GetData([System.Windows.Forms.DataFormats]::UnicodeText)`

**Nutzen:** Komfortabler als Copy-Paste

---

### 18. Weitere Audioformate ⭐⭐

**Features:**
- Nicht nur MP3, sondern auch:
  - `wav` (uncompressed, hohe Qualität, große Dateien)
  - `m4a` (AAC, kleinere Dateien)
  - `opus` (sehr effizient, moderne Kompression)
  - `flac` (lossless, mittlere Kompression)

**UI:**
- Dropdown "Audioformat" statt hartcodiertem `mp3`
- Optionen: `mp3` (Default), `wav`, `m4a`, `opus`, `flac`

**Nutzen:** Flexibler für verschiedene Use-Cases (Archiv vs. Streaming)

---

### 19. Dark Mode / Theme ⭐⭐

**Features:**
- Dunkles Farbschema (aktuell: helles Windows-Standard-Look)
- Umschaltbar in Einstellungen

**Technik:**
- `System.Windows.Forms.VisualStyles` anpassen
- Oder: Manuelle Farbzuweisung an Controls
- **Hinweis:** WinForms hat kein eingebautes Dark Mode (im Gegensatz zu WPF)

**Nutzen:** Modernerer Look, angenehmer bei dunkler Umgebung

---

### 20. Beispiel-Config-Datei (`SnugUI.example.json`) ⭐⭐

**Idee:** Eine Beispieldatei mit allen bekannten Config-Keys und
Platzhalter-Pfaden (statt echter Nutzer-Pfade) — für Menschen, die das Repo
nutzen und sehen wollen, welche Einstellungen es gibt.

**Timing — bewusst später:** Die Datei wird **erst erzeugt, wenn viele
Einstellungen bereits fest stehen** (grob: nach dem Einstellungs-Dialog und
den meisten Config-bringenden Features). Bis dahin experimentieren wir mit den
Keys herum; eine frühe Beispieldatei müsste bei jedem neuen Key von Hand
nachgezogen werden — unnötiger Re-Work.

**Technik/Regeln:**
- Wird **nie zur Laufzeit** erzeugt oder überschrieben — die echte
  `SnugUI.json` bleibt unberührt; die Beispiel-Datei ist reines Repo-Material
- Manuell neben den Features mitgepflegt (neuer Key → auch Beispiel-Datei),
  oder am Ende der Config-Phase einmalig aus der echten Config generiert
  (Pfade durch Platzhalter ersetzen)
- Gehört **ins Repo** (im Gegensatz zur echten `SnugUI.json`, siehe
  `.gitignore`); die `.gitignore` schließt weiterhin nur `SnugUI.json` aus

**Nutzen:** Schnelle Orientierung für Neueinsteiger; die Beispieldatei
dokumentiert die Config-Keys mit, ohne dass jemand die JSON-Struktur aus dem
Code rekonstruieren muss

---

### 21. Einstellungs-Dialog (GUI-Konfiguration) ⭐⭐

**Problem:** Neue Features (Clipboard, Toasts, Schnell-Download, …) bringen immer
mehr Config-Werte mit sich. Aktuell liegen alle in `SnugUI.json` —
funktioniert, aber für Nicht-Techniker ist „JSON-Datei mit Texteditor bearbeiten"
keine schöne Lösung.

**Idee:** Menüpunkt „Einstellungen" (z.B. Zahnrädchen oben rechts oder über ein
Menü) öffnet einen **klassischen Windows-Einstellungsdialog** mit allen Werten:
- Gruppen: Download-Ordner, Benennung, Qualität, Benachrichtigungen, Erweitert
- Each Feld = passende WinForms-Komponente (TextBox, Checkbox, Dropdown, Ordner-Dialog)
- „Speichern" → schreibt `SnugUI.json` (gleiche Keys wie heute)
- „Abbrechen" → verwirft Änderungen

**Wichtig:** Die Config-Datei bleibt die **Single Source of Truth** — der Dialog ist
nur ein bequemer Editor darauf. Wer die JSON-Datei von Hand anfasst, verliert nichts.

**Aufwand:** M (viele Felder + Ordner-Dialoge + Validierung), aber keine Kernlogik

**Abhängigkeit / Timing:** Erst bauen, wenn der Großteil der optionen-haltigen
Features (Clipboard, Toasts, Schnell-Download, …) umgesetzt ist — dann muss der
Dialog **nur einmal** alle Config-Werte abdecken und kann nicht jedes neue Feature
hinterher adaptive Anpassungen bekommen. Voraussetzung: UI-Prototyp gemerged
(Feature 1), damit er ins neue Layout passt.

**Aus dem UI-Prototyp (13.12.2026):** Die Menüleiste enthält bereits die
Platzhalter „Settings..." / „Check for Updates..." / „About" (vorerst nur
Optik), und der About-Dialog (Name/Version/Repo-Link) ist schon gebaut.
Bei Umsetzung wird **dieser vorhandene Punkt erweitert** — kein neues Feature,
keine zweite Menüleiste. „Check for Updates..." läuft auf Feature 14
(yt-dlp Self-Update) hinaus.

**Nutzen:** auch Nicht-Techniker kommen an alle Einstellungen; GUI bleibt übersichtlich,
weil alles hinter einem Button liegt

---

### 22. Mehrsprachigkeit (i18n) ⭐⭐

**Features:**
- Aktuell: Nur Deutsch
- Ziel: **Englisch** als Alternative (direkter Umschalter in GUI)
- **Langfristig:** Weitere Sprachen (Französisch, Spanisch, etc.)

**Design-Prinzipien:**
- Alle UI-Texte in **Ressourcen-Dateien** auslagern (nicht im Code hartcodiert)
- PS 5.1-kompatibel: z.B. `.resx`-Dateien oder JSON-Sprachdateien
- **Zentralisierter Ansatz:** Neue Personen können einfach eigene Sprachdateien erstellen/übersetzen
  - z.B. `SnugUI.de.json`, `SnugUI.en.json`
  - Keine Code-Änderungen nötig für Übersetzung

**UI:**
- Dropdown "Sprache" in Einstellungen: `Deutsch` / `English`
- Immediate Reload (GUI-Texte aktualisieren sich sofort)

**Nutzen:** Internationale Nutzbarkeit, Community-Contributions erleichtern

---

### 23. Parallele Downloads ⭐ (niedrigste Priorität)

**Status:** Bewusst später, da höheres Bot-Detection-Risiko bei YouTube

**Features:**
- Mehrere Downloads gleichzeitig (nicht nur sequentiell)
- **Option 1:** Nur für nicht-YouTube-Sites erlauben
- **Option 2:** User-Warnung + Opt-in ("Parallele Downloads können zu Sperren führen")

**Technik:**
- PS 5.1 hat kein `ForEach-Object -Parallel`
- **Workaround:** Thread-Pool via `System.Threading.Tasks` oder mehrere `Process`-Objekte verwalten
- Queue-Logik muss angepasst werden (statt "eins nach dem anderen")

**Nutzen:** Schneller bei großen Playlists (aber Risiko für IP-Bans)

---

### 24. Erweiterter Metadaten-Export ⭐ (Use-Case unklar)

**Features:**
- `--write-info-json` — Metadaten als `.info.json` speichern
- Checkbox "Metadaten speichern"

**Mögliche Use-Cases:**
- Database für spätere Suche
- Backup der Video-Informationen
- Integration mit anderen Tools

**Status:** **Use-Case noch unklar** — bei Bedarf später umsetzen

---

### 25. Download-Verlauf / Archiv ⭐ (nur zur Übersicht)

**Features:**
- **Nicht** zum Verhindern von Duplikaten (yt-dlp macht das selbst via `--download-archive`)
- **Sondern:** timeline-artige Übersicht "Welche Dateien wurden wann heruntergeladen?"
- Persistiert in **JSON-Datei** (statt Text-Datei, für bessere Struktur)

**UI:**
- Tab oder Dialog "Verlauf" mit Zeitleiste
- Filter nach Datum, Modus (Audio/Video), etc.

**Nutzen:** Übersichtliche Historie, Statistik ("Wie viele GB pro Monat?")

---

### 26. Filename-Template-Hilfetext ⭐ (muss noch verfeinert werden)

**Status:** Idee — noch nicht verfeinert, bewusst weit unten einsortiert.

**Idee:** Im Config-Bereich (SAVE AS → Filename, nur bei Naming „Custom"
editierbar) einen Hilfetext einblenden, der die yt-dlp-Output-Template-Logik
(`%(title)s`, `%(upload_date)s` …) erklärt — vielleicht als einblendbarer
Hinweis beim Fokussieren des Feldes. Die ?-Button-Template-Auswahl gibt es
im Prototyp schon; dieser Punkt wäre nur die ergänzende Erklärung.

**Offen:** Wo eingeblendet (ToolTip? Live-Label? Dialog?), welcher Umfang der
Template-Liste, Deutsch/Englisch.

---

## Architektur-Vorbereitung für v2

Neue Modi werden als **Registry** abgebildet (Name → Parameter-Builder + UI-Panel), sodass
„Playlist" und „Kapitel/Clips" als neue Einträge dazukommen, ohne die bestehende
Queue-/Prozess-Logik umzubauen. Aktueller Gegenpunkt: `New-YtDlpArguments` in
`SnugUI.ps1` (baut pro Modus nur Audio/Video).

## Offene Punkte / Bekannte Einschränkungen

- **Cookies** müssen manuell re-exportiert werden (Browser-Extension, Netscape-Format →
  `cookies.txt` im Projekt-Root ersetzen); die GUI warnt nur farbig ab Schwellwert. Ein
  Self-Service-Export-Assistent wäre möglich, verzichtet auf v1.
- **SABR-Warnungen im Log** sind bei aktiver Fallback-Kette harmlos (siehe ARCHITEKTUR.md 7.1);
  sollte YouTube die Kette erneut umstellen, ist nur die Client-Liste in
  `New-YtDlpArguments` anzupassen — kein Umbau nötig.
- **Kein Download-Verlauf/Archiv** — nachgewiesene Downloads sind nicht persistiert
  (Duplikate werden von yt-dlp selbst übersprungen).