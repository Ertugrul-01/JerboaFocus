<p align="center">
  <img src="./Jerboa.gif" width="170" alt="Jerboa waves, holds a countdown on a scroll and smiles under two hearts">
</p>

<h1 align="center">Jerboa Focus</h1>
<p align="center">A Pomodoro timer for macOS with a tiny study buddy<br>SwiftUI · AppKit · English and Turkish · MIT</p>
<p align="center">
  <strong><a href="https://github.com/Ertugrul-01/JerboaFocus/raw/refs/heads/main/JerboaFocus-macOS-arm64.zip">Download Jerboa Focus for Mac (.zip)</a></strong><br>
  Version 1.0.0 · Apple Silicon · macOS 14 or later · 7.4 MB<br>
  <a href="README.tr.md">Türkçe kılavuz</a>
</p>

I wanted a little desert mouse to wander around my screen while I studied. Then I kept watching it walk. That's why Jerboa stays where you put it by default.

Start a session and Jerboa holds up a scroll with the time left. You can close the control panel and still see the countdown over your notes. When it's time for a break, Jerboa takes a nap.

## Installation

1. [Download the Mac app](https://github.com/Ertugrul-01/JerboaFocus/raw/refs/heads/main/JerboaFocus-macOS-arm64.zip) and double-click `JerboaFocus-macOS-arm64.zip` to unzip it.
2. Drag `JerboaFocus.app` to **Applications** and open it from there.

The app is signed locally and hasn't been notarized by Apple. If macOS blocks it, you can [build from source](#build-and-test). This download runs on Apple Silicon Macs with macOS 14 or later. There is no Windows or Intel Mac build.

Jerboa Focus opens in English the first time you run it. To switch to Turkish, choose **Settings → Jerboa → Türkçe**. The app remembers your choice.

## Your first session

1. Click the large time display, enter 1–180 minutes and press **Return** or **Start focus**. Click the break length to enter 1–60 minutes.
2. Drag Jerboa to a corner of your screen. You can also check the time in the menu bar.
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

Every minute you focus earns Jerboa a treat. Pauses and breaks don't count. Click the heart to see how close you are to the next level and try the reactions you've unlocked between sessions.

If you miss a day, your streak resets. You keep your friendship level.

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
