# Plinko für CC:Tweaked 1.89

Plinko läuft auf einem Advanced Computer mit einem 3 × 3 Advanced Monitor. Es verwendet das virtuelle Guthaben deines Minecraft-Bankservers. Die Oberfläche im Spiel ist englisch. Grafik, Sounds und Ranglistenclient sind in `plinko.lua` enthalten.

## Installation

1. **Spielcomputer** – Verbinde neun Advanced-Monitorblöcke zu einer Fläche mit drei Blöcken Breite und drei Blöcken Höhe. Schließe sie oben am Computer an. Die Textgröße stellt sich automatisch auf 0,5. Das ergibt 57 × 38 Zeichen und mit den Grafikzeichen 114 × 114 Bildpunkte.
2. **Links** – Setze das Wireless Modem für Bank und Rangliste an die linke Seite. Der Bankcomputer hat die ID **6829**. Übernommen wurden der ATM-Name `casino_1`, das Protokoll `banking`, die fünfstellige PIN und das Einsatzlimit von 900 $.
3. **Rechts** – Schließe ein Wired Modem an. Verbinde es über Networking Cable mit je einem Wired Modem am Disk Drive und am Speaker. Aktiviere die Gerätemodems per Rechtsklick. Bei mehreren Geräten trage die passenden Namen in `cfg.drive` und `cfg.speaker` am Anfang von `plinko.lua` ein. Ohne Speaker läuft das Spiel stumm. Rednet darf am Spielcomputer nur links geöffnet sein.
4. **Spieldateien** – Sichere gegebenenfalls das bisherige Startprogramm. Kopiere `plinko.lua` und die `startup.lua` aus dem Hauptverzeichnis des ZIPs auf den Spielcomputer ins Hauptverzeichnis. Führe einmal ohne eingelegte Diskette `startup` aus.
5. **Bestehender Ranglistencomputer** – Verwende hier die beiden Dateien aus dem ZIP-Unterordner `Leaderboard`. Kopiere `leaderboard.lua` und die dortige `startup.lua` ins Hauptverzeichnis dieses Computers. Übernimm eigene Einstellungen für `monitor` und `trustedComputers`. Behalte `leaderboard_data` und alle Sicherungen. Starte mit `startup`. Bei aktiviertem Filter braucht die ID des Plinko-Computers eine Freigabe. Die Bank und die anderen Spiele können unverändert bleiben.

Die Rangliste läuft weiter auf dem bisherigen Ranglistencomputer. Auf dem Plinko-Monitor ist sie per Touch abrufbar. Beide Computer müssen sich über Rednet erreichen können. Bei mehreren Ranglistenservern trage die gewünschte Computer-ID unter `cfg.leaderboard` ein. Diese ID ist unabhängig von der Bank-ID.

## Bedienung

- Lege deine registrierte Bankdiskette ein. Tippe die fünfstellige PIN am Monitor oder über die Computertastatur ein. **<** löscht die letzte Ziffer. **OK** oder Enter bestätigt. Entnimm die Diskette am Laufwerk, um dich abzumelden. Solange die Karte angemeldet bleibt, kann jeder am Monitor damit spielen.
- **Bet** änderst du mit Minus und Plus. Zur Wahl stehen 10, 20, 50, 100, 200, 300, 400, 500, 700 und 900 $. Die Zehnerschritte ermöglichen Auszahlungen mit Zehntelfaktoren in ganzen Dollar.
- Tippe **Risk** an, um zwischen **Low**, **Mid** und **High** zu wechseln. **Rows** schaltet zwischen 8, 10 und 12 Reihen um. Die Startwerte sind 10 $, Mid und 8 Reihen.
- Der grüne **Start**-Knopf wechselt zwischen hell und dunkel. Pro Tipp fällt eine Kugel, sobald die Bank den Einsatz bestätigt hat. **Auto** spielt sofort los und verwendet denselben Einsatz für jede weitere Kugel. **Stop** verhindert die nächste Abbuchung. Die angeforderte Kugel wird noch abgerechnet. Bei Kartenentnahme, zu wenig Guthaben oder Bankfehler endet Auto.
- **Top Pay** zeigt vor dem ersten Spiel die höchste mögliche Auszahlung. Danach zeigt **Last Pay** die letzte Auszahlung und darunter den Faktor und das Nettoergebnis. Der Lautsprecher oben rechts schaltet die Töne um.
- **Info → Payouts** zeigt pro Fach den Faktor, den Betrag zum aktuellen Einsatz und die Wahrscheinlichkeit für ein einzelnes Fach. Die Nummern laufen von links nach rechts. Bei einer Fachpaarung wie 1 / 9 gilt die angezeigte Chance für jedes der beiden Fächer einzeln.
- **Leaderboard** auf der Startseite und **Ranks** im Spiel öffnen **Casino** und **Plinko**. Mit **Prev** und **Next** blätterst du. Tippe den aktiven Reiter erneut an, um die Daten zu aktualisieren. W, L und D stehen für Siege, Niederlagen und Gleichstände. Net zeigt die Summe aus Auszahlungen abzüglich Einsätzen.

