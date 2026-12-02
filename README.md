# Hanoi Go MVP 1.2

Flutter starter project for iOS and Android, with a starter Supabase schema and a merchant portal shell.

## Run locally
1. Install Flutter on a development computer.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Supabase
1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Review and strengthen all Row Level Security policies before public launch.

## Cloud builds
Connect this repository to Codemagic and select `codemagic.yaml`.
Android workflow creates a release APK.
The iOS workflow requires valid Apple signing assets and a unique bundle identifier before it can produce a distributable IPA.

## Important limitations
This is a starter MVP scaffold, not a finished production app. Demo listings are placeholders. Authentication screens, live Supabase queries, complete merchant CRUD, admin approval UI, payments, maps, image upload, localization framework, privacy and abuse protections still need implementation and testing. Never commit service_role keys, passwords, signing certificates, or private keys.
