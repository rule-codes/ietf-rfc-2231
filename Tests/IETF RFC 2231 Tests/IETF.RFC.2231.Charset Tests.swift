import IETF_RFC_2045
import IETF_RFC_2231
import IETF_RFC_5646
import Testing

enum `IETF.RFC.2231.Charset Tests` {}

extension `IETF.RFC.2231.Charset Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}
    }
}

extension `IETF.RFC.2231.Charset Tests`.Test.Unit {

    @Test
    func `a language suffix is split from the charset`() throws {
        let charset = IETF.RFC.`2231`.Charset(try IETF.RFC.`2045`.Charset("US-ASCII*EN"))

        #expect(charset.name == "US-ASCII")
        #expect(charset.language?.value == "en")
    }

    @Test
    func `a charset without a language stays whole`() throws {
        let charset = IETF.RFC.`2231`.Charset(try IETF.RFC.`2045`.Charset("UTF-8"))

        #expect(charset.name == "UTF-8")
        #expect(charset.language == nil)
    }

    @Test(arguments: ["UTF-8*", "*en"])
    func `a star without a charset before it or a language after it stays in the name`(name: String) throws {
        let charset = IETF.RFC.`2231`.Charset(try IETF.RFC.`2045`.Charset(name))

        #expect(charset.name == name)
        #expect(charset.language == nil)
    }
}
