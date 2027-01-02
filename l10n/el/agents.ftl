# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Αποδοχή
agents-ask-deny = Απόρριψη
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Απομνημόνευση για
agents-ask-site = Ο πράκτορας «{ $agent }» θέλει να ανοίξει το { $site }.
agents-ask-site-computer = Ο πράκτορας «{ $agent }» θέλει να ανοίξει το { $site }, μια υπηρεσία σε αυτήν τη συσκευή.
agents-ask-site-network = Ο πράκτορας «{ $agent }» θέλει να ανοίξει το { $site }, μια συσκευή στο τοπικό σας δίκτυο.
agents-ask-allow-all-sites = Αποδοχή όλων των ιστοτόπων
agents-ask-downloads = Ο πράκτορας «{ $agent }» θέλει να κατεβάσει αρχεία από το { $site }.
agents-ask-downloads-always-allow = Πάντα αποδοχή λήψεων
agents-ask-downloads-always-deny = Πάντα απόρριψη λήψεων
agents-ask-downloads-always-allow-site = Πάντα αποδοχή λήψεων από το { $site }
agents-ask-downloads-always-deny-site = Πάντα απόρριψη λήψεων από το { $site }
agents-ask-uploads = Ο πράκτορας «{ $agent }» θέλει να μεταφορτώσει αρχεία από αυτήν τη συσκευή στο { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Η «Αποδοχή» στέλνει μόνο αυτά τα αρχεία. Η «Πάντα αποδοχή» επιτρέπει επίσης στο { $agent } να στέλνει στο { $site } αρχεία από { $folders } χωρίς νέα ερώτηση, όπως επιλέγετε παρακάτω. Για τα κρυφά αρχεία γίνεται πάντα ερώτηση. Τώρα το { $agent } ζητά να στείλει:
agents-ask-uploads-always-allow = Πάντα αποδοχή μεταφορτώσεων
agents-ask-uploads-always-deny = Πάντα απόρριψη μεταφορτώσεων
agents-ask-uploads-always-allow-site = Πάντα αποδοχή μεταφορτώσεων στο { $site }
agents-ask-uploads-always-deny-site = Πάντα απόρριψη μεταφορτώσεων στο { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Η «Πάντα αποδοχή» καλύπτει
agents-ask-uploads-folder-only = Μόνο αυτόν τον φάκελο
agents-ask-uploads-subfolders = Αυτόν τον φάκελο και τους φακέλους μέσα σε αυτόν
agents-ask-devtools = Ο πράκτορας «{ $agent }» θέλει να χρησιμοποιήσει εργαλεία ανάπτυξης στο { $site }.
agents-ask-devtools-detail = Το { $agent } μπορεί να διαβάζει τα μηνύματα κονσόλας και την κίνηση δικτύου των σελίδων του { $site } και να εκτελεί σενάρια σε αυτές τις σελίδες. Τα μηνύματα κονσόλας, η κίνηση δικτύου και τα σενάρια μπορούν να φτάσουν σε στοιχεία λογαριασμού, κωδικούς σύνδεσης ή ό,τι πληκτρολογείτε. Το { -brand-short-name } απομνημονεύει την απάντησή σας. Μπορείτε να αλλάξετε την απάντησή σας στις Ρυθμίσεις › Πράκτορες.
agents-ask-devtools-detail-site = Το { $agent } μπορεί να διαβάζει τα μηνύματα κονσόλας και την κίνηση δικτύου των σελίδων του { $site } και να εκτελεί σενάρια σε αυτές τις σελίδες. Τα μηνύματα κονσόλας, η κίνηση δικτύου και τα σενάρια μπορούν να φτάσουν σε στοιχεία λογαριασμού, κωδικούς σύνδεσης ή ό,τι πληκτρολογείτε. Το { -brand-short-name } απομνημονεύει την απάντησή σας για το { $site }. Μπορείτε να αλλάξετε την απάντησή σας στις Ρυθμίσεις › Πράκτορες.
agents-ask-markup = Ο πράκτορας «{ $agent }» θέλει να διαβάζει και να προσθέτει σημειώσεις Markup στο { $site }.
agents-ask-remove-notes = Ο πράκτορας «{ $agent }» θέλει να αφαιρέσει σημειώσεις Markup που δεν πρόσθεσε ο ίδιος.
agents-ask-remembered = Το { -brand-short-name } απομνημονεύει την απάντησή σας. Μπορείτε να αλλάξετε την απάντησή σας στις Ρυθμίσεις › Πράκτορες.
agents-ask-remembered-site = Το { -brand-short-name } απομνημονεύει την απάντησή σας για το { $site }. Μπορείτε να αλλάξετε την απάντησή σας στις Ρυθμίσεις › Πράκτορες.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] Το { -brand-short-name } απέκλεισε ένα αρχείο που αντικαταστάθηκε
       *[other] Το { -brand-short-name } απέκλεισε αρχεία που αντικαταστάθηκαν
    }
agents-files-replaced =
    { $count ->
        [one] Ο πράκτορας «{ $agent }» ζήτησε να μεταφορτώσει το { $files } στο { $site }. Ένα άλλο αρχείο αντικατέστησε το { $files } αφού το { -brand-short-name } έλεγξε τη μεταφόρτωση, οπότε το { -brand-short-name } απέκλεισε το νέο αρχείο.
       *[other] Ο πράκτορας «{ $agent }» ζήτησε να μεταφορτώσει τα { $files } στο { $site }. Άλλα αρχεία αντικατέστησαν τα { $files } αφού το { -brand-short-name } έλεγξε τη μεταφόρτωση, οπότε το { -brand-short-name } απέκλεισε τα νέα αρχεία.
    }
agents-files-replaced-settings = Ρυθμίσεις πράκτορα
agents-files-replaced-dismiss = Κλείσιμο

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Ο πράκτορας «{ $agent }» θέλει να ανοίξει μια εφαρμογή από το { $site }.
agents-ask-app-detail-named = Το { $site } ζητά να ανοίξει έναν σύνδεσμο { $scheme } με το { $app }. Η «Αποδοχή» ανοίγει μόνο αυτόν τον σύνδεσμο:
agents-ask-app-detail = Το { $site } ζητά να ανοίξει έναν σύνδεσμο { $scheme } σε άλλη εφαρμογή. Η «Αποδοχή» ανοίγει μόνο αυτόν τον σύνδεσμο:
agents-ask-app-always-allow = Πάντα αποδοχή συνδέσμων { $scheme }
agents-ask-app-always-deny = Πάντα απόρριψη συνδέσμων { $scheme }
agents-ask-app-always-allow-site = Πάντα αποδοχή συνδέσμων { $scheme } από το { $site }
agents-ask-app-always-deny-site = Πάντα απόρριψη συνδέσμων { $scheme } από το { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] Το { $site } προσφέρει { $count } εργαλείο στον πράκτορα «{ $agent }»: { $tools }. Να μπορεί το { $agent } να βλέπει και να χρησιμοποιεί το εργαλείο;
       *[other] Το { $site } προσφέρει { $count } εργαλεία στον πράκτορα «{ $agent }»: { $tools }. Να μπορεί το { $agent } να βλέπει και να χρησιμοποιεί τα εργαλεία;
    }