## Wie die Kugel fällt

Die Kugel startet in der Mitte. An jedem getroffenen Stift wählt der Zufallsgenerator von Lua einmal mit je 50 % Wahrscheinlichkeit links oder rechts. Nach acht Reihen gibt es neun Fächer. Bei sechs Rechtsbewegungen landet die Kugel im siebten Fach von links. Die dunkleren äußeren Stifte begrenzen das Brett.

Die Animation verwendet genau den gespeicherten Weg. Die Risikostufe verändert die Multiplikatoren, die Fallwahrscheinlichkeiten bleiben gleich. Die Spielfelder in der Mitte werden häufiger getroffen. Pro Kugel gilt **Auszahlung = Einsatz × Fachwert**. Bei einem Einsatz von 10 $ ergeben 2,8× eine Gutschrift von 28 $ und netto +18 $. Bei 0,4× kommen 4 $ zurück und netto bleiben −6 $.

Das Spiel hat eigene Auszahlungstabellen. Alle neun Kombinationen aus Brettgröße und Risiko ergeben rechnerisch **96,875 % mittlere Auszahlung**. Das ist ein langfristiger Mittelwert. Das höchste Fach zahlt bei zwölf Reihen und High **177×**. Die Grafik ist eine eigene Pixelzeichnung mit animierter Skyline, Sternen, Sonnenuntergang und leuchtender Kugelspur.

