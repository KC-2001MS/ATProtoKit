//
//  NetworkBskyJetstreamPlanSnapshot.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension NetworkBskyLexicon.Jetstream {

    /// The main data model definition for building a download plan of a Jetstream instance's archive.
    ///
    /// - Note: According to the AT Protocol specifications: "Build a download plan for the desired
    /// data pattern. The plan lists whole segments or block ranges that might contain events for the
    /// requested kinds, DIDs, and collections."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.planSnapshot`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/planSnapshot.json
    public struct PlanSnapshot: Sendable, Codable {

        /// A segment to download.
        public struct Segment: Sendable, Codable {

            /// The file name of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Segment filename to pass to
            /// getSegment or getBlock."
            public let name: String

            /// The index of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Zero-based segment index."
            public let index: Int

            /// The checksum of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "The segment's xxh3 metadata
            /// checksum, encoded as 16 hexadecimal characters."
            public let checksum: String

            /// The lowest sequence number in the segment.
            public let minimumSequence: Int

            /// The highest sequence number in the segment.
            public let maximumSequence: Int

            /// The way to download the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "How to download this segment.
            /// For segment, download the whole file with getSegment. For blocks, download the ranges
            /// listed in blocks with getBlock."
            public let mode: Mode

            /// An array of block ranges to download. Optional.
            ///
            /// - Note: According to the AT Protocol specifications: "Block ranges to download,
            /// including both endpoints. This field is present only when mode is blocks."
            public let blocks: [BlockRange]?

            enum CodingKeys: String, CodingKey {
                case name
                case index
                case checksum
                case minimumSequence = "minSeq"
                case maximumSequence = "maxSeq"
                case mode
                case blocks
            }

            // Enums
            /// The way to download a segment.
            public enum Mode: Sendable, Codable, Equatable, ATLexiconKnownValue {

                /// Indicates the whole segment file should be downloaded.
                case segment

                /// Indicates only the listed block ranges should be downloaded.
                case blocks

                /// An unknown value that the object may contain.
                case unknownValue(String)

                public var rawValue: String {
                    switch self {
                        case .segment:
                            return "segment"
                        case .blocks:
                            return "blocks"
                        case .unknownValue(let value):
                            return value
                    }
                }

                public init(rawValue: String) {
                    switch rawValue {
                        case "segment":
                            self = .segment
                        case "blocks":
                            self = .blocks
                        default:
                            self = .unknownValue(rawValue)
                    }
                }
            }
        }

        /// A range of blocks within a segment.
        public struct BlockRange: Sendable, Codable {

            /// The index of the first block in the range.
            ///
            /// - Note: According to the AT Protocol specifications: "Index of the first block in
            /// the range."
            public let first: Int

            /// The index of the last block in the range.
            ///
            /// - Note: According to the AT Protocol specifications: "Index of the last block in
            /// the range."
            public let last: Int
        }

        /// The statistics of the download plan.
        public struct Stats: Sendable, Codable {

            /// The number of segments that were examined.
            public let segmentsExamined: Int

            /// The number of segments that matched.
            public let segmentsMatched: Int

            /// The number of blocks that matched.
            public let blocksMatched: Int

            /// The number of items counted toward the server's limit per page.
            ///
            /// - Note: According to the AT Protocol specifications: "Number of items counted toward
            /// the server's per-page plan limit."
            public let entries: Int
        }

        // Enums
        /// The kind of event.
        public enum Kind: String, Sendable, Codable {

            /// A commit event.
            case commit

            /// An identity event.
            case identity

            /// An account event.
            case account

            /// A sync event.
            case sync
        }
    }

    /// A request body model for building a download plan of a Jetstream instance's archive.
    ///
    /// - Note: According to the AT Protocol specifications: "Build a download plan for the desired
    /// data pattern. The plan lists whole segments or block ranges that might contain events for the
    /// requested kinds, DIDs, and collections."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.planSnapshot`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/planSnapshot.json
    public struct PlanSnapshotRequestBody: Sendable, Codable {

        /// An array of event kinds to include. Optional.
        ///
        /// - Note: According to the AT Protocol specifications: "Event kinds to include. Omit this
        /// field or pass an empty array to include all kinds."
        public let kinds: [PlanSnapshot.Kind]?

        /// An array of decentralized identifiers (DIDs) to include. Optional.
        ///
        /// - Note: According to the AT Protocol specifications: "Only include data for these DIDs.
        /// Omit this field or pass an empty array to include all DIDs."
        public let dids: [String]?

        /// An array of collections to include. Optional.
        ///
        /// - Note: According to the AT Protocol specifications: "Collection NSIDs or namespace
        /// wildcards such as app.bsky.feed.*; constrains commit events only. Non-commit kinds are
        /// unaffected, so combine with kinds=commit for a commits-only collection plan. Rejected when
        /// kinds is set and excludes commit. Omit or pass an empty array to include all collections."
        public let collections: [String]?

        /// The sequence number to start after. Optional.
        ///
        /// - Note: According to the AT Protocol specifications: "Start after this sequence number.
        /// Events at or below it are not included."
        public let afterSequence: Int?

        /// The sequence number to stop at. Optional.
        ///
        /// - Note: According to the AT Protocol specifications: "Stop at this sequence number.
        /// Events above it are not included."
        public let beforeSequence: Int?

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            try container.truncatedEncodeIfPresent(self.kinds, forKey: .kinds, upToArrayLength: 4)
            try container.truncatedEncodeIfPresent(self.dids, forKey: .dids, upToArrayLength: 10_000)
            try container.truncatedEncodeIfPresent(self.collections, forKey: .collections, upToArrayLength: 100)
            try container.encodeIfPresent(self.afterSequence, forKey: .afterSequence)
            try container.encodeIfPresent(self.beforeSequence, forKey: .beforeSequence)
        }

        enum CodingKeys: String, CodingKey {
            case kinds
            case dids
            case collections
            case afterSequence = "afterSeq"
            case beforeSequence = "beforeSeq"
        }
    }

    /// An output model for building a download plan of a Jetstream instance's archive.
    ///
    /// - Note: According to the AT Protocol specifications: "Build a download plan for the desired
    /// data pattern. The plan lists whole segments or block ranges that might contain events for the
    /// requested kinds, DIDs, and collections."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.planSnapshot`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/planSnapshot.json
    public struct PlanSnapshotOutput: Sendable, Codable {

        /// The last sealed sequence number covered by this page.
        ///
        /// - Note: According to the AT Protocol specifications: "The last sealed sequence covered by
        /// this page. Use this value as afterSeq for the next page. If the response hits the server's
        /// page limit, this is the maxSeq of the last item returned; otherwise it equals sealedTipSeq.
        /// Planning is complete when plannedThroughSeq reaches sealedTipSeq."
        public let plannedThroughSequence: Int

        /// The last sequence number of the sealed archive for this snapshot.
        ///
        /// - Note: According to the AT Protocol specifications: "The end of the sealed archive for
        /// this snapshot, capped by beforeSeq when provided. Use this value as beforeSeq on later
        /// pages so the snapshot does not move while it is being downloaded."
        public let sealedTipSequence: Int

        /// An array of segments to download.
        public let segments: [PlanSnapshot.Segment]

        /// The statistics of the download plan.
        public let stats: PlanSnapshot.Stats

        enum CodingKeys: String, CodingKey {
            case plannedThroughSequence = "plannedThroughSeq"
            case sealedTipSequence = "sealedTipSeq"
            case segments
            case stats
        }
    }
}
