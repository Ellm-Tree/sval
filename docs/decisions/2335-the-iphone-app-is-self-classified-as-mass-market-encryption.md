# 2335. The iPhone app is self-classified as mass-market encryption

**Status:** Accepted on 2026-11-28.

## Context

The App Store distributes an app worldwide from the United States, so the
app falls under the US Export Administration Regulations, and the
classification is the developer's responsibility. Apple asks for each upload
whether the app uses encryption that needs export compliance documentation.

The iPhone app carries cryptography of its own, beside what iOS provides:

- The sync engine (`engine/`) encrypts the shared folder with AES-256-GCM,
  derives keys with HKDF, HMAC and SHA-2, and derives the key from a
  passphrase with Argon2id (RFC 9106).
- The Dropbox client reaches Dropbox's API over TLS with rustls and `ring`.
- The SMB client (`smb2`) signs and encrypts SMB 3 sessions with AES, CMAC,
  HMAC and SHA-2, and authenticates with NTLM, which uses MD5.

Every algorithm is a published standard. The user can't change any of it, and
the app is free retail software anyone can download.

France controls the supply of encryption separately. Its decree 2007-663
exempts no software that encrypts user data with AES-256, so supplying the
app in France needs a prior declaration to ANSSI. Apple asks for that
declaration only for distribution in France.

## Decision

- **The app is mass market, ECCN 5D992.c**, released from Category 5 Part 2
  by the Cryptography Note (Note 3 to Category 5 Part 2, Supplement 1 to
  Part 774). Its cryptography is standard, retail, free and fixed.
- **It is self-classified under 15 CFR 740.17(b)(1).** Records are kept as
  Part 762 requires.
- **No annual self-classification report is filed.** §740.17(e)(3) excludes
  complete binary images of the software running on an end item.
- **No BIS notification is filed for the public source.** §742.15(b) asks for
  one only for non-standard cryptography (§772.1).
- **App Store Connect's export compliance answers** are no to proprietary
  cryptography and yes to standard cryptography that iOS doesn't provide.
- **The app ships without France** until ANSSI has the declaration.
  `ITSAppUsesNonExemptEncryption` is `NO` while France is left out of
  availability. A build that adds France sets the key to `YES` with the
  `ITSEncryptionExportComplianceCode` Apple issues for the uploaded French
  declaration.

## Consequences

- A new algorithm in the engine or in a dependency of the iPhone build keeps
  this classification only if it is a published standard the user can't
  change. Proprietary or non-standard cryptography reopens it.
- Adding France needs the ANSSI declaration filed a month ahead
  (decree 2007-663, article 4), then a build with the new Info.plist keys.
