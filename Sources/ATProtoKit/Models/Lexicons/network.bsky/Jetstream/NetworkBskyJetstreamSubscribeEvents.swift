//
//  NetworkBskyJetstreamSubscribeEvents.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension NetworkBskyLexicon.Jetstream {

    /// The main data model definition for the event stream of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Stream every archived and live Jetstream
    /// event in seq order, framed per the xrpc.v1.json subprotocol. The kinds, dids, and collections
    /// filters are independent predicates ANDed together; each is match-all when omitted. See the
    /// parameter and error descriptions for cursor, filtering, and compression semantics."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.subscribeEvents`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/subscribeEvents.json
    public struct SubscribeEvents: Sendable, Codable {

        /// A single record mutation.
        ///
        /// - Note: According to the AT Protocol specifications: "A single record mutation (create,
        /// update, or delete)."
        public struct Commit: Sendable, Codable {

            /// The sequence number of the event.
            ///
            /// - Note: According to the AT Protocol specifications: "Jetstream's monotonic per-event
            /// sequence number; the stream cursor."
            public let sequence: Int

            /// The decentralized identifier (DID) of the repository.
            public let repositoryDID: String

            /// The display date and time of the event.
            ///
            /// - Note: According to the AT Protocol specifications: "The event's display timestamp,
            /// microsecond precision: when Jetstream witnessed the event, unless an operator timestamp
            /// import overrode it. Timestamp cursors translate against the witnessed time, so after an
            /// import this value may not be a faithful resume position."
            public let time: Date

            /// The date and time this Jetstream instance witnessed the event. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "When this Jetstream instance
            /// witnessed the event, microsecond precision. Never altered by timestamp imports and
            /// monotonic with seq on a single instance, so it is the value a
            /// ?cursor=<unix-microseconds> resume translates against. Unlike seq it is meaningful across
            /// instances (approximately: each instance witnesses independently), which makes it the
            /// portable resume position. Optional for compatibility with servers predating it."
            public let witnessedAt: Date?

            /// The revision of the repository.
            ///
            /// - Note: According to the AT Protocol specifications: "The repo rev of the commit that
            /// produced this op."
            public let revision: String

            /// The operation of the record.
            public let operation: Operation

            /// The collection of the record.
            ///
            /// - Note: According to the AT Protocol specifications: "Collection NSID of the record."
            public let collection: String

            /// The record key of the record.
            ///
            /// - Note: According to the AT Protocol specifications: "Record key."
            public let recordKey: String

            /// The record. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "The record decoded to JSON.
            /// Absent for deletes."
            public let record: UnknownType?

            /// The CID of the record. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "CID of the record. Absent
            /// for deletes."
            public let recordCID: String?

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.repositoryDID = try container.decode(String.self, forKey: .repositoryDID)
                self.time = try container.decodeDate(forKey: .time)
                self.witnessedAt = try container.decodeDateIfPresent(forKey: .witnessedAt)
                self.revision = try container.decode(String.self, forKey: .revision)
                self.operation = try container.decode(Operation.self, forKey: .operation)
                self.collection = try container.decode(String.self, forKey: .collection)
                self.recordKey = try container.decode(String.self, forKey: .recordKey)
                self.record = try container.decodeIfPresent(UnknownType.self, forKey: .record)
                self.recordCID = try container.decodeIfPresent(String.self, forKey: .recordCID)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.repositoryDID, forKey: .repositoryDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encodeDateIfPresent(self.witnessedAt, forKey: .witnessedAt)
                try container.encode(self.revision, forKey: .revision)
                try container.encode(self.operation, forKey: .operation)
                try container.encode(self.collection, forKey: .collection)
                try container.encode(self.recordKey, forKey: .recordKey)
                try container.encodeIfPresent(self.record, forKey: .record)
                try container.encodeIfPresent(self.recordCID, forKey: .recordCID)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case repositoryDID = "did"
                case time
                case witnessedAt
                case revision = "rev"
                case operation
                case collection
                case recordKey = "rkey"
                case record
                case recordCID = "cid"
            }

            // Enums
            /// The operation of a record.
            public enum Operation: Sendable, Codable, Equatable, ATLexiconKnownValue {

                /// Indicates the record was created.
                case create

                /// Indicates the record was updated.
                case update

                /// Indicates the record was deleted.
                case delete

                /// An unknown value that the object may contain.
                case unknownValue(String)

                public var rawValue: String {
                    switch self {
                        case .create:
                            return "create"
                        case .update:
                            return "update"
                        case .delete:
                            return "delete"
                        case .unknownValue(let value):
                            return value
                    }
                }

                public init(rawValue: String) {
                    switch rawValue {
                        case "create":
                            self = .create
                        case "update":
                            self = .update
                        case "delete":
                            self = .delete
                        default:
                            self = .unknownValue(rawValue)
                    }
                }
            }
        }

        /// An identity change of an account.
        ///
        /// - Note: According to the AT Protocol specifications: "An identity change (handle or DID
        /// document update), wrapping the upstream firehose event verbatim."
        public struct Identity: Sendable, Codable {

            /// The sequence number of the event.
            public let sequence: Int

            /// The decentralized identifier (DID) of the repository.
            public let repositoryDID: String

            /// The date and time Jetstream witnessed the event.
            ///
            /// - Note: According to the AT Protocol specifications: "The time Jetstream witnessed this
            /// event, microsecond precision. Timestamp imports apply only to record (commit) events, so
            /// this is always the witnessed time."
            public let time: Date

            /// The date and time this Jetstream instance witnessed the event. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "When this Jetstream instance
            /// witnessed the event, microsecond precision. Never altered by timestamp imports and
            /// monotonic with seq on a single instance, so it is the value a
            /// ?cursor=<unix-microseconds> resume translates against. Unlike seq it is meaningful across
            /// instances (approximately: each instance witnesses independently), which makes it the
            /// portable resume position. Optional for compatibility with servers predating it."
            public let witnessedAt: Date?

            /// The upstream `com.atproto.sync.subscribeRepos#identity` event.
            ///
            /// - Note: According to the AT Protocol specifications: "The upstream event; its seq and
            /// time are the upstream relay's, not Jetstream's."
            public let identity: ComAtprotoLexicon.Sync.SubscribeRepos.Identity

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.repositoryDID = try container.decode(String.self, forKey: .repositoryDID)
                self.time = try container.decodeDate(forKey: .time)
                self.witnessedAt = try container.decodeDateIfPresent(forKey: .witnessedAt)
                self.identity = try container.decode(ComAtprotoLexicon.Sync.SubscribeRepos.Identity.self, forKey: .identity)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.repositoryDID, forKey: .repositoryDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encodeDateIfPresent(self.witnessedAt, forKey: .witnessedAt)
                try container.encode(self.identity, forKey: .identity)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case repositoryDID = "did"
                case time
                case witnessedAt
                case identity
            }
        }

        /// An account status change.
        ///
        /// - Note: According to the AT Protocol specifications: "An account status change
        /// (active/deactivated/deleted/...), wrapping the upstream firehose event verbatim."
        public struct Account: Sendable, Codable {

            /// The sequence number of the event.
            public let sequence: Int

            /// The decentralized identifier (DID) of the repository.
            public let repositoryDID: String

            /// The date and time Jetstream witnessed the event.
            ///
            /// - Note: According to the AT Protocol specifications: "The time Jetstream witnessed this
            /// event, microsecond precision. Timestamp imports apply only to record (commit) events, so
            /// this is always the witnessed time."
            public let time: Date

            /// The date and time this Jetstream instance witnessed the event. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "When this Jetstream instance
            /// witnessed the event, microsecond precision. Never altered by timestamp imports and
            /// monotonic with seq on a single instance, so it is the value a
            /// ?cursor=<unix-microseconds> resume translates against. Unlike seq it is meaningful across
            /// instances (approximately: each instance witnesses independently), which makes it the
            /// portable resume position. Optional for compatibility with servers predating it."
            public let witnessedAt: Date?

            /// The upstream `com.atproto.sync.subscribeRepos#account` event.
            ///
            /// - Note: According to the AT Protocol specifications: "The upstream event; its seq and
            /// time are the upstream relay's, not Jetstream's."
            public let account: ComAtprotoLexicon.Sync.SubscribeRepos.Account

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.repositoryDID = try container.decode(String.self, forKey: .repositoryDID)
                self.time = try container.decodeDate(forKey: .time)
                self.witnessedAt = try container.decodeDateIfPresent(forKey: .witnessedAt)
                self.account = try container.decode(ComAtprotoLexicon.Sync.SubscribeRepos.Account.self, forKey: .account)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.repositoryDID, forKey: .repositoryDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encodeDateIfPresent(self.witnessedAt, forKey: .witnessedAt)
                try container.encode(self.account, forKey: .account)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case repositoryDID = "did"
                case time
                case witnessedAt
                case account
            }
        }

        /// An archived sync event.
        ///
        /// - Note: According to the AT Protocol specifications: "An archived #sync event (broken commit
        /// chain; consumers should resync the repo), wrapping the upstream firehose event verbatim.
        /// Never emitted on the legacy v1 /subscribe wire."
        public struct Sync: Sendable, Codable {

            /// The sequence number of the event.
            public let sequence: Int

            /// The decentralized identifier (DID) of the repository.
            public let repositoryDID: String

            /// The date and time Jetstream witnessed the event.
            ///
            /// - Note: According to the AT Protocol specifications: "The time Jetstream witnessed this
            /// event, microsecond precision. Timestamp imports apply only to record (commit) events, so
            /// this is always the witnessed time."
            public let time: Date

            /// The date and time this Jetstream instance witnessed the event. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "When this Jetstream instance
            /// witnessed the event, microsecond precision. Never altered by timestamp imports and
            /// monotonic with seq on a single instance, so it is the value a
            /// ?cursor=<unix-microseconds> resume translates against. Unlike seq it is meaningful across
            /// instances (approximately: each instance witnesses independently), which makes it the
            /// portable resume position. Optional for compatibility with servers predating it."
            public let witnessedAt: Date?

            /// The upstream `com.atproto.sync.subscribeRepos#sync` event.
            ///
            /// - Note: According to the AT Protocol specifications: "The upstream event; its seq and
            /// time are the upstream relay's, not Jetstream's."
            public let sync: ComAtprotoLexicon.Sync.SubscribeRepos.Sync

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.repositoryDID = try container.decode(String.self, forKey: .repositoryDID)
                self.time = try container.decodeDate(forKey: .time)
                self.witnessedAt = try container.decodeDateIfPresent(forKey: .witnessedAt)
                self.sync = try container.decode(ComAtprotoLexicon.Sync.SubscribeRepos.Sync.self, forKey: .sync)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.repositoryDID, forKey: .repositoryDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encodeDateIfPresent(self.witnessedAt, forKey: .witnessedAt)
                try container.encode(self.sync, forKey: .sync)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case repositoryDID = "did"
                case time
                case witnessedAt
                case sync
            }
        }

        /// An advisory notice about the stream.
        ///
        /// - Note: According to the AT Protocol specifications: "An advisory, non-fatal notice about
        /// the stream (mirrors com.atproto.sync.subscribeRepos#info). Carries no seq and does not
        /// advance the cursor. Cursor notices are sent as the first frame. OutdatedCursor: a
        /// unix-microseconds timestamp cursor below the retention floor or the oldest archived event
        /// was clamped up to it, so events may have been missed; the message names the seq actually
        /// resumed from. FutureCursor: a seq cursor beyond the next seq to be assigned (for example
        /// one from another archive) started at the live tip, below the cursor."
        public struct Info: Sendable, Codable {

            /// The name of the notice.
            public let name: Name

            /// The message of the notice. Optional.
            public let message: String?

            // Enums
            /// The name of a notice.
            public enum Name: Sendable, Codable, Equatable, ATLexiconKnownValue {

                /// Indicates a timestamp cursor was clamped up to the oldest available event.
                case outdatedCursor

                /// Indicates a sequence cursor was beyond the next sequence number to be assigned.
                case futureCursor

                /// An unknown value that the object may contain.
                case unknownValue(String)

                public var rawValue: String {
                    switch self {
                        case .outdatedCursor:
                            return "OutdatedCursor"
                        case .futureCursor:
                            return "FutureCursor"
                        case .unknownValue(let value):
                            return value
                    }
                }

                public init(rawValue: String) {
                    switch rawValue {
                        case "OutdatedCursor":
                            self = .outdatedCursor
                        case "FutureCursor":
                            self = .futureCursor
                        default:
                            self = .unknownValue(rawValue)
                    }
                }
            }
        }

        // Unions
        /// A reference containing the list of messages in the event stream.
        public enum MessageUnion: ATUnionProtocol {

            /// A single record mutation.
            case commit(NetworkBskyLexicon.Jetstream.SubscribeEvents.Commit)

            /// An identity change of an account.
            case identity(NetworkBskyLexicon.Jetstream.SubscribeEvents.Identity)

            /// An account status change.
            case account(NetworkBskyLexicon.Jetstream.SubscribeEvents.Account)

            /// An archived sync event.
            case sync(NetworkBskyLexicon.Jetstream.SubscribeEvents.Sync)

            /// An advisory notice about the stream.
            case info(NetworkBskyLexicon.Jetstream.SubscribeEvents.Info)

            /// An unknown case.
            case unknown(String, [String: CodableValue])

            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let type = try container.decodeIfPresent(String.self, forKey: .type)

                switch type {
                    case "network.bsky.jetstream.subscribeEvents#commit":
                        self = .commit(try NetworkBskyLexicon.Jetstream.SubscribeEvents.Commit(from: decoder))
                    case "network.bsky.jetstream.subscribeEvents#identity":
                        self = .identity(try NetworkBskyLexicon.Jetstream.SubscribeEvents.Identity(from: decoder))
                    case "network.bsky.jetstream.subscribeEvents#account":
                        self = .account(try NetworkBskyLexicon.Jetstream.SubscribeEvents.Account(from: decoder))
                    case "network.bsky.jetstream.subscribeEvents#sync":
                        self = .sync(try NetworkBskyLexicon.Jetstream.SubscribeEvents.Sync(from: decoder))
                    case "network.bsky.jetstream.subscribeEvents#info":
                        self = .info(try NetworkBskyLexicon.Jetstream.SubscribeEvents.Info(from: decoder))
                    default:
                        let singleValueDecodingContainer = try decoder.singleValueContainer()
                        let dictionary = try Self.decodeDictionary(from: singleValueDecodingContainer, decoder: decoder)

                        self = .unknown(type ?? "unknown", dictionary)
                }
            }

            public func encode(to encoder: Encoder) throws {
                var container = encoder.singleValueContainer()

                switch self {
                    case .commit(let value):
                        try container.encode(value)
                    case .identity(let value):
                        try container.encode(value)
                    case .account(let value):
                        try container.encode(value)
                    case .sync(let value):
                        try container.encode(value)
                    case .info(let value):
                        try container.encode(value)
                    default:
                        break
                }
            }

            enum CodingKeys: String, CodingKey {
                case type = "$type"
            }
        }
    }
}
