# AGENTS.md — Arbeitsregeln für KI-Coding-Agenten

Projekt: **yt-dlp-snugui** (Name final, entschieden 2026-12-07) — kleines WinForms-GUI in
einer einzigen PowerShell-Datei als Frontend für `yt-dlp.exe`. Zielgruppe: Laien —
Doppelklick genügt, keine Installation.

Struktur: Code im Projekt-Root, Doku in `Docs/`.

## Dokumentation — Lesereihenfolge für Agenten

| Datei | Zweck |
|---|---|
| **diese Datei** | Arbeitsregeln (verbindlich für jede Session) |
| `Docs/PLAN.md` | Roadmap: Features in Nutzer-Priorität, Lernziel des Projekts |
| `Docs/ARCHITEKTUR.md` | Ist-Zustand, Design-Entscheidungen, Fehlerbilder, Test-Methodik |
| `Docs/CHANGELOG.md` | Was wurde wann ausgeliefert |
| `Docs/yt-dlp.README.md` | Referenz: offizielles yt-dlp-README — für Agenten beim Nachschlagen (Optionen, Fehlerbilder); für Endnutzer bewusst keine Lese-Doku |

Regeln in dieser Datei haben Vorrang; Widersprüche gegenüber `Docs/PLAN.md`/`Docs/ARCHITEKTUR.md`
dem Nutzer melden statt still auflösen.

