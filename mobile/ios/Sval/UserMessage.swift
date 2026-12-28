// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import UIKit

extension Error {
    /// What the app says of this error. `localizedDescription` prints an
    /// error with no sentence of its own as its type and code, so the app
    /// shows `fallback` for one: what couldn't be done, and what to do.
    /// `Diagnostics.name` is what the log gets.
    @MainActor
    func userMessage(or fallback: String) -> String {
        if let error = self as? ConnectorError { return error.sentence ?? fallback }
        if let sentence = (self as? LocalizedError)?.errorDescription { return sentence }
        // Foundation words its file errors for the user, such as a folder
        // that has been deleted.
        let error = self as NSError
        return error.domain == NSCocoaErrorDomain ? error.localizedDescription : fallback
    }
}

extension ConnectorError {
    /// Whether the server or provider answered and turned the sign-in down,
    /// which no later try mends until the user signs in again.
    var refusesSignIn: Bool {
        switch self {
        case .SignIn, .DropboxSignIn, .CloudSignIn: true
        default: false
        }
    }

    /// The payloads are the connectors' own text, such as a socket's error,
    /// so no sentence holds one.
    @MainActor
    fileprivate var sentence: String? {
        switch self {
        case .NotFound: "Sval can't find that folder."
        case .SignIn: "The server didn't accept that user name and password."
        case .AccessDenied: "This account can't open that share or folder."
        case .Unreachable:
            "Can't reach the server. Check that this device is on the same network, or connected to it by VPN."
        case .DropboxSignIn: "Dropbox didn't accept this device's sign-in. Sign in to Dropbox again."
        case .DropboxUnreachable: "Can't reach Dropbox. Check that this device is online."
        case .CloudSignIn(let service):
            "\(service.name) didn't accept this device's sign-in. Sign in to \(service.name) again."
        case .CloudUnreachable(let service): "Can't reach \(service.name). Check that this device is online."
        case .CloudSettingUp(let service):
            "\(service.name) is still setting up your storage. Try again in a few minutes."
        case .Other: nil
        }
    }
}
