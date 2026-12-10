# Campus Student Management System

A responsive Flutter application for student sign-in, registration, and profile
management. Firebase Authentication handles accounts; Cloud Firestore stores
student records in the `students/{uid}` collection.

## Project structure

```text
lib/
  app.dart                         Theme, Firebase setup screen, auth gate
  firebase_options.dart            Generated Firebase app options
  main.dart                        Firebase initialization and app startup
  data/student_options.dart        Shared department and year choices
  models/student_profile.dart      Student profile data model
  screens/
    auth/login_screen.dart         Email/password sign-in
    auth/register_screen.dart      Student registration
    dashboard_screen.dart          Student overview and summary
    profile_screen.dart            Edit student profile
    student_home_screen.dart       Responsive navigation and sign-out
  services/student_repository.dart Firebase Auth and Firestore operations
  widgets/                         Shared branding and authentication layout
test/
  widget_test.dart                 Startup and form validation tests
firestore.rules                    Per-student Firestore access rules
```

## Firebase setup

This app is connected to Firebase project `registration-page-6cb95`, with
separate Campus web and Android app registrations. The generated
`lib/firebase_options.dart` initializes Firebase for Chrome and Android.

In the Firebase console, enable **Email/Password** under Authentication →
Sign-in method and create a Cloud Firestore database if they are not already
enabled for this project. To connect a different Firebase project, run:

   ```sh
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-project-id> --platforms=android,web
   ```

In Firestore, configure security rules so each signed-in student can read and
write only their own `students/{uid}` document. Do not deploy open test rules
to production. The included `firestore.rules` provides this per-student access
policy. Review it before deploying with
`firebase deploy --only firestore:rules`, since deploying replaces the project's
current Firestore rules.

## Install, run, and verify

```sh
flutter pub get
flutter run -d chrome
```

To run on another available target, list devices with `flutter devices` and
replace `chrome` with that device ID.

```sh
flutter analyze
flutter test
```

## Web deployment

Build the static Flutter web app after Firebase has been configured:

```sh
flutter build web --release
```

The deployable site is in `build/web`. For Vercel, deploy that directory as a
static site (or configure your CI to run the Flutter web build and publish
`build/web`). Vercel's build environment must have Flutter installed if it runs
the build itself. Add the Firebase web app configuration through
`flutterfire configure` before deployment; Firebase web configuration is
included in the client bundle and is not a substitute for secure Firestore
rules. Add your deployed Vercel domain to Firebase Authentication's authorized
domains before testing sign-in on the deployed site.

## GitHub and Vercel deployment

The repository includes a GitHub Actions workflow at `.github/workflows/flutter-ci.yml`.
It installs the stable Flutter SDK, runs `flutter analyze` and `flutter test`, and
builds the web release on pushes to `main` and on pull requests.

To deploy with Vercel, import this GitHub repository in Vercel and keep the
project root at the repository root. The included `vercel.json` installs the
stable Flutter SDK, fetches Dart dependencies, builds the release, and publishes
`build/web`. After the first deployment, add the assigned Vercel domain to
Firebase Authentication's authorized domains.
