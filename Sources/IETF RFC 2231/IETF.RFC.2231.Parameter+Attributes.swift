import ASCII
import Byte
import IETF_RFC_2045
import IETF_RFC_4648
import IETF_RFC_5646

extension IETF.RFC.`2231`.Parameter {

    public var attributes: [(name: String, value: String)] {
        var sections: [String] = []
        var section = "\(charset?.description ?? "")'\(language?.value ?? "")'"
        for octet in value {
            let encoded = Self.encoded(octet)
            if section.utf8.count + encoded.utf8.count > Self.sectionLength {
                sections.append(section)
                section = ""
            }
            section += encoded
        }
        guard !sections.isEmpty else {
            return [(name: "\(name)*", value: section)]
        }
        sections.append(section)
        return sections.enumerated().map { number, value in
            (name: "\(name)*\(number)*", value: value)
        }
    }

    private static var sectionLength: Int { 60 }

    private static func encoded(_ octet: Byte) -> String {
        let unit = octet.bitPattern
        if Self.isAttributeCharacter(unit) {
            return String(Character(Unicode.Scalar(unit)))
        }
        let digits: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode([octet], case: .upper)
        return "%" + String(decoding: digits.lazy.map(\.underlying), as: UTF8.self)
    }

    private static func isAttributeCharacter(_ unit: UInt8) -> Bool {
        switch unit {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A: true
        default: "!#$&+-.^_`{|}~".utf8.contains(unit)
        }
    }
}
