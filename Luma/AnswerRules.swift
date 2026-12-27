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
