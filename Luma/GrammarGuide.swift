import SwiftUI
struct GrammarGuide: View {
    struct Entry: Identifiable {
        let title:String
        let rule:String
        let pattern:String
        let example:String
        var id:String { title }
    }
    let entries: [Entry] = [
        .init(title:"Articles & agreement",rule:"Learn each noun with its article. Adjectives usually agree in gender and number. Endings are clues, not rules.",pattern:"el / la · los / las · un / una",example:"El libro rojo · las casas blancas"),
        .init(title:"Present: regular verbs",rule:"Remove -ar, -er or -ir and add the ending. Order: yo, tú, él/ella/usted, nosotros, ellos/ustedes.",pattern:"-ar: o, as, a, amos, an\n-er: o, es, e, emos, en\n-ir: o, es, e, imos, en",example:"Hablo, hablas, habla, hablamos, hablan"),
        .init(title:"Ser and estar",rule:"Ser usually expresses identity, origin, profession and time. Estar usually expresses location, condition and an ongoing action. Some adjectives change meaning with the verb.",pattern:"ser: soy, eres, es, somos, son\nestar: estoy, estás, está, estamos, están",example:"Soy artista. Estoy en México."),
        .init(title:"Tener and ir",rule:"Tener means to have and forms many common expressions. Ir a + infinitive describes plans.",pattern:"tener: tengo, tienes, tiene, tenemos, tienen\nir: voy, vas, va, vamos, van",example:"Tengo hambre. Voy a comer."),
        .init(title:"Stem-changing verbs",rule:"Many verbs change the stem except in the nosotros form in the present tense.",pattern:"querer: quiero, quieres, quiere, queremos, quieren\npoder: puedo, puedes, puede, podemos, pueden",example:"Quiero viajar. Podemos ir juntos."),
        .init(title:"Gustar",rule:"The thing liked is the subject. Use gusta with a singular noun or infinitive; gustan with plural nouns.",pattern:"me / te / le / nos / les + gusta(n)",example:"Me gustan los libros. Me gusta dibujar."),
        .init(title:"Object pronouns",rule:"Direct objects receive an action; indirect objects receive its benefit. Pronouns usually go before a conjugated verb.",pattern:"direct: me, te, lo/la, nos, los/las\nindirect: me, te, le, nos, les",example:"Le doy el libro. Se lo doy."),
        .init(title:"Reflexive verbs",rule:"When the subject performs an action on itself, use a reflexive pronoun.",pattern:"me, te, se, nos, se",example:"Me levanto temprano. Nos acostamos tarde."),
        .init(title:"Preterite",rule:"Use for completed past actions or events with definite boundaries.",pattern:"-ar: é, aste, ó, amos, aron\n-er/-ir: í, iste, ió, imos, ieron",example:"Ayer compré pan y comí en casa."),
        .init(title:"Imperfect",rule:"Use for past habits, background conditions, descriptions and ongoing actions.",pattern:"-ar: aba, abas, aba, ábamos, aban\n-er/-ir: ía, ías, ía, íamos, ían\nIrregular: ser, ir, ver",example:"Era tarde cuando llegué."),
        .init(title:"Future",rule:"Add future endings directly to the infinitive. Several verbs have irregular stems.",pattern:"é, ás, á, emos, án\ntener → tendr- · poder → podr- · hacer → har-",example:"Mañana viajaré a Madrid."),
        .init(title:"Present perfect",rule:"Haber in the present + past participle. Regional usage varies; the simple past is common in Mexico for many recent events.",pattern:"he, has, ha, hemos, han\n-ar → ado; -er/-ir → ido",example:"He terminado. Hemos escrito."),
        .init(title:"Conditional",rule:"Use for hypotheticals and polite requests. Add endings to the infinitive, with the same irregular stems as the future.",pattern:"ía, ías, ía, íamos, ían",example:"Me gustaría viajar. ¿Podrías ayudarme?"),
        .init(title:"Present subjunctive",rule:"Often used after wishes, doubts, emotions and evaluations, particularly when a new subject is introduced.",pattern:"-ar: e, es, e, emos, en\n-er/-ir: a, as, a, amos, an",example:"Espero que estés bien. Quiero que vengas."),
        .init(title:"Hypothetical if clauses",rule:"For a real possibility use si + present indicative. For a hypothetical present use si + imperfect subjunctive and a conditional result.",pattern:"Si tengo tiempo, voy.\nSi tuviera tiempo, iría.",example:"Si viviera en México, practicaría más."),
        .init(title:"Por vs. para",rule:"Por commonly indicates reason, exchange or movement through; para indicates purpose, recipient, destination or deadline.",pattern:"por + reason · para + goal",example:"Gracias por venir. Estudio para aprender."),
        .init(title:"Spain: vosotros",rule:"In much of Spain, vosotros/vosotras is informal plural you. In Mexico and most of Latin America, ustedes is used instead.",pattern:"-ar: habláis · -er: coméis · -ir: vivís\nser: sois · estar: estáis · ir: vais",example:"¿Cómo estáis? (Spain) · ¿Cómo están? (Mexico)"),
        .init(title:"Concessive clauses",rule:"Although a fact is accepted, its consequence may be rejected. Indicative asserts the fact; subjunctive can present it as hypothetical or irrelevant to the outcome.",pattern:"aunque + indicative / subjunctive · si bien · por más que",example:"Aunque llueva, iré. Si bien es caro, es útil."),
        .init(title:"Reported speech",rule:"When reporting speech after a past verb, adjust time references as appropriate. Commands and requests usually become subordinate subjunctive clauses.",pattern:"dijo que + imperfect/conditional · pidió que + imperfect subjunctive",example:"Dijo que vendría. Nos pidió que esperáramos."),
        .init(title:"Passive and impersonal se",rule:"In passive-reflexive constructions, the verb agrees with the noun. In impersonal constructions, the verb remains singular.",pattern:"Se venden entradas. · Aquí se trabaja mucho.",example:"Se publicaron los resultados. Se vive bien aquí."),
        .init(title:"Relative clauses",rule:"Choose agreeing relative forms and retain required prepositions. Cuyo agrees with the possessed noun, not the owner.",pattern:"con quien · por el cual · cuyo/a/os/as · lo que",example:"La autora cuyas novelas leo. El asunto del que hablamos."),
        .init(title:"Temporal clauses",rule:"Use subjunctive with future events not yet realized after many temporal conjunctions; indicative for factual or habitual events.",pattern:"cuando · en cuanto · tan pronto como · hasta que",example:"Te aviso en cuanto llegue. Te aviso cuando llego."),
        .init(title:"Past counterfactuals",rule:"Use pluperfect subjunctive in the if-clause and conditional perfect for a result that did not occur.",pattern:"si hubiera + participio · habría + participio",example:"Si hubiera sabido, habría venido. De haberlo sabido, habría venido."),
        .init(title:"Hedging and stance",rule:"Strong writers distinguish an inference, a personal opinion, and a demonstrated fact. Choose a marker appropriate to the evidence.",pattern:"a juzgar por · cabe suponer · no cabe afirmar · con cautela",example:"A juzgar por los datos, parece plausible; no cabe afirmar que sea cierto."),
        .init(title:"Nuanced discourse markers",rule:"Markers guide the reader through contrasts, qualifications, reformulations and conclusions. They are not interchangeable.",pattern:"ahora bien · dicho de otro modo · en buena medida · a fin de cuentas",example:"Es viable. Ahora bien, requiere recursos. En definitiva, debemos valorarlo."),
        .init(title:"Pronunciation & spelling",rule:"Spanish vowels are generally steady. Written accents mark stress and distinguish certain words; ñ is a different letter from n.",pattern:"a, e, i, o, u · ñ · rr",example:"Año ≠ ano; sí ≠ si. Listen and repeat aloud.")
    ]
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                SectionHeading(title:"Grammar reference",detail:"Quick patterns to revisit as you practice.")
                ForEach(entries) { entry in
                    DisclosureGroup {
                        VStack(alignment:.leading,spacing:12) {
                            Text(entry.rule)
                            Text(entry.pattern).font(.system(.body,design:.monospaced)).frame(maxWidth:.infinity,alignment:.leading).padding(12).background(Color.lavender,in:RoundedRectangle(cornerRadius:12))
                            Text(entry.example).font(.subheadline.weight(.semibold)).foregroundStyle(Color.luma)
                        }.padding(.vertical,10)
                    } label: { Text(entry.title).font(.headline).foregroundStyle(Color.primary) }
                    .padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
                }
            }.padding(22)
        }.navigationTitle("Grammar").navigationBarTitleDisplayMode(.inline)
    }
}
