# Luma — native iPhone learning app
Version 0.4.0 (build 4) · SwiftUI · iOS 17+

Luma is a local-first Spanish learning app project with a purple and white visual identity and a structured path for beginner through advanced practice. v0.4 is a substantial expansion of the v0.1 source project. It keeps the same bundle identifier and progress-storage key to preserve old progress when installed over a compatible signed build.

## Course
- 96 lessons and 696 authored phrase/vocabulary items (not 696 distinct dictionary words); vocabulary units split into six-item sessions
- A1 foundations, A2 everyday conversation, B1 independent Spanish, B2 confident expression, C1 advanced Spanish, C2 nuance & mastery
- Spanish-first paraphrase comprehension and model recall for B1–C2 expansion lessons; optional English translation; accent-sensitive advanced writing checks
- 26 grammar reference topics, 14 graded reading/listening passages, 42 comprehension questions, listening-only mode, searchable phrase library
- 8 unlockable scripted adventures; original illustrated Mexico City-inspired world artwork
- 18-question placement check, manual level selection, 8 open-ended writing/speaking tasks with models and self-review
- Mexican and Spain Spanish installed device voices; on-device speech recognition where supported (transcript comparison, not phonetic grading)
- Adaptive review exercise difficulty: meaning recognition, listening, then typed recall as the review interval increases; review timing expands after successful scheduled retrieval
- All core content and progress are local. This release has no AI tutor, server, API key, or subscription requirement.

## Reward experience
- Ten bundled original app sound cues, including progressively richer combos, discovery, retry, lesson completion, level-up, planting and watering. Created with Sound and edited for short duration, gentle peaks and fades
- Animated purple bursts, completion celebrations, progress changes, haptic feedback and collectible crystal stages that remain earned
- Daily and weekly optional challenges, non-expiring crystals and persistent milestone badges
- XP, levels, streaks and mastery progress; no lives, countdown pressure, paid loot, or punishments for missing a day
- Sound toggle and volume, haptic toggle, animation toggle and iOS Reduce Motion handling
- Speech audio is separate from reward sounds; reward cues honor Silent Mode

## Run on iPhone (Windows-friendly workflow)
This ZIP contains native Xcode source, not a signed IPA. A Mac/Xcode or macOS cloud runner is required to build; Windows itself cannot build or sign a SwiftUI iOS target.
1. Extract the outer Luma folder. Open Luma.xcodeproj in Xcode on a Mac, with iOS 17+ support.
2. Select Luma scheme and run an iPhone simulator first.
3. For a physical device, choose your Apple Developer team in Signing & Capabilities. Keep the existing bundle ID if it is yours; otherwise choose a unique identifier and note that changing it creates a separate app installation and data container.
4. For TestFlight: create/select the Luma record in App Store Connect, sign and archive on Xcode, then upload the archive. Follow Apple's current requirements. A simulator build is not installable on a phone.
5. Optional: put the contents of the outer Luma folder in your own GitHub repo. The included workflow builds an unsigned simulator target for compile checks. It does not sign, publish or upload to TestFlight.

## Validation
Run python3 Scripts/validate_project.py from the outer Luma folder to check source references, lesson counts and IDs, adventure prerequisites, quiz choices, scheme/asset metadata and WAV duration/peaks. The authoring environment did not have Xcode, iOS SDK, Swift compiler, or iPhone runtime: native compilation, layout testing, sound listening/device feedback and device install remain to be verified. The sound files were decoded and checked for duration/levels; subjective audio review requires a device or playable audio environment.
See QA.md for the device test checklist.

## Scope and limitations
Course labels describe a learning progression, not an accredited CEFR result. v0.4 provides challenging material reaching selected C1/C2-style structures, but it is not a complete C2 course or a guarantee of fluency. The 10,518-entry frequency-based word bank is included. Frequency bands are not expert-validated CEFR lists; the dictionary glosses are adapted automatically and can contain ambiguity or regional variation. Authored contextual lessons, native-speaker recordings and independently validated language assessments are not exhaustive. Offline conversations remain scripted, and speech recognition compares recognized words rather than rating accent. Lesson content uses mainly Latin American Spanish, with selected regional contrasts and Spanish voice choices. Native voices and speech recognition support depend on the device. The AI tutor is deliberately removed for this release. No AI connection or credentials are needed.

## Source layout
- LumaApp.swift: navigation, daily dashboard, skill path, settings, progress
- Curriculum.swift, AdvancedCourse.swift, VocabularyCourse.swift: stable IDs and course content
- LessonView.swift: guided exercises, adaptive review and adventures
- Rewards.swift: sound player, crystal, reward effects and collection
- Progress.swift: preserved local progress, delayed review, permanent rewards and challenges
- AssessmentView.swift: placement, free writing and speaking
- SpeakView.swift: model audio and on-device recognition
- GrammarGuide.swift: reference explanations
- ReadingView.swift, AdvancedReading.swift: graded reading and search
- AdvancedAdventures.swift: additional guided conversations
- Assets.xcassets: original Luma branding and world art
- Sounds: ten WAV effects bundled in the application


## New in 0.4 – Mi jardín
- Original isometric pixel-art garden (18 original native image sprites), 6 permanent expansions and 50 seed milestones spanning the full 10,518-word curriculum. New unique study items add seedlings automatically; successful due reviews water plants; permanent mastery awards bring flowers into bloom. Completed course levels also unlock expansions. No plants wilt and there is no daily penalty.
- Choose unlocked plant varieties, rearrange and swap plants in a growing grid, collect a one-time bloom keepsake without removing a plant, listen to Spanish names of plants and decorations.
- Day/night based on local time, manually selectable daylight, rain or night scenes, seasonal colors, animated butterflies, birds and fireflies, pond, bridge, lantern, greenhouse and fountain. Reduced-motion/animation setting freezes ambient animation.
- New Sound-generated planting and watering effects; existing mastery/level cues used for harvest and expansions. Reward settings and silent mode respected.
- Garden tab takes the fifth tab slot. Progress is still available through Today.
- Garden save is an optional field added to luma.progress.v1. Existing progress, XP, lessons, mastered items, saved words and bundle ID com.lccreative.luma are unchanged. Older saved reviewed items receive initial water credit. The app retains one previous valid progress snapshot and preserves an unreadable blob for recovery before attempting a backup restore. Use same signing team and update in place; uninstalling is not a backup strategy.
- Run Codemagic's compile-only workflow, which validates files and runs native Swift garden model checks before the simulator build. Native compilation and actual iPhone test remain pending; no TestFlight upload is configured automatically.
- Art source: Scripts/build_garden_art.py (Pillow needed only to regenerate the already bundled PNGs). No external game assets. Dictionary attributions remain in Luma/Lexicon/ATTRIBUTION.txt.
