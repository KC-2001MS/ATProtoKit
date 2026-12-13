//
//  NetworkBskyJetstreamGetBlockMethod.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ATProtoKit {

    /// Downloads a single block within a sealed segment file of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Download a single block within a sealed
    /// segment file by index. Returns the raw zstd-compressed block frame exactly as stored on disk."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.getBlock`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/getBlock.json
    ///
    /// - Parameters:
    ///   - segment: The file name of the sealed segment.
    ///   - blockIndex: The zero-based index of the block within the segment.
    ///   - jetstreamURL: The URL of the Jetstream instance. Defaults to
    ///   `https://jetstream.us-east.bsky.network`.
    ///   - apiKey: The API key for the Jetstream instance, without the `Bearer` prefix. Optional.
    /// - Returns: The raw zstd-compressed block frame.
    ///
    /// - Throws: An ``ATProtoError``-conforming error type, depending on the issue. Go to
    /// ``ATAPIError`` and ``ATRequestPrepareError`` for more details.
    public func getBlock(
        segment: String,
        blockIndex: Int,
        jetstreamURL: String = "https://jetstream.us-east.bsky.network",
        apiKey: String? = nil
    ) async throws -> Data {
        guard let requestURL = URL(string: "\(jetstreamURL)/xrpc/network.bsky.jetstream.getBlock") else {
            throw ATRequestPrepareError.invalidRequestURL
        }

        var queryItems = [(String, String)]()

        queryItems.append(("segment", segment))

        queryItems.append(("blockIndex", "\(blockIndex)"))

        let queryURL: URL

        do {
            queryURL = try apiClientService.setQueryItems(
                for: requestURL,
                with: queryItems
            )

            let request = apiClientService.createRequest(
                forRequest: queryURL,
                andMethod: .get,
                acceptValue: "application/octet-stream",
                contentTypeValue: nil,
                authorizationValue: apiKey.map { "Bearer \($0)" }
            )
            let response = try await apiClientService.sendRequest(request)

            return response
        } catch {
            throw error
        }
    }
}
