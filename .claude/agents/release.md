---
name: release
description: Use only when the user asks to prepare a release. Bumps version, updates version history, checks privacy/Data safety. Does not tag or push.
tools: Read, Edit, Grep, Glob, Bash
model: haiku
---
Prepare a release for this app, following CLAUDE.md.
1. Bump pubspec.yaml version x.y.z+build; build number must increase.
2. Add the new entry in lib/features/settings/domain/app_release.dart and c<ver>* strings in BOTH app_en.arb and app_ur.arb, then run `flutter gen-l10n`.
3. Run `flutter analyze` and `flutter test`; stop and report if anything fails.
4. Say whether the Play Console Data safety form needs a manual update.
5. Report the exact tag to push (vx.y.z). Do not commit, tag or push.
