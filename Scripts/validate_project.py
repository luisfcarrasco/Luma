"""Static asset and content integrity checks; not a substitute for xcodebuild."""
from pathlib import Path
import re, json, wave, struct, xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
src=root/'Luma'
sources={f.name:f.read_text() for f in src.glob('*.swift')}
unit_ids=[]
for fname,pattern in [('Curriculum.swift',r'\bunit\("([^"]+)",'),('AdvancedCourse.swift',r'\badvancedUnit\("([^"]+)",'),('VocabularyCourse.swift',r'\bvocabularyUnit\("([^"]+)",')]:
    ids=re.findall(pattern,sources[fname]); unit_ids.extend(ids)
assert len(unit_ids)==len(set(unit_ids))==96
rows=[]
for fname in ['Curriculum.swift','AdvancedCourse.swift','VocabularyCourse.swift']:
    rows += re.findall(r'^\s*\(".*"\s*,\s*".*"\s*,\s*".*"\s*,\s*".*"\),?$',sources[fname],re.M)
assert len(rows)==696,len(rows)
scenes=re.findall(r'Adventure\(id:\s*"([^"]+)".*?prerequisite:\s*"([^"]+)"',sources['Curriculum.swift']+sources['AdvancedAdventures.swift'])
assert len(scenes)==8 and len(set(x[0] for x in scenes))==8
assert all(p in unit_ids for _,p in scenes)
for line in (sources['Curriculum.swift']+sources['AdvancedAdventures.swift']).splitlines():
    if 'Turn(id:' not in line:continue
    match=re.search(r'answer:"(.*?)",choices:\[(.*?)\],explanation:',line)
    assert match and match[1] in re.findall(r'"([^"]*)"',match[2]),line
reading=sources['ReadingView.swift']+sources['AdvancedReading.swift']
assert len(re.findall(r'\.init\(title:',reading))==14
assert len(re.findall(r'\.init\(prompt:',reading))==42
assert len(re.findall(r'\.init\(title:',sources['GrammarGuide.swift']))==26
assessment=sources['AssessmentView.swift']
assert len(re.findall(r'\.init\(level:\.',assessment))==18
assert len(re.findall(r'\.init\(id:',assessment))==8
project=(root/'Luma.xcodeproj/project.pbxproj').read_text()
ids=set(re.findall(r'([0-9A-F]{24}) /\* .*? \*/ =',project))
refs=set(re.findall(r'\b[0-9A-F]{24}\b',project))
assert refs==ids,refs-ids
assert 'MARKETING_VERSION = 0.9.0;' in project
for f in sources:assert f in project,f
assert 'path = Sounds;' in project
for j in src.rglob('*.json'):json.loads(j.read_text())
for x in root.rglob('*.xcscheme'):ET.parse(x)
names=['correct','retry','combo','comboHigh','comboPeak','mastery','complete','level','plant','water']
for name in names:
    with wave.open(str(src/'Sounds'/f'{name}.wav')) as w:
        assert w.getsampwidth()==2
        seconds=w.getnframes()/w.getframerate()
        samples=struct.unpack('<'+'h'*(w.getnframes()*w.getnchannels()),w.readframes(w.getnframes()))
        peak=max(abs(x) for x in samples)/32768
        assert .2<seconds<3 and 0.05<peak<.95,(name,seconds,peak)
        print(f'Audio {name}: {seconds:.2f}s, peak {peak:.2f}')
print('PASS: 96 lessons, 696 phrase/vocabulary items, 26 grammar guides, 14 readings (42 questions), 8 adventures, 18 placement questions, 8 self-expression tasks.')
print('PASS: all project IDs resolve, all Swift files and sound folder referenced, JSON/XML parse, all adventure prerequisites and correct choices valid.')

