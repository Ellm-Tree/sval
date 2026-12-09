// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// The codes a person types to join: a pairing code another device shows, or
/// a sync key's backup. Both follow the desktop's `SvalPanelModel`
/// (`normalizeCode`, `fromBackupCode`), so a code that works there works here.
enum Codes {
    /// Spec §6.7's alphabet in the order a backup's characters index.
    static let backupAlphabet = Array("ABCDEFGHJKMNPQRSTVWXYZ0123456789")

    /// What the user typed, without spaces or dashes, uppercased, with the
    /// letters the alphabet leaves out for looking like digits read as them.
    static func bare(_ text: String) -> String {
        String(
            text.uppercased()
                .filter { !$0.isWhitespace && $0 != "-" }
                .map { character -> Character in
                    switch character {
                    case "I", "L": return "1"
                    case "O": return "0"
                    default: return character
                    }
                })
    }

    static func isPairingCode(_ text: String) -> Bool {
        let bare = bare(text)
        return bare.count == 12 && bare.allSatisfy(backupAlphabet.contains)
    }

    /// A pairing code as typed or pasted, grouped as the desktop shows it
    /// (`groupCodeEntry`): whatever dashes and spaces it holds go, and one
    /// dash goes between each group of four, up to twelve characters.
    /// `caret` is the caret's UTF-16 offset in `text`, and the result's
    /// stays after the character it followed.
    static func groupedPairingCode(_ text: String, caret: Int) -> (text: String, caret: Int) {
        let split = String.Index(utf16Offset: min(max(caret, 0), text.utf16.count), in: text)
        let before = bare(String(text[..<split])).count
        let kept = Array(bare(text).prefix(12))
        let grouped = stride(from: 0, to: kept.count, by: 4)
            .map { String(kept[$0..<min($0 + 4, kept.count)]) }
            .joined(separator: "-")
        let at = min(before, kept.count)
        // Each full group before the caret adds its dash, except a group
        // the caret ends, whose dash is still to come.
        let offset = min(at + max(0, (at + 3) / 4 - 1), grouped.count)
        let index = grouped.index(grouped.startIndex, offsetBy: offset)
        return (grouped, grouped.utf16.distance(from: grouped.startIndex, to: index))
    }

    /// A sync key as its backup shows it, in groups of four (`backupCode`,
    /// key-storage spec, "Backup and recovery").
    static func backup(of key: Data) -> String {
        var out = ""
        var bits = 0
        var value = 0
        for byte in key {
            value = (value << 8) | Int(byte)
            bits += 8
            while bits >= 5 {
                out.append(backupAlphabet[(value >> (bits - 5)) & 31])
                bits -= 5
            }
            value &= (1 << bits) - 1
        }
        if bits > 0 { out.append(backupAlphabet[(value << (5 - bits)) & 31]) }
        return stride(from: 0, to: out.count, by: 4).map { start -> String in
            let characters = Array(out)
            return String(characters[start..<min(start + 4, characters.count)])
        }.joined(separator: "-")
    }

    /// The 32-byte sync key a 52-character backup holds, or nil.
    static func syncKey(fromBackup text: String) -> Data? {
        let bare = bare(text)
        guard bare.count == 52 else {
            return nil
        }
        var bytes = [UInt8]()
        var bits = 0
        var value = 0
        for character in bare {
            guard let digit = backupAlphabet.firstIndex(of: character) else {
                return nil
            }
            value = (value << 5) | digit
            bits += 5
            if bits >= 8 {
                bytes.append(UInt8((value >> (bits - 8)) & 255))
                bits -= 8
                value &= (1 << bits) - 1
            }
        }
        // The last character carries four bits past the key, zero in a code
        // the desktop wrote.
        guard bytes.count == 32, value == 0 else {
            return nil
        }
        return Data(bytes)
    }
}
