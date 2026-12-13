//
//  NetworkBskyJetstreamListSegments.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension NetworkBskyLexicon.Jetstream {

    /// The main data model definition for listing the sealed segment files of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Enumerate sealed segment files available
    /// for download, in ascending index order."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.listSegments`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/listSegments.json
    public struct ListSegments: Sendable, Codable {

        /// A sealed segment file.
        public struct Segment: Sendable, Codable {

            /// The file name of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Segment filename; pass
            /// to getSegment."
            public let name: String

            /// The index of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Zero-based segment index."
            public let index: Int

            /// The size of the file, in bytes.
            ///
            /// - Note: According to the AT Protocol specifications: "File size in bytes."
            public let sizeBytes: Int

            /// The checksum of the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Segment-format xxh3 metadata
            /// checksum as 16-char hex; equals the getSegment ETag."
            public let checksum: String

            /// The number of events in the segment.
            ///
            /// - Note: According to the AT Protocol specifications: "Number of events in
            /// the segment."
            public let eventCount: Int

            /// The lowest sequence number in the segment.
            public let minimumSequence: Int

            /// The highest sequence number in the segment.
            public let maximumSequence: Int

            /// The earliest date and time an event in the segment was witnessed, in
            /// Unix microseconds.
            ///
            /// - Note: According to the AT Protocol specifications: "Earliest witnessed-at,
            /// unix microseconds."
            public let minimumWitnessedAt: Int

            /// The latest date and time an event in the segment was witnessed, in Unix microseconds.
            ///
            /// - Note: According to the AT Protocol specifications: "Latest witnessed-at,
            /// unix microseconds."
            public let maximumWitnessedAt: Int

            enum CodingKeys: String, CodingKey {
                case name
                case index
                case sizeBytes
                case checksum
                case eventCount
                case minimumSequence = "minSeq"
                case maximumSequence = "maxSeq"
                case minimumWitnessedAt = "minWitnessedAt"
                case maximumWitnessedAt = "maxWitnessedAt"
            }
        }
    }

    /// An output model for listing the sealed segment files of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Enumerate sealed segment files available
    /// for download, in ascending index order."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.listSegments`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/listSegments.json
    public struct ListSegmentsOutput: Sendable, Codable {

        /// The mark used to indicate the starting point for the next set of results. Optional.
        public let cursor: String?

        /// An array of sealed segment files.
        public let segments: [ListSegments.Segment]
    }
}
