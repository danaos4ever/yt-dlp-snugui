# Architektur: yt-dlp-snugui

Stand: 2026-12-06 · Status: **MVP vom Nutzer abgenommen** (alle Akzeptanztests bestanden,
inkl. echter YouTube-Downloads mit Cookies)

Dieses Dokument beschreibt den **Ist-Zustand** der Implementierung plus die Erkenntnisse
aus dem Umsetzungsprozess — die Referenz für zukünftige Erweiterungen.
Die Roadmap (was als Nächstes kommen soll) steht in `PLAN.md`.

---

## 1. Überblick & Dateistruktur

PowerShell-Skript mit Windows-Forms-GUI, das `yt-dlp.exe` im Hintergrund aufruft.
Eine einzige `.ps1`-Datei, kein externes Framework, keine Installation nötig.

```
yt-dlp-snugui/
├── AGENTS.md                    ← Arbeitsregeln für KI-Agenten
├── Docs/
│   ├── PLAN.md                  ← Roadmap / nächste Schritte
│   ├── ARCHITEKTUR.md           ← dieses Dokument
│   ├── CHANGELOG.md
│   └── yt-dlp.README.md         ← Referenz: offizielles yt-dlp-README (für Agenten
│                                   beim Nachschlagen; für Endnutzer keine Lese-Doku)
├── SnugUI.ps1               ← Hauptskript (GUI + Logik), UTF-8 mit BOM, ~1056 Zeilen
├── SnugUI.bat               ← Doppelklick-Starter (-STA -ExecutionPolicy Bypass)
├── example.txt                  ← Beispieldatei für „Aus Datei laden…"
├── SnugUI.json              ← Einstellungen (wird beim ersten Start erzeugt; kein Git)
├── SnugUI.log               ← Laufzeit-Log (dt. Umlaute, Zeitstempel pro Zeile; kein Git)
├── bin/                         ← Fremdbinaries, vom Nutzer unsichtbar „verpackt" (kein Git)
│   ├── yt-dlp.exe               ← Download-Engine (v2026.11.23)
│   ├── ffmpeg.exe / ffprobe.exe ← Konvertierung (MP3, MP4-Recode)
│   └── deno.exe                 ← JS-Runtime für yt-dlp
├── cookies.txt                  ← YouTube-Session-Cookies (Netscape-Format; NIEMALS in Git;
│                                   bleibt im Root — nutzerspezifisch)
└── Downloads/{Musik,Videos}     ← Zielordner (kein Git)
```

Alle Pfade werden relativ zum Skript-Verzeichnis (`$PSScriptRoot`) aufgelöst →
der Ordner ist portabel. Fremdbinaries liegen in `bin/` (`$script:BinDir`);
`--ffmpeg-location` und `--js-runtimes` zeigen dorthin. Kindprozesse bekommen
den `bin/`-Ordner zusätzlich vorangestellt in `PATH` (Absicherung, dass
ffmpeg/ffprobe/deno immer gefunden werden).

**Cookie-Regel:** Der Inhalt von `cookies.txt` wird vom Skript **nie** gelesen oder
angezeigt — nur das Datei-*Alter* wird geprüft und farbcodiert angezeigt
(Schwellwert einstellbar, Default 30 Tage). Re-Export manuell per Browser-Extension.

## 2. GUI-Aufbau (Fenster „yt-dlp Download-GUI")

Von oben nach unten:

