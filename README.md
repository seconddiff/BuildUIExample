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

`QuizAppTests` tests each screen's updater; `QuizAppUITests` taps through the app on a simulator.

## What it shows

| Screen | BuildUI |
|---|---|
| Quiz list | A store with `Shared`, `.listen`, `.onLoad`, pull to refresh with `triggerAndWait`, navigation |
| Play quiz | Reading a store in `update`, a countdown with `.listen` and `cancelInFlight`, a `Ticker` dependency tests control, `.merge` to stop the timer and navigate |
| Results | State from the route, navigation the router turns into "replace" and "start over" |
| Sync banner | `Broadcast` events from a `SyncStore`, a component with its own view model inside a screen, hiding with a cancellable timer |
| New quiz (a sheet, 2 steps) | A scoped store shared by the sheet's screens, bindings, `keepsRunningAfterClose` for saving, the list updating through `QuizStore` |

