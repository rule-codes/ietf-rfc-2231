import Byte
import IETF_RFC_2045
import IETF_RFC_2231
import IETF_RFC_5646
import Testing

enum `IETF.RFC.2231.Parameters Tests` {}

extension `IETF.RFC.2231.Parameters Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}

        @Suite
        struct `Edge Case` {}

        static func text(_ parameter: IETF.RFC.`2231`.Parameter?) -> String? {
            parameter.map { String(decoding: $0.value.map(\.bitPattern), as: UTF8.self) }
        }
    }
}

extension `IETF.RFC.2231.Parameters Tests`.Test.Unit {

    @Test
    func `continuations are joined in order`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([
            (name: "URL*1", value: "cs.utk.edu/pub/moore/bulk-mailer/bulk-mailer.tar"),
            (name: "URL*0", value: "ftp://"),
        ])

        #expect(
            `IETF.RFC.2231.Parameters Tests`.Test.text(parameters["url"])
                == "ftp://cs.utk.edu/pub/moore/bulk-mailer/bulk-mailer.tar"
        )
    }

    @Test
    func `an extended value carries its charset and language`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([
            (name: "title*", value: "us-ascii'en-us'This%20is%20%2A%2A%2Afun%2A%2A%2A")
        ])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["title"]) == "This is ***fun***")
        #expect(parameters["title"]?.charset == "US-ASCII")
        #expect(parameters["title"]?.language?.value == "en-US")
    }

    @Test
    func `extended and plain continuations combine`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([
            (name: "title*0*", value: "us-ascii'en'This%20is%20even%20more%20"),
            (name: "title*1*", value: "%2A%2A%2Afun%2A%2A%2A%20"),
            (name: "title*2", value: "isn't it!"),
        ])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["title"]) == "This is even more ***fun*** isn't it!")
        #expect(parameters["title"]?.language?.value == "en")
    }

    @Test
    func `a percent encoded octet outside ASCII is kept as an octet`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "filename*", value: "iso-8859-1''caf%E9.pdf")])

        #expect(parameters["filename"]?.value == [Byte](utf8: "caf") + [Byte(bitPattern: 0xE9)] + [Byte](utf8: ".pdf"))
        #expect(parameters["filename"]?.charset == "ISO-8859-1")
        #expect(parameters["filename"]?.language == nil)
    }

    @Test
    func `a plain parameter passes through`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "Filename", value: "a.pdf")])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["filename"]) == "a.pdf")
        #expect(parameters["filename"]?.charset == nil)
    }

    @Test
    func `the extended form wins over the plain form`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([
            (name: "filename", value: "fallback.pdf"),
            (name: "filename*", value: "utf-8''real.pdf"),
        ])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["filename"]) == "real.pdf")
    }
}

extension `IETF.RFC.2231.Parameters Tests`.Test.`Edge Case` {

    @Test
    func `a missing section is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.missingSection("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*0", value: "a"), (name: "x*2", value: "c")])
        }
    }

    @Test
    func `a duplicate section is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.duplicateSection("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*0", value: "a"), (name: "x*0", value: "b")])
        }
    }

    @Test
    func `a section number with a leading zero is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidSectionNumber("x*01")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*01", value: "a")])
        }
    }

    @Test(arguments: ["x*", "x*-1", "x*+1", "x*1a", "x*00", "x*99999999999999999999"])
    func `a section number is a decimal number without a sign or a leading zero`(name: String) {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidSectionNumber("\(name)*")) {
            try IETF.RFC.`2231`.Parameters([(name: "\(name)*", value: "''a")])
        }
    }

    @Test
    func `an escape that the value ends in is refused`() {
        for value in ["''%", "''%4", "''a%C3%"] {
            #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidPercentEncoding("x")) {
                try IETF.RFC.`2231`.Parameters([(name: "x*", value: value)])
            }
        }
    }

    @Test
    func `an extended value without its quotes is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.missingCharsetDelimiter("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*", value: "plain")])
        }
    }

    @Test
    func `a broken percent escape is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidPercentEncoding("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*", value: "''a%ZZ")])
        }
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidPercentEncoding("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*", value: "''a%4")])
        }
    }

    @Test
    func `a blank charset and language are absent`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "x*", value: "''abc")])

        #expect(parameters["x"]?.charset == nil)
        #expect(parameters["x"]?.language == nil)
    }

    @Test
    func `an empty value has no octets`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "x*", value: "''"), (name: "y", value: "")])

        #expect(parameters["x"]?.value == [])
        #expect(parameters["y"]?.value == [])
    }

    @Test
    func `the first of two plain forms counts`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "x", value: "a"), (name: "X", value: "b")])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["x"]) == "a")
    }

    @Test
    func `a quote in a later extended section belongs to the value`() throws {
        let parameters = try IETF.RFC.`2231`.Parameters([(name: "x*0*", value: "utf-8'en'a"), (name: "x*1*", value: "b'c'd%27")])

        #expect(`IETF.RFC.2231.Parameters Tests`.Test.text(parameters["x"]) == "ab'c'd'")
        #expect(parameters["x"]?.charset == "UTF-8")
        #expect(parameters["x"]?.language?.value == "en")
    }

    @Test
    func `a charset with a space is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidCharset("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*", value: "utf 8''a")])
        }
    }

    @Test
    func `an escape with a character outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`2231`.Parameter.Error.invalidPercentEncoding("x")) {
            try IETF.RFC.`2231`.Parameters([(name: "x*", value: "''%é")])
        }
    }
}