1. **Modus** — Radio: `Audio (MP3)` / `Video`
2. **Quellen** — Textfeld (eine URL pro Zeile) + Button `Aus Datei laden…`
3. **Ziel** — aktueller Zielordner + `Durchsuchen…`; Default je Modus aus den Einstellungen
4. **Namensschema** — Dropdown `Einfach / Kanal / Datum / Frei` (+ Template-Feld nur bei „Frei")
5. **Optionen** — Video: Auflösungs-Dropdown, CRF-Checkbox (0–51), MP4-Recode-Checkbox ·
   beide Modi: `Robust-Modus`-Checkbox (Default an)
6. **Cookie-Status** — Alter + Farbcode, Klick öffnet den Ordner
7. **Warteschlange** — ListView (`#`, `URL`, `Status`: wartend → läuft → fertig/Fehler/abgebrochen)
8. **Fortschritt & Log** — Fortschrittsbalken (echte Prozentwerte aus yt-dlp-Ausgabe) +
   auto-scrollendes, schreibgeschütztes Log-Textfeld (= „Terminal-Ausgabe")
9. **Kopf/Fuß** — `Einstellungen…`-Dialog; Statusleiste mit yt-dlp-Version + Queue-Zählung
10. **Aktionen** — `Download starten`, `Stopp` (bricht laufenden Download **und** Queue ab),
    `Fertige entfernen`

## 3. yt-dlp-Aufrufkonstruktion (`New-YtDlpArguments`)

**Immer** (jeder Aufruf):

```
--cookies "<skriptordner>\cookies.txt"   -4
--ffmpeg-location "<skriptordner>\bin"   --js-runtimes deno:<skriptordner>\bin\deno.exe   --newline
```

**Modus Audio:** `-x --audio-format mp3 --audio-quality 0`

**Modus Video:** `--recode-video mp4` (wenn aktiv, Default an) · Auflösung ≠ Beste:
`-S "res:<höhe>"` · CRF aktiv: `--postprocessor-args "VideoConvertor:-crf <wert>"`

**Robust-Modus:** `--extractor-args "youtube:player_client=android,web,tv,visionos,mweb"`
+ `--retries 50` — Details zum SABR-Hintergrund in Abschnitt 7.1.

**Mechanik:**
- **Eine URL pro yt-dlp-Prozess** → sauberer Status je Queues-Eintrag, keine `-a`-Tempdateien,
  keine Kommandozeilen-Limits. Bewusst **keine parallelen Downloads** (Bot-Detection-Risiko).
- Prozess startet mit `WorkingDirectory = Zielordner`; das `-o`-Template ist damit relativ.
- Manuelles Quoting über `ConvertTo-WinArg` (.NET Framework kennt kein
  `ProcessStartInfo.ArgumentList`; Templates/URLs enthalten Leerzeichen und `%`).

## 4. Namensschemata (`Get-OutputTemplate`)

| Preset | Template | Beispielergebnis |
|---|---|---|
| Einfach | `%(title)s.%(ext)s` | `Ziel\Titel.mp3` |
| Kanal | `%(channel)s/%(channel)s - %(title)s.%(ext)s` | `Ziel\Kanal\…mp3` |
| Datum | `<yyyyMMdd>/%(title)s.%(ext)s` — Datum berechnet **PowerShell** zur Laufzeit | `Ziel\20261206\Titel.mp3` |
| Frei | nutzerdefiniertes Template unverändert | frei |

> yt-dlp kennt kein `%(autodate)s` (gegen README v2026.11.23 geprüft) — der Datums-Ordner
> wird deshalb im Skript eingesetzt.

## 5. Prozess-Handling & Output-Pumping ⚠️ wichtigste Erkenntnis

Start über `System.Diagnostics.Process`: `RedirectStandardOutput/Error = $true`,
`StandardOutputEncoding = UTF8` (Umlaute), `UseShellExecute = $false`.

**Die Falle (hat den MVP-Release gekostet, s. 7.2):** Die naheliegende Lösung —
`add_OutputDataReceived`/`add_ErrorDataReceived`/`add_Exited` mit ScriptBlock-Delegaten +
`BeginOutputReadLine()` — **killt PowerShell 5.1 stumm**, sobald die Events auf
Threadpool-Threads feuern (kein Fehler im Log, Fenster verschwindet; im Task-Manager nur
kurzer Netzwerk-Ausschlag).

**Die Lösung (aktuell/implementiert):**
- Nach `$proc.Start()` nur `ReadLineAsync()`-Tasks starten (`$script:OutTask`/`$script:ErrTask`)
- Abarbeitung in `Pump-ProcessOutput`, aufgerufen vom **400-ms-UI-Timer** → läuft immer auf
  dem UI-Thread, keine Cross-Thread-Probleme
- UI-Updates ausschließlich via `BeginInvoke`
- Fortschritt: Regex `\[download\]\s+(\d+[.,]?\d*)%` auf Logzeilen → Fortschrittsbalken

**Fehler & Stopp:**
- Exit-Code ≠ 0 → Eintrag = `Fehler`, Queue arbeitet mit dem nächsten Eintrag weiter
- `Stopp`: `taskkill.exe /F /T /PID <pid>` beendet yt-dlp **inkl. ffmpeg-Kindprozessen**
  (keine verwaisten Prozesse); `$script:CanceledCurrent` verhindert, dass der abgebrochene
  Lauf als „fertig" gilt

## 6. Einstellungen & Persistenz (`SnugUI.json`)

Beim ersten Start mit Defaults erzeugt; gespeichert bei jeder Änderung und beim Beenden
(`ConvertTo-Json`/`ConvertFrom-Json`, PS-5.1-kompatibel). Unbekannte Felder in alter Config
werden igniniert → Defaults greifen (vorwärtskompatibles Laden).

| Feld | Default |
|---|---|
| `defaultAudioFolder` / `defaultVideoFolder` | `<skriptordner>\Downloads\Musik` / `…\Videos` |
| `namingPreset` / `customTemplate` | `einfach` / `""` |
| `robustMode` | `true` |
| `cookieWarnDays` | `30` |
| `videoResolution` | `best` |
| `videoCrfEnabled` / `videoCrf` | `false` / `30` |
| `recodeMp4` | `true` |

## 7. Erkenntnisse aus der Umsetzung (Fehlerbilder → Lösungen)

### 7.1 YouTube SABR-only-Experiment (Formatfehler beim Download)

**Bild:** `WARNING: Some android client https formats have been skipped as they are missing
a URL … SABR-only streaming experiment` + `ERROR: Requested format is not available`.

**Ursache:** YouTube spielt für die Clients `android` und `web` zeitweise nur noch
SABR-Streams ohne Download-URL aus (yt-dlp-Issue #12482). Der Robust-Modus setzte
ursprünglich genau diese zwei Clients fest (Übernahme aus den Nutzer-Beispielen in
`example.txt`) → nichts verfügbar.

**Fix:** Erweiterte Client-Kette `android,web,tv,visionos,mweb` — die ersten beiden bleiben
bevorzugt (Robust-Absicht), `tv`/`visionos`/`mweb` greifen als Fallback ein.

**Für Erweiterungen wichtig:** Die SABR-WARNING kann künftig **harmlos im Log stehen**,
solange danach Formate gefunden werden. Nur wenn gar kein Format kommt, ist ein neuer
Fallback-Client nötig — prüfen mit `--list-formats` bzw. einem anderen Client in der Kette.
Auch für neue Modi (Playlist/Clips) gilt: nie nur `android,web` erzwingen.

### 7.2 Stummer Crash beim Download-Klick (PS 5.1 Event-Handler-Falle)

**Bild:** .NET-Fehlerdialog („ListViewItem … kann nicht verglichen werden"), Fenster
verschwindet ~2–3 s nach Klick auf „Download", keine eigene Fehlermeldung.

**Ursache/Lösung:** siehe Abschnitt 5 — Process-Events mit ScriptBlock-Delegaten sind auf
PS 5.1 tabu; stattdessen `ReadLineAsync` + UI-Timer-Pump. **Regel für alles Asynchrone in
diesem Skript: Logik nur im UI-Thread (Timer/`BeginInvoke`) laufen lassen.**

### 7.3 Sonstiges

- `%(autodate)s` existiert nicht in yt-dlp → Datumsordner per PowerShell (Abschnitt 4)
- PS 5.1 ohne BOM = ANSI-Annahme → deutsche Umlaute in GUI-Labels zerfallen; Datei **muss**
  UTF-8 mit BOM bleiben (nach jedem Edit prüfen!)

## 8. Technik-Restriktionen (PowerShell 5.1)

- Keine `??`-/Ternary-Operatoren, kein `ForEach-Object -Parallel`, kein `ArgumentList`
- WinForms via `Add-Type -AssemblyName System.Windows.Forms` + `System.Drawing`
- Starter erzwingt **STA**: `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File …`
- `.ps1` als **UTF-8 mit BOM** speichern (PS 5.1 sonst ANSI)

## 9. Test-Methodik (Bewährte Checks für Erweiterungen)

Nach jeder Änderung an `SnugUI.ps1` in dieser Reihenfolge:

1. **BOM-Check:** `head -c 3 SnugUI.ps1 | xxd -p` → muss `efbbbf` liefern
2. **Syntax-Check:** `[System.Management.Automation.PSParser]::Tokenize(...)` via
   `powershell.exe -NoProfile -Command` (in Git Bash `$` doppelt escapen: `\$`)
3. **SelfTest:** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File SnugUI.ps1 -SelfTest`
   → prüft die Argument-Konstruktion headless gegen eine Prüfliste, Exit 0 erwartet
4. **GUI-Autotest** (bei Änderungen an Prozess-Logik/GUI): Skript nach `_autotest_tmp.ps1`
   kopieren und per Injection-Vorlage vor `[void]$form.ShowDialog()` einen WinForms-Timer
   einfügen, der `Add-SourcesFromText '<url>'` + `$btnStart.PerformClick()` auslöst;
   im Hintergrund starten, nach ~30 s `SnugUI.log` und Zielordner prüfen, Testfenster
   per `Stop-Process` killen (Hintergrund-Task meldet dann „failed" — erwartet), Temp löschen.

Echte YouTube-Downloads mit Cookies sind der Nutzer-Testabschnitt; als kleines Testvideo
hat sich `https://www.youtube.com/watch?v=i7XdavaN-k8` (~280 KB) bewährt.

## 10. Nicht-Ziele (bewusst, v1)

Kein yt-dlp-Self-Update, kein Download-Verlauf/Archiv, keine Benachrichtigungen,
kein Drag&Drop, keine Mehrsprachigkeit, keine parallelen Downloads.