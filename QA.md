# Luma 0.4 device acceptance checklist

Static checks: run Scripts/validate_project.py. Native checks require Xcode and an iPhone or simulator.

1. Build Debug on simulator with the Luma scheme. Launch and navigate all five tabs.
2. On Today, select a level or placement; confirm recommended lesson changes. Open one lesson in each A1–C2 group; finish a full basic lesson and a two-part vocabulary unit.
3. Answer correctly and incorrectly, complete a 3/6/9 combo, and observe XP, short chimes, richer combo audio, haptics, and burst animations. Confirm level-up and lesson completion screens. Verify audio doesn't obscure a Spanish utterance.
4. Turn off reward sound; verify TTS still plays and reward cues stop. Test sound volume, Silent Mode, haptics, dark mode and iOS Reduce Motion.
5. Finish a three-session weekly goal and daily XP challenge, claim both rewards; try claiming again. Restart app and verify crystals, achievements and claims persist. Missing a day must never erase earned items. Replay a completed lesson before review is due: mastery interval must not increase early.
6. Review a due phrase, including accent-sensitive recall in Spanish-first mode. Confirm difficulty increases by interval, and an error schedules early review.
7. Finish one reading and adventure, verify first completion XP only. Try the listening-only toggle, translation hints, 18-question placement and C2 expression journal; restart and verify draft.
8. On physical iPhone, authorize speech recognition/microphone. Verify on-device speech works when supported, final transcript stops microphone, permissions-denied fallback works, and audio resumes after leaving recording.
9. Check Dynamic Type and VoiceOver, reduced motion, small iPhone and large display, iOS 17+, portrait and landscape if orientation allowed.
10. Build Release and archive after choosing the developer team and correct bundle identifier. Validate signed build before TestFlight.


## v0.4 release gate
- Install v0.2 or v0.3, complete a lesson, save XP/review/crystal/streak, update in place with v0.4 signed by same team; verify values remain and garden reflects previous learning.
- Verify vocabulary counts, search accents/English, save/remove, complete a six-word session, spelling, due review and sounds.
- Fresh install: garden starts empty except the bench; answer a first unique item and verify a seedling. Complete additional items to expand; schedule a due review, verify water grows only after first-try due recall; master an item and verify permanent bloom. Keep missing days and deliberately miss a review; no existing bloom or unlocked expansion should disappear.
- Inspect each tier, auto/day/night/rain mode, seasonal palette, butterfly/bird/firefly motion and Reduce Motion. Check on small and large iPhone. Test tap, VoiceOver plot list, pronunciation, select unlocked plant, move/swap, harvest keepsake, relaunch and verify persistent layout and keepsake.
- Test sound volume, silent mode, haptics, speech, no AI links or server requests, offline mode and settings.
- Native Swift model checks included in Codemagic; simulator compilation and physical device tests required before distribution.
