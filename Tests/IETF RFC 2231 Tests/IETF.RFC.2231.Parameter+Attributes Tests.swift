import Byte
import IETF_RFC_2045
import IETF_RFC_2231
import Testing

enum `IETF.RFC.2231.Parameter Attributes Tests` {}

extension `IETF.RFC.2231.Parameter Attributes Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}

        static func parameter(_ value: String) -> IETF.RFC.`2231`.Parameter {
            IETF.RFC.`2231`.Parameter(name: "filename", charset: .utf8, language: nil, value: [Byte](utf8: value))
        }
    }
}

extension `IETF.RFC.2231.Parameter Attributes Tests`.Test.Unit {

    @Test
    func `a short value is one extended attribute`() {
        let attributes = `IETF.RFC.2231.Parameter Attributes Tests`.Test.parameter("é 'a'*%.txt").attributes

        #expect(attributes.map(\.name) == ["filename*"])
        #expect(attributes.map(\.value) == ["UTF-8''%C3%A9%20%27a%27%2A%25.txt"])
    }

    @Test
    func `an octet below sixteen keeps its leading zero`() {
        let attributes = `IETF.RFC.2231.Parameter Attributes Tests`.Test.parameter("\t\r\n").attributes

        #expect(attributes.map(\.value) == ["UTF-8''%09%0D%0A"])
    }

    @Test(arguments: [String(repeating: "日本語", count: 30), String(repeating: "a", count: 200)])
    func `a long value is split into numbered sections that read back`(value: String) throws {
        let original = `IETF.RFC.2231.Parameter Attributes Tests`.Test.parameter(value)
        let attributes = original.attributes

        #expect(attributes.count > 1)
        #expect(attributes.allSatisfy { $0.value.utf8.count <= 60 })
        #expect(try IETF.RFC.`2231`.Parameters(attributes)["filename"]?.value == original.value)
    }

    @Test
    func `an absent charset and language leave their places empty`() {
        let parameter = IETF.RFC.`2231`.Parameter(name: "x", charset: nil, language: nil, value: [Byte](utf8: "a b"))

        #expect(parameter.attributes.map(\.value) == ["''a%20b"])
    }
}
