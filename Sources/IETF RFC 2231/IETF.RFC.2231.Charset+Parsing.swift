public import IETF_RFC_2045
import IETF_RFC_5646

extension IETF.RFC.`2231`.Charset {

    public init(_ charset: IETF.RFC.`2045`.Charset) {
        let parts = charset.description.split(separator: "*", maxSplits: 1)
        self.init(
            name: parts.count == 2 ? IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: String(parts[0])) : charset,
            language: parts.count == 2 ? Self.language(parts[1]) : nil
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
