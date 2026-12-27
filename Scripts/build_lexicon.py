"""Build the app's separate openly licensed lexical dataset from parsed source rows.
Input is JSON array of dictionary entries in rank order. Do not use generated filler.
"""
import json, pathlib, argparse, re, unicodedata
p=argparse.ArgumentParser()
p.add_argument("input",type=pathlib.Path); p.add_argument("output",type=pathlib.Path)
a=p.parse_args()
rows=json.loads(a.input.read_text())
# Editorial review of frequent terms, including cases where dictionary sense ordering
# did not match the intended common meaning. Additional senses remain context-dependent.
overrides={
'venir':('v','','to come',['to arrive']),
'haber':('v','','to have (auxiliary verb)',['there is; there are (hay)']),
'deber':('v','','to owe; to have to',['must; should']),
'gustar':('v','','to please; to like (as in me gusta)',['to taste']),
'mi':('det','','my',['the musical note mi']),
'buena':('adj','','good (feminine singular)',['kind; suitable']),
'mañana':('adv','','tomorrow',['morning (noun: la mañana)']),
'cuenta':('n','f','account; bill; count',[]),
'sacar':('v','','to take out; to remove',['to get; obtain']),
'contar':('v','','to count; to tell',['to rely on (contar con)']),
'mismo':('adj','','same; identical',['oneself (with pronouns)']),
'dejar':('v','','to leave; to let',['to stop doing (dejar de)']),
'pasar':('v','','to pass; to happen',['to spend (time)']),
'encontrar':('v','','to find; to meet',[]),
'querer':('v','','to want; to love',[]),
'por':('prep','','by; for; through',['because of; per']),
'para':('prep','','for; in order to',['by a deadline; toward']),
'ser':('v','','to be (identity or defining property)',[]),
'estar':('v','','to be (state or location)',[]),
'se':('pron','','reflexive, reciprocal or impersonal pronoun',[]),
'ya':('adv','','already; now',['yet; anymore (depending on context)']),
'él':('pron','','he; him',[]),
'ella':('pron','','she; her',[]),
'yo':('pron','','I',[]),
'tú':('pron','','you (informal singular)',[]),
'usted':('pron','','you (formal singular)',[]),
'ustedes':('pron','','you (plural)',[]),
'de':('prep','','of; from',[]),
'qué':('pron','','what?',[]),
'que':('conj','','that; who; which',[]),
'el':('art','m','the (masculine singular)',[]),
'sobre':('prep','','on; about; above',[]),
'retrasado':('adj','','delayed; running late',[]),
'conseguir':('v','','to get; to achieve',[]),
'llevar':('v','','to carry; to take; to wear',[]),
'traer':('v','','to bring',[]),
'detente':('n','m','protective religious badge or emblem',[]),
'embarazo':('n','m','pregnancy',[]),
'embarazada':('adj','','pregnant',[]),
'actual':('adj','','current; present-day',[]),
'asistir':('v','','to attend; to assist',[]),
'pretender':('v','','to intend; to claim; to aspire',[]),
'sensible':('adj','','sensitive; perceptible',[]),
'éxito':('n','m','success',[]),
'carpeta':('n','f','folder; binder',[]),
'sopa':('n','f','soup',[]),
'ropa':('n','f','clothing',[]),
'vaso':('n','m','glass; cup (drinking vessel)',[]),
'embarcar':('v','','to board; to embark',[]),
'coger':('v','','to take; to grab (common in Spain; regional meanings vary)',[]),
'ordenador':('n','m','computer (especially Spain)',[]),
'computadora':('n','f','computer (especially Latin America)',[]),
}
bad=re.compile(r'^(?:figurative senses?|literal senses?|general senses?|other senses?|transitive|intransitive|reflexive|pronominal|main senses?|general meaning|in the literal sense|in a figurative sense)[.: ]*$',re.I)
offensive=re.compile(r'\b(?:retarded|retard|faggot|nigger|cunt|whore|slut|fuck\w*|shit\w*|asshole\w*)\b',re.I)
seen=set(); output=[]
for row in rows:
    word=unicodedata.normalize('NFC',row['word'].strip().lower())
    if word in seen: continue
    if word in overrides:
        pos,gender,meaning,more=overrides[word]
    else:
        pos,gender=row['pos'],row['gender']
        senses=[s.strip() for s in [row['meaning']]+row['more'] if s.strip() and not bad.fullmatch(s.strip()) and not offensive.search(s) and not s.strip().endswith(':')]
        if not senses:continue
        meaning,*more=senses
    seen.add(word)
    output.append(dict(word=word, pos=pos,gender=gender,meaning=meaning,more=more[:2]))
# Add high-priority basics that are absent because of frequency-source tagging.
extra=[('no','adv','','no; not'),('sí','adv','','yes'),('la','art','f','the (feminine singular)'),('los','art','m-p','the (masculine plural)'),('las','art','f-p','the (feminine plural)'),('un','art','m','a; an'),('una','art','f','a; an'),('lo','pron','','it; him; that which'),('me','pron','','me'),('te','pron','','you; yourself'),('le','pron','','to him; to her; to you'),('nos','pron','','us; ourselves'),('su','det','','his; her; your; their'),('tu','det','','your (informal singular)'),('este','det','','this'),('ese','det','','that')]
add=[dict(word=w,pos=pos,gender=g,meaning=m,more=[]) for w,pos,g,m in extra if w not in seen]
output=add+output
assert len(output)>=10000 and len({x['word'] for x in output})==len(output)
# Approximate learning bands from frequency order; not CEFR certification.
ends=[700,1900,3700,5900,8200,len(output)]
for i,row in enumerate(output):
    row['rank']=i+1
    row['band']=next(b for b,end in enumerate(ends) if i<end)
a.output.write_text(json.dumps(output,ensure_ascii=False,separators=(',',':'))+'\n')
print(len(output), 'unique vocabulary entries', [ends[0]]+[ends[i]-ends[i-1] for i in range(1,len(ends))])
