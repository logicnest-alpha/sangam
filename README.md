# Sangam

Sangam is a Flutter-based community action platform for organizing local impact projects, volunteer coordination, AI-assisted issue detection, and measurable social impact.

## Structure

- lib/app: app bootstrap and theme wiring
- lib/features/home/presentation: home feed experience
- lib/features/map/presentation: smart map experience
- lib/features/community/presentation: community circles experience
- lib/features/profile/presentation: profile and impact summary

## Getting started

1. Install Flutter SDK.
2. Run `flutter pub get`.
3. Run on web-server to avoid Chrome launch issues:
   ```powershell
   flutter run -d web-server
   ```
4. Alternatively, run on Edge if Chrome fails:
   ```powershell
   flutter run -d edge
   ```
5. If you want Windows desktop support, enable it and generate desktop files:
   ```powershell
   flutter config --enable-windows-desktop
   flutter create .
   flutter pub get
   flutter run -d windows
   ```

## Notes

- `lib/core/supabase/supabase_client.dart` now uses the Supabase project URL, not the REST endpoint.
- If Chrome fails with a paging file or launch error, use `web-server` or `edge`.
- If Flutter resolves to the wrong `flutter` binary, add `C:\Users\visha\develop\flutter\bin` to the front of your PATH.
