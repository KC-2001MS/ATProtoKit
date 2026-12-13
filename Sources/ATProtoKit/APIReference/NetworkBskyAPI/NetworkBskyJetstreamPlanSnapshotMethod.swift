//
//  NetworkBskyJetstreamPlanSnapshotMethod.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-12-13.
//

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension ATProtoKit {

    /// Builds a download plan of a Jetstream instance's archive.
    ///
    /// - Note: According to the AT Protocol specifications: "Build a download plan for the desired
    /// data pattern. The plan lists whole segments or block ranges that might contain events for the
    /// requested kinds, DIDs, and collections."
    ///
    /// - SeeAlso: This is based on the [`network.bsky.jetstream.planSnapshot`][github] lexicon.
    ///
    /// [github]: https://github.com/bluesky-social/jetstream/blob/main/lexicons/network/bsky/jetstream/planSnapshot.json
    ///
    /// - Parameters:
    ///   - kinds: An array of event kinds to include. Optional. Limited to 4 items.
    ///   - dids: An array of decentralized identifiers (DIDs) to include. Optional. Limited to
    ///   10,000 items.
    ///   - collections: An array of collection NSIDs or namespace wildcards to include. Optional.
    ///   Limited to 100 items.
    ///   - afterSequence: The sequence number to start after. Optional.
    ///   - beforeSequence: The sequence number to stop at. Optional.
    ///   - jetstreamURL: The URL of the Jetstream instance. Defaults to
    ///   `https://jetstream.us-east.bsky.network`.
    ///   - apiKey: The API key for the Jetstream instance, without the `Bearer` prefix. Optional.
    /// - Returns: An array of segments and block ranges to download, along with the sequence numbers
    /// used to continue the plan.
    ///
    /// - Throws: An ``ATProtoError``-conforming error type, depending on the issue. Go to
    /// ``ATAPIError`` and ``ATRequestPrepareError`` for more details.
    public func planSnapshot(
        kinds: [NetworkBskyLexicon.Jetstream.PlanSnapshot.Kind]? = nil,
        dids: [String]? = nil,
        collections: [String]? = nil,
        afterSequence: Int? = nil,
        beforeSequence: Int? = nil,
        jetstreamURL: String = "https://jetstream.us-east.bsky.network",
        apiKey: String? = nil
    ) async throws -> NetworkBskyLexicon.Jetstream.PlanSnapshotOutput {
        guard let requestURL = URL(string: "\(jetstreamURL)/xrpc/network.bsky.jetstream.planSnapshot") else {
            throw ATRequestPrepareError.invalidRequestURL
        }

        let requestBody = NetworkBskyLexicon.Jetstream.PlanSnapshotRequestBody(
            kinds: kinds,
            dids: dids,
            collections: collections,
            afterSequence: afterSequence,
            beforeSequence: beforeSequence
        )

        do {
            let request = apiClientService.createRequest(
                forRequest: requestURL,
                andMethod: .post,
                acceptValue: "application/json",
                contentTypeValue: "application/json",
                authorizationValue: apiKey.map { "Bearer \($0)" }
            )
            let response = try await apiClientService.sendRequest(
                request,
                withEncodingBody: requestBody,
                decodeTo: NetworkBskyLexicon.Jetstream.PlanSnapshotOutput.self
            )

            return response
        } catch {
            throw error
        }
    }
}
