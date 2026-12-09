# Changelog — yt-dlp-snugui (yt-dlp Download-GUI)

Alle relevanten Änderungen am Projekt. Format orientiert sich an
[Keep a Changelog](https://keepachangelog.com/de/1.1.0/), Versionierung nach
[SemVer](https://semver.org/lang/de/).

## [Unreleased]

### Hinzugefügt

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

- **Test-Infrastruktur & Test-Richtlinien** (Fundament, VOR der UI-Arbeit)
- UI-Überarbeitung & Layout-Definition (inkl. Fix: „Liste leeren" wird verdeckt)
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
  die meisten Config-Keys feststehen (PLAN.md Feature 17)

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