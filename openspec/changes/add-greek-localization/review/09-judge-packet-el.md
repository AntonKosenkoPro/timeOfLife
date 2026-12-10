# Judge packet — Greek full pass (family C input, 316 keys + S01/S02 stringsdict)

Product: Lifio, a personal time-tracking iOS app. Target locale: Modern Greek / Greece (el).
Review criteria (spec: monotonic accents, tonos/dialytika, U+037E erotimatiko, U+0387 ano teleia; consistent verbs; CLDR one/other; placeholders identity/type preserved, positional reordering allowed; qualifier keywords, units, brand tokens stay English; tight fit):
For EACH row: compare SOURCE (English) vs CANDIDATE (Greek), using BACK-TRANSLATION as a cross-check, and return verdict PASS / REVISE / BLOCK plus a one-line rationale.
Output: one line per ID - `ID | verdict | rationale`. No other text.

| ID | L10n key | Tight | Area context | Element | Source (EN) | Candidate (EL) | Back-translation (EN) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| G001 | account.cleanupRetryConfirm |  | Account | button or action label | Clean up now | Εκκαθάριση τώρα | Cleanup now |
| G002 | account.cleanupRetryMessage |  | Account | explanatory body text | Your account was deleted, but some local data could not be removed. Retry cleanup now. | Ο λογαριασμός σας διαγράφηκε, αλλά ορισμένα τοπικά δεδομένα δεν μπόρεσαν να καταργηθούν. Δοκιμάστε ξανά την εκκαθάριση τώρα. | Your account was deleted, but some local data could not be removed. Try the cleanup again now. |
| G003 | account.cleanupRetryTitle |  | Account | heading text | Finish account cleanup | Ολοκλήρωση εκκαθάρισης λογαριασμού | Completing account cleanup |
| G004 | account.deleteConfirm | TIGHT | Account | button or action label | Delete account and local data | Διαγραφή λογαριασμού και τοπικών δεδομένων | Delete account and local data |
| G005 | account.deleteError |  | Account | explanatory/error text | Could not delete your account. Please try again. | Δεν ήταν δυνατή η διαγραφή του λογαριασμού σας. Δοκιμάστε ξανά. | Your account could not be deleted. Try again. |
| G006 | account.deleteFailedTitle |  | Account | heading text | Couldn't delete account | Αδυναμία διαγραφής λογαριασμού | Unable to delete account |
| G007 | account.deleteLocalData |  | Account | interface text | Delete local data | Διαγραφή τοπικών δεδομένων | Delete local data |
| G008 | account.deleteMessage |  | Account | explanatory/error text | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Αυτό διαγράφει οριστικά τον λογαριασμό Lifio και όλες τις συγχρονισμένες εγγραφές, κατηγορίες και σημειώσεις, και καταργεί τα δεδομένα αυτού του λογαριασμού από αυτήν τη συσκευή. Οι άλλες συσκευές σας θα αποσυνδεθούν. | This permanently deletes the Lifio account and all synchronized entries, categories and notes, and removes this account's data from this device. Your other devices will be signed out. |
| G009 | account.deleteOffline |  | Account | interface text | You are offline. Connect and try again. | Είστε εκτός σύνδεσης. Συνδεθείτε και δοκιμάστε ξανά. | You are offline. Sign in and try again. |
| G010 | account.deleteOfflineTitle |  | Account | heading text | You're offline | Είστε εκτός σύνδεσης | You are offline |
| G011 | account.deleteTitle |  | Account | heading text | Delete account and local data? | Διαγραφή λογαριασμού και τοπικών δεδομένων; | Delete account and local data? |
| G012 | account.deletingProgress |  | Account | interface text | Deleting account… | Διαγραφή λογαριασμού… | Delete account… |
| G013 | account.identityFooter |  | Account | explanatory/error text | Signing out keeps this device's data. Signing back in restores it. | Η αποσύνδεση διατηρεί τα δεδομένα αυτής της συσκευής. Η επανασύνδεση τα επαναφέρει. | Signing out keeps this device's data. Signing back in restores it. |
| G014 | account.identitySection |  | Account | interface text | Account | Λογαριασμός | Account |
| G015 | account.pendingAppleUnlink |  | Account | interface text | Account deleted. Apple authorization unlinking is still in progress and completes automatically. | Ο λογαριασμός διαγράφηκε. Η αποσύνδεση της εξουσιοδότησης Apple βρίσκεται σε εξέλιξη και θα ολοκληρωθεί αυτόματα. | The account was deleted. Revoking Apple authorization is in progress and will complete automatically. |
| G016 | account.permanentFooter |  | Account | explanatory/error text | Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | Διαγράφει οριστικά τον λογαριασμό Lifio και τα συγχρονισμένα δεδομένα σας, καθώς και τα δεδομένα αυτού του λογαριασμού σε αυτήν τη συσκευή. Οι άλλες συσκευές σας θα αποσυνδεθούν. | Permanently deletes the Lifio account and your synchronized data, as well as this account's data on this device. Your other devices will be signed out. |
| G017 | account.permanentSection |  | Account | interface text | Permanent Deletion | Οριστική διαγραφή | Permanent deletion |
| G018 | account.signOutConfirmMessage |  | Account | explanatory body text | You will be signed out on this device. Your data stays on this device and on the relay. | Θα αποσυνδεθείτε σε αυτήν τη συσκευή. Τα δεδομένα σας παραμένουν σε αυτήν τη συσκευή και στο ρελέ. | You will be signed out on this device. Your data remains on this device and on the relay. |
| G019 | account.signOutConfirmTitle |  | Account | heading text | Sign out? | Αποσύνδεση; | Sign out? |
| G020 | account.stillExists |  | Account | interface text | Your account still exists. No data was deleted. | Ο λογαριασμός σας εξακολουθεί να υπάρχει. Δεν διαγράφηκαν δεδομένα. | Your account still exists. No data was deleted. |
| G021 | account.stillExistsTitle |  | Account | heading text | Account still exists | Ο λογαριασμός εξακολουθεί να υπάρχει | The account still exists |
| G022 | account.thisDeviceFooter |  | Account | explanatory/error text | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | Καταργεί μόνο τα δεδομένα αυτού του λογαριασμού από αυτήν τη συσκευή και σας αποσυνδέει. Τα συγχρονισμένα δεδομένα παραμένουν στο ρελέ. | Removes only this account's data from this device and signs you out. The synchronized data remains on the relay. |
| G023 | account.thisDeviceSection |  | Account | interface text | This Device | Αυτή η συσκευή | This device |
| G024 | account.title |  | Account | heading text | Account | Λογαριασμός | Account |
| G025 | activity.savedWithDuration |  | Live Activity | button or action label | Saved %@ | Αποθηκεύτηκε %@ | Saved %@ |
| G026 | app.name |  | App | interface text | Lifio | Lifio | Lifio |
| G027 | appleSignIn.error |  | Apple sign-in | button or action label | Sign in with Apple failed. Please try again. | Η σύνδεση με Apple απέτυχε. Δοκιμάστε ξανά. | Sign in with Apple failed. Try again. |
| G028 | appleSignIn.title |  | Apple sign-in | heading text | Sign in with Apple | Σύνδεση με Apple | Sign in with Apple |
| G029 | authGate.title |  | Auth gate | heading text | Log in to start tracking | Συνδεθείτε για να ξεκινήσετε την παρακολούθηση | Sign in to start tracking |
| G030 | catalogIcon.airplane |  | Icon a11y | accessibility label | Airplane | Αεροπλάνο | Airplane |
| G031 | catalogIcon.bed.double |  | Icon a11y | accessibility label | Bed | Κρεβάτι | Bed |
| G032 | catalogIcon.bicycle |  | Icon a11y | accessibility label | Bicycle | Ποδήλατο | Bicycle |
| G033 | catalogIcon.bird |  | Icon a11y | accessibility label | Bird | Πουλί | Bird |
| G034 | catalogIcon.book |  | Icon a11y | accessibility label | Book | Βιβλίο | Book |
| G035 | catalogIcon.books |  | Icon a11y | accessibility label | Books | Βιβλία | Books |
| G036 | catalogIcon.brain.head.profile |  | Icon a11y | accessibility label | Brain | Εγκέφαλος | Brain |
| G037 | catalogIcon.briefcase |  | Icon a11y | accessibility label | Briefcase | Χαρτοφύλακας | Briefcase |
| G038 | catalogIcon.camera |  | Icon a11y | accessibility label | Camera | Κάμερα | Camera |
| G039 | catalogIcon.car.fill |  | Icon a11y | accessibility label | Car | Αυτοκίνητο | Car |
| G040 | catalogIcon.carrot |  | Icon a11y | accessibility label | Carrot | Καρότο | Carrot |
| G041 | catalogIcon.cart |  | Icon a11y | accessibility label | Shopping cart | Καλάθι αγορών | Shopping cart |
| G042 | catalogIcon.cat |  | Icon a11y | accessibility label | Cat | Γάτα | Cat |
| G043 | catalogIcon.clock |  | Icon a11y | accessibility label | Clock | Ρολόι | Clock |
| G044 | catalogIcon.cup.and.saucer |  | Icon a11y | accessibility label | Cup and saucer | Φλιτζάνι και πιατάκι | Cup and saucer |
| G045 | catalogIcon.desktopcomputer |  | Icon a11y | accessibility label | Desktop computer | Επιτραπέζιος υπολογιστής | Desktop computer |
| G046 | catalogIcon.dishwasher |  | Icon a11y | accessibility label | Dishwasher | Πλυντήριο πιάτων | Dishwasher |
| G047 | catalogIcon.dog |  | Icon a11y | accessibility label | Dog | Σκύλος | Dog |
| G048 | catalogIcon.dryer |  | Icon a11y | accessibility label | Dryer | Στεγνωτήριο | Dryer |
| G049 | catalogIcon.dumbbell |  | Icon a11y | accessibility label | Dumbbell | Αλτήρας | Dumbbell |
| G050 | catalogIcon.figure.and.child.holdinghands |  | Icon a11y | accessibility label | Family | Οικογένεια | Family |
| G051 | catalogIcon.figure.basketball |  | Icon a11y | accessibility label | Basketball | Καλαθοσφαίριση | Basketball |
| G052 | catalogIcon.figure.core.training |  | Icon a11y | accessibility label | Core training | Προπόνηση κορμού | Core training |
| G053 | catalogIcon.figure.cycling |  | Icon a11y | accessibility label | Cycling | Ποδηλασία | Cycling |
| G054 | catalogIcon.figure.gymnastics |  | Icon a11y | accessibility label | Gymnastics | Γυμναστική | Exercise |
| G055 | catalogIcon.figure.mindandbody |  | Icon a11y | accessibility label | Mind and body | Νους και σώμα | Mind and body |
| G056 | catalogIcon.figure.run |  | Icon a11y | accessibility label | Running | Τρέξιμο | Running |
| G057 | catalogIcon.figure.soccer |  | Icon a11y | accessibility label | Soccer | Ποδόσφαιρο | Soccer |
| G058 | catalogIcon.figure.strengthtraining |  | Icon a11y | accessibility label | Strength training | Προπόνηση δύναμης | Strength training |
| G059 | catalogIcon.figure.swimming |  | Icon a11y | accessibility label | Swimming | Κολύμβηση | Swimming |
| G060 | catalogIcon.figure.tennis |  | Icon a11y | accessibility label | Tennis | Τένις | Tennis |
| G061 | catalogIcon.figure.walk |  | Icon a11y | accessibility label | Walking | Περπάτημα | Walking |
| G062 | catalogIcon.figure.yoga |  | Icon a11y | accessibility label | Yoga | Γιόγκα | Yoga |
| G063 | catalogIcon.film |  | Icon a11y | accessibility label | Film | Ταινία | Movie |
| G064 | catalogIcon.fish |  | Icon a11y | accessibility label | Fish | Ψάρι | Fish |
| G065 | catalogIcon.fork.knife |  | Icon a11y | accessibility label | Fork and knife | Πιρούνι και μαχαίρι | Fork and knife |
| G066 | catalogIcon.gamecontroller |  | Icon a11y | accessibility label | Game controller | Χειριστήριο παιχνιδιού | Game controller |
| G067 | catalogIcon.graduationcap |  | Icon a11y | accessibility label | Graduation cap | Καπέλο αποφοίτησης | Graduation cap |
| G068 | catalogIcon.guitar |  | Icon a11y | accessibility label | Guitar | Κιθάρα | Guitar |
| G069 | catalogIcon.hammer |  | Icon a11y | accessibility label | Hammer | Σφυρί | Hammer |
| G070 | catalogIcon.heart |  | Icon a11y | accessibility label | Heart | Καρδιά | Heart |
| G071 | catalogIcon.house |  | Icon a11y | accessibility label | House | Σπίτι | House |
| G072 | catalogIcon.keyboard |  | Icon a11y | accessibility label | Keyboard | Πληκτρολόγιο | Keyboard |
| G073 | catalogIcon.lamp.table |  | Icon a11y | accessibility label | Table lamp | Επιτραπέζιο φωτιστικό | Desk lamp |
| G074 | catalogIcon.laptopcomputer |  | Icon a11y | accessibility label | Laptop | Φορητός υπολογιστής | Laptop |
| G075 | catalogIcon.leaf |  | Icon a11y | accessibility label | Leaf | Φύλλο | Leaf |
| G076 | catalogIcon.moon.stars |  | Icon a11y | accessibility label | Moon and stars | Φεγγάρι και αστέρια | Moon and stars |
| G077 | catalogIcon.moon.zzz |  | Icon a11y | accessibility label | Sleeping moon | Φεγγάρι ύπνου | Sleep moon |
| G078 | catalogIcon.music.note |  | Icon a11y | accessibility label | Music note | Νότα | Note |
| G079 | catalogIcon.musicalnotes |  | Icon a11y | accessibility label | Music notes | Νότες | Notes |
| G080 | catalogIcon.paintbrush |  | Icon a11y | accessibility label | Paintbrush | Πινέλο | Paintbrush |
| G081 | catalogIcon.pawprint |  | Icon a11y | accessibility label | Paw print | Πατημασιά | Paw print |
| G082 | catalogIcon.pencil.and.ruler |  | Icon a11y | accessibility label | Pencil and ruler | Μολύβι και χάρακας | Pencil and ruler |
| G083 | catalogIcon.person.2 |  | Icon a11y | accessibility label | People | Άνθρωποι | People |
| G084 | catalogIcon.phone |  | Icon a11y | accessibility label | Phone | Τηλέφωνο | Phone |
| G085 | catalogIcon.pill |  | Icon a11y | accessibility label | Pill | Χάπι | Pill |
| G086 | catalogIcon.refrigerator |  | Icon a11y | accessibility label | Refrigerator | Ψυγείο | Refrigerator |
| G087 | catalogIcon.shower |  | Icon a11y | accessibility label | Shower | Ντους | Shower |
| G088 | catalogIcon.sofa |  | Icon a11y | accessibility label | Sofa | Καναπές | Sofa |
| G089 | catalogIcon.sparkles |  | Icon a11y | accessibility label | Sparkles | Λαμπυρίσματα | Sparkles |
| G090 | catalogIcon.stethoscope |  | Icon a11y | accessibility label | Stethoscope | Στηθοσκόπιο | Stethoscope |
| G091 | catalogIcon.stroller |  | Icon a11y | accessibility label | Stroller | Καρότσι | Stroller |
| G092 | catalogIcon.tag |  | Icon a11y | accessibility label | Tag | Ετικέτα | Tag |
| G093 | catalogIcon.teddybear |  | Icon a11y | accessibility label | Teddy bear | Αρκουδάκι | Teddy bear |
| G094 | catalogIcon.tv |  | Icon a11y | accessibility label | Television | Τηλεόραση | Television |
| G095 | catalogIcon.washer |  | Icon a11y | accessibility label | Washer | Πλυντήριο | Washing machine |
| G096 | category.nameRequired |  | Category | interface text | Enter a category name. | Εισαγάγετε όνομα κατηγορίας. | Enter a category name. |
| G097 | category.nameTooLong |  | Category | interface text | Name must be at most 60 characters. | Το όνομα πρέπει να έχει το πολύ 60 χαρακτήρες. | The name must have at most 60 characters. |
| G098 | category.seed.education |  | Starter categories | interface text | Education | Εκπαίδευση | Education |
| G099 | category.seed.entertainment |  | Starter categories | interface text | Entertainment | Ψυχαγωγία | Entertainment |
| G100 | category.seed.food |  | Starter categories | interface text | Food | Φαγητό | Food |
| G101 | category.seed.hobby |  | Starter categories | interface text | Hobby | Χόμπι | Hobby |
| G102 | category.seed.relax |  | Starter categories | interface text | Relax | Χαλάρωση | Relaxation |
| G103 | category.seed.sleep |  | Starter categories | interface text | Sleep | Ύπνος | Sleep |
| G104 | category.seed.sport |  | Starter categories | interface text | Sport | Αθλητισμός | Sports |
| G105 | category.seed.work |  | Starter categories | interface text | Work | Εργασία | Work |
| G106 | categoryEditor.cancel | TIGHT | Category editor | button or action label | Cancel | Ακύρωση | Cancel |
| G107 | categoryEditor.confirmSaveLabel |  | Category editor | button or action label | Save category | Αποθήκευση κατηγορίας | Save category |
| G108 | categoryEditor.createTitle |  | Category editor | heading text | New category | Νέα κατηγορία | New category |
| G109 | categoryEditor.delete | TIGHT | Category editor | interface text | Delete category | Διαγραφή κατηγορίας | Delete category |
| G110 | categoryEditor.dismissLabel |  | Category editor | button or action label | Close | Κλείσιμο | Close |
| G111 | categoryEditor.editTitle |  | Category editor | heading text | Edit category | Επεξεργασία κατηγορίας | Edit category |
| G112 | categoryEditor.iconLabel |  | Category editor | field/label text | Icon | Εικονίδιο | Icon |
| G113 | categoryEditor.iconUnavailable |  | Category editor | interface text | This icon is unavailable on this iOS version and is shown as a tag. | Αυτό το εικονίδιο δεν είναι διαθέσιμο σε αυτήν την έκδοση iOS και εμφανίζεται ως ετικέτα. | This icon is not available in this iOS version and is displayed as a tag. |
| G114 | categoryEditor.nameLabel |  | Category editor | field/label text | Name | Όνομα | Name |
| G115 | categoryEditor.namePlaceholder |  | Category editor | field placeholder | e.g. Sport | π.χ. Αθλητισμός | e.g. Sports |
| G116 | categoryEditor.save | TIGHT | Category editor | button or action label | Save | Αποθήκευση | Save |
| G117 | common.and |  | Common | interface text | and | και | and |
| G118 | common.ok | TIGHT | Common | button or action label | OK | Εντάξει | OK |
| G119 | delete.category.confirm |  | Delete category | button or action label | Delete | Διαγραφή | Delete |
| G120 | delete.category.message |  | Delete category | explanatory/error text | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | Το %@ θα αφαιρεθεί από όλες τις εγγραφές. Οι εγγραφές σας διατηρούνται. Μπορείτε να ανακινήσετε για αναίρεση. | The %@ will be removed from all entries. Your entries are kept. You can shake to undo. |
| G121 | delete.category.title |  | Delete category | heading text | Delete category? | Διαγραφή κατηγορίας; | Delete category? |
| G122 | emailEntry.email |  | Email entry | interface text | Email | Email | Email |
| G123 | emailEntry.submit |  | Email entry | button or action label | Continue | Συνέχεια | Continue |
| G124 | emailEntry.subtitle |  | Email entry | heading text | Enter your email and we’ll send you a one-time code. | Εισαγάγετε το email σας και θα σας στείλουμε έναν κωδικό μίας χρήσης. | Enter your email and we will send you a one-time code. |
| G125 | emailEntry.title |  | Email entry | heading text | Continue with Email | Συνέχεια με email | Continue with email |
| G126 | entry.categoriesLabel |  | Entry form | field/label text | Categories | Κατηγορίες | Categories |
| G127 | entry.confirmAddLabel | TIGHT | Entry form | button or action label | Add entry | Προσθήκη εγγραφής | Add entry |
| G128 | entry.confirmSaveLabel | TIGHT | Entry form | button or action label | Save entry | Αποθήκευση εγγραφής | Save entry |
| G129 | entry.deleteConfirm |  | Entry form | button or action label | Delete | Διαγραφή | Delete |
| G130 | entry.deleteMessage |  | Entry form | explanatory/error text | This entry will be deleted. You can shake to undo. | Αυτή η εγγραφή θα διαγραφεί. Μπορείτε να ανακινήσετε για αναίρεση. | This entry will be deleted. You can shake to undo. |
| G131 | entry.deleteTitle |  | Entry form | heading text | Delete this entry? | Διαγραφή αυτής της εγγραφής; | Delete this entry? |
| G132 | entry.dismissLabel |  | Entry form | button or action label | Close | Κλείσιμο | Close |
| G133 | entry.duration |  | Entry form | interface text | Duration: %@ | Διάρκεια: %@ | Duration: %@ |
| G134 | entry.editTitle |  | Entry form | heading text | Edit entry | Επεξεργασία εγγραφής | Edit entry |
| G135 | entry.invalidInterval |  | Entry form | explanatory/error text | End must be after Start | Η λήξη πρέπει να είναι μετά την έναρξη | The end must be after the start |
| G136 | entry.nameLabel |  | Entry form | field/label text | Name | Όνομα | Name |
| G137 | entry.namePlaceholder |  | Entry form | field placeholder | e.g. Gym | π.χ. Γυμναστήριο | e.g. Gym |
| G138 | entry.notesLabel |  | Entry form | field/label text | Notes | Σημειώσεις | Notes |
| G139 | entry.notesPlaceholder |  | Entry form | field placeholder | Optional notes | Προαιρετικές σημειώσεις | Optional notes |
| G140 | entry.staleError |  | Entry form | explanatory/error text | This entry changed elsewhere. Dismiss and reopen it, then try again. | Αυτή η εγγραφή άλλαξε αλλού. Κλείστε την και ανοίξτε την ξανά και δοκιμάστε ξανά. | This entry changed elsewhere. Close it and open it again and try again. |
| G141 | error.apple_not_configured |  | Server error | explanatory/error text | Sign in with Apple is temporarily unavailable. Please try again later. | Η σύνδεση με Apple δεν είναι προσωρινά διαθέσιμη. Δοκιμάστε ξανά αργότερα. | Sign in with Apple is temporarily unavailable. Try again later. |
| G142 | error.categoryExists |  | Server error | explanatory/error text | A category with this name already exists. | Υπάρχει ήδη κατηγορία με αυτό το όνομα. | A category with this name already exists. |
| G143 | error.conflict |  | Server error | explanatory/error text | Edited on another device. Showing the latest version. | Επεξεργάστηκε σε άλλη συσκευή. Εμφανίζεται η πιο πρόσφατη έκδοση. | Edited on another device. The most recent version is shown. |
| G144 | error.internal_error |  | Server error | explanatory/error text | The server encountered an error. Please try again. | Παρουσιάστηκε σφάλμα στον διακομιστή. Δοκιμάστε ξανά. | A server error occurred. Try again. |
| G145 | error.invalid_apple_token |  | Server error | button or action label | Sign in with Apple failed. Please try again. | Η σύνδεση με Apple απέτυχε. Δοκιμάστε ξανά. | Sign in with Apple failed. Try again. |
| G146 | error.invalid_body |  | Server error | explanatory/error text | Please check your input. | Ελέγξτε τα στοιχεία σας. | Check your details. |
| G147 | error.invalid_otp |  | Server error | explanatory/error text | Incorrect code. Try again. | Λανθασμένος κωδικός. Δοκιμάστε ξανά. | Wrong code. Try again. |
| G148 | error.invalid_refresh |  | Server error | explanatory/error text | Session expired. Please sign in again. | Η συνεδρία έληξε. Συνδεθείτε ξανά. | The session expired. Sign in again. |
| G149 | error.invalid_request |  | Server error | explanatory/error text | Missing device information. Please update the app and try again. | Λείπουν στοιχεία της συσκευής. Ενημερώστε την εφαρμογή και δοκιμάστε ξανά. | Device details are missing. Update the app and try again. |
| G150 | error.localPersistence |  | Server error | explanatory/error text | Could not save locally. Please try again. | Δεν ήταν δυνατή η τοπική αποθήκευση. Δοκιμάστε ξανά. | Local saving was not possible. Try again. |
| G151 | error.offline |  | Server error | explanatory/error text | You are offline. | Είστε εκτός σύνδεσης. | You are offline. |
| G152 | error.otp_attempts_exceeded |  | Server error | explanatory/error text | Too many attempts. Request a new code. | Πολλές προσπάθειες. Ζητήστε νέο κωδικό. | Too many attempts. Request a new code. |
| G153 | error.otp_expired |  | Server error | explanatory/error text | This code has expired. Request a new one. | Αυτός ο κωδικός έχει λήξει. Ζητήστε νέο. | This code has expired. Request a new one. |
| G154 | error.rate_limited |  | Server error | explanatory/error text | Too many attempts. Try again later. | Πολλές προσπάθειες. Δοκιμάστε ξανά αργότερα. | Too many attempts. Try again later. |
| G155 | error.refresh_attempt_completed |  | Server error | explanatory/error text | Session already updated. Please try again. | Η συνεδρία ενημερώθηκε ήδη. Δοκιμάστε ξανά. | The session was already updated. Try again. |
| G156 | error.refresh_attempt_conflict |  | Server error | explanatory/error text | Sign-in conflict. Please try again. | Διένεξη σύνδεσης. Δοκιμάστε ξανά. | Connection conflict. Try again. |
| G157 | error.refresh_expired |  | Server error | explanatory/error text | Session expired. Please sign in again. | Η συνεδρία έληξε. Συνδεθείτε ξανά. | The session expired. Sign in again. |
| G158 | error.token_reuse |  | Server error | button or action label | Session invalidated for security. Please sign in again. | Η συνεδρία ακυρώθηκε για λόγους ασφαλείας. Συνδεθείτε ξανά. | The session was cancelled for security reasons. Sign in again. |
| G159 | error.unauthorized |  | Server error | explanatory/error text | Session expired. Please sign in again. | Η συνεδρία έληξε. Συνδεθείτε ξανά. | The session expired. Sign in again. |
| G160 | error.unknown |  | Server error | explanatory/error text | Something went wrong. Please try again. | Κάτι πήγε στραβά. Δοκιμάστε ξανά. | Something went wrong. Try again. |
| G161 | guest.deleteLocalData |  | Guest | interface text | Delete local data | Διαγραφή τοπικών δεδομένων | Delete local data |
| G162 | guest.deleteLocalDataConfirmMessage |  | Guest | explanatory body text | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | Αυτό διαγράφει οριστικά όλες τις χρονικές εγγραφές, τις εργασίες, τις κατηγορίες, τα πρόχειρα και τα εκκρεμή τοπικά δεδομένα σε αυτήν τη συσκευή. Δεν υπάρχει λογαριασμός, επομένως δεν υπάρχει τίποτα για συγχρονισμό ή ανάκτηση στη συνέχεια. | This permanently deletes all time entries, tasks, categories, drafts and pending local data on this device. There is no account, so there is nothing to sync or recover afterwards. |
| G163 | guest.deleteLocalDataConfirmTitle |  | Guest | heading text | Delete local data? | Διαγραφή τοπικών δεδομένων; | Delete local data? |
| G164 | history.day.today |  | History | interface text | Today | Σήμερα | Today |
| G165 | history.day.yesterday |  | History | interface text | Yesterday | Χθες | Yesterday |
| G166 | history.emptySubtitle |  | History | heading text | Your completed sessions will form a timeline here. | Οι ολοκληρωμένες συνεδρίες σας θα σχηματίσουν εδώ ένα χρονολόγιο. | Your completed sessions will form a timeline here. |
| G167 | history.emptyTitle | TIGHT | History | heading text | Nothing here yet | Δεν υπάρχει τίποτα εδώ ακόμα | There is nothing here yet |
| G168 | history.hasNotes |  | History | interface text | has notes | έχει σημειώσεις | has notes |
| G169 | history.inProgress |  | History | interface text | In progress | Σε εξέλιξη | In progress |
| G170 | history.logTime |  | History | interface text | Log time | Καταγραφή χρόνου | Time tracking |
| G171 | history.matching |  | History | interface text | matching | αντίστοιχα | respectively |
| G172 | history.pull.offline |  | History | interface text | You're offline. Connect and try again. | Είστε εκτός σύνδεσης. Συνδεθείτε και δοκιμάστε ξανά. | You are offline. Sign in and try again. |
| G173 | history.search.clear | TIGHT | History | button or action label | Clear search | Εκκαθάριση αναζήτησης | Clear search |
| G174 | history.search.error.date |  | History | explanatory/error text | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | Ελέγξτε την ημερομηνία μετά το «%@». Χρησιμοποιήστε YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ ή HH:MM. | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ or HH:MM. |
| G175 | history.search.error.duration |  | History | explanatory/error text | Check the duration in \"%@\". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | Ελέγξτε τη διάρκεια στο «%@». Χρησιμοποιήστε μονάδες d/h/m/s, π.χ. 1h, 90m, 2d5h (με τη μεγαλύτερη μονάδα πρώτη). | Check the duration in \"%@\". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (with the largest unit first). |
| G176 | history.search.error.empty |  | History | explanatory/error text | Missing value after \"%@\". | Λείπει τιμή μετά το «%@». | Missing value after \"%@\". |
| G177 | history.search.error.has |  | History | explanatory/error text | Check has:\"%@\". Use has:notes or has:category (negate with -has:). | Ελέγξτε το has:«%@». Χρησιμοποιήστε has:notes ή has:category (άρνηση με -has:). | Check the has:\"%@\". Use has:notes or has:category (negation with -has:). |
| G178 | history.search.error.operator |  | History | explanatory/error text | Check \"%@\". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | Ελέγξτε το «%@». Χρησιμοποιήστε AND/OR μεταξύ ομάδων· οι παρενθέσεις και οι αρνητικοί προσδιοριστές (εκτός από -has:notes και -has:category) δεν υποστηρίζονται. | Check the \"%@\". Use AND/OR between groups; parentheses and negative qualifiers (except -has:notes and -has:category) are not supported. |
| G179 | history.search.error.quote |  | History | explanatory/error text | Unfinished quote. Close every \" and use \\\" or \\\\ inside phrases. | Μη κλεισμένο εισαγωγικό. Κλείστε κάθε \" και χρησιμοποιήστε \\\" ή \\\\ μέσα σε φράσεις. | Unclosed quote. Close every \" and use \\\" or \\\\ inside phrases. |
| G180 | history.search.error.range |  | History | explanatory/error text | Check the range \"%@\". Use A..B, A..*, or *..B with the earlier bound first. | Ελέγξτε το εύρος «%@». Χρησιμοποιήστε A..B, A..* ή *..B με το παλαιότερο όριο πρώτο. | Check the range \"%@\". Use A..B, A..* or *..B with the older bound first. |
| G181 | history.search.error.scope |  | History | explanatory/error text | Unknown field \"%@\". Use name, categories, or notes. | Άγνωστο πεδίο «%@». Χρησιμοποιήστε name, categories ή notes. | Unknown field \"%@\". Use name, categories or notes. |
| G182 | history.search.error.time |  | History | explanatory/error text | Check the time in \"%@\". Use HH:MM or HH:MM:SS (00:00–23:59). | Ελέγξτε την ώρα στο «%@». Χρησιμοποιήστε HH:MM ή HH:MM:SS (00:00–23:59). | Check the time in \"%@\". Use HH:MM or HH:MM:SS (00:00–23:59). |
| G183 | history.search.error.unknown |  | History | explanatory/error text | Unknown qualifier \"%@\". Use in:, started:, ended:, duration:, or has:. | Άγνωστος προσδιοριστής «%@». Χρησιμοποιήστε in:, started:, ended:, duration: ή has:. | Unknown qualifier \"%@\". Use in:, started:, ended:, duration: or has:. |
| G184 | history.search.hint |  | History | explanatory/error text | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | Παράδειγμα: πρωινό τρέξιμο in:name,notes started:2026-10-01..2026-10-31 OR κολύμπι has:notes | Example: morning running in:name,notes started:2026-10-01..2026-10-31 OR swimming has:notes |
| G185 | history.search.noResults |  | History | interface text | No matching entries | Δεν βρέθηκαν εγγραφές | No entries found |
| G186 | history.search.noResults.subtitle |  | History | heading text | Try different words or dates. | Δοκιμάστε διαφορετικές λέξεις ή ημερομηνίες. | Try different words or dates. |
| G187 | history.search.notesLabel |  | History | field/label text | Notes: | Σημειώσεις: | Notes: |
| G188 | history.search.prompt |  | History | interface text | Search entries by name and category | Αναζήτηση εγγραφών κατά όνομα και κατηγορία | Search entries by name and category |
| G189 | history.syncError.title |  | History | heading text | Sync failed | Ο συγχρονισμός απέτυχε | Sync failed |
| G190 | history.tracked |  | History | interface text | tracked | καταγράφηκε | recorded |
| G191 | insights.empty.today |  | Insights | explanatory/error text | Nothing tracked today yet. | Δεν καταγράφηκε τίποτα σήμερα ακόμα. | Nothing recorded today yet. |
| G192 | insights.empty.week |  | Insights | explanatory/error text | Nothing tracked this week yet. | Δεν καταγράφηκε τίποτα αυτήν την εβδομάδα ακόμα. | Nothing recorded this week yet. |
| G193 | insights.emptySubtitle |  | Insights | heading text | Patterns emerge after you have tracked a little time. | Τα μοτίβα εμφανίζονται αφού παρακολουθήσετε λίγο χρόνο. | Patterns appear after you track some time. |
| G194 | insights.emptyTitle | TIGHT | Insights | heading text | Nothing here yet | Δεν υπάρχει τίποτα εδώ ακόμα | There is nothing here yet |
| G195 | insights.footnote |  | Insights | interface text | An entry with several categories counts fully toward each. | Μία εγγραφή με πολλές κατηγορίες μετράται πλήρως σε καθεμία. | One entry with several categories is counted fully in each. |
| G196 | insights.lens.activity |  | Insights | interface text | By activity | Ανά δραστηριότητα | By activity |
| G197 | insights.lens.category |  | Insights | interface text | By category | Ανά κατηγορία | By category |
| G198 | insights.noCategory |  | Insights | interface text | Without category | Χωρίς κατηγορία | Without category |
| G199 | insights.period.all |  | Insights | interface text | All time | Όλος ο χρόνος | All time |
| G200 | insights.period.today |  | Insights | interface text | Today | Σήμερα | Today |
| G201 | insights.period.week |  | Insights | interface text | This week | Αυτή την εβδομάδα | This week |
| G202 | logTime.cancel | TIGHT | Log Time | button or action label | Cancel | Ακύρωση | Cancel |
| G203 | logTime.ends |  | Log Time | heading text | Ends | Λήξη | End |
| G204 | logTime.starts |  | Log Time | heading text | Starts | Έναρξη | Start |
| G205 | logTime.title |  | Log Time | heading text | Log Time | Καταγραφή χρόνου | Time tracking |
| G206 | manage.categories.add |  | Manage categories | button or action label | Add category | Προσθήκη κατηγορίας | Add category |
| G207 | manage.categories.editHint |  | Manage categories | explanatory/error text | Double-tap to edit. | Πατήστε δύο φορές για επεξεργασία. | Double-tap to edit. |
| G208 | manage.categories.emptySubtitle |  | Manage categories | heading text | Add one to tag your entries. | Προσθέστε μία για να επισημάνετε τις εγγραφές σας. | Add one to tag your entries. |
| G209 | manage.categories.emptyTitle |  | Manage categories | heading text | No categories yet | Δεν υπάρχουν κατηγορίες ακόμα | No categories yet |
| G210 | manage.categories.loading |  | Manage categories | interface text | Loading categories… | Φόρτωση κατηγοριών… | Loading categories… |
| G211 | manage.categories.rowA11y |  | Manage categories | interface text | Category | Κατηγορία | Category |
| G212 | manage.categories.title |  | Manage categories | heading text | Categories | Κατηγορίες | Categories |
| G213 | name.clear | TIGHT | Name picker | button or action label | Clear name | Εκκαθάριση ονόματος | Clear name |
| G214 | name.pickerNoMatchHint |  | Name picker | explanatory/error text | No matches — Done will use “%@” as a new name. | Δεν υπάρχουν αντιστοιχίες — η Ολοκλήρωση θα χρησιμοποιήσει το «%@» ως νέο όνομα. | No matches — Done will use \"%@\" as a new name. |
| G215 | name.pickerTitle |  | Name picker | heading text | Choose name | Επιλογή ονόματος | Name selection |
| G216 | notes.editorCounter |  | Notes | field/label text | %d/2000 | %d/2000 | %d/2000 |
| G217 | notes.editorPlaceholder |  | Notes | field placeholder | Dear diary... | Αγαπημένο ημερολόγιο... | Favorite calendar... |
| G218 | notes.editorSubtitle |  | Notes | heading text | %@ • %d/2000 | %@ • %d/2000 | %@ • %d/2000 |
| G219 | notes.stopDecisionDiscard |  | Notes | button or action label | Discard Changes | Απόρριψη αλλαγών | Discard changes |
| G220 | notes.stopDecisionMessage |  | Notes | explanatory body text | You have unsaved note changes. Review them before saving? | Έχετε μη αποθηκευμένες αλλαγές σημειώσεων. Θέλετε να τις ελέγξετε πριν από την αποθήκευση; | You have unsaved note changes. Do you want to review them before saving? |
| G221 | notes.stopDecisionReview |  | Notes | button or action label | Review Notes | Έλεγχος σημειώσεων | Review notes |
| G222 | notes.stopDecisionTitle |  | Notes | heading text | Timer stopped | Το χρονόμετρο σταμάτησε | The timer stopped |
| G223 | otp.codeHint |  | OTP | explanatory/error text | Double tap to edit | Πατήστε δύο φορές για επεξεργασία | Double-tap to edit |
| G224 | otp.codeLabel |  | OTP | field/label text | One-time code, %d digits | Κωδικός μίας χρήσης, %d ψηφία | One-time code, %d digits |
| G225 | otp.resend |  | OTP | button or action label | Resend code | Επαναποστολή κωδικού | Resend code |
| G226 | otp.resendCountdown |  | OTP | button or action label | Resend code in %ds | Επαναποστολή κωδικού σε %ds | Resend code in %ds |
| G227 | otp.sentTo |  | OTP | interface text | Enter the 6-digit code sent to %@ | Εισαγάγετε τον 6ψήφιο κωδικό που στάλθηκε στο %@ | Enter the 6-digit code sent to %@ |
| G228 | otp.title |  | OTP | heading text | Enter Code | Εισαγάγετε τον κωδικό | Enter the code |
| G229 | planner.add | TIGHT | Planner | button or action label | Add | Προσθήκη | Add |
| G230 | planner.blockedStart |  | Planner | button or action label | Stop the timer first. | Σταματήστε πρώτα το χρονόμετρο. | Stop the timer first. |
| G231 | planner.composerPlaceholder |  | Planner | field placeholder | Add a task | Προσθήκη εργασίας | Add task |
| G232 | planner.createTitle |  | Planner | heading text | New task | Νέα εργασία | New task |
| G233 | planner.deleteRunning |  | Planner | interface text | You can't delete the running task | Δεν μπορείτε να διαγράψετε την εκτελούμενη εργασία | You cannot delete the running task |
| G234 | planner.editorTitle |  | Planner | heading text | Edit task | Επεξεργασία εργασίας | Edit task |
| G235 | planner.emptyHint |  | Planner | explanatory/error text | No tasks yet. Add one below. | Δεν υπάρχουν εργασίες ακόμα. Προσθέστε μία παρακάτω. | No tasks yet. Add one below. |
| G236 | planner.inProgress |  | Planner | interface text | In progress | Σε εξέλιξη | In progress |
| G237 | planner.markDone | TIGHT | Planner | button or action label | Mark done | Σήμανση ως ολοκληρωμένη | Mark as complete |
| G238 | planner.nameTooLong |  | Planner | interface text | Name is too long (max %lld characters). | Το όνομα είναι πολύ μεγάλο (μέγ. %lld χαρακτήρες). | The name is too long (max. %lld characters). |
| G239 | planner.noMatch |  | Planner | interface text | No matches | Δεν υπάρχουν αντιστοιχίες | No matches |
| G240 | planner.progressLabel |  | Planner | field/label text | Done %1$d of %2$d | Ολοκληρώθηκαν %1$d από %2$d | %1$d of %2$d completed |
| G241 | planner.reopen | TIGHT | Planner | button or action label | Reopen | Εκ νέου άνοιγμα | Reopen |
| G242 | planner.reorder |  | Planner | button or action label | Reorder | Αναδιάταξη | Reorder |
| G243 | planner.save | TIGHT | Planner | button or action label | Save | Αποθήκευση | Save |
| G244 | planner.title |  | Planner | heading text | My Day | Η ημέρα μου | My day |
| G245 | profile.account |  | Profile | interface text | Account | Λογαριασμός | Account |
| G246 | profile.categories |  | Profile | interface text | Categories | Κατηγορίες | Categories |
| G247 | profile.enableSync |  | Profile | interface text | Enable sync | Ενεργοποίηση συγχρονισμού | Enable sync |
| G248 | profile.eraseCancel | TIGHT | Profile | button or action label | Cancel | Ακύρωση | Cancel |
| G249 | profile.eraseConfirm | TIGHT | Profile | button or action label | Erase | Διαγραφή | Delete |
| G250 | profile.eraseLocalData |  | Profile | button or action label | Erase local data | Διαγραφή τοπικών δεδομένων | Delete local data |
| G251 | profile.eraseLocalDataConfirmMessage |  | Profile | explanatory body text | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | Αυτό διαγράφει οριστικά όλες τις κατηγορίες, τις εγγραφές και τα εκκρεμή δεδομένα συγχρονισμού σε αυτήν τη συσκευή, και σας αποσυνδέει. | This permanently deletes all categories, entries and pending sync data on this device, and signs you out. |
| G252 | profile.eraseLocalDataConfirmTitle |  | Profile | heading text | Erase local data? | Διαγραφή τοπικών δεδομένων; | Delete local data? |
| G253 | profile.guestFooter |  | Profile | explanatory/error text | Your history stays on this device until you enable sync. | Το ιστορικό σας παραμένει σε αυτήν τη συσκευή μέχρι να ενεργοποιήσετε τον συγχρονισμό. | Your history remains on this device until you enable sync. |
| G254 | profile.lastSynced.ago |  | Profile | interface text | %@ ago | πριν από %@ | %@ ago |
| G255 | profile.lastSynced.justNow |  | Profile | interface text | Less than a minute ago | Πριν από λιγότερο από ένα λεπτό | Less than a minute ago |
| G256 | profile.onDevice |  | Profile | interface text | On This Device | Σε αυτήν τη συσκευή | On this device |
| G257 | profile.onDeviceFooter |  | Profile | explanatory/error text | Categories and time entries are stored on this device. Sync is optional. | Οι κατηγορίες και οι χρονικές εγγραφές αποθηκεύονται σε αυτήν τη συσκευή. Ο συγχρονισμός είναι προαιρετικός. | Categories and time entries are stored on this device. Sync is optional. |
| G258 | profile.signOut | TIGHT | Profile | button or action label | Sign Out | Αποσύνδεση | Sign out |
| G259 | profile.syncError |  | Profile | explanatory/error text | Sync failed. Try again. | Ο συγχρονισμός απέτυχε. Δοκιμάστε ξανά. | Sync failed. Try again. |
| G260 | profile.syncNow | TIGHT | Profile | interface text | Sync now | Συγχρονισμός τώρα | Sync now |
| G261 | profile.syncedSuccessfully |  | Profile | interface text | Synced successfully | Ο συγχρονισμός ολοκληρώθηκε | Sync completed |
| G262 | profile.syncing |  | Profile | interface text | Syncing… | Συγχρονισμός… | Syncing… |
| G263 | profile.title |  | Profile | heading text | Profile | Προφίλ | Profile |
| G264 | profile.versionDebugSuffix |  | Profile | interface text | Debug | Debug | Debug |
| G265 | profile.versionInternalSuffix |  | Profile | interface text | Internal | Internal | Internal |
| G266 | signOut.cancel |  | Sign out | button or action label | Cancel | Ακύρωση | Cancel |
| G267 | syncEnrollment.cancel | TIGHT | Sync enrollment | button or action label | Cancel | Ακύρωση | Cancel |
| G268 | syncEnrollment.error.cancelled |  | Sync enrollment | button or action label | Sync setup was cancelled. | Η ρύθμιση του συγχρονισμού ακυρώθηκε. | Sync setup was cancelled. |
| G269 | syncEnrollment.error.inProgress |  | Sync enrollment | explanatory/error text | Sync setup is already in progress. | Η ρύθμιση του συγχρονισμού είναι ήδη σε εξέλιξη. | Sync setup is already in progress. |
| G270 | syncEnrollment.error.noDataset |  | Sync enrollment | explanatory/error text | There is no on-device history to import. | Δεν υπάρχει ιστορικό στη συσκευή για εισαγωγή. | There is no history on the device to import. |
| G271 | syncEnrollment.error.preparation |  | Sync enrollment | explanatory/error text | Couldn’t prepare your account. Check your connection and try again. | Δεν ήταν δυνατή η προετοιμασία του λογαριασμού σας. Ελέγξτε τη σύνδεσή σας και δοκιμάστε ξανά. | Your account could not be prepared. Check your connection and try again. |
| G272 | syncEnrollment.error.unavailable |  | Sync enrollment | explanatory/error text | Sync setup is unavailable. Try again. | Η ρύθμιση του συγχρονισμού δεν είναι διαθέσιμη. Δοκιμάστε ξανά. | Sync setup is not available. Try again. |
| G273 | syncEnrollment.message |  | Sync enrollment | explanatory/error text | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | Το ιστορικό, οι κατηγορίες και οι εργασίες της συσκευής σας προστίθενται αυτόματα στον λογαριασμό σας. Τα υπάρχοντα δεδομένα του λογαριασμού διατηρούνται. | Your device's history, categories and tasks are added automatically to your account. The account's existing data is kept. |
| G274 | syncEnrollment.preparing |  | Sync enrollment | interface text | Preparing your account… | Προετοιμασία του λογαριασμού σας… | Preparing your account… |
| G275 | syncEnrollment.retry | TIGHT | Sync enrollment | button or action label | Try again | Δοκιμάστε ξανά | Try again |
| G276 | syncEnrollment.title |  | Sync enrollment | heading text | Enable sync | Ενεργοποίηση συγχρονισμού | Enable sync |
| G277 | tab.history | TIGHT | Tabs | tab label | History | Ιστορικό | History |
| G278 | tab.insights | TIGHT | Tabs | tab label | Insights | Στατιστικά | Statistics |
| G279 | tab.track | TIGHT | Tabs | tab label | Track | Παρακολούθηση | Tracking |
| G280 | timer.chooserRecent |  | Timer | button or action label | Recent | Πρόσφατα | Recent |
| G281 | timer.compactRunning |  | Timer | interface text | %@, timer running | %@, το χρονόμετρο εκτελείται | %@, the timer is running |
| G282 | timer.compactStop | TIGHT | Timer | button or action label | Stop and save timer | Διακοπή και αποθήκευση χρονομέτρου | Stop and save timer |
| G283 | timer.idlePrompt |  | Timer | interface text | Enter an activity name to start | Εισαγάγετε όνομα δραστηριότητας για έναρξη | Enter an activity name to start |
| G284 | timer.namePlaceholder |  | Timer | field placeholder | What did you work on? | Σε τι εργαστήκατε; | What did you work on? |
| G285 | timer.ready |  | Timer | interface text | Ready | Έτοιμο | Done |
| G286 | timer.recentsEmptyHint |  | Timer | explanatory/error text | Activities you track will appear here. | Οι δραστηριότητες που παρακολουθείτε θα εμφανιστούν εδώ. | The activities you track will appear here. |
| G287 | timer.running |  | Timer | interface text | Running | Σε εξέλιξη | In progress |
| G288 | timer.saved |  | Timer | button or action label | Saved | Αποθηκεύτηκε | Saved |
| G289 | timer.saving |  | Timer | interface text | Saving… | Αποθήκευση… | Saving… |
| G290 | timer.selectActivity |  | Timer | button or action label | Select %@ | Επιλογή %@ | Select %@ |
| G291 | timer.start | TIGHT | Timer | button or action label | Start | Έναρξη | Start |
| G292 | timer.startConfirm |  | Timer | button or action label | Confirm start time | Επιβεβαίωση ώρας έναρξης | Confirm start time |
| G293 | timer.startEditorTitle |  | Timer | heading text | Start time | Ώρα έναρξης | Start time |
| G294 | timer.startForward15 |  | Timer | button or action label | Move start 15 minutes later | Μετακίνηση έναρξης 15 λεπτά αργότερα | Move start 15 minutes later |
| G295 | timer.startForward30 |  | Timer | button or action label | Move start 30 minutes later | Μετακίνηση έναρξης 30 λεπτά αργότερα | Move start 30 minutes later |
| G296 | timer.startToday |  | Timer | button or action label | Today | Σήμερα | Today |
| G297 | timer.startYesterday |  | Timer | button or action label | Yesterday | Χθες | Yesterday |
| G298 | timer.startedAt |  | Timer | button or action label | Started %@ | Ξεκίνησε %@ | Started %@ |
| G299 | timer.startedYesterday |  | Timer | button or action label | Started yesterday %@ | Ξεκίνησε χθες %@ | Started yesterday %@ |
| G300 | timer.stop | TIGHT | Timer | button or action label | Stop | Διακοπή | Stop |
| G301 | timer.stopHint |  | Timer | explanatory body text | Stops the timer and saves the entry | Διακόπτει το χρονόμετρο και αποθηκεύει την εγγραφή | Stops the timer and saves the entry |
| G302 | track.resumeDormant |  | Track | interface text | Resume %@ | Συνέχεια %@ | Continue %@ |
| G303 | undo.notSelected |  | Undo/a11y | button or action label | Not selected | Μη επιλεγμένο | Not selected |
| G304 | undo.selected |  | Undo/a11y | button or action label | Selected | Επιλεγμένο | Selected |
| G305 | undo.selectedPosition |  | Undo/a11y | button or action label | Selected, %d of %d | Επιλεγμένο, %d από %d | Selected, %d of %d |
| G306 | validation.email.prefix |  | Validation | explanatory/error text | Email must | Το email πρέπει | The email must |
| G307 | validation.email.rule.invalid |  | Validation | explanatory/error text | be a valid email address | να είναι έγκυρη διεύθυνση email | be a valid email address |
| G308 | validation.email.rule.tooLong |  | Validation | explanatory/error text | be at most 254 characters | να έχει το πολύ 254 χαρακτήρες | have at most 254 characters |
| G309 | validation.emailEmpty |  | Validation | explanatory/error text | Email is required. | Το email είναι υποχρεωτικό. | Email is required. |
| G310 | validation.otp.prefix |  | Validation | explanatory/error text | Code must | Ο κωδικός πρέπει | The code must |
| G311 | validation.otp.rule.invalid |  | Validation | explanatory/error text | be a 6-digit code | να είναι 6ψήφιος κωδικός | be a 6-digit code |
| G312 | validation.otpEmpty |  | Validation | explanatory/error text | Enter the code. | Εισαγάγετε τον κωδικό. | Enter the code. |
| G313 | welcome.continueWithEmail |  | Welcome | interface text | Continue with Email | Συνέχεια με email | Continue with email |
| G314 | welcome.guestAction |  | Welcome | interface text | Continue without an account | Συνέχεια χωρίς λογαριασμό | Continue without an account |
| G315 | welcome.syncOptionalNote |  | Welcome | interface text | An account is only needed to sync across devices. | Ο λογαριασμός χρειάζεται μόνο για συγχρονισμό μεταξύ συσκευών. | An account is only needed for syncing between devices. |
| G316 | welcome.tagline |  | Welcome | interface text | Personal time tracker. | Προσωπικός χρονομετρητής. | Personal timer. |
| S01 | history.search.summary (one) |  | History | plural branch | %d matching entry | %d αντίστοιχη εγγραφή |  |
| S02 | history.search.summary (other) |  | History | plural branch | %d matching entries | %d αντίστοιχες εγγραφές |  |
