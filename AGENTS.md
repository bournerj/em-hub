# Agent instructions

General rules (principles, design file conventions, architecture) are in the shared file `~/code/rb/shared/AGENTS.md`, imported by `CLAUDE.md`. This file holds only what is specific to this project.

This project is EM Hub, the engineering management control centre: a native Mac app for engineering managers and their Head of Engineering. macOS comes first; web, iOS and possibly other platforms may follow. Keep design tokens, components and the data model platform-neutral so they can be reused, and don't assume a Mac window layout outside the Mac app.

## Design file

The design lives in the Paper file "engineering management control centre".

## Product

- Spec: https://claude.ai/artifact/4DM9XMxC6u28btVTE1wdeF
- Personal data (1:1s, growth plans, reviews, leave reasons, succession names) appears only in the engineering manager's view. The Head of Engineering sees succession gaps by team, with no names.
- Teams and people are never ranked against each other.

## Architecture specifics

- Library modules: `EMCore`, `DesignSystem`. Component modules: `SessionComponent`, `TodayComponent`. UI modules: `NavigationUI`, `TodayUI`. App wiring: `CompositionRoot`, `RootNavigation`.
- No raw strings: each UI module has `Resources/Localizable.xcstrings` and a typed `*Strings` enum with a translator comment per key.
- Announce changes to VoiceOver (`ScreenAnnouncement`, `.dsAnnouncing`).
- Run `scripts/check-design-system.sh` and `scripts/check_localisation.py` before finishing.
