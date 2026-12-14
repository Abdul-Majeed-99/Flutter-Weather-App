# Flutter Weather App

Search for a city, see its current weather and forecast, and keep a private
daily temperature history in Firebase. You do not need to create an account or
sign in: Firebase makes an anonymous account automatically in the background
when Firebase is configured.

In simple terms, WeatherAPI fetches the weather; Firebase is Google's online
service that identifies this app installation anonymously and stores its daily
readings in Cloud Firestore. The two services need separate setup keys.

## 1. Install Flutter and run the app

1. Install **Git for Windows**, **Android Studio**, and **Visual Studio Code**.
2. In VS Code, install the **Flutter** extension (it also installs Dart support).
3. Download the stable Flutter SDK from [flutter.dev](https://docs.flutter.dev/get-started/install/windows).
   Extract it somewhere simple, such as `C:\src\flutter`, then add
   `C:\src\flutter\bin` to your Windows `Path`.
4. Close and reopen VS Code. Open this project folder, then open
   **Terminal > New Terminal**. Run:

   ```powershell
   flutter doctor -v
   flutter pub get
   ```

   If `flutter pub get` reports that building with plugins requires symlink
   support, enable **Developer Mode** in Windows **Settings > System > For
   developers**, then run `flutter pub get` again.

   Follow any instructions from `flutter doctor` (especially installing the
   Android SDK and accepting Android licenses). The Android SDK is installed
   through Android Studio's **SDK Manager**.
5. To start without setting up any API keys yet, run:

   ```powershell
   flutter run -d chrome
   ```

   The app will explain that a WeatherAPI key is needed for live weather.

## 2. Add live weather

1. Create a free key at [WeatherAPI](https://www.weatherapi.com/).
2. In the project folder, copy the example settings file:

   ```powershell
   Copy-Item firebase_options.json.example firebase_options.json
   ```

3. Open `firebase_options.json` and replace `WEATHER_API_KEY` with your
   WeatherAPI key. Leave the Firebase values for now if you have not created a
   Firebase project yet.
4. Run the app with:

   ```powershell
   flutter run -d chrome --dart-define-from-file=firebase_options.json
   ```

The ignored `firebase_options.json` file stays on your computer and should not
be committed. Without Firebase values, live weather still works, but history
will not be saved to the cloud.

## 3. Connect Firebase for the calendar

1. Go to the [Firebase Console](https://console.firebase.google.com/) and
   create a project.
2. In the Firebase project, choose **Add app**. Add a **Web app** to run on
   Chrome. If you also want to run on Android, add an **Android app** too and
   use that app's Firebase settings when running on your phone.
3. In **Build > Authentication > Get started > Sign-in method**, enable
   **Anonymous**. This is automatic and does not show a sign-up or login page.
4. In **Build > Firestore Database**, choose **Create database**. Choose a
   location and create the database.
5. In Firestore's **Rules** tab, replace the rules with the contents of this
   project's `firestore.rules` file, then click **Publish**. These rules let
   each anonymous app installation read and write only its own history.
6. Open Firebase project settings (the gear icon), select the app you added,
   and copy its `apiKey`, `appId`, `messagingSenderId`, `projectId`, and, for
   the Web app, `authDomain` into the matching `FIREBASE_*` fields in
   `firebase_options.json`. Keep the WeatherAPI key in the same file.
7. Restart the app with:

   ```powershell
   flutter run -d chrome --dart-define-from-file=firebase_options.json
   ```

   For Android, use the Android app's Firebase values in the settings file
   before running the phone command below.

After Firebase is connected, open **Weather history** from the calendar icon
or the menu. A daily temperature and condition are saved when weather loads.
The calendar shows records from the day Firebase was connected onward; it
cannot retrieve weather from earlier dates retroactively. Each app installation
has its own anonymous Firebase identity, so uninstalling the app may make its
previous anonymous history inaccessible.

## 4. Run it on your Android phone

1. On your phone, open **Settings > About phone** and tap **Build number**
   seven times to enable Developer options.
2. In **Developer options**, turn on **USB debugging**. Connect the phone to
   your computer with a data-capable USB cable and approve the debugging
   prompt on your phone.
3. In the VS Code terminal, check that Flutter can see the phone:

   ```powershell
   flutter devices
   ```

4. Run on the listed device (replace `<device-id>` with the ID shown above):

   ```powershell
   flutter run -d <device-id> --dart-define-from-file=firebase_options.json
   ```

   Leave this terminal running while you try the app. Save the project in VS
   Code and Flutter hot reloads many UI changes; press `r` in the terminal to
   reload manually.

If `flutter devices` does not list the phone, check that USB debugging is
enabled, accept the prompt on the phone, try another cable/USB port, and run
`flutter doctor -v` to see which Android setup step is missing.

## 5. Upload the source to GitHub

1. Keep `firebase_options.json`, Android's `google-services.json`, signing
   files, and generated build output out of Git. The project `.gitignore`
   excludes these local files; do not force-add them. In particular,
   `firebase_options.json` contains your WeatherAPI key.
2. On [GitHub](https://github.com/), create a **new empty repository**. Do not
   add a README, license, or `.gitignore` there because this project already
   has its own files.
3. In PowerShell, move into this project folder and run:

   ```powershell
   flutter clean
   git status --short --branch
   git add .
   git status --short
   ```

   This project is already initialized locally on the `main` branch. If you
   start from a fresh copy that is not a Git repository, first run
   `git init -b main`.
   Check the staged file list and make sure no local configuration or generated
   files appear. If something sensitive is listed, stop and fix `.gitignore`
   before continuing.
4. Commit and connect the empty GitHub repository (replace the placeholders
   with your GitHub username and repository name):

   ```powershell
   git commit -m "Initial commit"
   git remote add origin https://github.com/<YOUR-USERNAME>/<REPOSITORY-NAME>.git
   git push -u origin main
   ```

   If Git asks for your identity before committing, set your name and GitHub
   email with `git config --global user.name "Your Name"` and
   `git config --global user.email "you@example.com"`, then retry the commit.
   Git for Windows may open a browser to authenticate you. Choose **Private**
   when creating the repository if you do not want the source to be public.
5. To work from a fresh clone later, run `flutter pub get`, create your local
   `firebase_options.json` from `firebase_options.json.example`, and provide
   your own service configuration as described above.

## Features

- Search a city, see current conditions, hourly details, and a three-day forecast.
- View a calendar of saved daily temperatures and upcoming forecast highs for the selected city.
- Save favorite cities locally on Android and iOS.
- Use current-location weather with device permission.
- Weather data is loaded through a repository and exposed to the UI with Riverpod.