agents-ask-tools-more = Το { $site } προσφέρει { $count } εργαλεία στον πράκτορα «{ $agent }»: { $tools } και { $more } ακόμη. Να μπορεί το { $agent } να βλέπει και να χρησιμοποιεί τα εργαλεία;
agents-ask-tools-detail = Το { $site } έγραψε αυτά τα εργαλεία και τις περιγραφές τους. Το { -brand-short-name } εξακολουθεί να ρωτά πριν ένα εργαλείο στείλει οτιδήποτε για το οποίο οι ρυθμίσεις σας για το { $site } προβλέπουν ερώτηση.
agents-ask-tool-call = Ο πράκτορας «{ $agent }» θέλει να χρησιμοποιήσει το εργαλείο «{ $tool }» του { $site }.
agents-ask-tool-call-detail = Αυτό το εργαλείο εκτελείται από τον κώδικα του ίδιου του { $site } και μπορεί να κάνει ό,τι μπορεί να κάνει ο λογαριασμός σας στο { $site }. Το { $site } περιγράφει το εργαλείο ως εξής: { $description }
agents-ask-tool-call-detail-undescribed = Αυτό το εργαλείο εκτελείται από τον κώδικα του ίδιου του { $site } και μπορεί να κάνει ό,τι μπορεί να κάνει ο λογαριασμός σας στο { $site }. Το { $site } περιγράφει το εργαλείο ως εξής: (χωρίς περιγραφή)
agents-ask-tool-call-sends = Το εργαλείο θα έστελνε: { $sent }
agents-ask-tool-always-allow = Πάντα αποδοχή του «{ $tool }»
agents-ask-tool-always-allow-site = Πάντα αποδοχή του «{ $tool }» στο { $site }
agents-ask-tools-always-deny = Πάντα απόρριψη των εργαλείων αυτού του ιστοτόπου
agents-ask-tools-always-deny-site = Πάντα απόρριψη των εργαλείων του { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Ο πράκτορας «{ $agent }» πρόκειται να στείλει:
agents-ask-writes-detail = Ένα κλικ ή μια πληκτρολόγηση στη σελίδα έστειλε αυτά τα αιτήματα. Να επιτραπούν;
agents-ask-writes-detail-late = Μια σελίδα όπου ο πράκτορας έκανε κλικ ή πληκτρολόγησε έστειλε αυτά τα αιτήματα αφού ο πράκτορας είχε τελειώσει. Να επιτραπούν;
# The last line of the list of requests.
agents-ask-writes-more = και { $count } ακόμη
agents-ask-writes-always-allow = Πάντα αποδοχή αλλαγών
agents-ask-writes-always-deny = Πάντα απόρριψη αλλαγών
agents-ask-writes-always-allow-sites = Πάντα αποδοχή αλλαγών στο { $sites }
agents-ask-writes-always-deny-sites = Πάντα απόρριψη αλλαγών στο { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Σύζευξη του πράκτορα «{ $agent }» με το { -brand-short-name };
agents-pair-detail = Ο πράκτορας αποκτά ξεχωριστό παράθυρο και Workspace και μπορεί να περιηγείται στο Workspace ενώ εσείς παρακολουθείτε.
agents-pair-again = Ο πράκτορας «{ $agent }» έχει συζευχθεί ξανά στο παρελθόν. Τα Workspace και τα δικαιώματα διατηρούνται από τις προηγούμενες συνεδρίες.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Απομονωμένο
agents-pair-asked-isolated = Το { $agent } ζήτησε απομονωμένο Workspace. Ο πράκτορας ξεκινά αποσυνδεδεμένος από κάθε ιστότοπο.
agents-pair-asked-shared = Το { $agent } ζήτησε κοινόχρηστο Workspace. Ο πράκτορας μπορεί να χρησιμοποιεί τις συνδέσεις σας σε κάθε ιστότοπο.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Να χρησιμοποιεί ο πράκτορας τις δικές μου συνδέσεις
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Απομόνωση του Workspace, ώστε ο πράκτορας να ξεκινά αποσυνδεδεμένος
agents-pair-deny = Απόρριψη
agents-pair-allow = Σύζευξη

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Εργασία: { $task }
agents-pair-fact-client = Εφαρμογή: { $client }
agents-pair-fact-dir = Εκκίνηση στο: { $dir }
agents-pair-fact-started = Έναρξη: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = Το { $agent } ελέγχει αυτό το Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = Το { $agent } ελέγχει αυτό το Workspace.
agents-overlay-stopped = Σταματήσατε το { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Σταματήσατε το { $agent }. Ο πράκτορας δεν μπορεί να ενεργήσει μέχρι να πατήσετε «Συνέχεια».
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = Το { $agent } σας περιμένει: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Αυτή η σελίδα ζητά να επιβεβαιώσετε ότι είστε άνθρωπος. Επιλέξτε «Ανάληψη ελέγχου» για να το κάνετε.
agents-overlay-take = Ανάληψη ελέγχου
agents-overlay-take-tooltip = Παύση του πράκτορα για να χρησιμοποιήσετε εσείς αυτό το Workspace. Επιστρέψτε το Workspace στον πράκτορα όταν τελειώσετε.
agents-overlay-stop = Διακοπή πράκτορα
agents-overlay-stop-label = Διακοπή του { $agent }
agents-overlay-stop-tooltip = Διακοπή του πράκτορα και τερματισμός αυτού που κάνει. Ο πράκτορας δεν μπορεί να ενεργήσει ξανά μέχρι να πατήσετε «Συνέχεια».
agents-overlay-resume = Συνέχεια
agents-overlay-resume-label = Συνέχεια του { $agent }
agents-overlay-resume-tooltip = Ο πράκτορας μπορεί να ενεργεί ξανά σε αυτό το Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Ευγενική λειτουργία: το πολύ { $rate } ενέργεια το δευτερόλεπτο σε κάθε ιστότοπο
       *[other] Ευγενική λειτουργία: το πολύ { $rate } ενέργειες το δευτερόλεπτο σε κάθε ιστότοπο
    }
agents-bar-you-control = Εσείς ελέγχετε αυτό το Workspace.
agents-bar-give-back = Επιστροφή του Workspace στο { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Εσείς ελέγχετε αυτό το Workspace. Το κουμπί «Επιστροφή του Workspace στο { $agent }» βρίσκεται πάνω από τη σελίδα.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Κάνει κλικ
agents-did-click = Έκανε κλικ
agents-doing-type = Πληκτρολογεί
agents-did-type = Πληκτρολόγησε
agents-doing-fill-form = Συμπληρώνει μια φόρμα
agents-did-fill-form = Συμπλήρωσε μια φόρμα
agents-doing-select-option = Επιλέγει μια επιλογή
agents-did-select-option = Επέλεξε μια επιλογή
agents-doing-press-keys = Πατά πλήκτρα
agents-did-press-keys = Πάτησε πλήκτρα
agents-doing-scroll = Κάνει κύλιση
agents-did-scroll = Έκανε κύλιση
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Απαντά στη σελίδα
agents-did-answer-dialog = Απάντησε σε ένα παράθυρο διαλόγου
agents-doing-upload = Μεταφορτώνει ένα αρχείο
agents-did-upload = Μεταφόρτωσε ένα αρχείο
agents-doing-read-notes = Διαβάζει σημειώσεις Markup
agents-did-read-notes = Διάβασε τις σημειώσεις Markup
agents-doing-add-note = Προσθέτει μια σημείωση Markup
agents-did-add-note = Πρόσθεσε μια σημείωση Markup
agents-doing-reply-note = Απαντά σε μια σημείωση Markup
agents-did-reply-note = Απάντησε σε μια σημείωση Markup
agents-doing-remove-note = Αφαιρεί μια σημείωση Markup
agents-did-remove-note = Αφαίρεσε μια σημείωση Markup
agents-doing-list-requests = Διαβάζει τα αιτήματα δικτύου
agents-did-list-requests = Διάβασε τα αιτήματα δικτύου
agents-doing-read-request = Διαβάζει ένα αίτημα δικτύου
agents-did-read-request = Διάβασε ένα αίτημα δικτύου
agents-doing-read-page = Διαβάζει τη σελίδα
agents-did-read-page = Διάβασε τη σελίδα
# The agent takes a screenshot.
agents-doing-screenshot = Κοιτάζει τη σελίδα
agents-did-screenshot = Κοίταξε τη σελίδα
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Διαβάζει μια σελίδα
agents-did-read-new-page = Διάβασε μια σελίδα
agents-doing-wait = Περιμένει τη σελίδα
agents-did-wait = Περίμενε τη σελίδα
agents-doing-read-console = Διαβάζει την κονσόλα
agents-did-read-console = Διάβασε την κονσόλα
agents-doing-run-script = Εκτελεί ένα σενάριο
agents-did-run-script = Εκτέλεσε ένα σενάριο
agents-doing-read-styles = Διαβάζει τα στιλ
agents-did-read-styles = Διάβασε τα στιλ
agents-doing-open-tab = Ανοίγει μια καρτέλα
agents-did-open-tab = Άνοιξε μια καρτέλα
agents-doing-navigate = Μεταβαίνει σε μια σελίδα
agents-did-navigate = Μετέβη σε μια σελίδα
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Πρόσβαση πρακτόρων
agents-access-switch = Να μπορούν οι πράκτορες ΤΝ να χρησιμοποιούν το { -brand-short-name }
agents-status-off = Κανένας πράκτορας ΤΝ δεν μπορεί να συνδεθεί στο { -brand-short-name }.
agents-status-on = Ενεργή.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Ενεργή. { $count } συζευγμένος πράκτορας.
       *[other] Ενεργή. { $count } συζευγμένοι πράκτορες.
    }
agents-status-on-none = Ενεργή. Κανένας συζευγμένος πράκτορας ακόμη.
agents-problem = Δεν ήταν δυνατή η έναρξη της πρόσβασης πρακτόρων.
agents-problem-file = Δεν ήταν δυνατή η έναρξη της πρόσβασης πρακτόρων: το { -brand-short-name } δεν μπορεί να διαβάσει τη λίστα των συζευγμένων πρακτόρων του.
agents-problem-directory = Δεν ήταν δυνατή η έναρξη της πρόσβασης πρακτόρων: το { -brand-short-name } δεν μπορεί να κάνει ιδιωτικό τον φάκελο πρακτόρων του.
agents-page-tools-switch = Να μπορούν οι ιστότοποι να προσφέρουν εργαλεία στους πράκτορες
agents-page-tools-description = Ένας ιστότοπος μπορεί να προσφέρει στους πράκτορες ΤΝ ενέργειες όπως αναζήτηση ή προσθήκη στο καλάθι.
agents-page-tools-description-off = Ένας ιστότοπος μπορεί να προσφέρει στους πράκτορες ΤΝ ενέργειες όπως αναζήτηση ή προσθήκη στο καλάθι. Ενεργοποιήστε την πρόσβαση πρακτόρων για να αλλάξετε αυτήν τη ρύθμιση.
agents-tailnet-switch = Να μπορούν οι πράκτορες ΤΝ του tailnet σας να χρησιμοποιούν το { -brand-short-name }
agents-tailnet-switch-off = Ενεργοποιήστε την πρόσβαση πρακτόρων για να αλλάξετε αυτήν τη ρύθμιση.
agents-tailnet-switch-off-kept = Το { -brand-short-name } διατηρεί τη σύνδεση και τις ρυθμίσεις σας στο Tailscale. Ενεργοποιήστε την πρόσβαση πρακτόρων για να αλλάξετε αυτήν τη ρύθμιση.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Όρια για κάθε πράκτορα
agents-polite-rate-label = Όριο ταχύτητας για ευγενικούς πράκτορες
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Όσο η «Ευγενική λειτουργία» είναι επιλεγμένη στην κάρτα ενός πράκτορα, ο πράκτορας κάνει το πολύ τόσες ενέργειες το δευτερόλεπτο σε έναν ιστότοπο.
agents-polite-rate-error = Εισαγάγετε έναν ακέραιο αριθμό από 1 έως 100.
agents-wait-label = Πόσο περιμένουν οι πράκτορες την απάντησή σας
agents-wait-description = Όταν ένας πράκτορας ζητά να κάνει κάτι, το { -brand-short-name } εμφανίζει μια ερώτηση και ο πράκτορας περιμένει την απάντησή σας για αυτό το διάστημα.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } λεπτό
       *[other] { $count } λεπτά
    }
