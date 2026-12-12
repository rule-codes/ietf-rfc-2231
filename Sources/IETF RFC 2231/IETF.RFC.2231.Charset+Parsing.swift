public import IETF_RFC_2045
import IETF_RFC_5646

extension IETF.RFC.`2231`.Charset {

    public init(_ charset: IETF.RFC.`2045`.Charset) {
        let text = charset.description
        guard let star = text.firstIndex(of: "*"), star != text.startIndex else {
            self.init(name: charset, language: nil)
            return
        }
        let rest = text[text.index(after: star)...]
        guard !rest.isEmpty else {
            self.init(name: charset, language: nil)
            return
        }
        self.init(
            name: IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: String(text[..<star])),
            language: Self.language(rest)
        )
    }

    static func language(_ text: some StringProtocol) -> IETF.RFC.`5646`.Tag? {
        do throws(IETF.RFC.`5646`.Error) {
            return try IETF.RFC.`5646`.Tag(text)
        } catch {
            return nil
        }
    }
}
