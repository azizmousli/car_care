# Flutter environment setup (Windows + VS Code)

Do this once per machine. About 45 minutes, mostly downloads.

## 1. Install Git and VS Code

1. Install **Git for Windows**: https://git-scm.com/download/win (default options).
2. Install **VS Code**: https://code.visualstudio.com
3. Open a terminal (PowerShell) and configure Git:

```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global core.autocrlf false
```

## 2. Install the Flutter SDK

Easiest way, from VS Code:

1. Install the **Flutter** extension (it also installs *Dart*).
2. `Ctrl+Shift+P` → **Flutter: New Project**. VS Code offers to **Download SDK**.
   Choose a folder with no spaces and not in `Program Files`, for example
   `C:\src\flutter`, and let it add Flutter to your PATH.
3. Close and reopen VS Code and the terminal, then check:

```powershell
flutter --version
```

Manual alternative: download the Flutter zip from https://docs.flutter.dev/get-started,
extract it to `C:\src\flutter`, and add `C:\src\flutter\bin` to the `Path`
environment variable.

**Same version for everybody.** `pubspec.yaml` requires Dart `^3.10.7`, so use a
recent stable Flutter. If `flutter --version` shows an older Dart, run
`flutter upgrade`. Agree on one version in the group and compare with
`flutter --version`.

## 3. Install the Android toolchain

1. Install **Android Studio**: https://developer.android.com/studio and open it once.
2. *More Actions → SDK Manager*:
   - **SDK Platforms**: tick the latest Android version.
   - **SDK Tools**: tick *Android SDK Command-line Tools (latest)*,
     *Android SDK Platform-Tools*.
   - Apply.
3. Accept the licenses:

```powershell
flutter doctor --android-licenses
```

4. Turn on **Developer Mode** in Windows (needed by Flutter plugins):
   run `start ms-settings:developers` and switch it on.

## 4. Check everything

```powershell
flutter doctor -v
```

You need green checks for **Flutter**, **Android toolchain** and **VS Code**.
Ignore the *Visual Studio* and *Chrome* lines (not used by this project).

## 5. Get the project

```powershell
git clone https://github.com/dhia-ghali/car_care.git
cd car_care
code .
flutter pub get
```

VS Code asks to install the recommended extensions (Flutter, Error Lens,
GitLens): accept. The project already contains the VS Code settings
(format on save) and launch configurations.

## 6. Use a real phone (needed for GPS and sensors)

1. On the phone: *Settings → About phone → tap **Build number** 7 times*.
2. *Settings → Developer options → enable **USB debugging***.
3. Plug it in with a data cable and accept the *Allow USB debugging* prompt.
4. Check that it is detected:

```powershell
flutter devices
```

5. In VS Code, click the device name in the bottom-right corner and select
   your phone.

The emulator works for screens and the database, but its GPS and gyroscope
are simulated. Test sensors on a real phone.

## 7. Run the app

1. `Ctrl+Shift+D` (Run and Debug).
2. Choose **Car Care DEV (menu des modules + données de test)**.
3. Press `F5`.

You land on a menu with every module and a test user + vehicle.
Hot reload: save the file. Hot restart: `Ctrl+Shift+F5`.

Normal launch (login flow): choose **Car Care (normal)**.

## 8. Before each commit

```powershell
dart format lib test
flutter analyze
flutter test
```

## 9. Common problems

| Problem | Fix |
|---|---|
| *Building with plugins requires symlink support* | Turn on Windows Developer Mode (step 3.4) |
| *cmdline-tools component is missing* | Install it in Android Studio SDK Manager (step 3.2) |
| *Android license status unknown* | `flutter doctor --android-licenses` |
| Phone not listed / *unauthorized* | Unplug, revoke USB debugging authorizations in Developer options, plug again, accept the prompt |
| *SDK version solving failed* / Dart version error | `flutter upgrade` |
| Weird build errors after pulling | `flutter clean` then `flutter pub get` |
| App crashes after someone changed a table | Uninstall the app from the phone, run again (see CONTRIBUTING, section 6) |
| Very slow first Android build | Normal: Gradle downloads dependencies once |
