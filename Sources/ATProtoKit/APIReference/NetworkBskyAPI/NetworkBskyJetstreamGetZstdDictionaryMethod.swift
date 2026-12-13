//
//  NetworkBskyJetstreamGetZstdDictionaryMethod.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ATProtoKit {

    /// Downloads the zstd dictionary used by the event stream of a Jetstream instance.
    ///
    /// - Note: According to the AT Protocol specifications: "Download the zstd dictionary used by the
    /// network.bsky.jetstream.subscribeEvents stream's optional compression scheme. The dictionary is
    /// requested by its zstd dictionary ID (the same ID embedded in every compressed frame's header);
    /// a client that wants compressed frames first fetches the server's current dictionary, then opts
    /// in on the websocket with zstdDictionary=<id>. The response is a raw zstd structured dictionary
    /// (RFC 8878 section 5), immutable for a given ID and CDN-cacheable. Servers may retire old
    /// dictionaries after retraining; a client holding a retired ID re-fetches without an id parameter
    /// to obtain the current one."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.getZstdDictionary`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/getZstdDictionary.json
    ///
    /// - Parameters:
    ///   - id: The ID of the zstd dictionary. Optional.
    ///   - jetstreamURL: The URL of the Jetstream instance. Defaults to
    ///   `https://jetstream.us-east.bsky.network`.
    /// - Returns: The raw zstd structured dictionary.
    ///
    /// - Throws: An ``ATProtoError``-conforming error type, depending on the issue. Go to
    /// ``ATAPIError`` and ``ATRequestPrepareError`` for more details.
    public func getZstdDictionary(
        id: Int? = nil,
        jetstreamURL: String = "https://jetstream.us-east.bsky.network"
    ) async throws -> Data {
        guard let requestURL = URL(string: "\(jetstreamURL)/xrpc/network.bsky.jetstream.getZstdDictionary") else {
            throw ATRequestPrepareError.invalidRequestURL
        }

        var queryItems = [(String, String)]()

        if let id {
            queryItems.append(("id", "\(id)"))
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
                acceptValue: "application/octet-stream",
                contentTypeValue: nil,
                authorizationValue: nil
            )
            let response = try await apiClientService.sendRequest(request)

            return response
        } catch {
            throw error
        }
    }
}