agents-wait-hours =
    { $count ->
        [one] { $count } ώρα
       *[other] { $count } ώρες
    }
agents-retention-label = Διαγραφή αχρησιμοποίητων Workspace πρακτόρων
agents-retention-description = Όταν καμία συνεδρία δεν έχει χρησιμοποιήσει το Workspace ενός πράκτορα για αυτό το διάστημα, το { -brand-short-name } διαγράφει το Workspace και τις καρτέλες του Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Μετά από { $count } ημέρα
       *[other] Μετά από { $count } ημέρες
    }
agents-retention-never = Ποτέ
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Να μπορεί το WebDriver να χρησιμοποιεί τα cookie των Workspace σας
agents-webdriver-cookies-description = Το { -brand-short-name } δίνει στις καρτέλες που ανοίγει το WebDriver ένα ξεχωριστό Workspace με ξεχωριστά cookie. Με αυτήν τη ρύθμιση ενεργή, τα σενάρια WebDriver αποκτούν τις συνδέσεις σας σε ιστοτόπους.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Χωρίς σύνδεση.
agents-client-connected = Συνδέθηκε.
agents-client-changed = Αυτή η εφαρμογή έχει μια καταχώριση του { -brand-short-name } που αλλάξατε εσείς. Η «Σύνδεση» αντικαθιστά την καταχώριση.
agents-client-moved = Αυτή η εφαρμογή δείχνει σε ένα { -brand-short-name } που έχει μετακινηθεί. Η «Σύνδεση» ενημερώνει την καταχώριση της εφαρμογής.
agents-client-broken = Αυτή η εφαρμογή δείχνει σε ένα { -brand-short-name } που δεν βρίσκεται σε αυτήν τη συσκευή. Η «Διόρθωση» κάνει την εφαρμογή να δείχνει σε αυτό το { -brand-short-name }.
agents-client-missing = Δεν βρέθηκε σε αυτήν τη συσκευή.
agents-client-unreadable = Το { -brand-short-name } δεν μπορεί να διαβάσει τις ρυθμίσεις αυτής της εφαρμογής, οπότε τις αφήνει όπως είναι.
agents-client-connect = Σύνδεση
agents-client-connect-label = Σύνδεση του { $app }
agents-client-disconnect = Αποσύνδεση
agents-client-disconnect-label = Αποσύνδεση του { $app }
agents-client-fix = Διόρθωση
agents-client-fix-label = Διόρθωση του { $app }
agents-client-not-changed = Το { -brand-short-name } δεν μπόρεσε να αλλάξει τις ρυθμίσεις του { $app }. Χρησιμοποιήστε τη διαδρομή ή το JSON παρακάτω για να προσθέσετε το { -brand-short-name } χειροκίνητα.
agents-client-claude-code-connected = Το Claude Code συνδέθηκε. Ξεκινήστε μια νέα συνεδρία Claude Code για να χρησιμοποιήσετε το { -brand-short-name }.
agents-client-claude-code-disconnected = Το Claude Code αποσυνδέθηκε. Ξεκινήστε μια νέα συνεδρία Claude Code για να πάψει να χρησιμοποιεί το { -brand-short-name }.
agents-client-claude-desktop-connected = Το Claude Desktop συνδέθηκε. Τερματίστε και ανοίξτε ξανά το Claude Desktop για να χρησιμοποιήσετε το { -brand-short-name }.
agents-client-claude-desktop-disconnected = Το Claude Desktop αποσυνδέθηκε. Τερματίστε και ανοίξτε ξανά το Claude Desktop για να πάψει να χρησιμοποιεί το { -brand-short-name }.
agents-client-chatgpt-connected = Η εφαρμογή ChatGPT για υπολογιστές και το Codex συνδέθηκαν. Επανεκκινήστε την εφαρμογή ChatGPT ή το Codex για να χρησιμοποιήσετε το { -brand-short-name }.
agents-client-chatgpt-disconnected = Η εφαρμογή ChatGPT για υπολογιστές και το Codex αποσυνδέθηκαν. Επανεκκινήστε την εφαρμογή ChatGPT και το Codex για να πάψουν να χρησιμοποιούν το { -brand-short-name }.
agents-client-cursor-connected = Το Cursor συνδέθηκε. Επανεκκινήστε το Cursor για να χρησιμοποιήσετε το { -brand-short-name }.
agents-client-cursor-disconnected = Το Cursor αποσυνδέθηκε. Επανεκκινήστε το Cursor για να πάψει να χρησιμοποιεί το { -brand-short-name }.
agents-client-mistral-connected = Το Mistral Vibe συνδέθηκε. Ξεκινήστε μια νέα συνεδρία Vibe για να χρησιμοποιήσετε το { -brand-short-name }.
agents-client-mistral-disconnected = Το Mistral Vibe αποσυνδέθηκε. Ξεκινήστε μια νέα συνεδρία Vibe για να πάψει να χρησιμοποιεί το { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = Το GNOME φέρνει κάθε νέο παράθυρο στο προσκήνιο, οπότε όταν μια εφαρμογή ΤΝ εκκινεί το { -brand-short-name }, το { -brand-short-name } ανοίγει πάνω από το παράθυρο όπου βρίσκεστε. Για να μένει το { -brand-short-name } πίσω από το παράθυρο όπου βρίσκεστε, εκτελέστε { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Αντιγράφηκε
agents-copy-failed = Δεν ήταν δυνατή η αντιγραφή. Το κείμενο είναι επιλεγμένο.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Κανένας συζευγμένος πράκτορας ακόμη
agents-list-empty-body = Οι πράκτορες που συζευγνύετε εμφανίζονται σε αυτήν τη λίστα.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Αυτός ο πράκτορας δεν έχει κανόνες ιστοτόπων.
        [one] Αυτός ο πράκτορας έχει { $count } κανόνα ιστοτόπου.
       *[other] Αυτός ο πράκτορας έχει { $count } κανόνες ιστοτόπων.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Στους άλλους ιστοτόπους, για το «Άνοιγμα σελίδων» ισχύει { $open ->
        [allow] «Αποδοχή»
        [deny] «Απόρριψη»
       *[ask] «Ερώτηση»
    } και για το «Πραγματοποίηση αλλαγών» { $changes ->
        [allow] «Αποδοχή»
        [deny] «Απόρριψη»
       *[ask] «Ερώτηση»
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Στους άλλους ιστοτόπους, για το «Άνοιγμα σελίδων» ισχύει { $open ->
        [allow] «Αποδοχή»
        [deny] «Απόρριψη»
       *[ask] «Ερώτηση»
    }, για το «Πραγματοποίηση αλλαγών» { $changes ->
        [allow] «Αποδοχή»
        [deny] «Απόρριψη»
       *[ask] «Ερώτηση»
    } και για τα «Εργαλεία ιστοτόπων» { $tools ->
        [off] «Ανενεργά»
        [on] «Ενεργά»
       *[ask] «Ερώτηση»
    }.
# A link to the agent's page.
agents-row-permissions = Δικαιώματα
agents-row-permissions-label = Δικαιώματα για το { $agent }
agents-row-unpair = Κατάργηση σύζευξης
agents-row-unpair-label = Κατάργηση σύζευξης του { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Πράκτορες
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Ρυθμίσεις
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Δικαιώματα
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Κατάργηση σύζευξης
agents-page-unpair-note = Η κατάργηση της σύζευξης αποσυνδέει τον πράκτορα και διαγράφει τα δικαιώματά του.
agents-page-unpair = Κατάργηση σύζευξης του { $agent }
agents-unpair-title = Κατάργηση σύζευξης του { $agent };
agents-unpair-body = Το { $agent } αποσυνδέεται τώρα και το { -brand-short-name } διαγράφει τα δικαιώματα του πράκτορα. Για να χρησιμοποιήσει ξανά το { -brand-short-name }, ο πράκτορας πρέπει να συζευχθεί ξανά.
agents-unpair-ok = Κατάργηση σύζευξης
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Διαγραφή και του Workspace αυτού του πράκτορα με τις καρτέλες του
       *[other] Διαγραφή και των { $count } Workspace αυτού του πράκτορα με τις καρτέλες τους
    }
agents-unpaired = Η σύζευξη του { $agent } καταργήθηκε. Η σύνδεση του πράκτορα έκλεισε.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace χωρίς τίτλο

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Ερώτηση
agents-setting-allow = Αποδοχή
agents-setting-deny = Απόρριψη
agents-every-site = Κάθε ιστότοπος
agents-every-site-note = Ένας ιστότοπος με δικό του κανόνα παρακάτω ακολουθεί εκείνον τον κανόνα για κάθε ρύθμιση που αλλάζει ο κανόνας.
agents-open-name = Άνοιγμα σελίδων
agents-open-every-label = Άνοιγμα σελίδων σε κάθε ιστότοπο
agents-open-every-ask = Το { -brand-short-name } σάς ρωτά την πρώτη φορά που ο πράκτορας ανοίγει έναν ιστότοπο και η απάντησή σας γίνεται ο κανόνας εκείνου του ιστοτόπου.
agents-open-every-allow = Ο πράκτορας ανοίγει και διαβάζει τις σελίδες ενός ιστοτόπου χωρίς ερώτηση, εκτός αν πρόκειται για υπηρεσία σε αυτήν τη συσκευή ή για άλλη συσκευή στο τοπικό σας δίκτυο.
agents-open-every-deny = Ο πράκτορας δεν μπορεί να ανοίξει ιστότοπο που δεν έχει δικό του κανόνα.
agents-changes-name = Πραγματοποίηση αλλαγών
agents-changes-every-label = Πραγματοποίηση αλλαγών σε κάθε ιστότοπο
agents-changes-every-ask = Το { -brand-short-name } σάς ρωτά πριν ο πράκτορας υποβάλει μια φόρμα ή κάνει άλλη αλλαγή σε έναν ιστότοπο.
agents-changes-every-allow = Ο πράκτορας υποβάλλει φόρμες και κάνει άλλες αλλαγές σε έναν ιστότοπο χωρίς ερώτηση.
agents-changes-every-deny = Ο πράκτορας δεν μπορεί να υποβάλλει φόρμες ούτε να κάνει άλλες αλλαγές σε έναν ιστότοπο.
agents-tools-heading = Εργαλεία ιστοτόπων
agents-tools-label = Εργαλεία ιστοτόπων για αυτόν τον πράκτορα
agents-tools-off = Ανενεργά
agents-tools-ask = Ερώτηση
agents-tools-on = Ενεργά
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Ανενεργά: Αυτός ο πράκτορας δεν βλέπει ποτέ τα εργαλεία κανενός ιστοτόπου. Το { -brand-short-name } διατηρεί τις ρυθμίσεις ανά ιστότοπο και τα απομνημονευμένα εργαλεία αυτού του πράκτορα.
agents-tools-ask-note = Ερώτηση: Το { -brand-short-name } σάς ρωτά πριν από κάθε κλήση εργαλείου αυτού του πράκτορα. Ο κανόνας ενός ιστοτόπου παρακάτω μπορεί να επιτρέψει ή να αποκλείσει τα εργαλεία εκείνου του ιστοτόπου.
agents-tools-on-note = Ενεργά: Οι κλήσεις εργαλείων ακολουθούν το επίπεδο πρόσβασης του ιστοτόπου. Τα απομνημονευμένα εργαλεία εκτελούνται χωρίς ερώτηση. Ο κανόνας ενός ιστοτόπου παρακάτω μπορεί να επιτρέψει ή να αποκλείσει τα εργαλεία εκείνου του ιστοτόπου.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Ενεργοποιήστε το «Να μπορούν οι ιστότοποι να προσφέρουν εργαλεία στους πράκτορες», ώστε αυτός ο πράκτορας να μπορεί να χρησιμοποιεί τα εργαλεία που προσφέρουν οι ιστότοποι.
agents-tools-hint-go = Μετάβαση στις Ρυθμίσεις › Πράκτορες
agents-notes-heading = Σημειώσεις Markup
agents-notes-remove-label = Αφαίρεση σημειώσεων που δεν πρόσθεσε ο πράκτορας
agents-notes-remove-what = Αν ο πράκτορας μπορεί να αφαιρεί σημειώσεις που προσθέσατε εσείς, άλλα άτομα ή άλλοι πράκτορες.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Ιστότοποι με δικούς τους κανόνες
agents-rules-add = Προσθήκη ιστοτόπου
agents-rules-empty-title = Κανένας κανόνας ιστοτόπου ακόμη
agents-rules-empty-body = Οι απαντήσεις σας στις ερωτήσεις του { -brand-short-name } εμφανίζονται εδώ ως κανόνες.
agents-rules-search = Εύρεση κανόνα ιστοτόπου
# The name of the choice of which rules the list shows.
agents-rules-filter = Εμφάνιση
agents-rules-filter-all = Όλοι οι κανόνες
agents-rules-filter-open-allowed = Το άνοιγμα σελίδων επιτρέπεται
agents-rules-filter-open-denied = Το άνοιγμα σελίδων απαγορεύεται
agents-rules-filter-changes-allowed = Οι αλλαγές επιτρέπονται
agents-rules-filter-changes-denied = Οι αλλαγές απαγορεύονται
agents-rules-filter-files = Με κανόνα για αρχεία, εργαλεία ανάπτυξης ή εφαρμογές
agents-rules-filter-tools = Τα εργαλεία ιστοτόπου επιτρέπονται
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Κανένας κανόνας δεν ταιριάζει με «{ $query }».
agents-rules-none-of-kind = Κανένας κανόνας αυτού του είδους.
agents-rules-clear = Απαλοιφή
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Εμφάνιση { $count } ακόμη
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Μόλις προστέθηκε
# Opens a rule's settings.
agents-rule-change = Αλλαγή κανόνα
agents-rule-label = Κανόνας για το { $site }
agents-rule-remove = Αφαίρεση κανόνα
agents-rule-remove-label = Αφαίρεση του κανόνα για το { $site }
agents-rule-removed = Ο κανόνας για το { $site } αφαιρέθηκε. Εκεί ισχύει πλέον η προεπιλογή.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Ο κανόνας για το { $site } αφαιρέθηκε. Εκεί ισχύει πλέον ο κανόνας για το { $parent }.
agents-not-saved = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει αυτήν την αλλαγή.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Επιτρέπεται στον πράκτορα: { $can }.
agents-rule-summary-cannot = Δεν επιτρέπεται στον πράκτορα: { $cannot }.
agents-rule-summary-both = Επιτρέπεται στον πράκτορα: { $can }. Δεν επιτρέπεται: { $cannot }.
agents-rule-can-open = άνοιγμα των σελίδων του ιστοτόπου
agents-rule-cannot-open = άνοιγμα των σελίδων του ιστοτόπου
agents-rule-can-changes = πραγματοποίηση αλλαγών
agents-rule-cannot-changes = πραγματοποίηση αλλαγών
agents-rule-can-download = λήψη αρχείων
agents-rule-cannot-download = λήψη αρχείων
agents-rule-can-upload =
    { $count ->
        [one] μεταφόρτωση από { $count } φάκελο
       *[other] μεταφόρτωση από { $count } φακέλους
    }
agents-rule-cannot-upload = μεταφόρτωση αρχείων
agents-rule-can-devtools = χρήση εργαλείων ανάπτυξης
agents-rule-cannot-devtools = χρήση εργαλείων ανάπτυξης
agents-rule-can-markup = χρήση σημειώσεων Markup
agents-rule-cannot-markup = χρήση σημειώσεων Markup
agents-rule-can-apps =
    { $count ->
        [one] άνοιγμα { $count } άλλης εφαρμογής
       *[other] άνοιγμα { $count } άλλων εφαρμογών
    }
agents-rule-cannot-apps =
    { $count ->
        [one] άνοιγμα { $count } άλλης εφαρμογής
       *[other] άνοιγμα { $count } άλλων εφαρμογών
    }
agents-rule-cannot-any-app = άνοιγμα άλλων εφαρμογών
agents-rule-can-tools = χρήση των εργαλείων του ιστοτόπου
agents-rule-cannot-tools = χρήση των εργαλείων του ιστοτόπου
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = Το { -brand-short-name } έχει απομνημονεύσει { $count } από τα εργαλεία του ιστοτόπου.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Όπως σε κάθε ιστότοπο ({ $answer ->
        [allow] Αποδοχή
        [deny] Απόρριψη
       *[ask] Ερώτηση
    })
agents-rule-open-what = Αν ο πράκτορας μπορεί να ανοίγει και να διαβάζει τις σελίδες του ιστοτόπου.
agents-rule-open-label = Άνοιγμα σελίδων στο { $site }
agents-rule-changes-what = Αν ο πράκτορας μπορεί να υποβάλλει φόρμες και να κάνει άλλες αλλαγές στον ιστότοπο.
agents-rule-changes-label = Πραγματοποίηση αλλαγών στο { $site }
agents-rule-downloads-name = Λήψεις
agents-rule-downloads-what = Αν ο πράκτορας μπορεί να αποθηκεύει αρχεία από τον ιστότοπο σε αυτήν τη συσκευή.
agents-rule-downloads-label = Λήψεις στο { $site }
agents-rule-uploads-name = Μεταφορτώσεις
agents-rule-uploads-what = Αν ο πράκτορας μπορεί να στέλνει αρχεία από αυτήν τη συσκευή στον ιστότοπο.
agents-rule-uploads-label = Μεταφορτώσεις στο { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Αποδοχή από { $count } φάκελο
       *[other] Αποδοχή από { $count } φακέλους
    }
agents-rule-devtools-name = Εργαλεία ανάπτυξης
agents-rule-devtools-what = Αν ο πράκτορας μπορεί να διαβάζει τα μηνύματα κονσόλας και την κίνηση δικτύου των σελίδων του ιστοτόπου και να εκτελεί σενάρια σε αυτές τις σελίδες.
agents-rule-devtools-label = Εργαλεία ανάπτυξης στο { $site }
agents-rule-markup-name = Σημειώσεις Markup
agents-rule-markup-what = Αν ο πράκτορας μπορεί να διαβάζει τις σημειώσεις στις σελίδες του ιστοτόπου, να προσθέτει σημειώσεις και απαντήσεις, να σημαίνει εκκρεμότητες ως ολοκληρωμένες και να αφαιρεί τις δικές του σημειώσεις.
agents-rule-markup-label = Σημειώσεις Markup στο { $site }
agents-rule-apps-name = Εφαρμογές
agents-rule-apps-what = Αν ο πράκτορας μπορεί να ανοίγει συνδέσμους του ιστοτόπου σε άλλη εφαρμογή, όπως το Zoom.
agents-rule-apps-label = Εφαρμογές στο { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } εφαρμογή
       *[other] { $count } εφαρμογές
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Σύνδεσμοι { $scheme } από το { $site }
agents-rule-tools-name = Εργαλεία ιστοτόπου
agents-rule-tools-what = Αν ο πράκτορας μπορεί να χρησιμοποιεί τα εργαλεία που προσφέρει ο ιστότοπος στους πράκτορες.
agents-rule-tools-label = Εργαλεία ιστοτόπου στο { $site }
agents-rule-tools-allowed = Επιτρέπονται
agents-rule-tools-blocked = Απαγορεύονται
agents-rule-tools-cannot-open = Ο πράκτορας δεν μπορεί να ανοίξει το { $site }, οπότε το { $site } δεν μπορεί να προσφέρει εργαλεία στον πράκτορα.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Τα εργαλεία στο { $site } αποκλείστηκαν. Διαγράφηκε { $count } απομνημονευμένο εργαλείο.
       *[other] Τα εργαλεία στο { $site } αποκλείστηκαν. Διαγράφηκαν { $count } απομνημονευμένα εργαλεία.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Διαγράφηκε { $count } απομνημονευμένο εργαλείο στο { $site }.
       *[other] Διαγράφηκαν { $count } απομνημονευμένα εργαλεία στο { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Απομνημονευμένα εργαλεία
agents-remembered-label = Απομνημονευμένα εργαλεία στο { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Κανένα ακόμη. Το { -brand-short-name } απομνημονεύει ένα εργαλείο όταν επιλέγετε «Πάντα αποδοχή» στην ερώτησή του. Η ερώτηση εμφανίζεται όσο η ρύθμιση «Εργαλεία ιστοτόπων» αυτού του πράκτορα είναι «Ενεργά».
agents-remembered-only-on = Το { -brand-short-name } χρησιμοποιεί τα απομνημονευμένα εργαλεία μόνο όσο η ρύθμιση «Εργαλεία ιστοτόπων» αυτού του πράκτορα είναι «Ενεργά».
agents-remembered-remove-label = Αφαίρεση του { $tool } από το { $site }
agents-remembered-forgot = Το { $tool } στο { $site } διαγράφηκε από τα απομνημονευμένα. Το { -brand-short-name } θα ρωτήσει την επόμενη φορά.
agents-upload-folders-title = Φάκελοι μεταφόρτωσης
agents-upload-folders-label = Φάκελοι μεταφόρτωσης στο { $site }
agents-upload-folder-remove-label = Αφαίρεση του { $path } από το { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = και οι φάκελοι μέσα σε αυτόν
agents-upload-folder-only = μόνο αυτός ο φάκελος
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Μόνο αυτός ο φάκελος
agents-upload-folder-narrow-label = Αποδοχή μόνο των αρχείων που βρίσκονται απευθείας στο { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Ιστότοπος ή διεύθυνση
agents-add-name = Προσθήκη κανόνα ιστοτόπου
agents-add-error = Εισαγάγετε έναν ιστότοπο όπως ebay.co.uk ή επικολλήστε μια διεύθυνση.
agents-add-open-label = Άνοιγμα σελίδων στον νέο ιστότοπο
agents-add-open-allow = Άνοιγμα σελίδων: Αποδοχή
agents-add-open-deny = Άνοιγμα σελίδων: Απόρριψη
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Ισχύει για
agents-add-scope-site = Ολόκληρος ο ιστότοπος
agents-add-empty = Πληκτρολογήστε έναν ιστότοπο ή επικολλήστε μια διεύθυνση από την καρτέλα του πράκτορα.
agents-add-exists = Το { $name } έχει ήδη κανόνα.
agents-add-show-rule = Εμφάνιση του κανόνα
agents-add-covers-host = Ο κανόνας καλύπτει το { $name } και κάθε διεύθυνση κάτω από αυτό.
agents-add-covers-suffix = Ο κανόνας καλύπτει μόνο το { $site }. Κάθε ιστότοπος κάτω από το { $site }, όπως το example.{ $site }, έχει τους δικούς του κανόνες.
agents-add-covers-site = Ο κανόνας καλύπτει το { $site } και κάθε διεύθυνση κάτω από αυτό.
agents-add-covers-site-example = Ο κανόνας καλύπτει το { $site } και κάθε διεύθυνση κάτω από αυτό, όπως το www.{ $site }.
agents-add-covers-site-unless = Ο κανόνας καλύπτει το { $site } και κάθε διεύθυνση κάτω από αυτό, εκτός αν μια διεύθυνση έχει δικό της κανόνα.
agents-add-covers-site-example-unless = Ο κανόνας καλύπτει το { $site } και κάθε διεύθυνση κάτω από αυτό, όπως το www.{ $site }, εκτός αν μια διεύθυνση έχει δικό της κανόνα.
# Stands before one of the four sentences above.
agents-add-part-of = Το { $host } ανήκει στο { $site }.
agents-added = Το { $name } προστέθηκε.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Ενεργή. Συνδέθηκε στο { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Ενεργή. Συνδέθηκε στο { $tailnet } ως { $login }.
agents-tailnet-connecting = Σύνδεση στο tailnet σας…
agents-tailnet-failed = Το βοηθητικό πρόγραμμα Tailscale του { -brand-short-name } δεν μπόρεσε να συνδεθεί στο tailnet σας.
agents-tailnet-sign-in = Σύνδεση στο Tailscale
agents-tailnet-sign-in-key = Σύνδεση με αρχείο κλειδιού ταυτοποίησης…
agents-tailnet-sign-in-failed = Το { -brand-short-name } δεν μπόρεσε να λάβει σύνδεσμο σύνδεσης από το Tailscale. Δοκιμάστε ξανά.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Επιλέξτε ένα αρχείο κλειδιού ταυτοποίησης του Tailscale
agents-tailnet-key-failed = Το { -brand-short-name } δεν μπόρεσε να συνδεθεί με το κλειδί ταυτοποίησης. Δοκιμάστε ξανά.
agents-tailnet-turn-on-failed = Δεν ήταν δυνατή η ενεργοποίηση της πρόσβασης πρακτόρων μέσω Tailscale. Ελέγξτε ότι αυτή η συσκευή επιτρέπει στο βοηθητικό πρόγραμμα Tailscale του { -brand-short-name } να ξεκινά όταν συνδέεστε και δοκιμάστε ξανά.
agents-tailnet-turn-off-failed = Το { -brand-short-name } δεν μπόρεσε να απενεργοποιήσει πλήρως την πρόσβαση πρακτόρων μέσω Tailscale. Δοκιμάστε ξανά.
agents-tailnet-off-title = Απενεργοποίηση της πρόσβασης πρακτόρων μέσω Tailscale;
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = Το { -brand-short-name } αποχωρεί από το tailnet σας και διαγράφει τη σύνδεση και κάθε ρύθμιση στις «Λεπτομέρειες Tailscale»: ποιος μπορεί να συνδεθεί, τι μπορούν να κάνουν οι πράκτορες στους ιστοτόπους, τους ιστοτόπους στα «Σύνθετα» και τις εφαρμογές που έχουν συνδεθεί.
agents-tailnet-off-ok = Απενεργοποίηση και διαγραφή
agents-tailnet-helper-note = Το βοηθητικό πρόγραμμα Tailscale του { -brand-short-name } διατηρεί ενεργή την πρόσβαση πρακτόρων μέσω Tailscale αφού τερματίσετε το { -brand-short-name } και ξεκινά ξανά όταν συνδέεστε σε αυτήν τη συσκευή.
agents-tailnet-save-failed = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει την αλλαγή. Δοκιμάστε ξανά.
agents-tailnet-list-not-sent = Το { -brand-short-name } αποθήκευσε την αλλαγή, αλλά το βοηθητικό πρόγραμμα Tailscale του { -brand-short-name } δεν έλαβε τη νέα λίστα με όσους μπορούν να συνδεθούν. Δοκιμάστε ξανά.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Οι πράκτορες του tailnet σας μπορούν να βρουν το { -brand-short-name } σε αυτήν τη διεύθυνση:
agents-tailnet-address-label = Διεύθυνση tailnet του { -brand-short-name }
agents-tailnet-address-copy-label = Αντιγραφή της διεύθυνσης tailnet του { -brand-short-name }
agents-tailnet-copy = Αντιγραφή
agents-tailnet-apps-setup = Οδηγίες ρύθμισης για εφαρμογές ΤΝ
agents-tailnet-app-claude-code-note = Εκτελέστε αυτήν την εντολή σε ένα τερματικό.
agents-tailnet-app-cursor-note = Προσθέστε το στο αρχείο mcp.json του Cursor.
agents-tailnet-app-codex-note = Προσθέστε το στο αρχείο config.toml του Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Άλλες εφαρμογές
agents-tailnet-app-other-note = Σε μια εφαρμογή που εκτελεί μόνο τοπικούς διακομιστές MCP, προσθέστε έναν διακομιστή που εκτελεί αυτήν την εντολή.
agents-tailnet-config-label = Ρύθμιση παραμέτρων για: { $app }
agents-tailnet-config-copy-label = Αντιγραφή ρύθμισης παραμέτρων για: { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Ποιος μπορεί να συνδεθεί
agents-tailnet-who-people = Συσκευές αυτών των ατόμων
agents-tailnet-who-devices = Επιπλέον αυτές οι συσκευές
agents-tailnet-who-select-all = Επιλογή όλων
agents-tailnet-who-select-none = Κανένα
agents-tailnet-who-you = Εσείς
agents-tailnet-who-you-login = Εσείς ({ $login })
agents-tailnet-who-tag = Συσκευές με ετικέτα { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Συσκευές με ετικέτα { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Κανένα
agents-tailnet-picked-none-added = Δεν προστέθηκε καμία
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } άτομο
       *[other] { $count } άτομα
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } ετικέτα
       *[other] { $count } ετικέτες
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } συσκευή
       *[other] { $count } συσκευές
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } και { $second }
agents-tailnet-picked-three = { $first }, { $second } και { $third }
agents-tailnet-tag-warning = Κάθε συσκευή με αυτήν την ετικέτα μπορεί να συνδεθεί, ακόμη και συσκευές που θα προστεθούν αργότερα.
agents-tailnet-user-warning = Οι συσκευές αυτού του ατόμου αποκτούν την ίδια πρόσβαση με τις δικές σας συσκευές.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Τι μπορούν να κάνουν οι πράκτορες στους ιστοτόπους
agents-tailnet-access-full = Ανάγνωση και ενέργειες
agents-tailnet-access-full-description = Οι πράκτορες μπορούν να ανοίγουν κάθε ιστότοπο που δεν έχετε αποκλείσει, να κάνουν κλικ, να πληκτρολογούν και να στέλνουν φόρμες.
agents-tailnet-access-read-only = Μόνο ανάγνωση
agents-tailnet-access-read-only-description = Οι πράκτορες μπορούν να ανοίγουν κάθε ιστότοπο που δεν έχετε αποκλείσει και να διαβάζουν τις σελίδες του, αλλά ποτέ να κάνουν κλικ, να πληκτρολογούν ή να στέλνουν φόρμες.
agents-tailnet-downloads-switch = Οι πράκτορες μπορούν να κατεβάζουν αρχεία
agents-tailnet-uploads-switch = Οι πράκτορες μπορούν να μεταφορτώνουν αρχεία από έναν επιλεγμένο φάκελο
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Επιλέξτε τον φάκελο από τον οποίο οι πράκτορες μπορούν να μεταφορτώνουν αρχεία
agents-tailnet-uploads-folder = Οι πράκτορες μπορούν να μεταφορτώνουν αρχεία από το { $folder }.
agents-tailnet-devtools-switch = Οι πράκτορες μπορούν να χρησιμοποιούν εργαλεία ανάπτυξης
agents-tailnet-isolated-switch = Οι πράκτορες εργάζονται σε απομονωμένο Workspace
agents-tailnet-isolated-note = Ένα απομονωμένο Workspace έχει τις δικές του συνδέσεις σε ιστοτόπους και τα δικά του cookie, οπότε οι πράκτορες δεν μπορούν να χρησιμοποιήσουν τα δικά σας.
agents-tailnet-combination-warning = Οι πράκτορες ενεργούν στους ιστοτόπους με τις δικές σας συνδέσεις, οπότε οποιαδήποτε σελίδα διαβάζει ένας πράκτορας θα μπορούσε να τον ξεγελάσει ώστε να κάνει πράγματα στους λογαριασμούς σας ενώ δεν παρακολουθεί κανείς.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Ιστότοποι που μπορούν να χρησιμοποιούν οι πράκτορες
agents-tailnet-sites-use-empty = Οι πράκτορες ακολουθούν τις παραπάνω ρυθμίσεις σε κάθε ιστότοπο. Προσθέστε έναν ιστότοπο για να του δώσετε δικές του ρυθμίσεις.
agents-tailnet-sites-local-note = Για να μπορούν οι πράκτορες να φτάσουν σε μια συσκευή του τοπικού σας δικτύου, προσθέστε τη διεύθυνση της συσκευής, όπως 192.168.1.7.
agents-tailnet-sites-blocked-heading = Ιστότοποι που δεν μπορούν να ανοίξουν οι πράκτορες
agents-tailnet-sites-blocked-empty = Κανένας ιστότοπος δεν έχει αποκλειστεί.
agents-tailnet-sites-add = Προσθήκη ιστοτόπου…
agents-tailnet-sites-edit = Επεξεργασία…
agents-tailnet-sites-edit-label = Επεξεργασία του { $site }
agents-tailnet-sites-remove = Αφαίρεση
agents-tailnet-sites-remove-label = Αφαίρεση του { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Επιτρέπεται στους πράκτορες: { $allowed }.
agents-tailnet-site-summary-none = { $level }. Χωρίς λήψεις, μεταφορτώσεις ή εργαλεία ανάπτυξης.
agents-tailnet-site-can-download = λήψη αρχείων
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = μεταφόρτωση αρχείων από το { $folder }
agents-tailnet-site-can-devtools = χρήση εργαλείων ανάπτυξης στον ιστότοπο
agents-tailnet-dialog-use-title = Ιστότοποι που μπορούν να χρησιμοποιούν οι πράκτορες
agents-tailnet-dialog-blocked-title = Ιστότοποι που δεν μπορούν να ανοίξουν οι πράκτορες
agents-tailnet-dialog-site = Ιστότοπος
agents-tailnet-dialog-site-error = Εισαγάγετε έναν ιστότοπο, όπως example.com, ή μια διεύθυνση, όπως 192.168.1.7.
agents-tailnet-dialog-access = Πρόσβαση
agents-tailnet-dialog-downloads = Λήψεις
agents-tailnet-dialog-uploads = Μεταφορτώσεις
agents-tailnet-dialog-devtools = Εργαλεία ανάπτυξης
agents-tailnet-dialog-allow = Αποδοχή
agents-tailnet-dialog-deny = Απόρριψη
agents-tailnet-dialog-add = Προσθήκη
agents-tailnet-dialog-save = Αποθήκευση
agents-tailnet-dialog-cancel = Ακύρωση

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Εφαρμογές που έχουν συνδεθεί
agents-tailnet-entries-empty = Καμία εφαρμογή δεν έχει συνδεθεί ακόμη.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } στη συσκευή «{ $device }»
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Διακοπή
agents-tailnet-entry-stop-label = Διακοπή: { $name }
agents-tailnet-entry-resume = Συνέχεια
agents-tailnet-entry-resume-label = Συνέχεια: { $name }
agents-tailnet-entry-delete = Διαγραφή Workspace
agents-tailnet-entry-delete-label = Διαγραφή των Workspace για: { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Διαγραφή του Workspace για: { $name };
       *[other] Διαγραφή των { $count } Workspace για: { $name };
    }
agents-tailnet-delete-body =
    { $count ->
        [one] Το { -brand-short-name } διαγράφει και κάθε καρτέλα του Workspace.
       *[other] Το { -brand-short-name } διαγράφει και κάθε καρτέλα των Workspace.
    }
agents-tailnet-delete-ok = Διαγραφή

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Σύνδεση εφαρμογής ΤΝ
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Οδηγίες ρύθμισης για εφαρμογές ΤΝ
# Connect is the button beside each app in the list.
agents-clients-note = Η «Σύνδεση» προσθέτει το { -brand-short-name } στις ρυθμίσεις μιας εφαρμογής, ώστε η εφαρμογή να μπορεί να χρησιμοποιεί το { -brand-short-name } όσο η πρόσβαση πρακτόρων είναι ενεργή.
agents-clients-other-heading = Άλλες εφαρμογές
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Σε άλλη εφαρμογή που εκτελεί τοπικούς διακομιστές MCP, προσθέστε έναν διακομιστή με όνομα sval που εκτελεί αυτό το αρχείο ή επικολλήστε αυτό το JSON στη ρύθμιση παραμέτρων της εφαρμογής.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Διαδρομή του sval-mcp
agents-clients-copy-path = Αντιγραφή
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Ρύθμιση παραμέτρων MCP για το { -brand-short-name }
agents-clients-copy-json = Αντιγραφή JSON
agents-paired-heading = Συζευγμένοι πράκτορες
agents-paired-off = Η πρόσβαση πρακτόρων είναι ανενεργή. Ενεργοποιήστε την πρόσβαση πρακτόρων για να δείτε και να αλλάξετε τους συζευγμένους πράκτορές σας. Το { -brand-short-name } διατηρεί τις συζεύξεις και τα δικαιώματα των πρακτόρων.
agents-paired-loading = Φόρτωση πρακτόρων…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Λεπτομέρειες Tailscale
