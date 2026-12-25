# Solitaire

A free Klondike solitaire game for iPhone. No ads, no in-app purchases, no
account, no tracking. It exists because every solitaire in the App Store
interrupts the game with something.

## Features

- Klondike with draw 1 or draw 3 (Settings)
- Tap a card to send it to the best legal spot, or drag it where you want
- Unlimited undo, and redo of what was undone until the next move
- Move counter and timer; the clock pauses in the background and while
  Settings are open, and can be turned off for untimed games (no time bonus,
  no best time)
- Scoring: none, standard (Windows-style points with a time bonus) or Vegas
  ($52 per game, $5 per card on a foundation, limited passes through the
  stock, optional balance carried between games)
- Statistics per draw mode and overall: games played and won, win rate, best
  time, fewest moves, current and longest win streak (Settings → Statistics);
  abandoning a started game counts as a loss
- Best scores: the ten highest standard-scored wins per draw mode and overall,
  each with its date, time, moves and deal number (Settings → Statistics →
  Best Scores); Vegas wins are not ranked, since every one pays $208
- Cards fly between piles, turn over and are dealt from the stock; a bouncing
  cascade celebrates the win; haptic feedback on moves, refused moves and the
  win (Settings → Play → Haptics); sound effects for a draw, a card put down
  or turned over, an undo and the win, off by default, muted in silent mode
  and mixed with other apps' music (Settings → Play → Sound effects)
- Left-handed layout: stock and waste on the right of the top row, under the
  left thumb (Settings → Play)
- Accessibility: full VoiceOver play (every card and pile is described, and
  each card offers its legal moves as actions, so no drag is needed), Dynamic
  Type on the toolbar and settings, Reduce Motion, a high-contrast card style
  with Increase Contrast, a four-colour deck and large print (Settings → Cards)
- Three card-back designs and four table colours (Settings → Cards)
- The current game resumes when you reopen the app
- "Finish" button once every card is face up, or finish automatically
  (Settings → Finish automatically)
- Hint button: highlights a useful move (a card to a foundation, a run that
  uncovers a face-down card, a waste card to the tableau, then the draw), or
  says that no useful move is left
- Deal numbers: every deal has a number (Settings → Deal) to share or type
  in to play that deal; "Replay This Deal" in the new-game dialog starts the
  same deal over
- Winnable deals only (Settings → Rules): new games are dealt until a solver
  finds a way to win them
- English, Dutch, French (Canada), German, Italian, Japanese, Korean,
  Portuguese (Brazil), Simplified Chinese and Spanish, following the
  language set on the device

## Devices

iPhone in portrait and landscape, iPad in every orientation, including Split
View and Stage Manager windows: the cards take the width of the board unless
its height is the tighter limit, as in landscape, and then the board is
centred. With a hardware keyboard, ⌘Z undoes, ⇧⌘Z redoes, ⌘N starts a new
game (asking first when a started game would be lost) and the space bar
draws; hold ⌘ on an iPad to see them.

## Requirements

