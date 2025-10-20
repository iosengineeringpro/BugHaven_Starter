
# iOS Debugging Challenge (SwiftUI + Combine + Concurrency)

This starter challenge mirrors common issues found in iOS apps:
- **Task 1 — SwiftUI UI/state bugs (MVVM)**
- **Task 2 — Implement data fetching in three paradigms:** callbacks (GCD), **Combine**, and **Swift Concurrency (async/await)**
- **Task 3 — Fix an auth/login race condition / state bug**

The project is intentionally **buggy**. Your goal is to make the app behave correctly and pass the tests (where provided).

## Minimum Versions
- **Xcode 15+**, **Swift 5.9+**
- iOS 16+

---

## App Overview

- **Models**: `Item`, `AuthToken`
- **Services**: `APIClient` protocol + `RealAPIClient` (intentionally buggy), `AuthManager` (intentionally buggy)
- **ViewModels**: `ItemsViewModel`, `LoginViewModel` (contain subtle threading/state/cancellation bugs)
- **Views**: `ContentView`, `LoginView`, `ItemsListView` (SwiftUI state wiring intentionally problematic)
- **Utilities**: Helpers (e.g., `CancelableBag`, main-thread checks)
- **Tests**: Starting points for async & Combine tests (incomplete on purpose)

Run the app. You’ll see a login screen first, then an items list. Expect flaky behavior at first — that’s by design.

---

## Your Tasks

### Task 1 — SwiftUI UI/State Bugs (MVVM)
- Fix the state wiring issues in the views. Look for **`// BUG:`** and **`// TODO:`** markers.
- Symptoms you should eliminate:
  - Tapping “Log in” sometimes leaves UI in the wrong state.
  - Items list sometimes doesn’t update after fetch.
  - Pull-to-refresh / reload triggers odd flickers or duplicated rows.
- Be thoughtful about **`@State` vs `@StateObject` vs `@ObservedObject`**, `@Published`, `@MainActor`.

### Task 2 — Data Fetch in Three Paradigms
Implement **the same `fetchItems()`** logic three ways inside `RealAPIClient`:
1. **Callbacks/GCD**: `fetchItemsCallback(completion:)`
2. **Combine**: `fetchItemsPublisher() -> AnyPublisher<[Item], Error>`
3. **Swift Concurrency**: `fetchItemsAsync() async throws -> [Item]`

The **`ItemsViewModel`** has an enum `FetchMode` to switch strategies. Fix thread-safety, scheduler usage, and cancellation. Make sure UI updates happen on the main actor.

### Task 3 — Auth/Login Race Condition
- `AuthManager` simulates a login API with a token. It has deliberate **race conditions** (shared mutable state, missing isolation, out-of-order updates).
- Symptoms you should eliminate:
  - Two rapid logins can cause “logged out” state to stick or the wrong token to be stored.
  - Intermittent failed login even with correct credentials.
- Fix using **actor isolation**, `@MainActor` where needed, or other safe synchronization. Preserve responsiveness.

### Bonus
- Add **tests** for async/await and Combine flows in `BugHaven_StarterTests/`. Make them deterministic with injected schedulers and short timeouts.
- Add cancellation handling (e.g., cancel inflight fetch when switching fetch mode).

---

## Hints & Gotchas to Look For

- **State mutations off the main thread** in view models — add `@MainActor` or dispatch to main when updating UI-facing properties.
- **Combine retain cycles** (`sink` capturing `self` strongly) and lost `AnyCancellable`s.
- **Duplicate requests / no cancellation** when tapping buttons repeatedly.
- **Race conditions** in `AuthManager` (shared token/state). Consider **actors**.
- **Improper use of `@ObservedObject` vs `@StateObject`** causing view model re-creation.
- **Incorrect `.receive(on:)` vs `.subscribe(on:)`** in Combine.

---

## Running Manual Test Scenarios

1. Launch the app → **LoginView**.
   - Enter username/password “anything” (mock accepts most inputs but is flaky initially).
   - Tap **Log In** rapidly 2–3 times. Expect buggy behavior, then fix.

2. After login → **ItemsListView**.
   - Tap **Reload** multiple times; toggle **Fetch Mode** between Callback/Combine/Async.
   - Pull-to-refresh (if you wire it up) or tap Reload; ensure items update exactly once, in order.

---

## What “Done” Looks Like

- You can **log in reliably once**; state reflects “authenticated” with a stable token.
- **Items load** using all three modes; UI updates reliably; no flickers / duplicates / stale state.
- No obvious retain cycles; switching modes cancels or sequences requests sanely.
- Optional: basic tests pass, or you can add your own.

Good luck, have fun, and narrate your debugging process like you would in an interview!
