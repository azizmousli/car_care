# Car Care

Flutter mobile app (Android) to manage vehicles locally: maintenance, fuel,
expenses, garages/map, trips/weather. Data is stored in SQLite (`sqflite`),
no back-office. Spec: *Cahier des charges CarCare v1.0*.

## Quick start

1. Set up your machine: [docs/SETUP_VSCODE.md](docs/SETUP_VSCODE.md)
2. Read the team rules: [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)
3. Run: `flutter pub get`, then in VS Code press **F5** and pick
   **"Car Care DEV (menu des modules + données de test)"**. It opens a menu
   with every module and a test user + test vehicle, so nobody has to wait
   for another member's work.

## Project structure

```
lib/
├── main.dart                  # entry point (frozen)
├── app/                       # assembles the app (frozen)
│   ├── app.dart               #   MaterialApp
│   ├── modules.dart           #   list of the 7 modules
│   ├── routes.dart            #   routes built from the modules
│   └── modules_screen.dart    #   dev menu to open any module
├── core/                      # shared by all modules (frozen)
│   ├── database/              #   app_database.dart, dev_seed.dart
│   ├── module/                #   feature_module.dart (module contract)
│   ├── session/               #   app_session.dart (current user / vehicle)
│   ├── theme/                 #   colors
│   └── widgets/               #   shared widgets
└── features/                  # ONE FOLDER PER MEMBER
    ├── auth/                  #   Task 1  user (done: signup/login)
    ├── dashboard/             #   Task 1  home + statistics (phase 2)
    ├── vehicles/              #   Task 2
    ├── maintenance/           #   Task 3  (+ reminders)
    ├── fuel/                  #   Task 4  (+ expenses)
    ├── maps/                  #   Task 5  garages, map, charging stations
    └── driving/               #   Task 6  trips + weather
        ├── <module>_module.dart   # the module's single entry object
        ├── data/                  # table SQL + repository (DB access)
        ├── models/                # plain Dart classes
        ├── services/              # external APIs (http)
        ├── sensors/               # phone sensors
        ├── screens/               # pages
        └── widgets/               # module-specific widgets
test/features/<module>/        # tests, same split
```

This matches section 7 of the CDC (models, database, services, sensors,
screens, widgets), grouped per module so that each member works in a folder
nobody else touches.
