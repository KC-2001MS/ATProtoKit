//
//  NetworkBskyJetstreamListSegmentsMethod.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ATProtoKit {

    /// Lists the sealed segment files of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Enumerate sealed segment files available
    /// for download, in ascending index order."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.listSegments`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/listSegments.json
    ///
    /// - Parameters:
    ///   - limit: The number of items that can be in the list. Optional. Defaults to `100`. Can
    ///   only choose between `1` and `1000`.
    ///   - cursor: The mark used to indicate the starting point for the next set of results.
    ///   Optional.
    ///   - jetstreamURL: The URL of the Jetstream instance. Defaults to
    ///   `https://jetstream.us-east.bsky.network`.
    ///   - apiKey: The API key for the Jetstream instance, without the `Bearer` prefix. Optional.
    /// - Returns: An array of sealed segment files, with an optional cursor to extend the array.
    ///
    /// - Throws: An ``ATProtoError``-conforming error type, depending on the issue. Go to
    /// ``ATAPIError`` and ``ATRequestPrepareError`` for more details.
    public func listSegments(
        limit: Int? = 100,
        cursor: String? = nil,
        jetstreamURL: String = "https://jetstream.us-east.bsky.network",
        apiKey: String? = nil
    ) async throws -> NetworkBskyLexicon.Jetstream.ListSegmentsOutput {
        guard let requestURL = URL(string: "\(jetstreamURL)/xrpc/network.bsky.jetstream.listSegments") else {
            throw ATRequestPrepareError.invalidRequestURL
        }

        var queryItems = [(String, String)]()

        if let limit {
            let finalLimit = max(1, min(limit, 1_000))
            queryItems.append(("limit", "\(finalLimit)"))
        }

        if let cursor {
            queryItems.append(("cursor", cursor))
        }

        let queryURL: URL

        do {
            queryURL = try apiClientService.setQueryItems(
                for: requestURL,
                with: queryItems
            )

            let request = apiClientService.createRequest(
                forRequest: queryURL,
                andMethod: .get,
                acceptValue: "application/json",
                contentTypeValue: nil,
                authorizationValue: apiKey.map { "Bearer \($0)" }
            )
            let response = try await apiClientService.sendRequest(
                request,
                decodeTo: NetworkBskyLexicon.Jetstream.ListSegmentsOutput.self
            )

            return response
        } catch {
            throw error
        }
    }
}
