# HUMAN.md — Persönliches Lerntagebuch

Die persönlichen Erkenntnisse des Nutzers aus den Mini-Retros
(Interstitial Journaling, siehe `AGENTS.md` → Session-Workflow).
Neueste Einträge oben. Jeder Eintrag besteht aus: Datum, einer
Zusammenfassung des Tages (von der KI erstellt) und den Erkenntnissen
des Nutzers aus dem Abschluss-Gespräch.

---

## 2026-12-13

**Zusammenfassung des Tages (von der KI zusammengetragen):**

UI-Prototyp-Runde: Aus der Scribble-Zeichnung entstand in mehreren
Feinschliff-Schritten `UI-Prototype.ps1` — Menüleiste, SINGLE/BATCH-Tabs,
SHOW/HIDE-CONFIG-Konfigurationsbereich, Processing Queue mit Play/Pause-
Steuerung und LIVE VIEW. Der Prototyp wurde vom Nutzer abgenommen. Dazu:
`Docs/PLAN.md` neu sortiert (Feature 1 = Merge + echte yt-dlp-Anbindung,
2 = Versions-Management, 3 = Test-Infrastruktur, 4 = Config-Integration;
alle weiteren Features umnummeriert), `Docs/CHANGELOG.md` mit der
UI-Zusammenfassung erweitert, `Docs/ARCHITEKTUR.md` um Abschnitt 11
(Prototyp-Aufbau und Design-Entscheidungen) ergänzt. Neu in den
Arbeitsregeln: halb-automatisierter Release-Schritt (Versions-Boost +
README-Update, nur auf Nutzer-Freigabe) und Interstitial Journaling.

**Statistik des Tages:**

| Kennzahl | Wert |
|---|---|
| Generierte Tokens | 603.734 |
| Ø Tokens/Task | 760 |
| Ø Geschwindigkeit | 198,0 t/s |

**Meine Erkenntnisse (aus dem Abschluss-Gespräch / Mini-Retro):**

- **Versteckte Konfiguration lohnt sich zu hinterfragen:** Ich nutze Kimi Code
  1.7.0.0 mit Qwen4-35B-A3B-UD-Q4_K_XL in LM Studio bei ~102k Token Context.
  Mir ist aufgefallen, dass der Context im Coding Agent immer öfter
  zusammengefasst („compact") wurde — schon bei weniger als 50% des
  verfügbaren Fensters. In der Kimi-Code-Oberfläche gibt es dafür keine
  Einstellung; mit Hilfe von Google KI bin ich in der Konfigurationsdatei
  (`C:\Users\***\.kimi-code\config.toml`) auf `[loop_control]` gestoßen:

  ```toml
  [loop_control]
  # Prozentualer Schwellenwert für Auto-Compact (Wert zwischen 0.5 und 0.99, Standard: 0.85)
  compaction_trigger_ratio = 0.85

  # Reservierte Tokens für die Antwortgenerierung (Standard: 50000)
  reserved_context_size = 15000
  ```

  Beides griff während der Laufzeit ohne Neustart — deutlich längere Sessions
  ohne Zusammenfassung, ohne Qualitätsnachteil.
  **Learning:** Nur weil eine Software eine hohe Versionsnummer hat und schon
  länger verfügbar ist, heißt es nicht, dass jedes Feature perfekt funktioniert.
  Wie oft lohnt es sich, die KI zu fragen, um versteckte Konfiguration zu
  finden, die nur in der Doku des Herstellers irgendwo versteckt liegt.
- **Scribbles sind ein Ankerpunkt — auch wenn das Tool nicht ideal ist:**
  Ich habe die UI-Scribbles in Excalidraw gemalt (kostenlos, wirklich top) —
  für die spätere Verwendung mit dem Modell war das Tool aber fast völlig
  nutzlos, das Meiste lief dann über Beschreiben. Dennoch war die Zeit mit den
  Scribbles nicht vergebens: Sie gaben mir im ganzen Prozess einen Ankerpunkt,
  an dem ich mich orientieren und mir die UI besser vorstellen konnte,
  bevor sie gebaut wurde — besonders wertvoll, wenn man wie ich sonst keine
  Windows-UIs baut.
  **Beim nächsten Mal:** ein anderes UI-Scribble-Tool mit realistischeren
  UI-Elementen verwenden; die Funktionsweise lässt sich allerdings vermutlich
  nicht besser grafisch beschreiben als anhand eines Prototyps plus
  Texteingabe direkt im Kontextfenster.