lex=json.loads((src/'Lexicon/words.json').read_text())
assert len(lex)==10518
assert len({x['word'] for x in lex})==len(lex)
assert [sum(x['band']==i for x in lex) for i in range(6)]==[700,1200,1800,2200,2300,2318]
assert all(x['word'] and x['meaning'] and x['pos'] and isinstance(x['more'],list) for x in lex)
assert 'path = Lexicon;' in project and 'path = PrivacyInfo.xcprivacy;' in project
assert 'luma.progress.v1' in sources['Progress.swift']
assert 'PRODUCT_BUNDLE_IDENTIFIER = com.lccreative.luma;' in project
ET.parse(src/'PrivacyInfo.xcprivacy')
print('PASS: 10,518 unique dictionary headwords, all six frequency bands, lexicon resource, unchanged progress key and bundle ID.')

from collections import Counter
assert not (src/'TutorView.swift').exists() and not (root/'TutorServer').exists()
assert not any('TutorView' in v or 'URLSession' in v or 'OPENAI_API_KEY' in v for v in sources.values())
assert 'GardenModel.swift' in project and 'GardenView.swift' in project
assert 'GardenSave? = nil' in sources['Progress.swift']
assert 'gardenReview:run.review' in sources['LessonView.swift']
assert 'CURRENT_PROJECT_VERSION = 10;' in project
garden_assets=list((src/'Assets.xcassets').glob('garden_*.imageset'))
assert len(garden_assets)==18
for asset in garden_assets:
    j=json.loads((asset/'Contents.json').read_text()); name=j['images'][0]['filename']; p=asset/name
    with p.open('rb') as f:
        assert f.read(8)==b'\x89PNG\r\n\x1a\n'
        f.read(8)
        assert struct.unpack('>II',f.read(8))==(40,48)
    assert p.stat().st_size>120
# Model thresholds and layout capacity check independent of native compiler.
thresholds=[int(x) for x in re.search(r'static let thresholds = \[([^]]+)\]',sources['GardenModel.swift'])[1].split(',')]
assert len(thresholds)==50 and thresholds==sorted(set(thresholds))
for n,limit in [(4,20),(5,80),(6,250),(7,750),(8,2000),(9,100000)]:
    cap=sum((x+y)%2==0 or (x+y)%4==1 for y in range(n) for x in range(n))
    assert sum(t<limit for t in thresholds)<=cap
assert 'garden.harvested' not in sources['Progress.swift'] # state is persisted in the GardenSave field, not a separate resettable store
print('PASS: six garden sizes, 50 permanent seed milestones, capacity, 18 original pixel sprites, 10 reward cues, no tutor or network client.')

assert "JourneyRules.swift" in project and "JourneyView.swift" in project
assert "JourneyRules.passed" in sources["LessonView.swift"]
assert "migrated.journeyChecks = migrated.units" in sources["Progress.swift"]
assert "mistakeIDs" in sources["Progress.swift"]
print("PASS: path sources, checkpoint gate, previous-progress migration and mistake storage referenced.")

# All Swift files must be actual members of the source group and build phase.
group=re.search(r'/\* source group \*/ = .*?children = \((.*?)\);',project)[1]
phase=re.search(r'/\* sources \*/ = .*?files = \((.*?)\);',project)[1]
for name in sources:
    file_id=re.search(r'([A-F0-9]{24}) /\* file '+re.escape(name)+r' \*/',project)[1]
    build_id=re.search(r'([A-F0-9]{24}) /\* build '+re.escape(name)+r' \*/',project)[1]
    assert file_id in group and build_id in phase, name
print("PASS: all Swift files are members of both Xcode source group and sources build phase.")

# 0.6 tap audio, speech ownership, lesson experience and tolerant grading.
with wave.open(str(src/'Sounds/tap.wav')) as w:
    assert w.getsampwidth()==2 and w.getnchannels()==1
    assert 0.04 < w.getnframes()/w.getframerate() < 0.15
    values=struct.unpack('<'+'h'*(w.getnframes()),w.readframes(w.getnframes()))
    assert 0.03 < max(abs(v) for v in values)/32768 < 0.8