Die Links-rechts-Regel und die Verteilung folgen dem [Plinko-Modell der UC San Diego](https://mathweb.ucsd.edu/~alina/crypto-applets/plinko/). Die Wahl von Reihen, Risiko und Multiplikatoren orientiert sich am [Überblick zu Plinko-Varianten](https://wizardofodds.com/games/plinko/). Die Anzeige nutzt [Monitor und blit](https://tweaked.cc/peripheral/monitor.html), der Ton [playNote](https://tweaked.cc/peripheral/speaker.html).

## Admin und Neustart

**Strg+T** öffnet die Passwortabfrage am Computer. Kurzes **Strg+R** fragt vor einem Neustart nach dem Passwort, sofern das Spiel die Tastenereignisse erhält. Gib das vereinbarte Adminpasswort mit richtiger Großschreibung ein und bestätige mit Enter. Tab oder 30 Sekunden Wartezeit brechen die Abfrage ab. Der Spielcomputer wartet beim autorisierten Beenden auf eine offene Bankantwort oder deren Zeitüberschreitung.

[Strg+T ist als Ereignis abfangbar](https://tweaked.cc/event/terminate.html). [Langes Strg+R erzwingt in ComputerCraft einen Neustart](https://www.computercraft.info/wiki/Hardcoded_Events). Beim Booten startet der Automat über `startup.lua` wieder gesperrt. Eine eingelegte Karte benötigt erneut ihre PIN. Die beiden Startprogramme deaktivieren auf dem jeweiligen Computer den Disketten-Autostart dauerhaft. Für den Rückbau lässt sich die Einstellung mit `set shell.allow_disk_startup true` wieder einschalten. Der Passwortschutz setzt voraus, dass andere Spieler keinen Zugriff auf die Programmdateien oder Computerblöcke haben.

## Bank und Wiederaufnahme

Die Bank erhält die Disketten-ID und die PIN über das vorhandene Protokoll mit `bal`, `wit` und `dep`. Das Protokoll überträgt die PIN unverschlüsselt. Verwende nur eine eigene Spiel-PIN. Das lokale Journal in `/.plinko` enthält keine PIN. Das Spiel schreibt keine Daten auf die Diskette.

- **Karte entfernt oder Neustart während des Falls** – Melde dieselbe Diskette am selben Automaten wieder an. Eine bestätigte, noch offene Kugel läuft mit ihrem gespeicherten Weg weiter. Dafür gibt es keinen neuen Einsatz. Auto bleibt aus.
- **Credit declined** – Die Bank hat die Gutschrift abgelehnt. Nach Klärung mit der Bank kann **Collect** die offene Gutschrift erneut anfordern. Neue Einsätze bleiben bis zur Auszahlung gesperrt.
- **Bank not responding** – Nach acht Sekunden stoppt das Spiel und wartet weiter auf die verspätete Antwort. Das Bankprotokoll hat keine eindeutige Vorgangsnummer. Eine unbestätigte Buchung wird niemals automatisch erneut gesendet. Prüfe Verbindung und Bankprotokoll.
- **Pending payment** – Beende das Spiel am Computer mit Strg+T und dem Passwort. Mit `plinko check 123` siehst du die offene Buchung. Ersetze 123 durch die Disketten-ID. `wit` bedeutet Einsatz und `dep` Auszahlung. **Erst nach eindeutigem Abgleich mit der Bank** bestätigst du das tatsächliche Ergebnis mit `plinko check 123 booked` oder `plinko check 123 declined`. Der Befehl korrigiert nur den lokalen Stand. Starte danach `startup` und melde die Karte erneut an.

Die Rangliste erhält pro abgerechneter Kugel eine Ergebnisnachricht über `casino_leaderboard_v1`. Reine Kontostandsmeldungen zählen nicht als Spiel. Das Programm puffert unbestätigte Meldungen ohne PIN in `/leaderboard_outbox`. Doppelte Nachrichten erkennt die Rangliste über ihre ID. Zwischen der Bankbestätigung und dem Speichern der Ranglistenmeldung kann ein Stromausfall zu einem fehlenden Statistik-Eintrag führen. Lösche die Outbox und das Journal während des Betriebs nicht.

## Prüfung und Entwicklung

Getestet mit der Cobalt-Laufzeit und der Tabellenserialisierung aus CC:Tweaked 1.89.2 für Minecraft 1.12.2. Die Tests simulieren Bank, Rednet, Monitor, Laufwerk und Speaker. Sie prüfen alle 16.128 Pfade einschließlich Risikostufen, Touch-Bedienung, Auto, Kartenwechsel, Admin, Wiederaufnahme und die echte Ranglistenlogik des Projekts. Ein Live-Test am Minecraft-Server steht aus.

Der Quellordner enthält die getrennten Lua-Module. `node src/build.cjs` baut daraus die eigenständige `plinko.lua`. Zum Testen Java 17 oder neuer mit der lokalen Mod-JAR verwenden. Setze für die Passwortprüfung die Umgebungsvariable `PLINKO_TEST_PASSWORD` auf das vereinbarte Passwort.

```text
java -cp "<CC-Tweaked-JAR>" tests/CobaltCheck.java tests/check.lua .check/frames.txt
java -cp "<CC-Tweaked-JAR>" tests/CobaltCheck.java tests/boot.lua
node tests/preview.cjs
```

Der letzte Schritt benötigt das Node-Modul `sharp` und rendert die Monitorausgabe als PNG und GIF. Auf dem Minecraft-Computer sind keine zusätzlichen Programme, externen Grafiken oder HTTP-Zugriffe erforderlich.
