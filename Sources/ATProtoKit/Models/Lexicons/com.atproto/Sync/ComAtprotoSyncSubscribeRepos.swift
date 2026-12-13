//
//  ComAtprotoSyncSubscribeRepos.swift
//
//
//  Created by Christopher Jr Riley on 2024-05-20.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ComAtprotoLexicon.Sync {

    /// The main data model definition for the firehose service.
    ///
    /// - Note: According to the AT Protocol specifications: "Repository event stream, aka Firehose
    /// endpoint. Outputs repo commits with diff data, and identity update events, for all
    /// repositories on the current server. See the atproto specifications for details around
    /// stream sequencing, repo versioning, CAR diff format, and more. Public and does not require
    /// auth; implemented by PDS and Relay."
    ///
    /// - SeeAlso: This is based on the [`com.atproto.sync.subscribeRepos`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/atproto/blob/main/lexicons/com/atproto/sync/subscribeRepos.json
    public struct SubscribeRepos: Sendable, Codable {

        /// A definition model for a change to an account's identity.
        ///
        /// - Note: According to the AT Protocol specifications: "Represents a change to an account's
        /// identity. Could be an updated handle, signing key, or pds hosting endpoint. Serves as a
        /// prod to all downstream services to refresh their identity cache."
        ///
        /// - SeeAlso: This is based on the [`com.atproto.sync.subscribeRepos`][github] lexicon.
        ///
        /// [github]: https://github.com/bluesky-social/atproto/blob/main/lexicons/com/atproto/sync/subscribeRepos.json
        public struct Identity: Sendable, Codable {

            /// The sequence number of the event.
            public let sequence: Int

            /// The decentralized identifier (DID) of the account.
            public let accountDID: String

            /// The date and time of the event.
            public let time: Date

            /// The current handle of the account. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "The current handle for the
            /// account, or 'handle.invalid' if validation fails. This field is optional, might have
            /// been validated or passed-through from an upstream source. Semantics and behaviors for
            /// PDS vs Relay may evolve in the future; see atproto specs for more details."
            public let handle: String?

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.accountDID = try container.decode(String.self, forKey: .accountDID)
                self.time = try container.decodeDate(forKey: .time)
                self.handle = try container.decodeIfPresent(String.self, forKey: .handle)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.accountDID, forKey: .accountDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encodeIfPresent(self.handle, forKey: .handle)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case accountDID = "did"
                case time
                case handle
            }
        }

        /// A definition model for a change to an account's status on a host.
        ///
        /// - Note: According to the AT Protocol specifications: "Represents a change to an account's
        /// status on a host (eg, PDS or Relay). The semantics of this event are that the status is
        /// at the host which emitted the event, not necessarily that at the currently active PDS.
        /// Eg, a Relay takedown would emit a takedown with active=false, even if the PDS is
        /// still active."
        ///
        /// - SeeAlso: This is based on the [`com.atproto.sync.subscribeRepos`][github] lexicon.
        ///
        /// [github]: https://github.com/bluesky-social/atproto/blob/main/lexicons/com/atproto/sync/subscribeRepos.json
        public struct Account: Sendable, Codable {

            /// The sequence number of the event.
            public let sequence: Int

            /// The decentralized identifier (DID) of the account.
            public let accountDID: String

            /// The date and time of the event.
            public let time: Date

            /// Indicates whether the account is active.
            ///
            /// - Note: According to the AT Protocol specifications: "Indicates that the account has a
            /// repository which can be fetched from the host that emitted this event."
            public let isActive: Bool

            /// The status of the account. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "If active=false, this optional
            /// field indicates a reason for why the account is not active."
            public let status: Status?

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.accountDID = try container.decode(String.self, forKey: .accountDID)
                self.time = try container.decodeDate(forKey: .time)
                self.isActive = try container.decode(Bool.self, forKey: .isActive)
                self.status = try container.decodeIfPresent(Status.self, forKey: .status)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.accountDID, forKey: .accountDID)
                try container.encodeDate(self.time, forKey: .time)
                try container.encode(self.isActive, forKey: .isActive)
                try container.encodeIfPresent(self.status, forKey: .status)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case accountDID = "did"
                case time
                case isActive = "active"
                case status
            }

            // Enums
            /// The reason why the account is not active.
            public enum Status: Sendable, Codable, Equatable, ATLexiconKnownValue {

                /// Indicates the account has been taken down.
                case takenDown

                /// Indicates the account has been suspended.
                case suspended

                /// Indicates the account has been deleted.
                case deleted

                /// Indicates the account has been deactivated.
                case deactivated

                /// Indicates the account has been desynchronized.
                case desynchronized

                /// Indicates the account has been throttled.
                case throttled

                /// An unknown value that the object may contain.
                case unknownValue(String)

                public var rawValue: String {
                    switch self {
                        case .takenDown:
                            return "takendown"
                        case .suspended:
                            return "suspended"
                        case .deleted:
                            return "deleted"
                        case .deactivated:
                            return "deactivated"
                        case .desynchronized:
                            return "desynchronized"
                        case .throttled:
                            return "throttled"
                        case .unknownValue(let value):
                            return value
                    }
                }

                public init(rawValue: String) {
                    switch rawValue {
                        case "takendown":
                            self = .takenDown
                        case "suspended":
                            self = .suspended
                        case "deleted":
                            self = .deleted
                        case "deactivated":
                            self = .deactivated
                        case "desynchronized":
                            self = .desynchronized
                        case "throttled":
                            self = .throttled
                        default:
                            self = .unknownValue(rawValue)
                    }
                }
            }
        }

        /// A definition model for updating a repository to a new state.
        ///
        /// - Note: According to the AT Protocol specifications: "Updates the repo to a new state,
        /// without necessarily including that state on the firehose. Used to recover from broken
        /// commit streams, data loss incidents, or in situations where upstream host does not know
        /// recent state of the repository."
        ///
        /// - SeeAlso: This is based on the [`com.atproto.sync.subscribeRepos`][github] lexicon.
        ///
        /// [github]: https://github.com/bluesky-social/atproto/blob/main/lexicons/com/atproto/sync/subscribeRepos.json
        public struct Sync: Sendable, Codable {

            /// The sequence number of the event.
            ///
            /// - Note: According to the AT Protocol specifications: "The stream sequence number of
            /// this message."
            public let sequence: Int

            /// The decentralized identifier (DID) of the account.
            ///
            /// - Note: According to the AT Protocol specifications: "The account this repo event
            /// corresponds to. Must match that in the commit object."
            public let accountDID: String

            /// The CAR file containing the commit.
            ///
            /// - Note: According to the AT Protocol specifications: "CAR file containing the commit,
            /// as a block. The CAR header must include the commit block CID as the first 'root'."
            public let blocks: Data

            /// The revision of the commit.
            ///
            /// - Note: According to the AT Protocol specifications: "The rev of the commit. This value
            /// must match that in the commit object."
            public let revision: String

            /// The date and time of the event.
            ///
            /// - Note: According to the AT Protocol specifications: "Timestamp of when this message was
            /// originally broadcast."
            public let time: Date

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                self.sequence = try container.decode(Int.self, forKey: .sequence)
                self.accountDID = try container.decode(String.self, forKey: .accountDID)
                self.blocks = try container.decodeBytes(forKey: .blocks)
                self.revision = try container.decode(String.self, forKey: .revision)
                self.time = try container.decodeDate(forKey: .time)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                try container.encode(self.sequence, forKey: .sequence)
                try container.encode(self.accountDID, forKey: .accountDID)
                try container.encodeBytes(self.blocks, forKey: .blocks)
                try container.encode(self.revision, forKey: .revision)
                try container.encodeDate(self.time, forKey: .time)
            }

            enum CodingKeys: String, CodingKey {
                case sequence = "seq"
                case accountDID = "did"
                case blocks
                case revision = "rev"
                case time
            }
        }
    }
}
