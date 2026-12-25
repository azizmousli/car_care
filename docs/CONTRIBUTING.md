# Team rules

Goal: six people work in parallel and `main` never breaks.
The structure makes conflicts nearly impossible **as long as these rules are
followed**.

## 1. Who owns what

| Task | Module folder | Branch | Owner |
|---|---|---|---|
| 1 | `features/auth`, then `features/dashboard` | `feature/auth`, `feature/dashboard` | ______ |
| 2 | `features/vehicles` | `feature/vehicles` | ______ |
| 3 | `features/maintenance` | `feature/maintenance` | ______ |
| 4 | `features/fuel` | `feature/fuel` | ______ |
| 5 | `features/maps` | `feature/maps` | ______ |
| 6 | `features/driving` | `feature/driving` | ______ |

(Fill in the names. Tests go in `test/features/<module>/`.)

## 2. Golden rules

1. **Only edit files inside your own module folder** (and your test folder).
2. **Never import another module's files.** Modules talk through `core/`
   only (see section 5). Exception: the dashboard reads the shared database
   tables directly, read-only.
3. **Shared files are frozen**: `lib/main.dart`, `lib/app/*`, `lib/core/*`,
   `pubspec.yaml`, `pubspec.lock`, `android/**/AndroidManifest.xml`.
   Need to change one (new package, new permission, new shared widget)?
   Announce it in the group, make a tiny PR `chore: ...` containing only that
   change, merge it first, then everybody runs `git merge origin/main`.
4. **Your table's SQL lives in your module** (`data/<table>_table.dart`).
   Nobody else edits it. Table list is already assembled in
   `core/database/app_database.dart`.
5. **Merge `main` into your branch every day**, before you start working.

## 3. Daily workflow

```bash
git checkout feature/driving            # your branch
git fetch origin
git merge origin/main                   # bring in everyone's merged work
flutter pub get                         # in case dependencies changed

# ... work, commit often ...

dart format lib test
flutter analyze
flutter test
git push -u origin feature/driving      # then open a Pull Request to main
```

Commit messages: `type(module): short description`, for example
`feat(driving): add trip list screen`, `fix(fuel): wrong cost per km`.
Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.

On GitHub: protect `main` (Settings → Branches → require a pull request).
Merge a PR only when `flutter analyze` and `flutter test` pass.

## 4. If you get a merge conflict

It should only happen in a shared file. Never resolve it blindly:

- `pubspec.lock`: take main's version, then regenerate it.
  `git checkout origin/main -- pubspec.lock` then `flutter pub get`.
- `pubspec.yaml`: keep the lines from both sides, then `flutter pub get`.
- Any other file outside your module: you probably edited something you
  should not have. Restore it: `git checkout origin/main -- <file>`.
- A conflict inside your own module means two people edited it; talk first.

## 5. How modules talk to each other

- **Current user / vehicle**: `AppSession.currentUserId` and
  `AppSession.currentVehicleId` (in `core/session/app_session.dart`).
  Auth sets the user, Vehicles sets the vehicle, everyone else only **reads**.
  Never hard-code a vehicle id.
- **Database**: always `final db = await AppDatabase.instance;`. Every table
  with a `vehicle_id` has `ON DELETE CASCADE`.
- **Navigation**: each module exposes `<module>_module.dart`. To open another
  module use its route name as a string, for example
  `Navigator.pushNamed(context, '/vehicules')`.
- **Working alone**: run the *DEV* launch configuration. It creates a test
  user and a test vehicle (`SEED_DEV_DATA`), and opens a menu of all modules
  (`START_ROUTE=/modules`). Your module then works exactly as it will in the
  final app, so integration needs no code change.

## 6. Database changes during development

Tables are created with `CREATE TABLE IF NOT EXISTS`. Adding a table or a new
module needs nothing else. If you **change the columns of an existing table**,
uninstall the app from the phone/emulator (or clear its data) so the database
is recreated.

Only the `users` / `session` tables have a version number and migrations
(`features/auth/data/auth_tables.dart`, `auth_migrations.dart`): that is the
auth owner's job. Nobody else bumps the database version.

## 6b. Android packages

Two packages are pinned on purpose because their newer versions need Android
SDK 37 and Gradle/AGP 9, which this project does not use yet:
`flutter_local_notifications` stays on `^21.0.0` and `permission_handler` on
`^12.0.0`. Do not run `flutter pub upgrade --major-versions` on them. The whole
team upgrades them together, in one `chore:` PR, when the Android toolchain is
upgraded.

## 7. Checklist before opening a PR

- [ ] Only my module (and my tests) changed
- [ ] The module opens from the dev menu and from its route
- [ ] Uses `AppSession.currentVehicleId`, no hard-coded ids
- [ ] No-network error and permission-denied cases are handled
      (required by section 10 of the CDC)
- [ ] CRUD complete: create, read, update, delete
- [ ] `dart format lib test`, `flutter analyze`, `flutter test` pass
- [ ] Tried on a real Android phone if sensors/GPS are involved
