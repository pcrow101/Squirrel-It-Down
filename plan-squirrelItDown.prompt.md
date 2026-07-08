# Plan: Squirrel-It-Down 2×2 iCloud To-Do App

Build a macOS SwiftUI app with a 2×2 grid of pastel-colored to-do lists ("Do It First", "Schedule It", "Do It After", "Wait and See"), each supporting add/edit/delete/reorder, with data synced via SwiftData + CloudKit. This is currently a macOS-only target (SDKROOT = macosx) with App Sandbox enabled but no CloudKit entitlement yet. Future development will include iOS/iPadOS support, but for now focus on macOS.

## Data Model
- `TodoItem` (`@Model`, final class):
  - `id: UUID` (default `UUID()`)
  - `text: String`
  - `isCompleted: Bool` (default `false`)
  - `dueDate: Date?` (optional — only meaningfully used by "Schedule It"; nil shows as "No date")
  - `listType: ListType` (stored as raw `String`/`Int` for CloudKit compatibility — SwiftData + CloudKit requires all properties have defaults or be optional, and enums must be `Codable`/`RawRepresentable` backed by a primitive)
  - `sortOrder: Int` (default `0`) — drives manual drag-to-reorder ordering per list
  - `createdAt: Date` (default `.now`)
- `ListType: Int, Codable, CaseIterable`: `.doItFirst`, `.scheduleIt`, `.doItAfter`, `.waitAndSee` — each case maps to its title + pastel color.
- All properties must have default values (CloudKit requirement for SwiftData); no unique constraints (unsupported with CloudKit sync).

## Steps
1. **Enable CloudKit capability**: In Xcode → target → Signing & Capabilities, add "iCloud" capability, check "CloudKit", and let Xcode create a container (e.g. `iCloud.uk.co.firefrog.Squirrel-It-Down`). This generates `Squirrel-It-Down.entitlements` and requires a Team ID — must be done manually in Xcode since it needs interactive signing setup.
2. **Model**: Add `TodoItem.swift` and `ListType.swift` (or combine) defining the `@Model` and enum as above, satisfying CloudKit's SwiftData constraints (defaults everywhere, no `@Attribute(.unique)`).
3. **App entry**: Update `Squirrel_It_DownApp.swift` to build a `ModelContainer` with a `ModelConfiguration(cloudKitDatabase: .private("iCloud.uk.co.firefrog.Squirrel-It-Down"))`, wrapped in a computed container property with error handling (fallback to local-only store if CloudKit init fails), and inject via `.modelContainer(...)`.
4. **TodoListCard view**: Reusable card taking `listType: ListType`. Uses `@Query` (filtered/sorted by `listType` + `sortOrder`) to fetch items, renders:
   - Title header styled per Apple HIG (`.font(.headline)`, padding).
   - Pastel background (rounded rectangle, `.background(listType.color.opacity(...))`, subtle shadow/border consistent with macOS 26 "Liquid Glass"/materials where sensible).
   - `List` or `ScrollView` + `LazyVStack` of `ListRow`s supporting:
     - **Drag-to-reorder**: use `.onMove(perform:)` inside a `List` (simplest, native macOS support) or `.draggable`/`.dropDestination` if using a non-`List` container; updates `sortOrder` for all affected items and persists via `modelContext.save()`.
     - **Delete**: `.onDelete(perform:)` (List) plus a hover/context-menu delete button for parity with macOS interaction patterns; calls `modelContext.delete(item)`.
     - **Inline edit**: tapping/double-clicking text turns it into an editable `TextField` (or always-editable `TextField` styled as plain text, common macOS to-do pattern).
   - Footer "Add item" row: `TextField` + return-to-commit, creates new `TodoItem` with next `sortOrder` value, inserts into `modelContext`.
5. **ContentView**: Rewrite to a `Grid` (or `LazyVGrid` with 2 fixed flexible columns) producing an equal 2×2 layout:
   - Row 1: `TodoListCard(.doItFirst)` (green), `TodoListCard(.scheduleIt)` (orange)
   - Row 2: `TodoListCard(.doItAfter)` (blue), `TodoListCard(.waitAndSee)` (purple)
   - Use `.aspectRatio`/`GeometryReader` or `Grid` row/column sizing so all four cards stay equal size on window resize; minimum window size set via `.frame(minWidth:minHeight:)` on the scene.
6. **Pastel colors**: Add color sets to `Assets.xcassets` (`PastelGreen`, `PastelOrange`, `PastelBlue`, `PastelPurple`) with distinct light/dark-mode variants for proper contrast/legibility, referenced via `Color("PastelGreen")` etc. in `ListType`.
7. **ListRow view**: 
   - Leading: `Button` with `checkmark.circle.fill` / `circle` SF Symbol toggling `isCompleted` (strikethrough + secondary color text when completed).
   - Middle: editable `TextField` bound to `item.text`.
   - Trailing (only for `.scheduleIt`): a compact `DatePicker` (`.datePickerStyle(.compact)`, `.labelsHidden()`) bound to an optional-date wrapper, showing "No date" placeholder button that reveals the picker when tapped, since `DatePicker` needs a non-optional `Date` binding — use a small helper `Binding<Date>` with a "clear date" button alongside it.
   - Drag handle indicator (`Image(systemName: "line.3.horizontal")`) shown on hover, matching macOS reordering conventions.
8. **Persistence/save**: Rely on SwiftData's autosave (`ModelContext.autosaveEnabled = true`, default) plus explicit `try? modelContext.save()` after destructive/reorder operations to ensure timely CloudKit sync.
9. **Testing**: Update `Squirrel-It-DownTests` with unit tests for `TodoItem` creation/defaults and reorder logic (recomputing `sortOrder`); update UI tests smoke-testing add/toggle/delete per quadrant.

## Notes / Requirements Confirmed
- CloudKit sync required (not local-only) — needs a paid Apple Developer Team ID configured in Xcode before first build with the capability enabled.
- "Schedule It" dates are optional — items without a date show a neutral "No date" placeholder instead of a date.
- Drag-to-reorder is included for all four lists, backed by a persisted `sortOrder` field on `TodoItem`.
