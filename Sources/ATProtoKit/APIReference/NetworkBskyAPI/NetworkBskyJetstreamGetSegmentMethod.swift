//
//  NetworkBskyJetstreamGetSegmentMethod.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ATProtoKit {

    /// Downloads a sealed segment file of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Download a sealed segment file by name."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.getSegment`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/getSegment.json
    ///
    /// - Parameters:
    ///   - name: The file name of the segment.
    ///   - jetstreamURL: The URL of the Jetstream instance. Defaults to
    ///   `https://jetstream.us-east.bsky.network`.
    ///   - apiKey: The API key for the Jetstream instance, without the `Bearer` prefix. Optional.
    /// - Returns: The sealed segment file.
    ///
    /// - Throws: An ``ATProtoError``-conforming error type, depending on the issue. Go to
    /// ``ATAPIError`` and ``ATRequestPrepareError`` for more details.
    public func getSegment(
        name: String,
        jetstreamURL: String = "https://jetstream.us-east.bsky.network",
        apiKey: String? = nil
    ) async throws -> Data {
        guard let requestURL = URL(string: "\(jetstreamURL)/xrpc/network.bsky.jetstream.getSegment") else {
            throw ATRequestPrepareError.invalidRequestURL
        }

        var queryItems = [(String, String)]()

        queryItems.append(("name", name))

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