**`Docs/PLAN.md` hat ein Inhaltsverzeichnis** (`## Inhaltsverzeichnis`, direkt vor
„Warum es dieses Projekt gibt"): Links auf die großen Abschnitte + nummerierte Liste aller
Features mit Anker-Links. **Pflege-Pflicht:** Jede Änderung an Überschriften oder
Feature-Liste in `Docs/PLAN.md` (Hinzufügen, Erledigen/Entfernen, Umbenennen,
Umnummerieren) muss im selben Schritt im TOC nachgezogen werden. Anker-Slug nach
GitHub-Regeln (Kleinbuchstaben, Satzzeichen/Emojis raus, Leerzeichen → Bindestrich;
dadurch entstehen z. B. trailing `-` nach Emojis und doppelte `--` bei `&`/`/`).
Links in VS Code/GitHub testen, Kimi-Code-Vorschau springt nicht.

## Arbeitsweise (eiserne Regeln)

1. **Refinement vor Umsetzung.** Kein Code, bevor der Nutzer das Feature
   besprochen und freigegeben hat. „Heute nichts umsetzen" ist ein legitimer Modus.
2. **GUI-Auswirkung immer prüfen.** Vor jeder Umsetzung: Wie beeinflusst das Feature
   das GUI-Aussehen? Neue Layout-Bereiche in `Docs/ARCHITEKTUR.md` nachtragen.
   Akzeptanzkriterium UI: *Kein GUI-Element darf beim Verkleinern/Overlay verdeckt
   oder abgeschnitten werden.*
3. **Eine Datei, keine Abhängigkeiten.** Alles bleibt in `SnugUI.ps1`.
   Keine externen Module, keine NuGet-Pakete.
4. **PS 5.1 ist die Zielplattform** (auf dem Nutzerrechner, keine Wahl):
   - Keine `??`/Ternary-Operatoren, kein `ForEach-Object -Parallel`, kein
     `ProcessStartInfo.ArgumentList`, kein `-Encoding utf8BOM`-Komfort
   - `Add-Type -AssemblyName System.Windows.Forms` + `System.Drawing` für GUI
   - Starter erzwingt STA (`SnugUI.bat`)
   - **Asynchrones nur im UI-Thread:** Process-Output via `ReadLineAsync` +
     400-ms-UI-Timer-Pump; UI-Updates nur via `BeginInvoke`. ScriptBlock-Events
     (`add_OutputDataReceived` etc.) killen PS 5.1 stumm — tabu (ARCHITEKTUR 5/7.2).
5. **UTF-8 mit BOM.** `.ps1`-Dateien müssen UTF-8 **mit BOM** bleiben, sonst
   zerfallen deutsche Umlaute (PS 5.1 nimmt sonst ANSI an). Nach jedem Edit prüfen.
6. **Cookies anfassen wie Gift:** Inhalt von `cookies.txt` wird nie gelesen oder
   angezeigt — nur das Datei-Alter. Nie in Logs, nie committen.
7. **Nie nur `android,web` als YouTube-Clients erzwingen** (SABR-Fehlerbild,
   ARCHITEKTUR 7.1). Robust-Modus-Kette: `android,web,tv,visionos,mweb`.

## Git-Hygiene

- Repo: `git@github.com:danaos4ever/yt-dlp-snugui.git`, Branch `main`.
  `.gitignore` schließt aus: `cookies.txt`, `bin/` (Fremdbinaries),
  `Downloads/`, `*.log`, `SnugUI.json` (Nutzer-Einstellungen). Nur Skript,
  .bat, MD-Dateien, `.gitignore`, LICENSE.
- **Am Ende jeder Session / jedes Milestones committen** — kleine, beschreibende
  Messages mit Feature-Bezug („Feature 3: Clipboard-Monitoring",
  „Fix: Liste-leeren-Button verdeckt"); am Ende pushen.
- **Vor dem Commit: Tests grün** (siehe Abschnitt „Tests nach jeder Änderung").

## Tests nach jeder Änderung an `SnugUI.ps1`

Reihenfolge (Details + Befehle in `Docs/ARCHITEKTUR.md` Abschnitt 9):

1. BOM-Check (`efbbbf`)
2. Syntax-Check via `[System.Management.Automation.PSParser]::Tokenize`
3. SelfTest: `… -File SnugUI.ps1 -SelfTest` → Exit 0
4. Bei Prozess-/GUI-Änderungen zusätzlich: GUI-Autotest (Injection-Vorlage,
   ARCHITEKTUR 9.4). Kleines echtes Testvideo: `https://www.youtube.com/watch?v=i7XdavaN-k8`

### Test-Pflichten für den Entwicklungsprozess (`Docs/PLAN.md` Feature 1)

- Sobald die Test-Infrastruktur vorhanden ist (`tests\Run-All.ps1`), muss sie
  **nach jeder Code-Änderung grün** sein — erst dann darf committet werden
- **Jedes neue Feature** bekommt Tests für seine Kernlogik mitgeliefert
- **Änderungen an Kernlogik** (Argument-Builder, Config, URL-Erkennung,
  Namens-Templates …): die passenden bestehenden Tests **mitanpassen**, nicht
  nur die neuen Fälle abdecken
- UI-Verhalten ist manuell über `tests\UI-Checkliste.md` abzusichern, bis
  Automatisierung möglich ist

## Definition of Done (pro Änderung) — gilt immer, auch für kleine Schritte

Jede Code-Änderung ist erst „erfolgreich abgeschlossen", wenn **alle** Punkte erfüllt sind:

- [ ] BOM-Check (`efbbbf`) bestanden
- [ ] Syntax-Check via `[System.Management.Automation.PSParser]::Tokenize` ohne Fehler
- [ ] Kurzer Startlauf (Smoke-Test): Fenster öffnet, keine Fehlermeldungen in der Konsole
- [ ] **Die Änderung wurde im laufenden Zustand geprüft:** das betroffene UI-Verhalten
      wurde nach der Änderung tatsächlich ausgelöst (z.B. Toggle klicken, Fenstergröße
      ändern, Button anklicken) — „Syntax ok" allein genügt nicht
- [ ] Nur die betroffene(n) Datei(en) angefasst — keine ungefragten Nebeneffekte
- [ ] Wenn Test-Infrastruktur existiert (`tests\Run-All.ps1`): Tests grün
- [ ] Fallstricke sofort in `Docs/ARCHITEKTUR.md` nachtragen (nicht aufheben)
- [ ] Bei Feature-Abschluss zusätzlich: Checkliste „Definition of Done (pro Feature)"

## Definition of Done (pro Feature)

- [ ] Code in `SnugUI.ps1` + alle 4 Tests bestanden
- [ ] `Docs/PLAN.md`: erledigte Aufgabe **entfernen** (nicht nur abhaken — die Checkliste
      bleibt kurz und aktuell;Historisches gehört ins CHANGELOG)
- [ ] `Docs/ARCHITEKTUR.md`: neue Design-Entscheidungen, Layout-Bereiche, Config-Keys,
      neue Fallstricke nachgetragen
- [ ] `Docs/CHANGELOG.md`: Eintrag unter „Unreleased" — **Pflicht bei jeder erledigten
      PLAN-Aufgabe**, auch wenn kein Code geändert wurde (z.B. GitHub-Anbindung)
- [ ] Nutzer-Abnahme: echter Download-Test durch den Nutzer (nicht durch den Agenten)

## Release-Prozess (CHANGELOG)

- Alles zwischen den Releases sammelt sich unter `## [Unreleased]` in
  `Docs/CHANGELOG.md` — jede erledigte PLAN-Aufgabe bekommt dort einen Eintrag
  (siehe Definition of Done)
- **Releases macht der Nutzer, nicht der Agent:** Ein Release wird NICHT nach
  jeder Session gemacht, sondern erst nach mehreren Features/Fixes — und nur
  wenn der Nutzer es explizit freigibt bzw. „beauftragt". Der Agent schlägt
  höchstens vor, führt aber nie eigenständig einen Release durch
- Ein „Release" ist bei diesem Projekt eine **Papier-Handlung** (CHANGELOG-
  Versionseintrag + ggf. Git-Tag) — es wird kein Binary gebaut, kein Installer
  erzeugt; ausgeliefert wird über das Repo selbst
- Bei einem Release: Unreleased-Block wird zur neuen Version
  (`## [x.y.z] - Datum`), die gesammelten Punkte werden dort zu einer
  zusammenhängenden Versions-Beschreibung verdichtet; darunter steht wieder
  ein leerer `## [Unreleased]`-Block für die nächste Runde
- Bei einem Release gehört auch dazu (halb-automatisiert — **der Agent bereitet
  nur vor, ausgelöst und freigegeben wird ausschließlich vom Nutzer, nie
  eigenständig**): Versionsnummer in `SnugUI.ps1` hochziehen
  (`$script:AppVersion`, Schema siehe PLAN.md Feature 2), `README.md`
  aktualisieren (aktuelle Version + Zusammenfassung der letzten Änderungen aus
  dem CHANGELOG-Versionseintrag), dann CHANGELOG-Eintrag + Git-Tag
- Versionierung nach SemVer; kleine Docs-/Repo-Änderungen müssen kein Release
  auslösen, aber im Unreleased-Block dokumentiert sein

## Session-Workflow

- Session-Start: `Docs/PLAN.md` (Position der Arbeit) und bei Code-Eingriff
  `Docs/ARCHITEKTUR.md` lesen.
- Session-Ende: offene Punkte und Erkenntnisse in `Docs/PLAN.md` bzw.
  `Docs/ARCHITEKTUR.md` festhalten — nie nur im Chatverlauf.
- **Interstitial Journaling (Mini-Retro):** Nach jedem abgeschlossenen
  Arbeitsabschluss — also nach dem CHANGELOG-Eintrag und dem Push der
  Änderungen (der Nutzer nennt solche Abschlüsse künftig „Releases") — regt der
  Agent den Nutzer kurz an: *Was habe ich heute gelernt und was würde ich beim
  nächsten Mal besser machen?* Die Antworten des Nutzers landen in
  `Docs/HUMAN.md` (Tagebuch: Datum + von der KI getragene Tages-
  Zusammenfassung + persönliche Erkenntnisse des Nutzers; der Agent kann
  mit gezielten Nachfragen vertiefen). Prozess-Änderungen → diese Datei.
- Bei Kontextverlust: `Docs/ARCHITEKTUR.md` ist die Wahrheit über den Ist-Zustand,
  `Docs/PLAN.md` über die Pläne. Nicht aus dem Gesprächsgedächtnis rekonstruieren.

## Lernziel-Hinweis

Dieses Projekt ist zugleich Lernprojekt für die Arbeit mit KI-Coding-Agenten
(Detail in `Docs/PLAN.md`). Entsprechend gilt: Entscheidungen und Trade-offs
**erklären** und dem Nutzer zur Freigabe vorlegen, nicht stillbeiseitelegen.