import Foundation

// Forgiving recall: accents, diaereses, ñ/ n, punctuation, capitalization and whitespace do not affect grading.
// The canonical spelling remains visible as a reminder, including the distinct Spanish letter ñ.
func normalized(_ value:String)->String {
    let preserved=value.precomposedStringWithCanonicalMapping.lowercased().replacingOccurrences(of:"ñ",with:"n")
    return preserved.folding(options:[.diacriticInsensitive],locale:Locale(identifier:"es"))
        .components(separatedBy:CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator:" ")
}
enum SpanishAnswers {
    static func matches(_ entered:String,_ expected:String)->Bool {
        !normalized(entered).isEmpty && normalized(entered)==normalized(expected)
    }
    static func needsSpellingReminder(_ entered:String,_ expected:String)->Bool {
        guard matches(entered,expected) else { return false }
        func spelling(_ text:String)->String {
            text.precomposedStringWithCanonicalMapping.lowercased().components(separatedBy:CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator:" ")
        }
        return spelling(entered) != spelling(expected)
    }
}

// Original, deliberately narrow translation variants. Dictation still checks the words that were read aloud.
enum TranslationVariants {
    static let byID:[String:[String]] = [
        "hello-0":["buenas"],
        "hello-3":["muchísimas gracias"],
        "hello-5":["encantado","encantada","encantado de conocerte","encantada de conocerte"],
        "cafe-2":["yo quiero un café","quisiera un café"],
        "cafe-4":["la cuenta por favor","por favor la cuenta"],
        "people-1":["mi nombre es Luis","soy Luis"],
        "people-3":["soy estadounidense","soy de los Estados Unidos"],
        "people-4":["me encuentro bien"],
        "city-0":["dónde queda el baño"],
        "city-3":["sigue recto","siga recto"],
        "city-5":["estoy perdida"],
        "ser-0":["soy mexicano","soy mexicana","yo soy mexicana"],
        "ser-1":["eres amable"],
        "estar-0":["estoy cansada","yo estoy cansado","yo estoy cansada"],
        "presentar-0":["yo trabajo en casa"],
        "presentar-1":["tú hablas español"],
        "presenter-0":["yo como arroz"],
        "tener-0":["yo tengo hambre"],
        "tener-4":["yo tengo que trabajar"],
        "ir-0":["yo voy al centro"],
        "want-0":["yo quiero aprender"],
        "preterite-0":["trabajé ayer","yo trabajé ayer"],
        "future-0":["mañana trabajaré","yo trabajaré mañana"],
        "perfect-0":["yo he terminado"]
    ]
    static func matches(_ entered:String,expected:String,id:String)->Bool {
        SpanishAnswers.matches(entered,expected) || (byID[id] ?? []).contains { SpanishAnswers.matches(entered,$0) }
    }
}
