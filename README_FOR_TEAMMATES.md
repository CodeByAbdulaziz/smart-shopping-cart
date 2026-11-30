# SmartCart teammate review copy

This ZIP is a review copy of the current working project, including uncommitted
source changes. Extract it to a new folder and work in that copy. The original
project was only read during export.

## Open and run in VS Code
1. Install Flutter with a Dart SDK satisfying ^3.13.3 (see pubspec.yaml), Chrome,
   VS Code, and the Flutter/Dart VS Code extensions.
2. Extract the ZIP and open its SmartCart folder (containing pubspec.yaml) using
   File > Open Folder in VS Code.
3. Run these commands in the VS Code terminal:

       flutter doctor
       flutter pub get
       flutter run -d chrome

This runs locally in guest mode. Flutter generates files in your extracted copy.
For optional Firebase Authentication:

    flutter run -d chrome --dart-define-from-file=firebase-config.json

Optional authentication connects to the existing Firebase project; account
actions can affect real accounts. Use guest mode for ordinary review.
Localhost may need authorization for Firebase sign-in.

Running the app does NOT automatically deploy or change the public Firebase
website. Publishing requires a separate explicit deployment and authorized
credentials. No such credentials are included.

## Included and excluded
Included: current source, tests, development tools, documentation, web files,
dependency manifests and lockfile, Flutter metadata, analysis configuration,
start-demo.ps1, 14 declared product images, 5 fonts with license notices, and
5 archived product-image fixtures required by an existing test.

firebase-config.json contains only the public Firebase browser API key, app ID,
project ID, messaging sender ID, auth domain, and public site URL. It is included
intentionally for optional authentication. firebase.json contains Hosting
settings; .firebaserc identifies the project; firebase-config.example.json is
the empty template. None grants administrative access. The original README's
statement that local Firebase config is excluded describes the repository;
this ZIP intentionally includes the reviewed public web configuration.

Excluded: Git history, build output, .dart_tool, Firebase/browser caches,
backups, IDE state, logs, temporary files, local verification screenshots,
unused alternative product images, and private credentials/authentication files.
Live-auth verification tools are preserved as source; they are for deliberate
owner-controlled testing and are not needed to run the app.

Optional tests: flutter test
Install Git too: one test uses git hash-object for the five archived image
fixtures. No Git history is needed. Tests were not run during export.

EXPORT_MANIFEST_SHA256.txt records every copied original file's SHA-256 hash.
The ZIP was reopened and every entry read and matched against its source bytes.
Main source and all declared assets were checked. Secret scanning and review
found no stored private credentials. Matches were the public Firebase key and
code expressions that generate temporary test passwords.