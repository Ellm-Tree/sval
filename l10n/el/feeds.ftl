# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Είδος
feeds-kind-group = Ομάδα
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Το Satellite Feed είναι μια ομάδα που γεμίζει μόνη της, με μία καρτέλα για κάθε δημοσίευση, pull request ή issue που παρακολουθεί.{ " " }
feeds-about-learn-more = Μάθετε περισσότερα

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Υπηρεσία
feeds-address-label = Διεύθυνση ροής
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Διακομιστής
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Εμφάνιση
feeds-search-label = Αναζήτηση
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Τύπος
feeds-token-label = Διακριτικό πρόσβασης
# A button that opens the service's page for making an access token.
feeds-token-page = Άνοιγμα σελίδας διακριτικών
# The label of the menu of the lengths of time below.
feeds-every-label = Ανανέωση κάθε
feeds-hide-read = Απόκρυψη δημοσιεύσεων αφού τις διαβάσετε

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Αιτήματα αξιολόγησης
feeds-preset-my-pull-requests = Τα pull request μου
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Τα merge request μου
feeds-preset-assigned-to-me = Ανατεθειμένα σε εμένα
feeds-preset-mentions = Αναφορές
feeds-show-custom = Προσαρμοσμένη αναζήτηση

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } λεπτό
   *[other] { $minutes } λεπτά
}
feeds-every-hours = { $hours ->
    [one] { $hours } ώρα
   *[other] { $hours } ώρες
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Πληκτρολογήστε όρους αναζήτησης του GitHub, όπως is:issue is:open label:bug ή is:pr is:open author:@me.
feeds-search-note-words = Πληκτρολογήστε λέξεις για αναζήτηση, όπως crash.
feeds-token-note-github = Χρησιμοποιήστε ένα διακριτικό τύπου «fine-grained» με πρόσβαση ανάγνωσης σε issue και pull request.
feeds-token-note-forgejo = Το διακριτικό χρειάζεται τα read:issue και read:repository.
feeds-token-note-gitlab = Το διακριτικό χρειάζεται το εύρος read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Όνομα χρήστη και κωδικός πρόσβασης
feeds-user-label = Όνομα χρήστη
feeds-password-label = Κωδικός πρόσβασης
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Αποθηκευμένο σε αυτήν τη συσκευή
feeds-sign-in-insecure = Το { -brand-short-name } δεν μπορεί να συνδεθεί σε ροή με διεύθυνση που ξεκινά με http://, επειδή το { -brand-short-name } στέλνει όνομα χρήστη και κωδικό πρόσβασης μόνο μέσω https://.
feeds-sign-in-forget = Διαγραφή αποθηκευμένων στοιχείων σύνδεσης

## What a field still lacks, shown under the field

feeds-error-address-missing = Πληκτρολογήστε τη διεύθυνση της ροής.
feeds-error-address-scheme = Πληκτρολογήστε μια διεύθυνση που ξεκινά με http:// ή https://.
feeds-error-server = Πληκτρολογήστε μόνο το όνομα του διακομιστή, όπως codeberg.org.
feeds-error-search = Πληκτρολογήστε μια αναζήτηση.
feeds-error-token = Επικολλήστε ένα διακριτικό πρόσβασης.
