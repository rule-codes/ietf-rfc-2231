import ASCII
import Byte
import IETF_RFC_2045
import IETF_RFC_4648
import IETF_RFC_5646

extension IETF.RFC.`2231`.Parameters {

    public init(_ attributes: some Swift::Sequence<(name: String, value: String)>) throws(IETF.RFC.`2231`.Parameter.Error) {
        let sections = try attributes.map { attribute throws(IETF.RFC.`2231`.Parameter.Error) in
            try IETF.RFC.`2231`.Parameter.Section(attribute: attribute.name, value: attribute.value)
        }
        let grouped = Dictionary(grouping: sections, by: \.name)
        var values: [String: IETF.RFC.`2231`.Parameter] = [:]
        for (name, group) in grouped {
            values[name] = try Self.parameter(name, group)
        }
        self.init(values: values)
    }

    public subscript(name: String) -> IETF.RFC.`2231`.Parameter? {
        values[name.lowercased()]
    }

    private static func parameter(
        _ name: String,
        _ sections: [IETF.RFC.`2231`.Parameter.Section]
    ) throws(IETF.RFC.`2231`.Parameter.Error) -> IETF.RFC.`2231`.Parameter {
        let numbered = sections.compactMap { section in section.number.map { (number: $0, section: section) } }
            .sorted { $0.number < $1.number }
        for (expected, entry) in numbered.enumerated() where entry.number != expected {
            throw numbered.count { $0.number == entry.number } > 1
                ? IETF.RFC.`2231`.Parameter.Error.duplicateSection(name)
                : IETF.RFC.`2231`.Parameter.Error.missingSection(name)
        }
        let plain = sections.prefix(1)
        let extended = sections.drop { !$0.isExtended }.prefix(1)
        let chosen = numbered.isEmpty ? Array(extended.isEmpty ? plain : extended) : numbered.map(\.section)
        var charset: IETF.RFC.`2045`.Charset?
        var language: IETF.RFC.`5646`.Tag?
        var octets: [Byte] = []
        for section in chosen {
            var text = section.value
            if section.isExtended, section.number ?? 0 == 0 {
                (charset, language, text) = try Self.initial(text, name: name)
            }
            try Self.append(text, isExtended: section.isExtended, name: name, to: &octets)
        }
        return IETF.RFC.`2231`.Parameter(name: name, charset: charset, language: language, value: octets)
    }

    private static func initial(
        _ value: String,
        name: String
    ) throws(IETF.RFC.`2231`.Parameter.Error) -> (IETF.RFC.`2045`.Charset?, IETF.RFC.`5646`.Tag?, String) {
        let parts = value.split(separator: "'", maxSplits: 2, omittingEmptySubsequences: false)
        guard parts.count == 3 else {
            throw .missingCharsetDelimiter(name)
        }
        let charset: IETF.RFC.`2045`.Charset?
        do throws(IETF.RFC.`2045`.Charset.Error) {
            charset = try parts[0].isEmpty ? nil : IETF.RFC.`2045`.Charset(parts[0])
        } catch {
            throw .invalidCharset(name)
        }
        return (charset, IETF.RFC.`2231`.Charset.language(parts[1]), String(parts[2]))
    }

    private static func append(
        _ value: String,
        isExtended: Bool,
        name: String,
        to octets: inout [Byte]
    ) throws(IETF.RFC.`2231`.Parameter.Error) {
        guard isExtended else {
            octets.append(contentsOf: value.utf8.lazy.map(Byte.init(bitPattern:)))
            return
        }
        octets.reserveCapacity(value.utf8.count)
        var units = value.utf8.makeIterator()
        while let unit = units.next() {
            guard unit == 0x25 else {
                octets.append(Byte(bitPattern: unit))
                continue
            }
            guard let high = units.next(), let low = units.next(),
                let octet = Self.hexadecimal(Byte(bitPattern: high), Byte(bitPattern: low))
            else {
                throw .invalidPercentEncoding(name)
            }
            octets.append(Byte(bitPattern: octet))
        }
    }

    private static func hexadecimal(_ high: Byte, _ low: Byte) -> UInt8? {
        do throws(ASCII.Code.Error) {
            return IETF.RFC.`4648`.Base16.decode(high: try ASCII.Code(high), low: try ASCII.Code(low))
        } catch {
            return nil
        }
    }
}
