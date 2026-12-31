# apk/

Release APK and Android App Bundle artifacts are copied here after a build. Generated
artifacts — do not edit by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk ..\apk\dativa-1.0.0.apk
flutter build appbundle --release
Copy-Item ..\Source-Code\build\app\outputs\bundle\release\app-release.aab ..\apk\dativa-1.0.0.aab
```

Install on a connected phone with `adb install -r <file>.apk`, or with
`flutter install` from `Source-Code/`.

The current release build uses the Flutter debug signing config. Configure a production
keystore before publishing to a store. The latest AAB file was generated and checked as a
valid archive, but Flutter could not complete its debug-symbol check because Android
cmdline-tools (`apkanalyzer`) are missing from this machine.
