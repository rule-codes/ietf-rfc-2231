#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2231
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        @Test func `IETF.RFC.2231.Charset.init(_:)`() throws {
            let charset = try IETF.RFC.`2045`.Charset("UTF-8")
            Self.record("IETF.RFC.`2231`.Charset.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2231`.Charset(charset))
            }
        }

        @Test func `IETF.RFC.2231.Charset.init(name:language:)`() throws {
            let charset = try IETF.RFC.`2045`.Charset("UTF-8")
            let language = try IETF.RFC.`5646`.Tag("en")
            Self.record("IETF.RFC.`2231`.Charset.init(name:language:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2231`.Charset(name: charset, language: language))
            }
        }

        @Test func `IETF.RFC.2231.Parameter.init(name:charset:language:value:)`() throws {
            let charset = try IETF.RFC.`2045`.Charset("UTF-8")
            let language = try IETF.RFC.`5646`.Tag("en")
            let value = [Byte](utf8: "a.pdf")
            Self.record("IETF.RFC.`2231`.Parameter.init(name:charset:language:value:)", expected: 0) {
                Benchmark.consume(
                    IETF.RFC.`2231`.Parameter(name: "filename", charset: charset, language: language, value: value)
                )
            }
        }

        @Test func `IETF.RFC.2231.Parameters.init(_:)`() {
            let attributes: [(name: String, value: String)] = [
                (name: "filename*0*", value: "iso-8859-1'en'caf%E9"),
                (name: "filename*1", value: ".pdf"),
            ]
            Self.record("IETF.RFC.`2231`.Parameters.init(_:)", expected: 20) {
                do { Benchmark.consume(try IETF.RFC.`2231`.Parameters(attributes)) } catch {}
            }
        }

        @Test func `IETF.RFC.2231.Parameters.init(values:)`() throws {
            let values = try IETF.RFC.`2231`.Parameters([(name: "filename", value: "a.pdf")]).values
            Self.record("IETF.RFC.`2231`.Parameters.init(values:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2231`.Parameters(values: values))
            }
        }

        @Test func `IETF.RFC.2231.Parameters.subscript(_:)`() throws {
            let parameters = try IETF.RFC.`2231`.Parameters([(name: "filename", value: "a.pdf")])
            Self.record("IETF.RFC.`2231`.Parameters.subscript(_:)", expected: 0) {
                Benchmark.consume(parameters["filename"])
            }
        }
    }
#endif
