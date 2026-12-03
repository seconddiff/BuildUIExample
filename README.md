# BuildUI Example

A small quiz app built with [BuildUI](https://github.com/seconddiff/BuildUI), to show its pieces
working together in a real app.

It is compiled like a new Xcode 26 app: main actor by default, with approachable concurrency.

## Run it

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen),
so it is not in the repo:

```sh
brew install xcodegen
xcodegen
open QuizApp.xcodeproj
```

Run `xcodegen` again after adding or removing files.

The packages in `Modules/` show up in Xcode under Package Dependencies.
`remove-packages-group.py`, which `xcodegen` runs after generating, keeps them out of the file list.

Testing the `QuizApp` scheme runs `QuizAppUITests`, which taps through the app on a simulator.
Each module's unit tests are in its own package: open the package's folder in Xcode, such as
`Modules/PlayImplementation`, and test it there, or from the command line, naming any iPhone
simulator you have (`xcrun simctl list devices available` lists them):

```sh
cd Modules/PlayImplementation
xcodebuild test -scheme PlayImplementation -destination 'platform=iOS Simulator,name=<an iPhone>'
```

## What it shows

| Screen | BuildUI |
|---|---|
| Quiz list | A store with `Shared`, `.listen`, `.onLoad`, pull to refresh with `triggerAndWait`, navigation |
| Play quiz | Reading a store in `update`, a countdown with `.listen` and `cancelInFlight`, a `Ticker` dependency tests control, `.merge` to stop the timer and navigate |
| Results | State from the route, navigation the feature turns into "replace" and "start over" |
| Sync banner | `Broadcast` events from a `SyncStore`, a component with its own view model inside a screen, hiding with a cancellable timer |
| New quiz (a sheet, 2 steps) | A scoped store shared by the sheet's screens, bindings, `keepsRunningAfterClose` for saving, the list updating through `QuizStore` |
| Loading and saving | The data layer: `Server` from `Networking`, `QuizDTO`s the way the server sends them, a `QuizMapper`, and `QuizAPI.live(server:)`. Screens and stores only ever see `Quiz` |

There is no real quiz server: the `PretendBackend` package answers the requests in JSON, after a
short wait, so the app runs without one. Like a real server, it shares no types with the app.
The quiz data layer is what a real app would ship: with a real server, `Server.quizzes` drops its
`send`, and the `PretendBackend` package goes. Syncing is pretend too, and simpler: `SyncAPI.live`
waits a moment and sometimes fails, to show the banner, without a data layer of its own.

## Modules

Each feature is split in two, following BuildUI's [modularization](https://github.com/seconddiff/BuildUI#modularization)
guide, and every module is its own Swift package in `Modules/`, so it can be opened, built and
tested on its own:

| Package | Holds | Depends on |
|---|---|---|
| `QuizKit` | The quiz model, the `Ticker`, and `QuizStore`, a `DependencyInterface` every feature reads | BuildUI |
| `Networking` | `Server`: builds requests, sends them, checks the answer and decodes it. Knows no quizzes | nothing |
| `PretendBackend` | A stand-in for the quiz server, answering in JSON. Delete it once there is a real one | nothing |
| `QuizKitImplementation` | `QuizStore`'s live value and the quiz data layer, in `Data/`, with its tests. Only the app links it | BuildUI, `QuizKit`, `Networking`, `PretendBackend` |
| `Quizzes` | `QuizzesRoute`, `QuizzesExit` | nothing |
| `QuizzesImplementation` | The list, the sync store and banner, and their tests | BuildUI, `Quizzes`, `QuizKit` |
| `Play` | `PlayRoute` | nothing |
| `PlayImplementation` | Playing a quiz and its results, and their tests | BuildUI, `Play`, `QuizKit` |
| `CreateQuiz` | `CreateQuizRoute` | nothing |
| `CreateQuizImplementation` | The 2-step sheet and its draft store, and their tests | BuildUI, `CreateQuiz`, `QuizKit` |

The app itself is only `AppRoute` and `AppView`, which shows each feature through its `Feature` entry
point and decides where the features' exits lead. Every implementation module has a
`FeatureStack` preview that runs the feature on its own.
