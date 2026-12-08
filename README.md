# Chess Tutor (iOS)

A SwiftUI iPhone app (Azərbaycanca / English) that teaches chess from the first move to the final checkmate. No third-party dependencies; the rules engine, search and coach are written in Swift.

## What's inside

| Tab | What you get |
|-----|--------------|
| **Learn** | 6 courses, 42 interactive lessons: opening principles, tactics (fork, pin, skewer, discovered attack), checkmate patterns, endgames, strategy and a thinking process |
| **Openings** | Italian, Ruy Lopez, Queen's Gambit, London, Sicilian, French, Caro-Kann and Scholar's Mate defence — *Watch* with an explanation for each move, or *Practice* by playing the book moves |
| **Puzzles** | 18 puzzles: mate-in-N, forks, skewers, discoveries — hints and explanations |
| **Play** | Play the engine at 3 levels with chess clocks (3+0, 5+0, 10+0, 5+3 or unlimited), captured pieces, resign and rematch; a coach grades each of your moves (opening principles, hung pieces, missed tactics), with hints and undo |
| **Puzzle Rush** | chess.com-style tactics sprint: 3 minutes, 3 strikes, best score saved |
| **Settings** | Language (Azərbaycanca default / English), board theme, coach toggle, reset progress |

## Build

Requires Xcode 15+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
xcodegen generate
open ChessTutor.xcodeproj   # pick your iPhone and press Run
```
Set your own signing team in *Signing & Capabilities* to run on a physical device.

## Tests

`Tools/selftest.sh` runs without Xcode: perft move-generator checks, and validates every puzzle, lesson task and opening line against the engine in both languages, checks that the Azerbaijani translations mirror the English content, and simulates solving every puzzle.

## Layout

```
ChessTutor/Engine   rules, search, coach
ChessTutor/Content  lessons, openings, puzzles (plain Swift data) + Azerbaijani translations
ChessTutor/Views    SwiftUI screens
Tools/              self-test, app icon generator (swift Tools/make_icon.swift <out.png>)
```
