# Judge packet - full French pass (family C input, 316 keys)

Product: Lifio, a personal time-tracking iOS app. Target locale: French (France, fr-FR conventions; fr-CA out of scope).
For EACH row: compare SOURCE (English) vs CANDIDATE (French), using BACK-TRANSLATION as a cross-check, and return verdict PASS / REVISE / BLOCK plus a one-line rationale.
Review criteria:
1. Semantic accuracy: the candidate must mean the same as the source, including the exact action, counts, and conditions.
2. Register consistency: vouvoiement in user-directed prose (vous/votre/vos, plural imperatives like Saisissez/Verifiez/Reessayez), infinitive for buttons/actions (Continuer/Annuler/Enregistrer), adjectival system states (En cours/Pret/Enregistre). Never tu. Flag any register slip.
3. Placeholders and technical tokens preserved exactly in identity and count: %@, %d, %ds, %lld, %1$d, %2$d, %#@entries@, and untranslated tokens (in:, started:, ended:, duration:, has:, -has:, AND/OR, HH:MM, HH:MM:SS, d/h/m/s units, A..B ranges). Positional reordering of placeholders is ALLOWED for French word order; added/dropped/changed placeholders are defects.
4. French orthography: full diacritics (never ASCII fallback), U+2019 apostrophes inside French words (ASCII quote stays ONLY inside syntax tokens), non-breaking space before : ; ! ? and inside guillemets << >>, U+2026 ellipsis (never three ASCII dots), p. ex. (not e.g.), AAAA-MM-JJ in human help glosses (syntax tokens keep YYYY).
5. Tight-surface fit: rows marked TIGHT render in constrained UI (tabs, buttons, day headers, footers, countdowns). An accurate but needlessly long candidate should be REVISE with a shorter accurate alternative; BLOCK only truncation-certain or semantically wrong text. The LONG flag (>1.3x EN length) is a review flag, never an auto-reject: pass on confirmed semantic accuracy and rendered fit.
6. Flag any bidirectional-text hazard (wrong order, unisolated Latin runs, invisible controls).
Output: one line per ID - `ID | verdict | rationale`. No other text.