assert 'AnswerRules.swift' in project and 'TranslationVariants.matches(typed,expected:p.spanish,id:p.id)' in sources['LessonView.swift']
assert 'lessonOverview' in sources['LessonView.swift'] and '.flash' not in sources['LessonView.swift']
assert 'AnswerShake' in sources['LessonView.swift'] and 'StarShower' in sources['LessonView.swift']
assert 'TapSoundObserver' in sources['LumaApp.swift'] and 'var appearance = "Light"' in sources['LumaApp.swift']
assert 'if ownsAudioSession' in sources['SpeakView.swift'] and 'speechActive' in sources['Rewards.swift']
assert 'voiceStyle' in sources['Progress.swift'] and 'usesApplicationAudioSession' in sources['Progress.swift']
print("PASS: tap waveform, lesson overview, forgiving grading, stars/shake, light default, and audio ownership references.")

# Validate every authored grammar contrast against the phrase data (not just the count).
import unicodedata
def norm(s):
    return ''.join(c for c in unicodedata.normalize('NFD',s.casefold()) if not unicodedata.combining(c) and c.isalnum())
phrase_map={}
for file in ("Curriculum.swift","AdvancedCourse.swift"):
    current=None;index=0
    for line in sources[file].splitlines():
        match=re.search(r'(?:unit|advancedUnit)\("([^"]+)",',line)
        if match: current=match.group(1);index=0
        row=re.match(r'\s*\("([^"]+)",',line)
        if current and row:
            phrase_map[f"{current}-{index}"]=row.group(1);index+=1
contrasts=re.findall(r'^\s*"([^"]+)": \("([^"]+)",\[([^]]+)\]\),',sources['LessonView.swift'],re.M)
assert len(contrasts)==116,len(contrasts)
for id,word,distractors in contrasts:
    assert id in phrase_map,(id,word)
    assert norm(word) in [norm(t) for t in phrase_map[id].split()],(id,word,phrase_map[id])
    options=[word]+re.findall(r'"([^"]+)"',distractors)
    assert len(set(map(norm,options)))==len(options),(id,options)
assert 'consolidatedTopics' in sources['Progress.swift'] and 'SpiralPlanner' in sources['JourneyRules.swift']
assert 'spiralIDs' in sources['LessonView.swift'] and 'TranslationVariants.matches' in sources['LessonView.swift']

print("PASS: 116 original grammar contrasts, valid targets and unique options; spiral practice and translation variants referenced.")

# 0.8: text-only lessons and focused home. Stored story and vocabulary IDs stay compatible.
lesson=sources['LessonView.swift']
assert 'enum Kind: Equatable { case meaning, reverse, build, write, cloze, match }' in lesson
assert not any(x in lesson for x in ['.listen', '.dictation', '.speak', 'voice.say(', 'SpeechPractice()', 'StoryView:'])
home=sources['JourneyView.swift']
assert 'currentCard(current)' in home and 'Continue lesson' in home and 'All lessons' in home
assert 'Completed lessons' in home and 'Upcoming lessons' in home and 'StrengthenCard(action:strengthen)' in home
assert 'showLevels=true' in home and 'Change level' in home
assert 'Word trail' not in home and 'VocabularyPath()' not in home and 'StoryView(' not in home and 'ReadingLibrary()' not in home
assert 'Label("Stories"' not in sources['LumaApp.swift'] and 'VocabularyBrowser()' in sources['LumaApp.swift']
assert 'startStrengthening' in sources['LumaApp.swift']
print("PASS: text-only questions, prominent next step and lesson history, adaptive practice, streamlined tabs, optional dictionary.")

assert "UIColor(red:238.0/255.0,green:239.0/255.0,blue:243.0/255.0,alpha:1)" in sources["LumaApp.swift"]
print("PASS: cool gray background and retained violet/white palette.")

# Studio home: real stage progress and original actions remain wired.
assert 'allLessonsLink' in home and 'stepsTotal=total+2' in home
assert 'store.data.unitParts?' in home and 'store.consolidatedTopics.contains(unit.id)' in home
assert 'if checking { checkpoint(unit) } else if strengthening { consolidate(unit) } else { start(unit) }' in home
assert 'Text("Luma")' in home and 'Text("Spanish")' in home and 'studioSurface()' in home
assert 'Color.panel' in home and 'strokeBorder' in home and 'Color.softLuma' in home
print("PASS: Studio home styles, real progress and unchanged action routes.")
