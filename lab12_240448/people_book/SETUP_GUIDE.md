# People Book: setup guide

1. Create the project and add the packages
   flutter create people_book --empty
   cd people_book
   flutter pub add http flutter_bloc shared_preferences sqflite path
   flutter pub add --dev bloc_test sqflite_common_ffi

2. Copy the files from this zip into the project, keeping the same paths
   lib/main.dart
   lib/models/person.dart, lib/models/people_page.dart
   lib/data/people_api.dart, lib/data/settings_store.dart, lib/data/favourites_db.dart
   lib/cubit/people_cubit.dart, lib/cubit/settings_cubit.dart, lib/cubit/favourites_cubit.dart
   lib/screens/people_screen.dart, details_screen.dart, favourites_screen.dart, settings_screen.dart
   lib/widgets/person_tile.dart, lib/widgets/note_dialog.dart
   bin/peek.dart
   test/models_test.dart, api_test.dart, people_cubit_test.dart, settings_store_test.dart, favourites_db_test.dart
   test/fixtures/people.json
   NOTES.md (project root)
   Delete test/widget_test.dart if flutter create made one.

3. Add the INTERNET permission in android/app/src/main/AndroidManifest.xml, above <application ...>
   <uses-permission android:name="android.permission.INTERNET"/>

4. Check and run
   dart run bin/peek.dart
   flutter pub get
   flutter analyze
   flutter test
   flutter run     (Android emulator or phone; sqflite does not run in Chrome)

5. Replace test/fixtures/people.json with your own saved response from
   https://randomuser.me/api/1.4/?results=3&seed=lab12 (the tests accept it).

6. Commit with the tags
   git add pubspec.yaml bin test/fixtures && git commit -m "P1 setup" && git tag p1-setup
   git add lib/models lib/data/people_api.dart test/models_test.dart test/api_test.dart && git commit -m "P2 api" && git tag p2-api
   git add lib/cubit/people_cubit.dart lib/screens/people_screen.dart lib/screens/details_screen.dart lib/widgets/person_tile.dart test/people_cubit_test.dart && git commit -m "P3 cubit" && git tag p3-cubit
   git add lib/data/settings_store.dart lib/cubit/settings_cubit.dart lib/screens/settings_screen.dart lib/main.dart test/settings_store_test.dart && git commit -m "P4 prefs" && git tag p4-prefs
   git add -A && git commit -m "P5 sqlite" && git tag p5-sqlite
   git push origin main --tags

7. Windows only: if flutter test says sqlite3.dll is missing, download it from sqlite.org and put it in the project root.
