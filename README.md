<p align="center">
  <img src="./Jerboa.gif" width="170" alt="Jerboa waves, holds a countdown on a scroll and smiles under two hearts">
</p>

<h1 align="center">Jerboa Focus</h1>
<p align="center">A quiet study companion for macOS<br>SwiftUI · AppKit · English and Turkish · MIT</p>
<p align="center"><a href="README.tr.md">Türkçe kılavuz</a></p>

Pick a subject, type the minutes and get back to work. A little desert mouse holds the countdown on a scroll above your windows. Close the control panel and Jerboa stays with you. When the break begins, your companion takes a nap.

## Getting started

The packaged app runs on Apple Silicon with macOS 14 or later. Unzip the macOS archive and open `JerboaFocus.app`. This build is ad hoc signed and has no Apple notarization. If macOS blocks the download, you can build from the source below.

Jerboa Focus starts in English on every Mac. Choose **Settings → Jerboa → Türkçe** to switch to Turkish. The app remembers your choice.

1. Click the large time display, enter 1–180 minutes and press **Return** or **Start focus**. Click the break length to enter 1–60 minutes.
2. Drag Jerboa to a convenient spot. Roaming is off by default. The timer also appears in the menu bar.
3. Click Jerboa to pause, resume or end a session. Click the menu bar timer to reopen the panel. Completed time counts even when you finish early.
4. Open **Stats** for the last seven days and the breakdown by subject. **Settings** lets you add subjects and change the language, goal, sounds and reactions.

| Shortcut in Jerboa Focus | Action |
| --- | --- |
| Space on the Focus tab | Start, pause or resume |
| ⌘M | Show or hide Jerboa |
| ⌘0 | Show the control panel |
| ⌘, | Open settings |
| ⌘Q | Quit and pause an active focus session |

## Friendship

Every focused minute earns a treat. The heart button shows progress and reactions you can play between sessions. Breaks and pauses earn no treats. Missing a day resets the daily streak, but your friendship level stays with you.

| Total focus | Level | New reactions |
| --- | --- | --- |
| Start | Just met | Pet, Cheer me on, Wave |
| 25 min | Friends | Blow a kiss |
| 90 min | Close friends | High five |
| 5 hr | Companions | Star dance |
| 15 hr | Best friends | Heart shower |

## Privacy

Jerboa Focus works offline. Subjects, daily totals, timer state and the editable distraction list stay in `~/Library/Application Support/JerboaFocus/data.json`. Language, visibility, roaming and position use macOS preferences.

With distraction reactions enabled, Jerboa compares the frontmost app’s identifier to your list during focus. The timer keeps running. The app saves no activity log and reads no screen contents or browser tabs. Turn off **React when I switch apps** to disable the check.

## Build and test

Use a Mac with Xcode Command Line Tools and a current macOS SDK. Tested with Swift 6.2 on Apple Silicon. There are no external package dependencies. From the project directory run

```sh
bash test.sh
bash build.sh
open build/JerboaFocus.app
```

The tests cover time accounting, midnight boundaries, persistence, input ranges, language changes, friendship thresholds, animation frames and screen bounds. The build script signs the bundle locally. To try the other language, open **Settings → Jerboa** and choose **Türkçe** or **English**.

## License and credits

The code, bundled artwork, animation and documentation are offered under the [MIT License](LICENSE) to the extent the contributors hold rights. The code was developed with AI assistance and the original artwork was AI-generated. The preview uses the app’s own animation frames.