- iOS 17 or later
- Xcode 27 or later to build (CI and the snapshot images use Xcode 27.2)
- [xcodegen](https://github.com/yonaskolb/XcodeGen) to regenerate the project
  (`brew install xcodegen`)
- [SwiftLint](https://github.com/realm/SwiftLint) and
  [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) for `make lint`
  (`brew install swiftlint swiftformat`)

## Building

```sh
xcodegen generate            # only after changing project.yml or adding files
open Solitaire.xcodeproj     # then run the Solitaire scheme on a simulator
```

From the command line:

```sh
xcodebuild build -project Solitaire.xcodeproj -scheme Solitaire \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## App icon and launch screen

The icon is two cards on the felt: the stock face down and a heart turned
over. `Design/AppIcon.svg` is the artwork; its colours are CSS variables at
the top of the file, and `Design/render_icons.swift` renders the light icon
and, with the background left clear for the system's own gradient, the dark
and the grey tinted icons into the asset catalog:

```sh
swift Design/render_icons.swift     # after editing Design/AppIcon.svg; commit the PNGs
```

The launch screen is the felt alone, from the same `Felt` colour asset the
board paints, so the game appears without a flash. `AppIconTests` and
`LaunchScreenTests` check the icon set and that the three greens agree.

## Sound effects

The five recordings are from Kenney's [Casino Audio](https://kenney.nl/assets/casino-audio)
(CC0, `Design/Sounds/License.txt`). The originals stay unchanged in
`Design/Sounds`; iOS cannot play Ogg, so a script converts them to AAC in the
app's resources, named after their `SoundEffect` case (needs ffmpeg):

```sh
Design/Sounds/convert_sounds.sh     # after changing a sound; commit the .m4a files
```

## Languages

The app is in English, Dutch (`nl`), French (Canada), German (`de`),
Italian (`it`), Japanese (`ja`), Korean (`ko`), Portuguese (Brazil) (`pt-BR`),
Simplified Chinese (`zh-Hans`) and Spanish (`es`, Latin American, which Spain
reads too). Every string the player reads or
VoiceOver speaks is in the String Catalog `Solitaire/Resources/Localizable.xcstrings`:
SwiftUI looks up the literals in `Text`, `Button`, `Toggle` and the like by
themselves, and text built in code goes through `String(localized:)`. The
compiler records every such string as it builds (`SWIFT_EMIT_LOC_STRINGS`), and
building in Xcode adds new ones to the catalog. From the command line:

```sh
make strings          # add the strings the code uses to the catalog, mark unused ones stale
make check-strings    # fail if the catalog is behind the code, as CI checks it
```

`LocalizableCatalogTests` fails until every key is translated into every
language of the catalog, with every plural form and the same arguments as the
English, and no key is stale. Card, suit and mode names live in the app
(`DisplayNames.swift`), not in the engine. A card has a second form for use
inside a sentence, one key per rank with the suit as argument
(`card.<rank>.inSentence`), because French says "le sept de cœur" where English
says "seven of hearts".

The App Store text is under `AppStore/metadata/<locale>/`, one file per App
Store Connect field (the layout fastlane deliver reads); `AppStoreMetadataTests`
checks every locale there has every field within the store's length limits, and
that the store and the app have the same languages. `LocalizationUITests`
launches the app in French to prove the lookup path; the catalog tests check
the content of every language. Portuguese and Simplified Chinese also have
targeted AX XXXL layout checks.

One localisation per language serves every region: iOS gives a player in
France, Belgium or Switzerland the `fr-CA` strings, not English. Add a regional
variant only when the wording has to differ.

### Adding a language

1. Look up the language's plural categories (Unicode CLDR) in
   `pluralCategories` in `SolitaireTests/LocalizableCatalogTests.swift`; add
   them if the language is not there.
2. In Xcode, open `Localizable.xcstrings`, add the language (+ under the
   language list) and translate every key, every plural form included. Keep
   the arguments: `%1$@` may move in the sentence but not change type.
3. Run `xcodegen generate` (it reads the languages from the catalog into
   `knownRegions`) and commit the project with the catalog.
4. Add `AppStore/metadata/<locale>/` with every field the `en-US` folder has,
   translated, under App Store Connect's locale code (`de-DE`, `es-ES`, `ja`,
   `zh-Hans`, …; `AppStoreMetadataTests` lists them). Translate the privacy
   policy as `PRIVACY.<locale>.md`, point `privacy_url` at it, add it to
   `privacyPolicies` in `AppStoreMetadataTests` and link it from `PRIVACY.md`.
   From the second version on, add `release_notes.txt` too.
5. Run the unit tests (`LocalizableCatalogTests`, `AppStoreMetadataTests`),
   then look at the app in the language (scheme option *App Language*, or
   `-AppleLanguages "(<language>)"`): the board, Settings, Statistics and the
   win panel, at a large text size too, since some languages run longer.
   `Scripts/screenshots.sh` takes the new locale's screenshots by itself.
6. Record the terms chosen (stock, waste, foundation, draw, score) in the
   wiki's Languages notes, as for French, so later strings stay consistent.

## Releasing

A release is a tag. Pushing `v<MARKETING_VERSION>` (the version in
`project.yml`, three numbers, such as `v1.0.0`) on a commit of `main` whose CI
passed runs `.github/workflows/release.yml`: it archives the app in Release,
signs it with the App Store Connect API key and uploads it, and the build
appears in TestFlight. The build number is the workflow's run number, so it
grows with every upload; upload only through the workflow, or a build made in
Xcode can take a number the workflow will reach later.

```sh
# after bumping MARKETING_VERSION in project.yml (xcodegen generate) and merging it
git tag v1.0.0 origin/main && git push origin v1.0.0
```

The workflow needs four repository secrets:

| Secret | What it is |
| --- | --- |
| `APP_STORE_CONNECT_API_KEY` | The `.p8` key file's contents (App Store Connect, Users and Access, Integrations; role Admin, which cloud-managed signing needs). |
| `APP_STORE_CONNECT_KEY_ID` | The key's ID. |
| `APP_STORE_CONNECT_ISSUER_ID` | The issuer ID shown above the keys. |
| `APPLE_TEAM_ID` | The team ID (Membership details in the developer account). |

Before the first upload, the app record must exist in App Store Connect, with
the bundle ID `quebec.spe.Solitaire`.

The store listing is under `AppStore/metadata/`: name, subtitle, description,
keywords, promotional text, privacy policy and support URLs per language, and
the copyright and category, in fastlane deliver's layout. `Scripts/upload-listing.sh`
uploads it with the age rating (`AppStore/age_rating.json`), the review
information and the screenshots (`AppStore/Deliverfile`; see "Submitting to
the App Store"). From the second version on, each language gets
a `release_notes.txt` for the version; the first version takes none.
`AppStoreMetadataTests` checks the fields and their length limits. The privacy
policy is `PRIVACY.md` (`PRIVACY.fr-CA.md` in French, `PRIVACY.es.md` in
Spanish, `PRIVACY.de.md` in German, `PRIVACY.it.md` in Italian,
`PRIVACY.ja.md` in Japanese, `PRIVACY.ko.md` in Korean,
`PRIVACY.pt-BR.md` in Portuguese, `PRIVACY.zh-Hans.md` in Simplified Chinese
and `PRIVACY.nl.md` in Dutch).

Privacy: `Solitaire/Resources/PrivacyInfo.xcprivacy` declares no tracking and
no data collected, and the one API Apple asks a reason for, `UserDefaults`
(settings the app keeps for itself). In App Store Connect the App Privacy
answer is "Data Not Collected". `PrivacyManifestTests` fails if the code starts
using another API that needs a reason before the manifest declares it.

Screenshots: `Scripts/screenshots.sh` runs `ScreenshotUITests` on the 6.9-inch
iPhone and the 13-inch iPad simulators (iOS 26.5), the two sizes App Store
Connect requires, in every store language, with the status bar at 9:41, and
writes `AppStore/screenshots/<locale>/`. Run it before a release; the images
are not committed. The test skips in normal runs.

### Submitting to the App Store

The workflow stops at TestFlight. `Scripts/upload-listing.sh` uploads the
listing and can submit it for review; what the App Store Connect API cannot
set is done in App Store Connect. Once, before the first release:

1. In Certificates, Identifiers & Profiles, register the explicit App ID
   `quebec.spe.Solitaire` under the team the project signs with
   (`DEVELOPMENT_TEAM` in `project.yml`); no capabilities.
2. In App Store Connect, Apps, +, New App: iOS, the name in
   `AppStore/metadata/en-US/name.txt`, primary language English (U.S.), that
   bundle ID, any SKU (`solitaire`). Names are unique across the store, the
   other languages' names too: if one is taken, choose another and change
   that `name.txt` (and the privacy policy that names the app). In Business,
   accept any pending agreement; a free app needs no paid-apps agreement.
3. Create the API key (role Admin) and set the four secrets above, for example
   `gh secret set APP_STORE_CONNECT_API_KEY < AuthKey_<id>.p8`. The `.p8` can
   be downloaded only once: keep it, the listing upload needs it too.
4. App Information: content rights, the app contains third-party content (the
   CC0 sounds) and has the rights to it.
5. App Privacy: the privacy policy URL (`privacy_url.txt`; the field is on this
   page, per language), then "Data Not Collected", and Publish.
6. Pricing and Availability: free, in every territory except China mainland. Apple requires games there
   to have a Chinese game approval number and supporting documents, which this app does not have. In Business, the EU
   Digital Services Act trader status: an individual who sells nothing
   declares themselves a non-trader.

Each release:

1. Bump `MARKETING_VERSION`, run `xcodegen generate`, and from the second
   version add `release_notes.txt` in every language; merge, and wait for CI
   on `main`.
2. Tag and push (above). The build appears in TestFlight after processing.
   Export compliance is answered by `ITSAppUsesNonExemptEncryption` in
   `project.yml`, so no question is asked. Install it from TestFlight on a
   device and play a game.
3. Run `Scripts/screenshots.sh`, then upload the listing:

   ```sh
   Scripts/upload-listing.sh ~/path/to/AuthKey_<KEYID>.p8 <issuer id>
   ```

   It installs fastlane under `build/bundle` (Ruby and Bundler from Homebrew;
   fastlane's usage reporting is off), creates or edits the version
   `MARKETING_VERSION`, and uploads, for every language, the name, subtitle,
   privacy policy URL, promotional text, description, keywords, support URL,
   What's New and the screenshots, plus category, copyright, age rating (4+:
   every answer None or No; Vegas scoring has no wagering and no money, so it
   is not simulated gambling) and the review notes. deliver shows a preview
   and asks before uploading. The review contact details stay out of the
   repository: set `REVIEW_FIRST_NAME`, `REVIEW_LAST_NAME`, `REVIEW_PHONE`
   (`+` and the country code first) and `REVIEW_EMAIL`. App Store Connect
   refuses a version's first upload without all four; later, an unset one is
   not sent, so the stored value stays. A new question in Apple's age-rating
   questionnaire also fails the upload until `AppStore/age_rating.json`
   answers it (the error names the attribute).
4. On the version page, choose the TestFlight build.
5. Run the upload again with `--submit` (or Add for Review, then Submit to App
   Review). The version is released by hand after approval. A rejection comes
   back in App Store Connect with the guideline it cites. A listing fix is
   resubmitted as it is; a fix to the app needs a new version (`1.0.1`), since
   its tag is what uploads a build and the rejected version's tag already
   exists.

## Layout

| Path | What it is |
| --- | --- |
| `SolitaireKit/` | Swift package with the game engine: cards, deal, rules, moves, undo, win detection. No UI, no Apple frameworks. |
| `Solitaire/` | The SwiftUI app: views, view model, settings, persistence. |
| `SolitaireTests/` | Unit tests for the app layer (view model, settings, stores, layout metrics). |
| `SolitaireUITests/` | XCUITests that play the game through the accessibility tree. |
| `SolitaireSnapshotTests/` | Image comparisons of the cards, the board (also at three screen sizes in both orientations), the win panel and Settings against the PNGs in `__Snapshots__`. |
| `Design/` | The app icon's source artwork (`AppIcon.svg`) and the script that renders the icon variants from it. |
| `AppStore/metadata/` | App Store name, subtitle, description, keywords, promotional text and URLs, per store language, plus copyright and category. |
| `AppStore/ExportOptions.plist` | How the release workflow signs and uploads the archive. |
| `PRIVACY.md`, `PRIVACY.fr-CA.md`, `PRIVACY.es.md`, `PRIVACY.de.md`, `PRIVACY.it.md`, `PRIVACY.ja.md`, `PRIVACY.ko.md`, `PRIVACY.pt-BR.md`, `PRIVACY.zh-Hans.md`, `PRIVACY.nl.md` | The privacy policy the App Store listing links to. |
| `Scripts/string-catalog.sh` | Syncs or checks the String Catalog against the strings the compiler extracted (`make strings`, `make check-strings`). |
| `Scripts/coverage.sh` | Line coverage as a table: the engine's, with its minimum (`make coverage`), or the app's from a test result bundle. CI puts both in the job summary. |
| `Scripts/archive-testflight.sh` | The ad hoc signed archive `mactest run testflight` uploads to TestFlight for internal testers (`make testflight`); its tests run with `make test-scripts`. |
| `Scripts/screenshots.sh` | Takes the App Store screenshots (see Releasing). |
| `Scripts/upload-listing.sh`, `AppStore/Deliverfile` | Uploads the App Store listing with fastlane deliver (see Releasing). |
| `project.yml` | xcodegen definition of the Xcode project. |
| `.swiftformat`, `.swiftlint.yml`, `Makefile` | Formatting and lint rules; `make lint` checks, `make format` rewrites. |
| `.github/workflows/ci.yml` | Lints and runs the package tests, with their coverage minimum, on every PR and push to `main`; on pushes to `main` only, for now, it also runs the simulator and snapshot tests, checks the String Catalog and reports the app's coverage. |
| `.github/workflows/release.yml` | On a version tag, archives the app and uploads it to TestFlight. |

## Testing

```sh
# Formatting and lint, as CI checks them; `make format` rewrites what SwiftFormat can fix
make lint

# The shell scripts' tests, over a stub xcodebuild (CI runs them in its lint job)
make test-scripts

# Engine, fast, no simulator needed
cd SolitaireKit && swift test

# Engine line coverage per file; fails below the minimum CI enforces (Scripts/coverage.sh)
make coverage

# Generated project up to date with project.yml (brew install xcodegen)
make check-project

# The app on the simulators, as CI runs it on main. Each target overrides its destination with
# SIMULATOR, IPAD_SIMULATOR or SNAPSHOT_SIMULATOR (make ui SIMULATOR='platform=iOS Simulator,name=iPhone 17 Pro')
make build          # the app and its test targets, no test run
make unit           # SolitaireTests on an iPhone
make check-strings  # the String Catalog matches the code
make snapshot       # SolitaireSnapshotTests, on the simulator the images were recorded on
make ui             # SolitaireUITests on an iPhone
make ipad           # LayoutUITests and KeyboardUITests again on an iPad
make app-coverage   # the app's coverage from the unit, snapshot and UI runs
```

For deterministic runs, launch with `--ui-testing` (in-memory storage, fresh
settings). Together with it, `-seed <number>` fixes the deal,
`-drawMode 1|3` sets the draw mode, `-scoringMode 0|1|2` sets the scoring
(none, standard, Vegas), `-winnableDealsOnly 1` turns the solver check on
and `-position completable|oneMoveFromCompletable|deadlocked`
starts from a fixed board instead of a deal (see `FixturePosition`); a normal
launch ignores them all.

### Snapshot tests

`SolitaireSnapshotTests` renders the views with
[swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing)
and compares them pixel for pixel (within a small tolerance) with the PNGs
committed under `SolitaireSnapshotTests/__Snapshots__`: every card face and
the back in each card style (large print too), every card back on every
table colour, the board at the deal, mid-game with a lifted run, mid-game in
large print and left-handed with a fanned waste, the win panel and the
Settings screen, in light and dark mode, and the board at the iPhone SE, iPhone Pro Max and iPad Pro sizes in both
orientations (`LayoutSnapshotTests`, light mode, drawn at those sizes on the
same simulator). The images are recorded on the iPhone 17 simulator running
iOS 27.2 with Xcode 27.2, the ones CI uses; on any other simulator the tests
skip, since the screen size would not match.

After a deliberate change to how something looks, re-record and commit the
new images:

```sh
make record-snapshots
```

It rewrites the PNGs in place, then runs the snapshot tests against them.
Review the changed PNGs before committing them. Each target leaves its result
bundle in `build/results/` and the failed snapshots with their diffs in
`build/snapshot-failures/`. When a
snapshot fails on CI, the failed image and a diff are uploaded as the
`snapshot-failures` artifact of the run.

## Licence

GPL-3.0, see `LICENSE`. The sound effects are Kenney's, under CC0 (see Sound
effects).