| ID | L10n key | Tight | Long | Area context | Element | Source (EN) | Candidate (FR) | Back-translation (EN) | Fixtures |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FR-47cbcebc2c | account.cleanupRetryConfirm |  | LONG | Account | Account | Clean up now | Nettoyer maintenant | Clean up now |  |
| FR-2277641d44 | account.cleanupRetryMessage | TIGHT | LONG | Account | Account | Your account was deleted, but some local data could not be removed. Retry cleanup now. | Votre compte a été supprimé, mais certaines données locales n’ont pas pu être effacées. Relancez le nettoyage maintenant. | Your account was deleted, but some local data could not be erased. Restart the cleanup now. |  |
| FR-fd7196de29 | account.cleanupRetryTitle |  | LONG | Account | Account | Finish account cleanup | Terminer le nettoyage du compte | Finish account cleanup |  |
| FR-f20b40b9a6 | account.deleteConfirm |  | LONG | Account | Account | Delete account and local data | Supprimer le compte et les données locales | Delete account and local data |  |
| FR-e77bb2f55f | account.deleteError |  |  | Account | Account | Could not delete your account. Please try again. | Impossible de supprimer votre compte. Veuillez réessayer. | Unable to delete your account. Please try again. |  |
| FR-c49d2c1a37 | account.deleteFailedTitle |  | LONG | Account | Account | Couldn't delete account | Suppression du compte impossible | Account deletion failed |  |
| FR-7d689d11c0 | account.deleteLocalData |  | LONG | Account | Account | Delete local data | Supprimer les données locales | Delete local data |  |
| FR-ecd1212bd1 | account.deleteMessage | TIGHT |  | Account | Account | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Supprime définitivement votre compte Lifio ainsi que toutes les entrées, catégories et notes synchronisées, et retire les données de ce compte sur cet appareil. Vos autres appareils seront déconnectés. | Permanently deletes your Lifio account along with all synced entries, categories, and notes, and removes this account's data on this device. Your other devices will be signed out. |  |
| FR-b116b282f7 | account.deleteOffline |  |  | Account | Account | You are offline. Connect and try again. | Vous êtes hors ligne. Connectez-vous et réessayez. | You are offline. Sign in and try again. |  |
| FR-d327210d81 | account.deleteOfflineTitle |  | LONG | Account | Account | You're offline | Vous êtes hors ligne | You are offline |  |
| FR-ae8aad7bb2 | account.deleteTitle |  | LONG | Account | Account | Delete account and local data? | Supprimer le compte et les données locales ? | Delete account and local data? |  |
| FR-6ab26a989c | account.deletingProgress |  |  | Account | Account | Deleting account… | Suppression du compte… | Deleting account… |  |
| FR-99bfb8e417 | account.identityFooter | TIGHT | LONG | Account | Account | Signing out keeps this device's data. Signing back in restores it. | La déconnexion conserve les données de cet appareil. Reconnectez-vous pour les retrouver. | Signing out keeps this device's data. Sign in again to get it back. |  |
| FR-8726d6d11a | account.identitySection |  |  | Account | Account | Account | Compte | Account |  |
| FR-37cfd68273 | account.pendingAppleUnlink | TIGHT |  | Account | Account | Account deleted. Apple authorization unlinking is still in progress and completes automatically. | Compte supprimé. La dissociation de l’autorisation Apple est en cours et se terminera automatiquement. | Account deleted. Revoking the Apple authorization is in progress and will finish automatically. |  |
| FR-c237936f0d | account.permanentFooter | TIGHT |  | Account | Account | Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | Supprime définitivement votre compte Lifio et les données synchronisées, ainsi que les données de ce compte sur cet appareil. Vos autres appareils seront déconnectés. | Permanently deletes your Lifio account and the synced data, as well as this account's data on this device. Your other devices will be signed out. |  |
| FR-62cc633dd3 | account.permanentSection |  |  | Account | Account | Permanent Deletion | Suppression définitive | Delete permanently |  |
| FR-252a8b0f64 | account.signOutConfirmMessage | TIGHT |  | Account | Account | You will be signed out on this device. Your data stays on this device and on the relay. | Vous serez déconnecté sur cet appareil. Vos données restent sur cet appareil et sur le relais. | You will be signed out on this device. Your data stays on this device and on the relay. |  |
| FR-e3aa432758 | account.signOutConfirmTitle |  | LONG | Account | Account | Sign out? | Se déconnecter ? | Sign out? |  |
| FR-4c0461b938 | account.stillExists | TIGHT | LONG | Account | Account | Your account still exists. No data was deleted. | Votre compte existe toujours. Aucune donnée n’a été supprimée. | Your account still exists. No data was deleted. |  |
| FR-0e25006860 | account.stillExistsTitle |  |  | Account | Account | Account still exists | Le compte existe toujours | The account still exists |  |
| FR-0ec7668ed9 | account.thisDeviceFooter | TIGHT |  | Account | Account | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | Supprime uniquement les données de ce compte sur cet appareil et vous déconnecte. Les données synchronisées restent sur le relais. | Deletes only this account's data on this device and signs you out. Synced data stays on the relay. |  |
| FR-5003b277ac | account.thisDeviceSection |  |  | Account | Account | This Device | Cet appareil | This device |  |
| FR-d694bcc016 | account.title |  |  | Account | Account | Account | Compte | Account |  |
| FR-49e1471b9c | activity.savedWithDuration |  | LONG | Live Activity | Live Activity | Saved %@ | %@ enregistré | %@ saved | « Exemple » |
| FR-7f75361aac | app.name |  |  | App shell | App shell | Lifio | Lifio | Lifio |  |
| FR-7b55a60106 | appleSignIn.error |  |  | Sign in with Apple | Sign in with Apple | Sign in with Apple failed. Please try again. | La connexion avec Apple a échoué. Veuillez réessayer. | Sign in with Apple failed. Please try again. |  |
| FR-0e6efe7bf6 | appleSignIn.title |  |  | Sign in with Apple | Sign in with Apple | Sign in with Apple | Se connecter avec Apple | Sign in with Apple |  |
| FR-6d86e2b1eb | authGate.title |  | LONG | Auth gate | Auth gate | Log in to start tracking | Connectez-vous pour commencer le suivi | Sign in to start tracking |  |
| FR-58f1e11e43 | catalogIcon.airplane |  |  | Icon a11y | Icon a11y | Airplane | Avion | Airplane |  |
| FR-dbfce983b6 | catalogIcon.bed.double |  |  | Icon a11y | Icon a11y | Bed | Lit | Bed |  |
| FR-24ca825443 | catalogIcon.bicycle |  |  | Icon a11y | Icon a11y | Bicycle | Vélo | Bicycle |  |
| FR-a876746430 | catalogIcon.bird |  | LONG | Icon a11y | Icon a11y | Bird | Oiseau | Bird |  |
| FR-4ee2916629 | catalogIcon.book |  |  | Icon a11y | Icon a11y | Book | Livre | Book |  |
| FR-53048f1e1d | catalogIcon.books |  |  | Icon a11y | Icon a11y | Books | Livres | Books |  |
| FR-7795422643 | catalogIcon.brain.head.profile |  | LONG | Icon a11y | Icon a11y | Brain | Cerveau | Brain |  |
| FR-b56e8ddeae | catalogIcon.briefcase |  |  | Icon a11y | Icon a11y | Briefcase | Mallette | Briefcase |  |
| FR-0a5e27aa39 | catalogIcon.camera |  | LONG | Icon a11y | Icon a11y | Camera | Appareil photo | Camera |  |
| FR-e34e35cc37 | catalogIcon.car.fill |  | LONG | Icon a11y | Icon a11y | Car | Voiture | Car |  |
| FR-e17152d036 | catalogIcon.carrot |  |  | Icon a11y | Icon a11y | Carrot | Carotte | Carrot |  |
| FR-4b0144d96f | catalogIcon.cart |  |  | Icon a11y | Icon a11y | Shopping cart | Panier | Basket |  |
| FR-5de9873587 | catalogIcon.cat |  | LONG | Icon a11y | Icon a11y | Cat | Chat | Cat |  |
| FR-dc72d4336c | catalogIcon.clock |  | LONG | Icon a11y | Icon a11y | Clock | Horloge | Clock |  |
| FR-c31a4c03c2 | catalogIcon.cup.and.saucer |  |  | Icon a11y | Icon a11y | Cup and saucer | Tasse et soucoupe | Cup and saucer |  |
| FR-f008aee361 | catalogIcon.desktopcomputer |  |  | Icon a11y | Icon a11y | Desktop computer | Ordinateur de bureau | Desktop computer |  |
| FR-a68c404310 | catalogIcon.dishwasher |  | LONG | Icon a11y | Icon a11y | Dishwasher | Lave-vaisselle | Dishwasher |  |
| FR-0c84dece61 | catalogIcon.dog |  | LONG | Icon a11y | Icon a11y | Dog | Chien | Dog |  |
| FR-411d46c4e2 | catalogIcon.dryer |  | LONG | Icon a11y | Icon a11y | Dryer | Sèche-linge | Dryer |  |
| FR-2c84f74bc9 | catalogIcon.dumbbell |  |  | Icon a11y | Icon a11y | Dumbbell | Haltère | Dumbbell |  |
| FR-32d747b182 | catalogIcon.figure.and.child.holdinghands |  |  | Icon a11y | Icon a11y | Family | Famille | Family |  |
| FR-c0bbe4158a | catalogIcon.figure.basketball |  |  | Icon a11y | Icon a11y | Basketball | Basket | Basketball |  |
| FR-cb7102ab0f | catalogIcon.figure.core.training |  |  | Icon a11y | Icon a11y | Core training | Gainage | Planking |  |
| FR-255f9ce2ef | catalogIcon.figure.cycling |  |  | Icon a11y | Icon a11y | Cycling | Cyclisme | Cycling |  |
| FR-cf6ca785fd | catalogIcon.figure.gymnastics |  |  | Icon a11y | Icon a11y | Gymnastics | Gymnastique | Gymnastics |  |
| FR-3e924ccba9 | catalogIcon.figure.mindandbody |  |  | Icon a11y | Icon a11y | Mind and body | Corps et esprit | Body and mind |  |
| FR-07ce032b10 | catalogIcon.figure.run |  |  | Icon a11y | Icon a11y | Running | Course | Running |  |
| FR-813d90b032 | catalogIcon.figure.soccer |  | LONG | Icon a11y | Icon a11y | Soccer | Football | Football |  |
| FR-7665c8634b | catalogIcon.figure.strengthtraining |  |  | Icon a11y | Icon a11y | Strength training | Musculation | Weight training |  |
| FR-74f12039d1 | catalogIcon.figure.swimming |  |  | Icon a11y | Icon a11y | Swimming | Natation | Swimming |  |
| FR-e59fdb2a4e | catalogIcon.figure.tennis |  |  | Icon a11y | Icon a11y | Tennis | Tennis | Tennis |  |
| FR-80873f283c | catalogIcon.figure.walk |  |  | Icon a11y | Icon a11y | Walking | Marche | Walking |  |
| FR-559133b7e2 | catalogIcon.figure.yoga |  |  | Icon a11y | Icon a11y | Yoga | Yoga | Yoga |  |
| FR-df54207ef9 | catalogIcon.film |  |  | Icon a11y | Icon a11y | Film | Film | Film |  |
| FR-e75ae5478b | catalogIcon.fish |  | LONG | Icon a11y | Icon a11y | Fish | Poisson | Fish |  |
| FR-126df90545 | catalogIcon.fork.knife |  | LONG | Icon a11y | Icon a11y | Fork and knife | Fourchette et couteau | Fork and knife |  |
| FR-df9ec17307 | catalogIcon.gamecontroller |  |  | Icon a11y | Icon a11y | Game controller | Manette de jeu | Game controller |  |
| FR-13f11e8a53 | catalogIcon.graduationcap |  |  | Icon a11y | Icon a11y | Graduation cap | Toque de diplômé | Graduation cap |  |
| FR-7be283fd0f | catalogIcon.guitar |  |  | Icon a11y | Icon a11y | Guitar | Guitare | Guitar |  |
| FR-3e7c4c0f54 | catalogIcon.hammer |  |  | Icon a11y | Icon a11y | Hammer | Marteau | Hammer |  |
| FR-8af4565d1c | catalogIcon.heart |  |  | Icon a11y | Icon a11y | Heart | Cœur | Heart |  |
| FR-457a3bc1be | catalogIcon.house |  |  | Icon a11y | Icon a11y | House | Maison | House |  |
| FR-e4521b2b5a | catalogIcon.keyboard |  |  | Icon a11y | Icon a11y | Keyboard | Clavier | Keyboard |  |
| FR-e53fed9ee3 | catalogIcon.lamp.table |  | LONG | Icon a11y | Icon a11y | Table lamp | Lampe de table | Table lamp |  |
| FR-b573371a6c | catalogIcon.laptopcomputer |  | LONG | Icon a11y | Icon a11y | Laptop | Ordinateur portable | Laptop |  |
| FR-4296506f5c | catalogIcon.leaf |  | LONG | Icon a11y | Icon a11y | Leaf | Feuille | Leaf |  |
| FR-86c90a8f9d | catalogIcon.moon.stars |  |  | Icon a11y | Icon a11y | Moon and stars | Lune et étoiles | Moon and stars |  |
| FR-52fbfedaec | catalogIcon.moon.zzz |  |  | Icon a11y | Icon a11y | Sleeping moon | Lune endormie | Sleeping moon |  |
| FR-503147a7f0 | catalogIcon.music.note |  | LONG | Icon a11y | Icon a11y | Music note | Note de musique | Music note |  |
| FR-c417d714c9 | catalogIcon.musicalnotes |  | LONG | Icon a11y | Icon a11y | Music notes | Notes de musique | Music notes |  |
| FR-16f919defe | catalogIcon.paintbrush |  |  | Icon a11y | Icon a11y | Paintbrush | Pinceau | Paintbrush |  |
| FR-b526deaa11 | catalogIcon.pawprint |  | LONG | Icon a11y | Icon a11y | Paw print | Empreinte de patte | Paw print |  |
| FR-a001040b8a | catalogIcon.pencil.and.ruler |  |  | Icon a11y | Icon a11y | Pencil and ruler | Crayon et règle | Pencil and ruler |  |
| FR-58f6123148 | catalogIcon.person.2 |  | LONG | Icon a11y | Icon a11y | People | Personnes | People |  |
| FR-e277b12f81 | catalogIcon.phone |  | LONG | Icon a11y | Icon a11y | Phone | Téléphone | Telephone |  |
| FR-bd887572d9 | catalogIcon.pill |  | LONG | Icon a11y | Icon a11y | Pill | Pilule | Pill |  |
| FR-d3713ae322 | catalogIcon.refrigerator |  |  | Icon a11y | Icon a11y | Refrigerator | Réfrigérateur | Refrigerator |  |
| FR-7578b2954e | catalogIcon.shower |  |  | Icon a11y | Icon a11y | Shower | Douche | Shower |  |
| FR-a730fc4b24 | catalogIcon.sofa |  | LONG | Icon a11y | Icon a11y | Sofa | Canapé | Sofa |  |
| FR-f42b390637 | catalogIcon.sparkles |  |  | Icon a11y | Icon a11y | Sparkles | Étincelles | Sparkles |  |
| FR-068b463f00 | catalogIcon.stethoscope |  |  | Icon a11y | Icon a11y | Stethoscope | Stéthoscope | Stethoscope |  |
| FR-45312aaeda | catalogIcon.stroller |  |  | Icon a11y | Icon a11y | Stroller | Poussette | Stroller |  |
| FR-d9a16dc49b | catalogIcon.tag |  | LONG | Icon a11y | Icon a11y | Tag | Étiquette | Tag |  |
| FR-adfc03f718 | catalogIcon.teddybear |  | LONG | Icon a11y | Icon a11y | Teddy bear | Ourson en peluche | Teddy bear |  |
| FR-dff5f90d53 | catalogIcon.tv |  |  | Icon a11y | Icon a11y | Television | Télévision | Television |  |
| FR-8ec78732c6 | catalogIcon.washer |  | LONG | Icon a11y | Icon a11y | Washer | Lave-linge | Washing machine |  |
| FR-e5ce50aa1f | category.nameRequired |  | LONG | Category editor | Category editor | Enter a category name. | Saisissez un nom de catégorie. | Enter a category name. |  |
| FR-466104129c | category.nameTooLong |  | LONG | Category editor | Category editor | Name must be at most 60 characters. | Le nom doit comporter 60 caractères au maximum. | The name must be at most 60 characters. |  |
| FR-77a6724cc4 | category.seed.education |  |  | Starter categories | Starter categories | Education | Études | Studies |  |
| FR-cf309b4992 | category.seed.entertainment |  |  | Starter categories | Starter categories | Entertainment | Divertissement | Entertainment |  |
| FR-8e23879df4 | category.seed.food |  | LONG | Starter categories | Starter categories | Food | Alimentation | Food |  |
| FR-3fb9d7971a | category.seed.hobby |  | LONG | Starter categories | Starter categories | Hobby | Loisirs | Leisure |  |
| FR-47f1dabe2a | category.seed.relax |  | LONG | Starter categories | Starter categories | Relax | Détente | Relaxation |  |
| FR-6fc6f2cb0f | category.seed.sleep |  | LONG | Starter categories | Starter categories | Sleep | Sommeil | Sleep |  |
| FR-4771c60262 | category.seed.sport |  |  | Starter categories | Starter categories | Sport | Sport | Sport |  |
| FR-5ac798728f | category.seed.work |  | LONG | Starter categories | Starter categories | Work | Travail | Work |  |
| FR-7c928ef6f2 | categoryEditor.cancel |  |  | Category editor | Category editor | Cancel | Annuler | Cancel |  |
| FR-5cdaf6821e | categoryEditor.confirmSaveLabel |  | LONG | Category editor | Category editor | Save category | Enregistrer la catégorie | Save category |  |
| FR-5843cde9ba | categoryEditor.createTitle |  | LONG | Category editor | Category editor | New category | Nouvelle catégorie | New category |  |
| FR-507a918be4 | categoryEditor.delete |  | LONG | Category editor | Category editor | Delete category | Supprimer la catégorie | Delete category |  |
| FR-003ed4be4f | categoryEditor.dismissLabel |  |  | Category editor | Category editor | Close | Fermer | Close |  |
| FR-e13339e269 | categoryEditor.editTitle |  | LONG | Category editor | Category editor | Edit category | Modifier la catégorie | Edit category |  |
| FR-5ff01ff91b | categoryEditor.iconLabel |  |  | Category editor | Category editor | Icon | Icône | Icon |  |
| FR-10c165d528 | categoryEditor.iconUnavailable | TIGHT |  | Category editor | Category editor | This icon is unavailable on this iOS version and is shown as a tag. | Cette icône est indisponible sur cette version d’iOS et s’affiche comme une étiquette. | This icon is unavailable on this version of iOS and appears as a tag. |  |
| FR-84ab28774b | categoryEditor.nameLabel |  |  | Category editor | Category editor | Name | Nom | Name |  |
| FR-dead41a883 | categoryEditor.namePlaceholder |  |  | Category editor | Category editor | e.g. Sport | p. ex. Sport | e.g. Sport |  |
| FR-c3c8cc7152 | categoryEditor.save |  | LONG | Category editor | Category editor | Save | Enregistrer | Save |  |
| FR-05d650dc73 | common.and |  |  | Common | Common | and | et | and |  |
| FR-4705e1e8be | common.ok |  |  | Common | Common | OK | OK | OK |  |
| FR-a40585b7da | delete.category.confirm |  | LONG | Manage categories | Manage categories | Delete | Supprimer | Delete |  |
| FR-1566c2fe49 | delete.category.message | TIGHT |  | Manage categories | Manage categories | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | %@ sera retiré de toutes les entrées. Vos entrées sont conservées. Secouez pour annuler. | %@ will be removed from all entries. Your entries are kept. Shake to undo. | « Exemple » |
| FR-4e72e60321 | delete.category.title |  | LONG | Manage categories | Manage categories | Delete category? | Supprimer la catégorie ? | Delete category? |  |
| FR-4c9fe793fd | emailEntry.email |  |  | Email entry | Email entry | Email | E-mail | Email |  |
| FR-ed2a9ae859 | emailEntry.submit |  |  | Email entry | Email entry | Continue | Continuer | Continue |  |
| FR-b39f8623af | emailEntry.subtitle | TIGHT | LONG | Email entry | Email entry | Enter your email and we’ll send you a one-time code. | Saisissez votre e-mail et nous vous enverrons un code à usage unique. | Enter your email and we'll send you a one-time code. |  |
| FR-7f5fa9076e | emailEntry.title |  |  | Email entry | Email entry | Continue with Email | Continuer avec un e-mail | Continue with email |  |
| FR-c680777760 | entry.categoriesLabel |  |  | Entry form | Entry form | Categories | Catégories | Categories |  |
| FR-5347b5b48b | entry.confirmAddLabel |  | LONG | Entry form | Entry form | Add entry | Ajouter l’entrée | Add entry |  |
| FR-2474c09b54 | entry.confirmSaveLabel |  | LONG | Entry form | Entry form | Save entry | Enregistrer l’entrée | Save entry |  |
| FR-bb8bae8a0c | entry.deleteConfirm |  | LONG | Entry form | Entry form | Delete | Supprimer | Delete |  |
| FR-8745068522 | entry.deleteMessage |  |  | Entry form | Entry form | This entry will be deleted. You can shake to undo. | Cette entrée sera supprimée. Secouez pour annuler. | This entry will be deleted. Shake to undo. |  |
| FR-a2c7028ccc | entry.deleteTitle |  | LONG | Entry form | Entry form | Delete this entry? | Supprimer cette entrée ? | Delete this entry? |  |
| FR-54107bee05 | entry.dismissLabel |  |  | Entry form | Entry form | Close | Fermer | Close |  |
| FR-0ba22b9010 | entry.duration |  |  | Entry form | Entry form | Duration: %@ | Durée : %@ | Duration: %@ | « Exemple » |
| FR-0c884ac263 | entry.editTitle |  | LONG | Entry form | Entry form | Edit entry | Modifier l’entrée | Edit entry |  |
| FR-260c3190d1 | entry.invalidInterval |  | LONG | Entry form | Entry form | End must be after Start | La fin doit être après le début | The end must be after the start |  |
| FR-7ee2134267 | entry.nameLabel |  |  | Entry form | Entry form | Name | Nom | Name |  |
| FR-94c0041ef7 | entry.namePlaceholder |  | LONG | Entry form | Entry form | e.g. Gym | p. ex. Sport | e.g. Sport |  |
| FR-d00da9de0d | entry.notesLabel |  |  | Entry form | Entry form | Notes | Notes | Notes |  |
| FR-0018124136 | entry.notesPlaceholder |  |  | Entry form | Entry form | Optional notes | Notes facultatives | Optional notes |  |
| FR-2a20479629 | entry.staleError | TIGHT |  | Entry form | Entry form | This entry changed elsewhere. Dismiss and reopen it, then try again. | Cette entrée a été modifiée ailleurs. Fermez-la, rouvrez-la, puis réessayez. | This entry was changed elsewhere. Close it, reopen it, and try again. |  |
| FR-1458dd31b5 | error.apple_not_configured | TIGHT |  | Server errors | Server errors | Sign in with Apple is temporarily unavailable. Please try again later. | La connexion avec Apple est temporairement indisponible. Veuillez réessayer plus tard. | Sign in with Apple is temporarily unavailable. Please try again later. |  |
| FR-ff1d27ec25 | error.categoryExists |  |  | Server errors | Server errors | A category with this name already exists. | Une catégorie portant ce nom existe déjà. | A category with this name already exists. |  |
| FR-bbf767013b | error.conflict | TIGHT |  | Server errors | Server errors | Edited on another device. Showing the latest version. | Modifié sur un autre appareil. Affichage de la dernière version. | Changed on another device. Showing the latest version. |  |
| FR-f1fc0cffd8 | error.internal_error |  |  | Server errors | Server errors | The server encountered an error. Please try again. | Le serveur a rencontré une erreur. Veuillez réessayer. | The server encountered an error. Please try again. |  |
| FR-19614935a1 | error.invalid_apple_token |  |  | Server errors | Server errors | Sign in with Apple failed. Please try again. | La connexion avec Apple a échoué. Veuillez réessayer. | Sign in with Apple failed. Please try again. |  |
| FR-985c852028 | error.invalid_body |  |  | Server errors | Server errors | Please check your input. | Veuillez vérifier votre saisie. | Please check your input. |  |
| FR-068f0b9e23 | error.invalid_otp |  |  | Server errors | Server errors | Incorrect code. Try again. | Code incorrect. Réessayez. | Incorrect code. Try again. |  |
| FR-d90fce5cfa | error.invalid_refresh |  |  | Server errors | Server errors | Session expired. Please sign in again. | Session expirée. Veuillez vous reconnecter. | Session expired. Please sign in again. |  |
| FR-3559312533 | error.invalid_request | TIGHT |  | Server errors | Server errors | Missing device information. Please update the app and try again. | Informations sur l’appareil manquantes. Mettez à jour l’app et réessayez. | Device information is missing. Update the app and try again. |  |
| FR-a46cd022f5 | error.localPersistence |  |  | Server errors | Server errors | Could not save locally. Please try again. | Enregistrement local impossible. Veuillez réessayer. | Local save failed. Please try again. |  |
| FR-6e860bef78 | error.offline |  | LONG | Server errors | Server errors | You are offline. | Vous êtes hors ligne. | You are offline. |  |
| FR-defff0bde3 | error.otp_attempts_exceeded |  |  | Server errors | Server errors | Too many attempts. Request a new code. | Trop de tentatives. Demandez un nouveau code. | Too many attempts. Request a new code. |  |
| FR-c0a59afa0f | error.otp_expired |  |  | Server errors | Server errors | This code has expired. Request a new one. | Ce code a expiré. Demandez-en un nouveau. | This code has expired. Request a new one. |  |
| FR-953f4bbfc8 | error.rate_limited |  |  | Server errors | Server errors | Too many attempts. Try again later. | Trop de tentatives. Réessayez plus tard. | Too many attempts. Try again later. |  |
| FR-915bf4cf78 | error.refresh_attempt_completed |  |  | Server errors | Server errors | Session already updated. Please try again. | Session déjà mise à jour. Veuillez réessayer. | Session already updated. Please try again. |  |
| FR-5aca5f1e67 | error.refresh_attempt_conflict |  |  | Server errors | Server errors | Sign-in conflict. Please try again. | Conflit de connexion. Veuillez réessayer. | Sign-in conflict. Please try again. |  |
| FR-74f377f42c | error.refresh_expired |  |  | Server errors | Server errors | Session expired. Please sign in again. | Session expirée. Veuillez vous reconnecter. | Session expired. Please sign in again. |  |
| FR-5fd636d166 | error.token_reuse | TIGHT | LONG | Server errors | Server errors | Session invalidated for security. Please sign in again. | Session invalidée pour des raisons de sécurité. Veuillez vous reconnecter. | Session invalidated for security reasons. Please sign in again. |  |
| FR-8ef2bb3402 | error.unauthorized |  |  | Server errors | Server errors | Session expired. Please sign in again. | Session expirée. Veuillez vous reconnecter. | Session expired. Please sign in again. |  |
| FR-d6f59ede90 | error.unknown |  |  | Server errors | Server errors | Something went wrong. Please try again. | Une erreur s’est produite. Veuillez réessayer. | An error occurred. Please try again. |  |
| FR-edc32509fb | guest.deleteLocalData |  | LONG | Guest | Guest | Delete local data | Supprimer les données locales | Delete local data |  |
| FR-facf879678 | guest.deleteLocalDataConfirmMessage | TIGHT |  | Guest | Guest | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | Supprime définitivement toutes les entrées de temps, tâches, catégories, brouillons et données locales en attente sur cet appareil. Aucun compte n’est associé, il n’y a donc rien à synchroniser ni à récupérer. | Permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is associated, so there is nothing to sync or recover. |  |
| FR-e5533b9d44 | guest.deleteLocalDataConfirmTitle |  | LONG | Guest | Guest | Delete local data? | Supprimer les données locales ? | Delete local data? |  |
| FR-cc12f347dc | history.day.today |  | LONG | History | History | Today | Aujourd’hui | Today |  |
| FR-a222b83d0b | history.day.yesterday |  |  | History | History | Yesterday | Hier | Yesterday |  |
| FR-3907411998 | history.emptySubtitle |  |  | History | History | Your completed sessions will form a timeline here. | Vos sessions terminées formeront une chronologie ici. | Your finished sessions will form a timeline here. |  |
| FR-5bffc6f583 | history.emptyTitle |  | LONG | History | History | Nothing here yet | Rien ici pour le moment | Nothing here yet |  |
| FR-190099e93c | history.hasNotes |  | LONG | History | History | has notes | avec des notes | with notes |  |
| FR-8f15a3eaaf | history.inProgress |  |  | History | History | In progress | En cours | In progress |  |
| FR-3effa6d017 | history.logTime |  | LONG | History | History | Log time | Saisir du temps | Log time |  |
| FR-cdd039d138 | history.matching |  | LONG | History | History | matching | correspondant | matching |  |
| FR-bba0200517 | history.pull.offline |  | LONG | History | History | You're offline. Connect and try again. | Vous êtes hors ligne. Connectez-vous et réessayez. | You are offline. Sign in and try again. |  |
| FR-b08fc87ccf | history.search.clear |  | LONG | History | History | Clear search | Effacer la recherche | Clear search |  |
| FR-94563d999d | history.search.error.date | TIGHT |  | History | History | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | Vérifiez la date après « %@ ». Utilisez AAAA-MM-JJ, AAAA-MM-JJTHH:MM:SSZ ou HH:MM. | Check the date after "%@". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ or HH:MM. | « Exemple » |
| FR-190ab5c9e1 | history.search.error.duration | TIGHT |  | History | History | Check the duration in \"%@\". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | Vérifiez la durée dans « %@ ». Utilisez les unités d/h/m/s, p. ex. 1h, 90m, 2d5h (plus grande unité d’abord). | Check the duration in "%@". Use the d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | « Exemple » |
| FR-6b0b4de8a1 | history.search.error.empty |  |  | History | History | Missing value after \"%@\". | Valeur manquante après « %@ ». | Missing value after "%@". | « Exemple » |
| FR-5ba4b68789 | history.search.error.has | TIGHT |  | History | History | Check has:\"%@\". Use has:notes or has:category (negate with -has:). | Vérifiez has:« %@ ». Utilisez has:notes ou has:category (négation avec -has:). | Check has:"%@". Use has:notes or has:category (negate with -has:). | « Exemple » |
| FR-add4653fd2 | history.search.error.operator | TIGHT |  | History | History | Check \"%@\". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | Vérifiez « %@ ». Utilisez AND/OR entre les groupes ; les parenthèses et les qualificateurs niés (sauf -has:notes et -has:category) ne sont pas pris en charge. | Check "%@". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | « Exemple » |
| FR-ecf39b6a9f | history.search.error.quote | TIGHT |  | History | History | Unfinished quote. Close every \" and use \\\" or \\\\ inside phrases. | Guillemet non fermé. Fermez chaque \" et utilisez \\\" ou \\\\ dans les expressions. | Unclosed quote. Close each \" and use \\\" or \\\\ in expressions. |  |
| FR-a07c5380da | history.search.error.range | TIGHT |  | History | History | Check the range \"%@\". Use A..B, A..*, or *..B with the earlier bound first. | Vérifiez la plage « %@ ». Utilisez A..B, A..* ou *..B, borne la plus ancienne d’abord. | Check the range "%@". Use A..B, A..* or *..B, oldest bound first. | « Exemple » |
| FR-b1b1ee3189 | history.search.error.scope |  |  | History | History | Unknown field \"%@\". Use name, categories, or notes. | Champ inconnu « %@ ». Utilisez name, categories ou notes. | Unknown field "%@". Use name, categories or notes. | « Exemple » |
| FR-322bbec778 | history.search.error.time | TIGHT |  | History | History | Check the time in \"%@\". Use HH:MM or HH:MM:SS (00:00–23:59). | Vérifiez l’heure dans « %@ ». Utilisez HH:MM ou HH:MM:SS (00:00–23:59). | Check the time in "%@". Use HH:MM or HH:MM:SS (00:00–23:59). | « Exemple » |
| FR-21a955ca76 | history.search.error.unknown | TIGHT |  | History | History | Unknown qualifier \"%@\". Use in:, started:, ended:, duration:, or has:. | Qualificateur inconnu « %@ ». Utilisez in:, started:, ended:, duration: ou has:. | Unknown qualifier "%@". Use in:, started:, ended:, duration: or has:. | « Exemple » |
| FR-230d386c5e | history.search.hint | TIGHT |  | History | History | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | Exemple : morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes |  |
| FR-c07f9d608b | history.search.noResults |  | LONG | History | History | No matching entries | Aucune entrée correspondante | No matching entries |  |
| FR-c56290cb63 | history.search.noResults.subtitle |  |  | History | History | Try different words or dates. | Essayez d’autres mots ou dates. | Try other words or dates. |  |
| FR-e02914a2a7 | history.search.notesLabel |  |  | History | History | Notes: | Notes : | Notes: |  |
| FR-1162d938e5 | history.search.prompt |  |  | History | History | Search entries by name and category | Rechercher par nom et catégorie | Search by name and category |  |
| FR-c149ce73f8 | history.syncError.title |  | LONG | History | History | Sync failed | Échec de la synchronisation | Sync failed |  |
| FR-30c9592acd | history.tracked |  |  | History | History | tracked | suivi | tracked |  |
| FR-9330cc4f49 | insights.empty.today |  | LONG | Insights | Insights | Nothing tracked today yet. | Rien suivi aujourd’hui pour le moment. | Nothing tracked today yet. |  |
| FR-5c82c14d66 | insights.empty.week |  | LONG | Insights | Insights | Nothing tracked this week yet. | Rien suivi cette semaine pour le moment. | Nothing tracked this week yet. |  |
| FR-a3fd68a10e | insights.emptySubtitle |  |  | Insights | Insights | Patterns emerge after you have tracked a little time. | Des tendances apparaîtront après un peu de suivi. | Trends will appear after a bit of tracking. |  |
| FR-9ffb13166c | insights.emptyTitle |  | LONG | Insights | Insights | Nothing here yet | Rien ici pour le moment | Nothing here yet |  |
| FR-c330b98e64 | insights.footnote | TIGHT |  | Insights | Insights | An entry with several categories counts fully toward each. | Une entrée avec plusieurs catégories compte pleinement pour chacune. | An entry with several categories counts fully toward each one. |  |
| FR-eed5fb29d3 | insights.lens.activity |  |  | Insights | Insights | By activity | Par activité | By activity |  |
| FR-149c828fc2 | insights.lens.category |  |  | Insights | Insights | By category | Par catégorie | By category |  |
| FR-2759c668c0 | insights.noCategory |  |  | Insights | Insights | Without category | Sans catégorie | No category |  |
| FR-94ff171063 | insights.period.all |  | LONG | Insights | Insights | All time | Toute la période | All time |  |
| FR-da6fd680b9 | insights.period.today |  | LONG | Insights | Insights | Today | Aujourd’hui | Today |  |
| FR-5691d67444 | insights.period.week |  | LONG | Insights | Insights | This week | Cette semaine | This week |  |
| FR-17f712ec30 | logTime.cancel |  |  | Log Time sheet | Log Time sheet | Cancel | Annuler | Cancel |  |
| FR-ca4a7e10b0 | logTime.ends |  |  | Log Time sheet | Log Time sheet | Ends | Fin | End |  |
| FR-d4b6596246 | logTime.starts |  |  | Log Time sheet | Log Time sheet | Starts | Début | Start |  |
| FR-48e9acd091 | logTime.title |  | LONG | Log Time sheet | Log Time sheet | Log Time | Saisir du temps | Log time |  |
| FR-2ef4474d28 | manage.categories.add |  | LONG | Manage categories | Manage categories | Add category | Ajouter une catégorie | Add category |  |
| FR-cfe571b660 | manage.categories.editHint |  | LONG | Manage categories | Manage categories | Double-tap to edit. | Touchez deux fois pour modifier. | Double tap to edit. |  |
| FR-f15059a27d | manage.categories.emptySubtitle |  | LONG | Manage categories | Manage categories | Add one to tag your entries. | Ajoutez-en une pour étiqueter vos entrées. | Add one to tag your entries. |  |
| FR-d24bd17f3e | manage.categories.emptyTitle |  | LONG | Manage categories | Manage categories | No categories yet | Aucune catégorie pour le moment | No categories yet |  |
| FR-e92f52aa69 | manage.categories.loading |  | LONG | Manage categories | Manage categories | Loading categories… | Chargement des catégories… | Loading categories… |  |
| FR-f34f3b5f6b | manage.categories.rowA11y |  |  | Manage categories | Manage categories | Category | Catégorie | Category |  |
| FR-f777dc6829 | manage.categories.title |  |  | Manage categories | Manage categories | Categories | Catégories | Categories |  |
| FR-780e90ec5d | name.clear |  | LONG | Name picker | Name picker | Clear name | Effacer le nom | Clear name |  |
| FR-15490e78e9 | name.pickerNoMatchHint |  |  | Name picker | Name picker | No matches — Done will use “%@” as a new name. | Aucun résultat — OK utilisera « %@ » comme nouveau nom. | No results — OK will use "%@" as the new name. | « Exemple » |
| FR-3f5db2798c | name.pickerTitle |  |  | Name picker | Name picker | Choose name | Choisir un nom | Choose a name |  |
| FR-8f8a153e85 | notes.editorCounter |  |  | Notes | Notes | %d/2000 | %d/2000 | %d/2000 | 3 |
| FR-a0578abf6b | notes.editorPlaceholder |  |  | Notes | Notes | Dear diary... | Cher journal… | Dear diary… |  |
| FR-dda801e8f7 | notes.editorSubtitle | TIGHT |  | Notes | Notes | %@ • %d/2000 | %@ • %d/2000 | %@ • %d/2000 | « Exemple »; 3 |
| FR-202fed19cd | notes.stopDecisionDiscard |  | LONG | Notes | Notes | Discard Changes | Ignorer les modifications | Discard changes |  |
| FR-66a2346235 | notes.stopDecisionMessage | TIGHT | LONG | Notes | Notes | You have unsaved note changes. Review them before saving? | Vous avez des modifications de notes non enregistrées. Les vérifier avant d’enregistrer ? | You have unsaved note changes. Review them before saving? |  |
| FR-b515b2cce7 | notes.stopDecisionReview |  | LONG | Notes | Notes | Review Notes | Vérifier les notes | Review notes |  |
| FR-1b7c1109b2 | notes.stopDecisionTitle |  |  | Notes | Notes | Timer stopped | Minuteur arrêté | Timer stopped |  |
| FR-b78884b9dc | otp.codeHint |  | LONG | OTP entry | OTP entry | Double tap to edit | Touchez deux fois pour modifier | Double tap to edit |  |
| FR-6f03cf06d1 | otp.codeLabel |  | LONG | OTP entry | OTP entry | One-time code, %d digits | Code à usage unique, %d chiffres | One-time code, %d digits | 3 |
| FR-c3d767f694 | otp.resend |  | LONG | OTP entry | OTP entry | Resend code | Renvoyer le code | Resend code |  |
| FR-62178af31b | otp.resendCountdown |  | LONG | OTP entry | OTP entry | Resend code in %ds | Renvoyer le code dans %ds | Resend code in %ds | 45s |
| FR-ea7c4c01d7 | otp.sentTo |  |  | OTP entry | OTP entry | Enter the 6-digit code sent to %@ | Saisissez le code à 6 chiffres envoyé à %@ | Enter the 6-digit code sent to %@ | « Exemple » |
| FR-b4baa8be03 | otp.title |  | LONG | OTP entry | OTP entry | Enter Code | Saisissez le code | Enter the code |  |
| FR-5d5118c2e8 | planner.add |  | LONG | My Day planner | My Day planner | Add | Ajouter | Add |  |
| FR-eeaa98f369 | planner.blockedStart |  | LONG | My Day planner | My Day planner | Stop the timer first. | Arrêtez d’abord le minuteur. | Stop the timer first. |  |
| FR-f98c39a88c | planner.composerPlaceholder |  | LONG | My Day planner | My Day planner | Add a task | Ajouter une tâche | Add task |  |
| FR-9e9d00d15c | planner.createTitle |  | LONG | My Day planner | My Day planner | New task | Nouvelle tâche | New task |  |
| FR-eea82c3269 | planner.deleteRunning |  |  | My Day planner | My Day planner | You can't delete the running task | Impossible de supprimer la tâche en cours | Cannot delete the current task |  |
| FR-8d82acded8 | planner.editorTitle |  | LONG | My Day planner | My Day planner | Edit task | Modifier la tâche | Edit task |  |
| FR-f56ff90587 | planner.emptyHint |  | LONG | My Day planner | My Day planner | No tasks yet. Add one below. | Aucune tâche pour le moment. Ajoutez-en une ci-dessous. | No tasks yet. Add one below. |  |
| FR-ced0663813 | planner.inProgress |  |  | My Day planner | My Day planner | In progress | En cours | In progress |  |
| FR-4d8c983b97 | planner.markDone |  | LONG | My Day planner | My Day planner | Mark done | Marquer comme terminée | Mark as complete |  |
| FR-363c6a5eb1 | planner.nameTooLong |  |  | My Day planner | My Day planner | Name is too long (max %lld characters). | Le nom est trop long (%lld caractères max). | The name is too long (%lld characters max). | 72 |
| FR-2ce2df86c4 | planner.noMatch |  | LONG | My Day planner | My Day planner | No matches | Aucun résultat | No results |  |
| FR-be01709cd8 | planner.progressLabel | TIGHT | LONG | My Day planner | My Day planner | Done %1$d of %2$d | %1$d sur %2$d terminées | %1$d of %2$d completed | 2; 5 |
| FR-5c0b5892f9 | planner.reopen |  |  | My Day planner | My Day planner | Reopen | Rouvrir | Reopen |  |
| FR-d37dc513ac | planner.reorder |  | LONG | My Day planner | My Day planner | Reorder | Réorganiser | Reorder |  |
| FR-beb2e22937 | planner.save |  | LONG | My Day planner | My Day planner | Save | Enregistrer | Save |  |
| FR-2cd7669ad4 | planner.title |  | LONG | My Day planner | My Day planner | My Day | Ma journée | My Day |  |
| FR-124e747b34 | profile.account |  |  | Profile | Profile | Account | Compte | Account |  |
| FR-ffa8181ae2 | profile.categories |  |  | Profile | Profile | Categories | Catégories | Categories |  |
| FR-575f905287 | profile.enableSync |  | LONG | Profile | Profile | Enable sync | Activer la synchronisation | Enable sync |  |
| FR-4007b65211 | profile.eraseCancel |  |  | Profile | Profile | Cancel | Annuler | Cancel |  |
| FR-58cc1c8b4a | profile.eraseConfirm |  | LONG | Profile | Profile | Erase | Effacer | Erase |  |
| FR-b7511d112e | profile.eraseLocalData |  | LONG | Profile | Profile | Erase local data | Effacer les données locales | Erase local data |  |
| FR-e23cdbb062 | profile.eraseLocalDataConfirmMessage | TIGHT |  | Profile | Profile | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | Supprime définitivement toutes les catégories, entrées et données de synchronisation en attente sur cet appareil, et vous déconnecte. | Permanently deletes all categories, entries, and pending sync data on this device, and signs you out. |  |
| FR-eb41476b4d | profile.eraseLocalDataConfirmTitle |  | LONG | Profile | Profile | Erase local data? | Effacer les données locales ? | Erase local data? |  |
| FR-4baa757d07 | profile.guestFooter | TIGHT | LONG | Profile | Profile | Your history stays on this device until you enable sync. | Votre historique reste sur cet appareil jusqu’à l’activation de la synchronisation. | Your history stays on this device until sync is enabled. |  |
| FR-636b8b6076 | profile.lastSynced.ago | TIGHT | LONG | Profile | Profile | %@ ago | il y a %@ | %@ ago | « Exemple » |
| FR-28f98c10fc | profile.lastSynced.justNow |  |  | Profile | Profile | Less than a minute ago | Il y a moins d’une minute | Less than a minute ago |  |
| FR-0b5e5effaf | profile.onDevice |  |  | Profile | Profile | On This Device | Sur cet appareil | On this device |  |
| FR-2874855273 | profile.onDeviceFooter | TIGHT | LONG | Profile | Profile | Categories and time entries are stored on this device. Sync is optional. | Les catégories et les entrées de temps sont stockées sur cet appareil. La synchronisation est facultative. | Categories and time entries are stored on this device. Sync is optional. |  |
| FR-33740fd84a | profile.signOut |  | LONG | Profile | Profile | Sign Out | Se déconnecter | Sign out |  |
| FR-52aba68b84 | profile.syncError |  | LONG | Profile | Profile | Sync failed. Try again. | Échec de la synchronisation. Réessayez. | Sync failed. Try again. |  |
| FR-c41a48e550 | profile.syncNow |  | LONG | Profile | Profile | Sync now | Synchroniser | Sync |  |
| FR-be172b9f1e | profile.syncedSuccessfully |  |  | Profile | Profile | Synced successfully | Synchronisé avec succès | Synced successfully |  |
| FR-bce716e96a | profile.syncing |  | LONG | Profile | Profile | Syncing… | Synchronisation… | Syncing… |  |
| FR-d7ec272bbe | profile.title |  |  | Profile | Profile | Profile | Profil | Profile |  |
| FR-fbd2b09495 | profile.versionDebugSuffix |  |  | Profile | Profile | Debug | Debug | Debug |  |
| FR-d4f7a0706c | profile.versionInternalSuffix |  |  | Profile | Profile | Internal | Internal | Internal |  |
| FR-3d33347c9d | signOut.cancel |  |  | Sign-out | Sign-out | Cancel | Annuler | Cancel |  |
| FR-c7f558a037 | syncEnrollment.cancel |  |  | Enable-sync enrollment | Enable-sync enrollment | Cancel | Annuler | Cancel |  |
| FR-b5b9a73544 | syncEnrollment.error.cancelled |  | LONG | Enable-sync enrollment | Enable-sync enrollment | Sync setup was cancelled. | La configuration de la synchronisation a été annulée. | Sync setup was cancelled. |  |
| FR-3d59c314f8 | syncEnrollment.error.inProgress |  | LONG | Enable-sync enrollment | Enable-sync enrollment | Sync setup is already in progress. | La configuration de la synchronisation est déjà en cours. | Sync setup is already in progress. |  |
| FR-9b989814cb | syncEnrollment.error.noDataset |  |  | Enable-sync enrollment | Enable-sync enrollment | There is no on-device history to import. | Aucun historique sur l’appareil à importer. | No history on the device to import. |  |
| FR-0497e899f6 | syncEnrollment.error.preparation | TIGHT |  | Enable-sync enrollment | Enable-sync enrollment | Couldn’t prepare your account. Check your connection and try again. | Impossible de préparer votre compte. Vérifiez votre connexion et réessayez. | Cannot prepare your account. Check your connection and try again. |  |
| FR-82c8491962 | syncEnrollment.error.unavailable | TIGHT | LONG | Enable-sync enrollment | Enable-sync enrollment | Sync setup is unavailable. Try again. | La configuration de la synchronisation est indisponible. Réessayez. | Sync setup is unavailable. Try again. |  |
| FR-13aff19cc5 | syncEnrollment.message | TIGHT | LONG | Enable-sync enrollment | Enable-sync enrollment | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | Votre historique, vos catégories et vos tâches sur l’appareil sont ajoutés automatiquement à votre compte. Les données existantes du compte sont conservées. | Your history, categories, and tasks on the device are added to your account automatically. The account's existing data is kept. |  |
| FR-00e3b48de6 | syncEnrollment.preparing |  |  | Enable-sync enrollment | Enable-sync enrollment | Preparing your account… | Préparation de votre compte… | Preparing your account… |  |
| FR-9f5fbf1f84 | syncEnrollment.retry |  |  | Enable-sync enrollment | Enable-sync enrollment | Try again | Réessayer | Try again |  |
| FR-2c16744bbd | syncEnrollment.title |  | LONG | Enable-sync enrollment | Enable-sync enrollment | Enable sync | Activer la synchronisation | Enable sync |  |
| FR-f4d8cfaf55 | tab.history |  | LONG | App shell tabs | App shell tabs | History | Historique | History |  |
| FR-f0b550260b | tab.insights |  |  | App shell tabs | App shell tabs | Insights | Analyses | Insights |  |
| FR-7203ab8ec9 | tab.track |  |  | App shell tabs | App shell tabs | Track | Suivi | Track |  |
| FR-b84a203d7a | timer.chooserRecent |  |  | Track timer | Track timer | Recent | Récents | Recents |  |
| FR-4ef46914a7 | timer.compactRunning | TIGHT |  | Track timer | Track timer | %@, timer running | %@, minuteur en cours | %@, timer running | « Exemple » |
| FR-6d2f60dff0 | timer.compactStop |  | LONG | Track timer | Track timer | Stop and save timer | Arrêter et enregistrer le minuteur | Stop and save the timer |  |
| FR-cece4bd1ad | timer.idlePrompt |  |  | Track timer | Track timer | Enter an activity name to start | Saisissez une activité pour démarrer | Enter an activity to start |  |
| FR-b384e66478 | timer.namePlaceholder |  | LONG | Track timer | Track timer | What did you work on? | Sur quoi avez-vous travaillé ? | What did you work on? |  |
| FR-17db988f0d | timer.ready |  |  | Track timer | Track timer | Ready | Prêt | Ready |  |
| FR-bb6c065a94 | timer.recentsEmptyHint |  |  | Track timer | Track timer | Activities you track will appear here. | Les activités suivies apparaîtront ici. | Tracked activities will appear here. |  |
| FR-c18fddff44 | timer.running |  |  | Track timer | Track timer | Running | En cours | In progress |  |
| FR-e6574866f9 | timer.saved |  | LONG | Track timer | Track timer | Saved | Enregistré | Saved |  |
| FR-281d7a3082 | timer.saving |  | LONG | Track timer | Track timer | Saving… | Enregistrement… | Saving… |  |
| FR-99efc85026 | timer.selectActivity |  | LONG | Track timer | Track timer | Select %@ | Sélectionner %@ | Select %@ | « Exemple » |
| FR-31ad8bd7b7 | timer.start |  | LONG | Track timer | Track timer | Start | Démarrer | Start |  |
| FR-4f7fc36f2b | timer.startConfirm |  | LONG | Track timer | Track timer | Confirm start time | Confirmer l’heure de début | Confirm start time |  |
| FR-8e6b0d7f2f | timer.startEditorTitle |  | LONG | Track timer | Track timer | Start time | Heure de début | Start time |  |
| FR-485edb5e9a | timer.startForward15 |  |  | Track timer | Track timer | Move start 15 minutes later | Retarder le début de 15 minutes | Delay the start by 15 minutes |  |
| FR-46ff8d8fb2 | timer.startForward30 |  |  | Track timer | Track timer | Move start 30 minutes later | Retarder le début de 30 minutes | Delay the start by 30 minutes |  |
| FR-233ad8b3c7 | timer.startToday |  | LONG | Track timer | Track timer | Today | Aujourd’hui | Today |  |
| FR-64386aa075 | timer.startYesterday |  |  | Track timer | Track timer | Yesterday | Hier | Yesterday |  |
| FR-7d2dfe21c9 | timer.startedAt |  |  | Track timer | Track timer | Started %@ | Début : %@ | Start: %@ | « Exemple » |
| FR-4ed0277a94 | timer.startedYesterday |  |  | Track timer | Track timer | Started yesterday %@ | Début hier : %@ | Started yesterday: %@ | « Exemple » |
| FR-248b293519 | timer.stop |  | LONG | Track timer | Track timer | Stop | Arrêter | Stop |  |
| FR-9c6b72edcf | timer.stopHint |  |  | Track timer | Track timer | Stops the timer and saves the entry | Arrête le minuteur et enregistre l’entrée | Stops the timer and saves the entry |  |
| FR-ada20e4cf1 | track.resumeDormant |  | LONG | App shell | App shell | Resume %@ | Reprendre %@ | Resume %@ | « Exemple » |
| FR-b8c0ee465b | undo.notSelected |  |  | App shell | App shell | Not selected | Non sélectionné | Not selected |  |
| FR-24bd6b3b3f | undo.selected |  | LONG | App shell | App shell | Selected | Sélectionné | Selected |  |
| FR-8606e4e57f | undo.selectedPosition |  |  | App shell | App shell | Selected, %d of %d | Sélectionné, %d sur %d | Selected, %d of %d | 3; 3 |
| FR-23e70cacf6 | validation.email.prefix |  |  | Validation | Validation | Email must | L’e-mail doit | The email must |  |
| FR-be83665cfb | validation.email.rule.invalid |  |  | Validation | Validation | be a valid email address | être une adresse e-mail valide | be a valid email address |  |
| FR-f6a94cf648 | validation.email.rule.tooLong |  | LONG | Validation | Validation | be at most 254 characters | comporter 254 caractères au maximum | be at most 254 characters |  |
| FR-6da6d1a100 | validation.emailEmpty |  |  | Validation | Validation | Email is required. | L’e-mail est requis. | Email is required. |  |
| FR-9c97161577 | validation.otp.prefix |  | LONG | Validation | Validation | Code must | Le code doit | The code must |  |
| FR-75332e4b27 | validation.otp.rule.invalid |  | LONG | Validation | Validation | be a 6-digit code | être un code à 6 chiffres | be a 6-digit code |  |
| FR-c82ea0d961 | validation.otpEmpty |  |  | Validation | Validation | Enter the code. | Saisissez le code. | Enter the code. |  |
| FR-976d69f979 | welcome.continueWithEmail |  |  | Welcome/guest | Welcome/guest | Continue with Email | Continuer avec un e-mail | Continue with email |  |
| FR-59c8832cae | welcome.guestAction |  |  | Welcome/guest | Welcome/guest | Continue without an account | Continuer sans compte | Continue without an account |  |
| FR-94f6584adc | welcome.syncOptionalNote | TIGHT | LONG | Welcome/guest | Welcome/guest | An account is only needed to sync across devices. | Un compte est uniquement nécessaire pour synchroniser vos appareils. | An account is only needed to sync your devices. |  |
| FR-550f96e3ff | welcome.tagline |  |  | Welcome/guest | Welcome/guest | Personal time tracker. | Suivi du temps personnel. | Personal time tracking. |  |
