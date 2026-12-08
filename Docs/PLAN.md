# Roadmap: yt-dlp-snugui

Stand: 2026-12-08 · **MVP abgeschlossen & vom Nutzer abgenommen** (alle Tests bestanden)

> **➡️ Nächster Schritt: GitHub-Anbindung** — lokales `git init` + `.gitignore` +
> erster Commit, dann Remote anlegen und pushen (Details + Checkliste in der
> Git-Sektion unten; Verzeichnis-Umbau ist erledigt, nur die Config-Pfade
> sind noch alt).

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
> Skript („yt-dlp Download-GUI") kommt erst mit der UI-Überarbeitung (Feature 1).

> Architektur, Ist-Zustand und die Erkenntnisse aus der Umsetzung (inkl. der beiden
> Fehlerbilder SABR-Formatfehler und PS-5.1-Crash) stehen in **`ARCHITEKTUR.md`** —
> dort auch die Test-Methodik für Erweiterungen. Dieses Dokument enthält nur noch,
> was für die nächsten Schritte relevant ist.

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

### 1. UI-Überarbeitung & Layout-Definition ⭐⭐⭐⭐⭐

**Status:** GRUNDLEGEND für alle weiteren Features

**Aufgabe:**
- Grundsätzliches Definieren, welche GUI-Teile wo platziert werden sollen
- Dokumentation in **ARCHITEKTUR.md** (Abschnitt "GUI-Layout-Definition")
- Bei jeder Feature-Planung: **Abfrage** — "Wie beeinflusst das Feature das GUI-Aussehen?"
- Layout-Regeln sollten konsistent bleiben (Radio-Buttons für Modi, Dropdowns für Optionen, etc.)

**Bekannter Fehler (beim Start):**
- Die Schaltfläche **„Liste leeren"** (rechter Button-Stack neben der Queue-Liste) wird
  beim Start von der darunterliegenden Aktionszeile („Download starten" / „Stopp" /
  „Fertige entfernen" / Fortschrittsbalken) **verdeckt** — siehe Screenshot vom 06.12.2026
- Vermutliche Ursache: `$queueButtons` (FlowLayoutPanel, `AutoSize`/`GrowAndShrink`)
  wird vom TableLayoutPanel nicht genug Höhe zugeteilt; die dritte Schaltfläche
  („Liste leeren") fällt aus dem Sichtbereich / wird übermalt (Yt-dlp-gui.ps1 ~Z. 427–446
  und ~Z. 450–469)
- Fix zusammen mit der UI-Überarbeitung einbauen (Layout neu aufsetzen → Fehler verschwindet mit)

**Allgemeines Akzeptanzkriterium (gilt für ALLE künftigen UI-Änderungen):**
- **GUI-Elemente dürfen niemals beim Verkleinern, Maximieren/Wiederherstellen oder
  erneuten Anzeigen der GUI ausgeblendet, abgeschnitten oder überlagert werden**
- Test bei jeder UI-Änderung: Fenster auf **Mindestgröße** verkleinern, maximieren,
  wiederherstellen — alle Bedienelemente müssen sichtbar und erreichbar bleiben
- Vermeidung: Docking/Anchor/AutoSize statt fester Koordinaten; keine Überlappung
  von Panels; mindestens eine dokumentierte **Mindestfenstergröße** (`MinimumSize`)

**Vorteil:** Verhindert UI-Chaos bei weiteren Erweiterungen; alle Entwickler wissen, wo was hingehört.

---

### 2. Clipboard-Monitoring ⭐⭐⭐⭐⭐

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
  übernommen — Details in Feature 7 (Clips / Zeitbereiche)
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

### 3. Schnell-Download (Quick Download) ⭐⭐⭐⭐⭐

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

**Abhängigkeit:** Keine (kann sofort nach UI-Überarbeitung gebaut werden)

**Nutzen:**
- **Maximaler Komfort:** URL einfügen → 1 Klick → sofortiger Download
- Weniger Klicks für den häufigsten Fall (einzelne Datei)
- Queue bleibt für Batch-Downloads (Textdatei)

---

### 4. Thumbnail-Optionen ⭐⭐⭐⭐

**Features:**
- `--write-thumbnail` — Thumbnail als separate Bilddatei speichern
- `--embed-thumbnail` — Thumbnail in MP3/MP4 einbetten (Cover-Art)
- **Frage:** Ist das auch für MP3s möglich? → **Ja**, yt-dlp unterstützt das via `--embed-thumbnail`

**UI:**
- Checkbox "Thumbnail einbetten" / "Thumbnail speichern"
- Optional: Thumbnail-Format-Auswahl (jpg/png)

**Nutzen:** Professionellere Audiosammlung mit Album-Art; schöner in Musikplayern

---

### 5. Binary-Check & Auto-Download beim Start ⭐⭐⭐⭐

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
- **Feature 10 (yt-dlp Self-Update):** gleiche Start-Prüfstelle und Infrastruktur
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

### 6. Kontextmenü (Rechtsklick auf Queue-Einträge) ⭐⭐⭐⭐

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

### 7. Clips / Zeitbereiche ⭐⭐⭐⭐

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
- **Regel:** Beim Einfügen einer Clipboard-URL (Feature 2) wird `t=<Sekunden>`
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

### 8. Kapitel-Splitting ⭐⭐⭐⭐

**Features:**
- `--split-chapters` — Video in einzelne Kapitel-Dateien aufteilen
- Optional: `--paths` für benutzerdefinierte Ordner (z.B. `%(chapter_title)s/`)

**UI:**
- Checkbox "Nach Kapiteln aufteilen"
- Optional: Ordner-Template-Feld (z.B. `%(title)s/%(chapter_title)s.%(ext)s`)

**Nutzen:** Lange Tutorial-Videos, Hörbücher, Courseware

---

### 9. Playlist-Modus ⭐⭐⭐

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

### 10. yt-dlp Self-Update ⭐⭐⭐

**Features:**
- Button "yt-dlp aktualisieren" → `yt-dlp -U` ausführen
- **Start-Prüfung (gleiches Scan-Fenster wie Feature 5 Binary-Check):** Beim GUI-Start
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
- Download + Fortschritts-Dialog: **Infrastruktur aus Feature 5 wiederverwenden**
  (gleiches Start-Prüffenster, gleicher Download-Mechanismus)
- YouTube bricht regelmäßig wegen yt-dlp-Altern → häufige Updates sind kein
  Nice-to-have, sondern erhalten die Funktionalität

**Aufwand:** S–M (GitHub-Abfrage + Dialog + Config-Keys sind klein; der aufwendige
Teil — Download mit Fortschritt — kommt aus Feature 5)

**Nutzen:** Immer aktuelle yt-dlp-Features + Bugfixes; funktioniert weiterhin,
auch wenn YouTube die alten Versionen aushebelt

---

### 11. Besserer Fehlerdialog ⭐⭐⭐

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

### 12. Toast-Benachrichtigungen (Fertig-Meldung) ⭐⭐⭐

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
    alle Config-Werte gesammelt) ist als eigene Feature-Idee notiert → Feature 15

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

### 13. Drag & Drop (URLs ins GUI ziehen) ⭐⭐

**Features:**
- URLs direkt aus Browser in GUI-Fenster ziehen
- Automatisch in Textfeld einfügen

**Technik:**
- `AllowDrop = $true` auf Textfeld
- `DragEnter` / `DragDrop` Events
- `e.Data.GetData([System.Windows.Forms.DataFormats]::UnicodeText)`

**Nutzen:** Komfortabler als Copy-Paste

---

### 14. Weitere Audioformate ⭐⭐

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

### 15. Dark Mode / Theme ⭐⭐

**Features:**
- Dunkles Farbschema (aktuell: helles Windows-Standard-Look)
- Umschaltbar in Einstellungen

**Technik:**
- `System.Windows.Forms.VisualStyles` anpassen
- Oder: Manuelle Farbzuweisung an Controls
- **Hinweis:** WinForms hat kein eingebautes Dark Mode (im Gegensatz zu WPF)

**Nutzen:** Modernerer Look, angenehmer bei dunkler Umgebung

---

### 16. Einstellungs-Dialog (GUI-Konfiguration) ⭐⭐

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
hinterher adaptive Anpassungen bekommen. Voraussetzung: nach der UI-Überarbeitung
(Feature 1), damit er ins neue Layout passt

**Nutzen:** auch Nicht-Techniker kommen an alle Einstellungen; GUI bleibt übersichtlich,
weil alles hinter einem Button liegt

---

### 17. Mehrsprachigkeit (i18n) ⭐⭐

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

### 18. Parallele Downloads ⭐ (niedrigste Priorität)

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

### 19. Erweiterter Metadaten-Export ⭐ (Use-Case unklar)

**Features:**
- `--write-info-json` — Metadaten als `.info.json` speichern
- Checkbox "Metadaten speichern"

**Mögliche Use-Cases:**
- Database für spätere Suche
- Backup der Video-Informationen
- Integration mit anderen Tools

**Status:** **Use-Case noch unklar** — bei Bedarf später umsetzen

---

### 20. Download-Verlauf / Archiv ⭐ (nur zur Übersicht)

**Features:**
- **Nicht** zum Verhindern von Duplikaten (yt-dlp macht das selbst via `--download-archive`)
- **Sondern:** timeline-artige Übersicht "Welche Dateien wurden wann heruntergeladen?"
- Persistiert in **JSON-Datei** (statt Text-Datei, für bessere Struktur)

**UI:**
- Tab oder Dialog "Verlauf" mit Zeitleiste
- Filter nach Datum, Modus (Audio/Video), etc.

**Nutzen:** Übersichtliche Historie, Statistik ("Wie viele GB pro Monat?")

---

## Qualitätsziele (gelten für JEDES Feature, keine einzelnen Features)

### Automatisierte Tests

**Warum:** Das Projekt wird über viele Sessions hinweg (teils KI-gestützt) weiterentwickelt.
Ohne Tests kann jede Änderung unabsichtlich kaputt machen, was vorher lief — besonders
kritisch, wenn die KI Code aus früheren Sessions nicht mehr im Kontext hat.

**Grundvoraussetzung — testbare Architektur:**
- Kernlogik von WinForms **entkoppeln**: reine Funktionen (Argument-Builder,
  Config-Lesen/Schreiben, URL-Erkennung, Namens-Templates) müssen ohne GUI testbar sein
- Aktueller Gegenpunkt: `New-YtDlpArguments` in `SnugUI.ps1` ist bereits eine
  gute Ausgangsbasis — sie ist nur noch auszulagern/entkopplern

**Was getestet wird (Kandidaten, PS 5.1-kompatibel):**
| Bereich | Testidee |
|---|---|
| `New-YtDlpArguments` | Für jeden Modus (Audio/Video/später Playlist/Clips) die erwarteten Argumente prüfen |
| Config | Schreiben → Lesen → Round-Trip; fehlende Keys → Defaults |
| URL-Erkennung | Gültige/ungültige URLs (Basis für Clipboard-Monitoring + Drag&Drop) |
| Namens-Templates | Presets ("einfach" etc.) → erwarteter Dateiname |
| Cookie-Warnung | Schwellwert `cookieWarnDays` → Warn-Stufen |
| yt-dlp-Integration (optional, Netzwerk) | `--simulate`-Dry-Run gegen bekannte URL — prüfen, dass der Aufruf durchgeht |

**Test-Framework — zwei Optionen:**
1. **Pester** (Standard für PowerShell-Tests, `Invoke-Pester`) — externe Modul-
   Abhängigkeit, aber etabliert und mächtig; läuft offline
2. **Schlanker Eigen-Harness** (z.B. `tests\Run-All.ps1` mit eigenen
   `Assert-Equal`-Funktionen) — keine Abhängigkeit, weniger Features

→ Entscheidung bei der ersten Umsetzungs-Session (Nutzer-Wunsch einholen)

**Struktur:**
```
yt-dlp-snugui\
├── tests\
│   ├── Run-All.ps1              ← ein Befehl, alle Tests
│   ├── Test-YtDlpArguments.ps1
│   ├── Test-Config.ps1
│   └── ...
```

**Prozess-Regeln (wichtig für KI-Sessions):**
- **Nach jeder Code-Änderung:** `tests\Run-All.ps1` ausführen — muss grün sein
- **Jedes neue Feature** bekommt Tests für seine Kernlogik mitgeliefert
- **UI-Verhalten** (Layout, keine verdeckten Elemente, Mindestgröße) ist in PS 5.1
  schwer zu automatisieren → **manuelle Checkliste** als Ergänzung:
  `tests\UI-Checkliste.md` (Fenster verkleinern/maximieren, alle Buttons sichtbar, …
  — inkl. Akzeptanzkriterium aus Feature 1)
- Tests sind **Doku**: sie zeigen jeder künftigen Session (Mensch oder KI), welches
  Verhalten garantiert ist

**Aufwand:** XS–S für den Anfang (2–3 Testdateien + Runner); wächst mit den Features

---

### Versionsverwaltung mit Git (+ GitHub, sobald Zugang besteht)

**Warum:** Jede KI-Session startet ohne Gedächtnis — die Git-Historie ist das
Gedächtnis des Projekts. Außerdem: Rückgängig machen, Zwischenstände sichern,
und (Ziel) andere Menschen zum Projekt ziehen, die z.B. übersetzen oder Features
beitragen.

**Status (2026-12-08):** ⏳ **NÄCHSTER SCHRITT.** Verzeichnis-Umbau ist abgeschlossen:
Projekt liegt in `E:\Projekte\Development\yt-dlp-snugui\`, Code im **Root**,
Doku in **`Docs/`** (früher `Test1/YT-DWL/`). Git ist lokal **noch nicht
initialisiert**, `.gitignore` fehlt noch. GitHub-Konto/Zugang: siehe Checkliste unten.

**Was ins Repo gehört:**
- `AGENTS.md` (Root), `Docs/PLAN.md`, `Docs/ARCHITEKTUR.md`, `Docs/CHANGELOG.md`,
  `Docs/yt-dlp.README.md` (Doku/Referenz)
- `SnugUI.ps1`, `SnugUI.bat`, `example.txt` (Code, Root)
- `tests/` (sobald vorhanden)
- `.gitignore` (siehe unten)
- `AGENTS.md` (Root), `Docs/` (PLAN, ARCHITEKTUR, CHANGELOG, yt-dlp.README)

**Was NIEMALS ins Repo gehört:**
- ⛔ **`cookies.txt`** — enthält aktive Browser-Session-Tokens! (Sicherheitsrisiko,
  auch in einem öffentlichen Repo nie committen)
- ⛔ **Große Binaries** in `bin/` (`yt-dlp.exe`, `ffmpeg.exe`, `ffprobe.exe`,
  `deno.exe` — zusammen ~400 MB): gehören nicht in Git. stattdessen:
  `setup.ps1`-Skript bzw. Feature 5 (Auto-Download), das die Binaries von den
  offiziellen Quellen herunterlädt (Versionsstand dokumentieren)
- ⛔ `SnugUI.log`, `Downloads/` — Laufzeitdaten
- ⚠️ `SnugUI.json` — enthält lokale Absolute Pfade des Nutzers →
  nicht committen; stattdessen `SnugUI.example.json` mit Beispielpfaden

**Vorgeschlagener `.gitignore` (angepasst an die neue Struktur):**
```
cookies.txt
bin/
Downloads/
*.log
SnugUI.json
```

**Commit-Disziplin (auch für KI-Sessions):**
- Am **Ende jeder Session / jedes Milestones** committen — kleine, beschreibende Messages
  (z.B. „Feature: Clipboard-Monitoring", „Fix: Liste-leeren-Button verdeckt")
- Vor dem Commit: Tests grün (siehe Qualitätsziel „Automatisierte Tests")

**Verzeichnis-Umbau (Migration) — Status: ERLEDIGT (Stand 2026-12-08):**

Erledigt: `Test1/YT-DWL/` → `yt-dlp-snugui/` (Code im Root, Doku in `Docs/`,
`src/` wieder entfernt) ✅ · Name final: **`yt-dlp-snugui`** ✅

Restpunkte aus der Migration:
- [x] `SnugUI.config.json`: Absolute Pfade in `defaultAudioFolder`/
  `defaultVideoFolder` auf den neuen Root-Pfad korrigiert (08.12.2026)
- [x] Pfad-Referenzen in den Docs nachgezogen (08.12.2026: PLAN.md,
  ARCHITEKTUR.md, CHANGELOG.md, AGENTS.md aktualisiert)
- [x] Programm-Dateien umbenannt: `SnugUI.ps1`, `SnugUI.bat`,
  `SnugUI.config.json`, `SnugUI.log` (08.12.2026) — interne Referenzen im
  Skript + der .bat mitgezogen
- [x] Testlauf: BOM-Check (`efbbbf`), Syntax-Check, `-SelfTest` → Exit 0
  (08.12.2026, nach dem Umbenannen)
- [x] Fremdbinaries nach `bin/` verschoben: `yt-dlp.exe`, `ffmpeg.exe`,
  `ffprobe.exe`, `deno.exe` (08.12.2026) — Skript-Pfade (`BinDir`,
  `--ffmpeg-location`, `--js-runtimes`, PATH) mitgezogen; Tests grün.
  `cookies.txt` bleibt im Root (nutzerspezifisch, eigene Entscheidung)
- [x] Config umbenannt: `SnugUI.config.json` → `SnugUI.json` (08.12.2026) —
  `$ConfigPath` im Skript + Docs mitgezogen; Tests grün. Manueller GUI-Test
  des Nutzers: erfolgreich (08.12.2026, vor dem Umbenennen der Config)
- [ ] GUI-Start per Doppelklick auf `SnugUI.bat` — vom Nutzer abnehmen
  (nach der Config-Umbenennung: einmal gegenprüfen, dass die bestehende
  `SnugUI.json` gelesen und keine frische Config mit Defaults erzeugt wurde)
  (erwartet: frische Config wird mit korrigierten Pfaden gelesen, Downloads
  landen in `yt-dlp-snugui\Downloads\…`)

**GitHub-Schritte (der eigentliche nächste Schritt):**
- [x] Repo-Name final: **`yt-dlp-snugui`** (entschieden 2026-12-07; Prüfung auf
  GitHub ergab keine Namenskollisionen)
- [ ] GitHub-Konto vorhanden/anlegen
- [ ] `.gitignore` anlegen (siehe Vorschlag oben)
- [ ] `git init` + erster Commit mit der sauberen Struktur
- [ ] Remote anlegen (`git remote add origin …`) + `git push` —Repo **privat**
  zum Start, später ggf. öffentlich für Community-Beiträge
- [ ] Danach Kimi-Session mit neuem Pfad/Klon neu starten — die `AGENTS.md`
  wird dann automatisch geladen und übergibt das Projektwissen

**Wichtig:** Der Umbau muss NICHT innerhalb einer Session passieren. Das Projektwissen
liegt vollständig in den `.md`-Dateien (AGENTS.md, PLAN.md, ARCHITEKTUR.md,
CHANGELOG.md) — jede KI, die das Verzeichnis ausliest, findet den Zustand und die
Roadmap wieder. Das ist ein zentrales Learning dieses Projekts.

**Aufwand:** XS für lokales `git init` + `.gitignore` + erster Commit;
S für das `setup.ps1`-Binary-Download-Skript; XS für den Verzeichnis-Umbau
(vom Nutzer manuell, ~15 Minuten)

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