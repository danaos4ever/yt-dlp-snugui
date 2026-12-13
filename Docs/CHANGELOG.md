# Changelog — yt-dlp-snugui (yt-dlp Download-GUI)

Alle relevanten Änderungen am Projekt. Format orientiert sich an
[Keep a Changelog](https://keepachangelog.com/de/1.1.0/), Versionierung nach
[SemVer](https://semver.org/lang/de/).

## [Unreleased]

### Hinzugefügt

- **UI-Prototyp erstellt & abgenommen** (13.12.2026): eigenständige Datei
  `UI-Prototype.ps1` (noch nicht committet), Layout nach Scribble
  `Docs/snugUI-2026-12-13-1418.png`, in mehreren Nutzer-Runden abgenommen.
  Das neue UI im Überblick: Menüleiste (Settings... / Check for Updates... /
  About — vorerst reine Optik), Tabs SINGLE/BATCH, URL-Eingabefeld bzw.
  URL-Liste mit Import („From File"; „From Telegram" bereits platziert, aber
  deaktiviert), Radio „Download as: Video and Audio / Only Audio" (blendet
  den VIDEO-Config-Bereich aus), Toggle „SHOW CONFIG"/„HIDE CONFIG", der den
  Konfigurationsbereich ein-/ausblendet (VIDEO: Preset/Format/Codec/Quality/
  Solution; AUDIO: Preset/Format/Quality; SELECT SEGMENT: From/To je H/M/S;
  SAVE AS: Directory + Naming (Simple/Channel/Date/Custom) + Filename mit
  ?-Button für einen yt-dlp-Namens-Template-Dialog), DOWNLOAD-Button (reiht
  URL(s) in die Queue ein und startet die Verarbeitung nur wenn keine läuft),
  PROCESSING QUEUE (Spalten #/Source/Status/Settings) mit ↑/↓/✕- und einem
  Play/Pause-Button (▶/⏸; ✕ ohne Auswahl fragt „Remove all entries from the
  queue?" mit YES/NO ab), LIVE VIEW-Ausgabefenster und Fortschrittsbalken
  mit fester Höhe, ganz unten verankert. Fenster default 770×650,
  Mindestgröße 455×650; Config-Felder skalieren nie über die Breite
  „Filename-Feld + ?-Button". Die Queue-Verarbeitung ist derzeit eine
  Timed-Simulation — wird beim Merge (PLAN.md Feature 1) durch echte
  yt-dlp-Aufrufe ersetzt und soll als Test-Szenario übernommen werden.
- **GitHub-Anbindung** (09.12.2026): Repo `danaos4ever/yt-dlp-snugui` verbunden,
  `.gitignore` angelegt (`cookies.txt`, `bin/`, `Downloads/`, `*.log`,
  `SnugUI.json`), erster Commit gepusht. SSH-Zugriff via neuem Ed25519-Key
- **Manuelle Nutzer-Abnahme** (09.12.2026): MP3- und Video-Download per
  Doppelklick auf `SnugUI.bat` erfolgreich; bestehende `SnugUI.json` wird sauber
  gelesen. Damit ist die Migration nach dem Verzeichnis-Umbau vollständig
  abgeschlossen — erledigte Migration-Restpunkte aus PLAN.md entfernt
- **Git-Sektion aus PLAN.md entfernt** (09.12.2026): GitHub-Anbindung ist
  erledigt; die dauerhaften Regeln (Was nie ins Repo gehört, Commit-Disziplin,
  Tests vor Commit) sind in `AGENTS.md` → „Git-Hygiene" zusammengeführt

### Geändert

- **Versions-Management als Feature 2 in PLAN.md aufgenommen** (13.12.2026):
  Drei-Stellen-Schema (MAJOR bleibt 0, bis alle wichtigen Features erledigt
  sind; MINOR pro Feature; PATCH für Bugfixes), Version als Single Source of
  Truth in `SnugUI.ps1` (`$script:AppVersion`), Update-Erkennung über GitHub
  (Releases-API/Git-Tags); README.md nennt beim Release Version +
  Änderungs-Zusammenfassung — halb-automatisierter DoD-Schritt (Nutzer
  gibt frei, Agent bereitet nur vor, in `AGENTS.md` → Release-Prozess
  festgehalten) — Details und offene Punkte im Feature; alte
  Features 2–25 um eine Position nach unten (jetzt 3–26)
- **PLAN.md neu sortiert** (13.12.2026, nach Abschluss der UI-Prototyp-Runde):
  Feature 1 = „UI-Prototyp mergen & echte yt-dlp-Anbindung" (nimmt das alte
  Feature „UI-Überarbeitung & Layout-Definition" auf), Feature 2 =
  Test-Infrastruktur (inkl. GUI-Test-Szenario auf Basis der Prototyp-Simulation),
  Feature 3 = Config-Integration (Presets & Defaults aus `SnugUI.json`, neu);
  alte Features 3–23 um eine Position nach unten; neues Feature 25
  „Filename-Template-Hilfetext" (muss noch verfeinert werden); Inhaltsverzeichnis
  mitgezogen; Settings-Dialog und Telegram-Import bleiben bestehende Features
- **Test-Infrastruktur als eigenes Feature 1 in PLAN.md elevated** (09.12.2026):
  Der bisherige „Qualitätsziele"-Block unten wurde zum eigenständigen Feature
  „1. Test-Infrastruktur & Test-Richtlinien (Fundament)"-promoviert und steht
  jetzt VOR der UI-Überarbeitung; alle Features neu numeriert (UI-Überarbeitung
  = Feature 2, … bis 22 = Download-Verlauf); Test-Pflichten (Tests für jedes
  neue Feature, Tests bei Kernlogik-Änderungen mitanpassen, grün vor Commit)
  in `AGENTS.md` verankert. Framework-Empfehlung: schlanker Eigen-Harness
  (`tests\Run-All.ps1`) — Entscheidung bei Umsetzung mit Nutzer
- **Projekt final benannt: `yt-dlp-snugui`** (entschieden 2026-12-07)
- Verzeichnis-Struktur umgebaut: Code ins Projekt-Root (kein `src/` mehr),
  Doku (`PLAN.md`, `ARCHITEKTUR.md`, `CHANGELOG.md`) nach `Docs/`;
  `AGENTS.md` bleibt im Root. Fremdes yt-dlp-README als
  `Docs/yt-dlp.README.md` (Agenten-Referenz, keine Endnutzer-Doku)
- Alle Pfad-Referenzen in AGENTS.md/PLAN.md/ARCHITEKTUR.md/CHANGELOG.md nachgezogen
- **Config umbenannt: `SnugUI.json`** (08.12.2026) — kurzer Name, im Root
  eindeutig (einzige `.json`); `SnugUI.config.json` entfällt
- **Fremdbinaries nach `bin/` verschoben** (08.12.2026): `yt-dlp.exe`,
  `ffmpeg.exe`, `ffprobe.exe`, `deno.exe` — Skript nutzt jetzt `bin/` für
  `--ffmpeg-location`, `--js-runtimes` und PATH-Absicherung; Root bleibt auf
  „eigene" Dateien reduziert. `cookies.txt` bleibt im Root (nutzerspezifisch).
  Tests: BOM, Syntax, SelfTest → grün
- **Programm-Dateien umbenannt** (08.12.2026): `yt-dlp-gui.ps1` → `SnugUI.ps1`,
  `YT-DLP-GUI.bat` → `SnugUI.bat`, `yt-dlp-gui.config.json` → `SnugUI.config.json`,
  Log → `SnugUI.log`; interne Referenzen im Skript und in der .bat mitgezogen.
  Config-Pfade (`defaultAudioFolder`/`defaultVideoFolder`) auf den neuen
  Root-Pfad korrigiert. Tests: BOM, Syntax, SelfTest → grün

### Geplant (Reihenfolge = Nutzer-Priorität, Details in PLAN.md)

- UI-Prototyp mergen & echte yt-dlp-Anbindung (Simulation → echte Worker,
  Pause/Play via Prozess-Kill)
- Versions-Management (Schema, Speicherort, Update-Erkennung)
- Test-Infrastruktur & Test-Richtlinien (inkl. GUI-Test-Szenario aus der
  Prototyp-Simulation)
- Config-Integration: Presets, Default-Konfiguration und Auswahllisten aus
  `SnugUI.json`
- Clipboard-Monitoring mit `?t=`-Clip-Erkennung
- Schnell-Download (direkt statt Warteschlange)
- Thumbnail-Optionen (`--embed-thumbnail` / `--write-thumbnail`)
- Binary-Check & Auto-Download fehlender Dateien beim Start
- Kontextmenü, Clips/Zeitbereiche, Kapitel-Splitting, Playlist-Modus
- yt-dlp Self-Update mit GitHub-Versionsabgleich
- Bessere Fehlerdialoge, Windows-Toast-Benachrichtigungen
- Drag & Drop, weitere Audioformate, Dark Mode, Einstellungs-Dialog,
  i18n, parallele Downloads, Metadaten-Export, Download-Verlauf
- Beispiel-Config-Datei (`SnugUI.example.json`) — bewusst erst später, wenn
  die meisten Config-Keys feststehen (PLAN.md Feature 20)

## [1.0.0] — 2026-12-06

Erster Release: **MVP**, vom Nutzer abgenommen (alle Akzeptanztests bestanden,
inkl. echter YouTube-Downloads mit Cookies).

### Hinzugefügt

- WinForms-GUI in einer einzigen PowerShell-Datei (`SnugUI.ps1`, PS 5.1,
  kein externes Framework), Doppelklick-Starter per `.bat`
- Modi **Audio (MP3)** und **Video** (Auflösung, CRF, MP4-Recode)
- Warteschlange mit Statusanzeige (wartend → läuft → fertig/Fehler/abgebrochen),
  Stopp bricht laufenden Download inkl. ffmpeg-Kindprozesse ab
- **Namensschemata:** Einfach / Kanal / Datum (per PowerShell, da yt-dlp kein
  `%(autodate)s` kennt) / Frei
- **Robust-Modus** (Default an): erweiterte YouTube-Client-Kette
  `android,web,tv,visionos,mweb` + Retries — Umgehung des SABR-only-Experiments
- Cookie-Status-Anzeige (nur Datei-Alter, Inhalt wird nie gelesen) mit
  konfigurierbarem Warn-Schwellwert
- Einstellungen in `SnugUI.json` (vorwärtskompatibel, Defaults
  beim ersten Start), Laufzeit-Log, SelfTest-Modus (`-SelfTest`)
- Echte Fortschritts-Prozentwerte aus yt-dlp-Ausgabe im GUI-Balken

### Erkenntnisse (dokumentiert in ARCHITEKTUR.md)

- PS-5.1-Falle: Process-Events mit ScriptBlock-Delegaten crashen still →
  Lösung: `ReadLineAsync` + UI-Timer-Pump (Abschnitt 5/7.2)
- SABR-Formatfehler bei erzwungenen `android,web`-Clients (Abschnitt 7.1)
- `.ps1` muss UTF-8 mit BOM bleiben (Abschnitt 7.3)

### Technische Umgebung (Lernprojekt — bewusst dokumentiert)

Dies ist ein AI-Coding-Lernprojekt; die eingesetzte Toolchain gehört daher
ebenso zur Historie wie der Code selbst:

- **LLM (lokal):** `unsloth/Qwen4-35B-A3B-GGUF/Qwen4-35B-A3B-UD-Q4_K_XL`
  (Quantisierung Q4_K_XL)
- **LLM-Host:** LM Studio (lokale Inferenz, kein Cloud-Dienst)
- **Coding Agent:** Kimi Code 1.6.0.0