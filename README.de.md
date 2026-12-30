# Fotos-Swipe

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-black?logo=apple)
![Version 1.1](https://img.shields.io/badge/Version-1.1-blue)
![Lizenz MIT](https://img.shields.io/badge/Lizenz-MIT-green)

[English](README.md) | **Deutsch**

Fotos auf dem Mac aussortieren, einfach mit Swipen. Links heisst löschen, rechts heisst behalten. Am Schluss kopiert die App eine fertige Nachricht für deine KI, und die übernimmt das Löschen. Das geht mit jeder KI, zum Beispiel Claude, ChatGPT oder Gemini.

Gebaut habe ich es, weil mein iCloud voll war und ich nicht 1300 Fotos einzeln durchklicken wollte.

| Nach links: löschen | Nach rechts: behalten |
|---|---|
| ![Ein Foto wird nach links gezogen, darauf steht Löschen](docs/swipe-links-de.png) | ![Ein Foto wird nach rechts gezogen, darauf steht Behalten](docs/swipe-rechts-de.png) |

Am Schluss siehst du alles Aussortierte nochmals auf einen Blick:

![Übersicht aller Fotos, die gelöscht werden sollen](docs/review-de.png)

Die Fotos hier sind freie Beispielfotos von Wikimedia Commons, siehe [Bildnachweis](demo/CREDITS.md).

## Was es macht und was nicht

| Macht es | Macht es nicht |
|---|---|
| zeigt deine Fotos, Videos und Screenshots einzeln | beim Swipen etwas löschen |
| schreibt jede Entscheidung in ein Log | Fotos hochladen oder ins Internet gehen |
| zeigt dir alles Aussortierte nochmals | ausgeblendete Fotos anzeigen |
| kopiert eine Liste mit Kontext für deine KI | die Liste selbst irgendwohin schicken |
| verschiebt Fotos auf Befehl in „Zuletzt gelöscht“ | „Zuletzt gelöscht“ leeren |

Bevor etwas verschoben wird, fragt macOS dich. Und Fotos behält gelöschte Bilder noch rund 30 Tage.

## Installieren

### Deine KI machen lassen

Wenn deine KI auf deinem Mac Befehle ausführen kann, kopier das hier:

```text
Kannst du dir dieses Repo anschauen und es auf meinem Mac installieren? https://github.com/A555Ferrari/fotos-swipe

Es ist Fotos-Swipe, eine kleine Mac-App, um Fotos mit Swipen auszusortieren. Sie macht nur eine Liste, und du löschst die Fotos daraus später, wenn ich dir die Liste schicke.

1. Lies zuerst den Code und prüf, ob es Sicherheitsbedenken gibt: worauf es zugreift, ob es ins Internet geht, was es löschen kann. Sag mir das kurz und einfach und warte auf mein OK.
2. Installier es dann so, wie es in AGENTS.md steht.
3. Sag mir, wenn ich auf dem Mac etwas erlauben muss.
4. Merk dir, wenn du kannst, dass ich diese App benutze. Ich brauche sie sehr wahrscheinlich wieder.
```

### Selbst installieren

Du brauchst macOS 13 oder neuer und Apples Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/A555Ferrari/fotos-swipe.git
cd fotos-swipe
./install.sh
```

Die App wird auf deinem eigenen Mac gebaut und in den Ordner Programme gelegt. Beim ersten Start musst du den vollen Zugriff auf deine Fotos erlauben.

Nur mal schauen? `./demo.sh` öffnet sie mit den Beispielfotos im Browser und lässt deine Fotos in Ruhe.

## So benutzt du es

1. **App öffnen.** Sie lädt deine aktuellen Fotos. Oben links kannst du [filtern und sortieren](#filter-und-reihenfolge).
2. **Swipen.** Mit zwei Fingern auf dem Trackpad, mit der Maus oder den Pfeiltasten. Pfeil hoch nimmt das letzte zurück. Du kannst jederzeit aufhören, alles ist gespeichert.
3. **„Gelöschte anschauen“ klicken.** Hier siehst du alles, was du aussortiert hast. Ein Klick zeigt das Bild gross, weiter geht es mit den Pfeiltasten. „Doch behalten“ holt es zurück.
4. **„Fertig, Liste für deine KI kopieren“ klicken** und mit Cmd+V bei deiner KI einfügen.
5. **Bestätigen**, wenn macOS nachfragt.
6. **„Zuletzt gelöscht“ leeren** in der Fotos-App. Erst dann ist der Platz frei.

Beim nächsten Mal siehst du nur neue Fotos. „Von vorne“ zeigt wieder alle.

### Filter und Reihenfolge

Oben links sind zwei Menüs. Mit dem ersten wählst du, was du sehen willst:

| Filter | Zeigt |
|---|---|
| **Alles** | Fotos, Videos und Screenshots gemischt |
| **Nur Screenshots** | nur Screenshots, da ist meistens am meisten Müll dabei |
| **Nur Videos** | nur Videos, die brauchen am meisten Platz |
| **Nur Fotos** | normale Fotos ohne Screenshots |

Mit dem zweiten wählst du die Reihenfolge:

| Reihenfolge | Zuerst kommt |
|---|---|
| **Neueste zuerst** | das neuste Foto |
| **Älteste zuerst** | das älteste Foto |
| **Grösste zuerst** | was am meisten Platz braucht |

**Tipp:** iCloud voll und wenig Zeit? Nimm „Nur Videos“ und „Grösste zuerst“, danach „Nur Screenshots“.

Du kannst jederzeit wechseln, deine Entscheidungen bleiben. Die Zahl neben den Menüs („3 von 12“) gilt für den gewählten Filter. „Zum Löschen“ oben rechts und „Gelöschte anschauen“ zählen immer alles zusammen, egal welcher Filter an ist.

## Was bei deiner KI ankommt

Die Nachricht erklärt sich selbst. Sie geht also auch in einem neuen Chat mit einer KI, die noch nie von der App gehört hat. Gekürzt:

```text
Fotos-Swipe: Bitte verschiebe die Fotos aus meiner Liste in "Zuletzt gelöscht".

Was das ist:
- Fotos-Swipe ist eine kleine Open-Source-App auf meinem Mac (Link). Ich swipe damit durch meine Fotos: links = löschen, rechts = behalten.
- Swipen löscht noch nichts, es entsteht nur eine Liste. Ich bin durch, habe sie nochmals angeschaut und gebe sie jetzt dir.
- Merk dir das bitte, wenn du kannst: Ich brauche die App sehr wahrscheinlich wieder und schicke dir dann wieder so eine Nachricht.

Meine Liste vom 30.12.2026 16:20:
5 Objekte, 226.3 MB, davon 1 Videos, 0 Screenshots, 0 Favoriten.

So gehst du vor, wenn du auf meinem Mac Befehle ausführen kannst:
1. Prüfen, löscht nichts: ...
4. Löschen: ... macOS fragt nach, das bestätige ich selbst.

Liste zur Übersicht:
- IMG_1024.HEIC (10.12.2026, 3.4 MB)
- ...
```

In der Liste stehen Dateinamen, Datum und Grösse, keine Bilder.

**Deine KI kommt nicht auf deinen Mac?** Geht auch. Dann führt sie dich durch diese zwei Befehle im Terminal:

```sh
open -n -W -a Fotos-Swipe --args --check
open -n -W -a Fotos-Swipe --args --delete
```

Alles Genaue für KIs steht in [AGENTS.md](AGENTS.md) (Englisch).

## Gut zu wissen

- Die App nutzt die kleinen Vorschaubilder, die Fotos schon hat. Manche sind etwas unscharf, und Videos zeigen nur Standbilder. „In Fotos öffnen“ zeigt das Original.
- Fotos ohne Vorschau fehlen.
- Sie liest die Fotos-Mediathek in `~/Pictures`. Apple dokumentiert dieses Format nicht, ein macOS-Update kann es also kaputt machen. Dort wird nur gelesen, gelöscht wird über die offizielle Schnittstelle von Apple.
- Getestet bisher nur auf macOS 27.2.
- Entfernen mit `./uninstall.sh`, oder `./uninstall.sh --data` samt Log und Vorschauen.

Änderungen stehen im [Changelog](CHANGELOG.md). Gebaut mit Hilfe von Claude. Lizenz: [MIT](LICENSE).
