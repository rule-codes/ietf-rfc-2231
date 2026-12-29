# ietf-rfc-2231

An independent implementation of IETF RFC 2231. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you read MIME header parameters, such as a filename in Content-Disposition, that may be split into numbered sections or carry a character set and language.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2231", branch: "main")`
- `.product(name: "IETF RFC 2231", package: "ietf-rfc-2231")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2231` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2231

- `IETF.RFC.2231` (enum)
- `IETF.RFC.2231.Charset` (struct)
- `IETF.RFC.2231.Parameter` (struct)
- `IETF.RFC.2231.Parameter.Error` (enum)
- `IETF.RFC.2231.Parameters` (struct)
