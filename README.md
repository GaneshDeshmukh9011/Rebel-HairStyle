# Rebel Hairstyle (TrimPro) - Phase 1

## Before the GitHub build works you MUST add one file

`lib/firebase_options.dart` is created from YOUR Firebase project. On your laptop:

1. Create the Firebase project and enable Email/Password + Firestore (see the Phase 1 guide).
2. Run once, in any empty Flutter project folder:
       dart pub global activate flutterfire_cli
       flutterfire configure
3. Upload the generated `lib/firebase_options.dart` into this repo's `lib/` folder.
   Keep the repo PRIVATE.

## Build the APK on GitHub

1. Push everything to the `main` branch.
2. GitHub -> Actions tab -> "Build APK" -> wait ~5-10 minutes.
3. Open the finished run -> Artifacts -> download `rebel-hairstyle-apk` (a zip) -> unzip -> app-release.apk.
4. Copy the APK to your phone and install it.

You can also run it manually: Actions -> Build APK -> Run workflow.
