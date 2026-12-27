import Foundation
@main struct AnswerRulesChecks {
    static func main() {
        precondition(SpanishAnswers.matches("BUENOS DIAS","Buenos días"))
        precondition(SpanishAnswers.matches("  ¿COMO   ESTAS?  ","¿Cómo estás?"))
        precondition(SpanishAnswers.matches("linguistica","lingüística"))
        precondition(SpanishAnswers.matches("man\u{0303}ana","Mañana"))
        precondition(SpanishAnswers.matches("manana","mañana"))
        precondition(SpanishAnswers.matches("ano","año"))
        precondition(!SpanishAnswers.matches("buenos noches","Buenos días"))
        precondition(!SpanishAnswers.matches(" ",""))
        precondition(SpanishAnswers.needsSpellingReminder("como estas","Cómo estás"))
        precondition(!SpanishAnswers.needsSpellingReminder("HOLA","Hola"))
        precondition(TranslationVariants.matches("soy mexicana",expected:"Yo soy mexicano",id:"ser-0"))
        precondition(TranslationVariants.matches("me encuentro bien",expected:"Estoy bien",id:"people-4"))
        precondition(!TranslationVariants.matches("soy mexicano",expected:"Ella es médica",id:"ser-2"))
        print("PASS: permissive accents, case, punctuation and whitespace; canonical spelling retained.")
    }
}
