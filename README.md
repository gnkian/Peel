<p align="center">
  <img src="Docs/assets/peel-logo.png" alt="Peel logo" width="88" />
</p>

# Peel

A free & open-source iOS & iPadOS application for reviewing Instagram follower relationships, built in SwiftUI.

Peel compares follower and following lists from Instagram data exports, helping users manually review their connections while keeping their review progress on-device.

## Interface

<p align="center">
  <img src="Docs/assets/review.png" width="250" alt="Review dashboard" />
  <img src="Docs/assets/unfollowers.png" width="250" alt="Unfollowers" />
  <img src="Docs/assets/followers.png" width="250" alt="Followers" />
</p>

<p align="center">
  <img src="Docs/assets/mutual.png" width="250" alt="Mutual connections" />
  <img src="Docs/assets/menu.png" width="250" alt="Menu" />
  <img src="Docs/assets/safetylimits.png" width="250" alt="Safety Limits" />
</p>

<p align="center">
  <img src="Docs/assets/ipad.png" width="700" alt="iPad interface" />
</p>

## Table of Contents

- [Interface](#interface)
- [Why to choose Peel](#why-to-choose-peel)
- [Features](#features)
- [Installation](#installation)
- [Getting started with Xcode](#getting-started-with-xcode)
- [Demo (Recruiters): Try the sample lists](#demo-try-the-sample-lists)
- [Safety Limits](#safety-limits)
- [Technologies](#technologies)
- [Testing and verification](#testing-and-verification)
- [Privacy](#privacy)
- [Documentation](#documentation)
- [An Honest Project reflection](#an-honest-project-reflection)
- [License](#license)
- [FAQ](#faq)


## Why to choose Peel

Many follower-management tools rely on automated account actions, unofficial integrations or external services that process personal relationship data.

Peel takes a different approach: local data analysis combined with guided manual review.

| Capability | Peel | Automation-based tools |
|---|---|---|
| Relationship analysis | Imported Instagram exports | May retrieve account data directly |
| Follow and unfollow actions | Performed manually | May execute automatically |
| Relationship data processing | On-device | May involve remote servers |
| Background account actions | None | May execute without user interaction |
| Password collection | No native password-entry form | Depends on implementation |
| User control | Individual account decisions | May support automated bulk actions |

### The safest approach possible

Peel deliberately avoids automated following and unfollowing, background account actions and private account-action APIs.

Its guided review workflow opens individual Instagram profiles and allows users to decide whether to take action themselves.

By avoiding automated account actions, Peel reduces exposure to risks specifically associated with automation-based follower-management tools, including automated activity detection and account restrictions.

The application also avoids requiring users to upload their complete relationship graph to a dedicated tracking backend.

Configurable Safety Limits help pace daily profile reviews, with saved daily usage and warnings when the selected allowance is reached. These are Peel review limits, not Instagram action limits or a guarantee of account safety.

These design choices reduce specific risks efficiently near almost impossible to get restricts, but do not guarantee protection against account restrictions or suspension. Instagram may still apply activity limits, security challenges or other enforcement measures.

Users remain responsible for their account activity.
Peel attempts to select the safest approach possible.

## Features

- Instagram data export import.
- Follower and following relationship comparison.
- Mutual and non-mutual relationship lists.
- Search, sorting, filtering and exclusions. Excluded accounts are skipped in all three review tabs and remain accessible through the All and Excluded filters.
- Guided manual profile review.
- Persistent review progress.
- Configurable daily Safety Limits and offline Safety Guidelines with official Instagram resource links.
- Checks for newer GitHub releases at startup and through Menu → About → Check for Updates, with manual installation only.
- Private profile-photo caching, with storage size and confirmed clearing in Menu → Reset Data.
- JSON backup and restoration.
- Bundled sample lists imported into the normal workspace through the Debug menu.
- Native iPhone and iPad layouts.

The **Mass Unfollow** feature is a guided manual review workflow, not an automated unfollowing mechanism.

## Installation

### Download Peel

Download the latest IPA

<p align="center">
  <a href="https://github.com/gnkian/Peel/releases/latest"><img src="https://img.shields.io/badge/Download-IPA-F97316?style=for-the-badge&logo=apple&logoColor=white" alt="Download IPA" /></a>
</p>

### Import repository to your prefered Signing Tool

```text
https://raw.githubusercontent.com/gnkian/Peel/main/altstore.json
```

### Free Sideloading (Requires refreshing every 7 days)
Computer Installation (Easiest)

<p align="center">
  <a href="https://altstore.io/"><img src="https://img.shields.io/badge/Install_with-AltStore-5BCE86?style=for-the-badge&logo=altstore&logoColor=white" alt="Install with AltStore" /></a>
  <a href="https://sideloadly.io/"><img src="https://img.shields.io/badge/Install_with-Sideloadly-3478F6?style=for-the-badge" alt="Install with Sideloadly" /></a>
</p>

Don't have a computer? (More technical)

<p align="center">
  <a href="https://sideinstaller.net/"><img src="https://img.shields.io/badge/Install_with-SideInstaller-8250DF?style=for-the-badge" alt="Install with SideInstaller" /></a>
</p>

### Premium Sideloading (Does not require refresh up to a year)

Have a Certificate? 

<p align="center">
  <a href="https://flarestore.app/signer/"><img src="https://img.shields.io/badge/Sign_with-FlareStore-F97316?style=for-the-badge" alt="Sign with FlareStore" /></a>
  <a href="https://rustsign.com/"><img src="https://img.shields.io/badge/Sign_with-RustSign-B7410E?style=for-the-badge" alt="Sign with RustSign" /></a>
</p>

### Requirements

- iPhone or iPad.
- iOS/iPadOS 17.0 or later as the application's deployment target.
- A compatible signing and installation method.
- Access to the release IPA.

### AltStore Classic

1. Download the Peel IPA.
2. Install AltStore Classic and configure AltServer using the official instructions.
3. Transfer the IPA to your device.
4. Open AltStore and navigate to **My Apps**.
5. Tap **+** and select the Peel IPA.
6. Complete signing and installation.

Use AltStore Classic rather than AltStore PAL for individual IPA installation.

[AltStore website](https://altstore.io/)

### Sideloadly

1. Install Sideloadly on macOS or Windows.
2. Download the Peel IPA.
3. Connect your iPhone or iPad to your computer.
4. Open Sideloadly and select your device.
5. Load the IPA and configure signing.
6. Start the installation.
7. Complete any required developer trust or Developer Mode setup.

[Sideloadly website](https://sideloadly.io/)

### SideInstaller

1. Follow the official SideInstaller setup instructions for your iOS version.
2. Download the Peel IPA and save it to Files.
3. Open SideInstaller.
4. Select its custom IPA installation option.
5. Choose the downloaded IPA and complete installation.

[SideInstaller website](https://sideinstaller.net/)

### Known free Installation limitations

- Free Apple Account signing typically requires renewal every seven days.

### FlareStore

1. Download the Peel IPA and save it to Files.
2. Open the [FlareStore Web Signer](https://flarestore.app/signer/).
3. Select the Peel IPA, your `.p12` certificate and matching `.mobileprovision` profile.
4. Enter the certificate password if required, then select **Sign Application**.
5. Follow the signer's installation instructions on your device.

### RustSign

For certificates managed through RustSign:

1. Download the Peel IPA and save it to Files.
2. Open [RustSign](https://rustsign.com/) and follow its Discord link.
3. Use `/forge` in the bot channel to open your signing dashboard.
4. Select **Upload App** and provide the Peel IPA.
5. Follow the bot's signing and installation instructions for your registered device.


## Getting started with Xcode

The simulator is the recommended environment for technical evaluation.

1. Clone or download the repository.
2. Open `Peel.xcodeproj` in Xcode.
3. Select the shared **Peel** scheme.
4. Choose an iPhone or iPad simulator.
5. Press **⌘R** to build and run.

No third-party package installation, API keys or backend configuration is required.

## Demo: Try the sample lists

### Are you a Recruiter?

For initial evaluation, use the bundled sample lists rather than a personal Instagram data export. No Instagram account is required to import the lists and explore relationship analysis.

1. Open Peel and select **Menu**.
2. Tap the application **Version** five times.
3. Dismiss the **Debug mode activated** popup, then open **Debug** below Version.
4. Select **Load Sample Lists**.
5. Read the replacement warning. If you have existing data, export a backup from **Menu → Backup** before continuing. Select **I Have Backed Up** to confirm, or **Cancel** to leave your data unchanged.
6. Explore **Review**, **Unfollowers**, **Followers** and **Mutual** using the normal interface.

The bundled archive contains 100 public company handles with fictional relationships:

- 20 mutual connections.
- 60 accounts that do not follow back.
- 20 followers you do not follow back.

Sample lists are an imported preset in the normal workspace, not a separate Demo Mode. Loading them replaces your current lists and exclusions and resets your review progress. Your Instagram login, Safety Limits settings and daily usage remain unchanged. If importing, validation or saving fails, your existing personal data is preserved.

Try searching, sorting, filtering, exclusions, profile review, saving progress and restoring a JSON backup. Sample accounts load profile photos using the same Instagram profile-photo requests as other accounts. Photos require internet access. If unavailable, Peel shows its standard placeholder. Importing the bundled sample archive itself does not require network access.

Profile browsing uses the normal Instagram browser and genuine login workflow. Peel does not falsely confirm login. Instagram may require you to sign in, and any actions you choose to take there are real. Sample relationships remain fictional and do not describe your Instagram account. Peel does not automatically follow or unfollow accounts.

The Debug menu also provides **Preview Fake Update**, **Hard Reset** and **Exit Debug Mode**. The update preview shows the changelog interface without checking for updates or downloading anything. Hard Reset requires confirmation and clears app data and settings, so export a backup first. Exit Debug Mode hides the Debug menu and requires five Version taps to reveal it again. It does not remove imported lists or their progress.

For automated keyboard-dragging verification, run `testKeyboardDraggingAcrossTabs()` on a real iPhone. DeviceHub may not launch the simulator software keyboard, causing the existing availability guard to skip the test. See the [testing documentation](Docs/Testing.md) for the verified results and device requirements.

## Safety Limits

Open **Menu → Safety Limits** to enable or disable the daily profile review limit and configure it from 25 to 100 profiles per day. Peel provides presets of 25 for new accounts under 12 months old and 100 for established accounts aged 12 months or more. These are Peel recommendations, not official Instagram allowances.

Daily usage is saved, and previously reviewed profiles are not counted again when navigating backward. When the allowance is reached, Peel warns you and restricts further Unfollowers review. Increasing the limit above the current daily usage restores review availability.

The counter tracks profile reviews, not confirmed unfollows. Safety Limits cannot prevent actions taken outside Peel or guarantee protection from Instagram restrictions. **Safety Guidelines** provides offline guidance and official Instagram resource links. Opening those external resources requires internet access.

## Technologies

- Swift
- SwiftUI
- WebKit
- UIKit
- URLSession
- UserDefaults and Codable
- Compression and ImageIO
- Swift Testing and XCTest

The application does not require a dedicated backend or external package dependencies.

## Testing and verification

The repository includes automated tests covering archive parsing, relationship comparison, persistence, failure handling and user interface behaviour.

Recorded test results, reproduction instructions and known limitations are available in the [testing documentation](Docs/Testing.md).

Simulator testing does not establish complete physical-device compatibility, live Instagram compatibility or production readiness.

## Privacy

Peel follows a local-first approach to relationship analysis and review progress.

- Imported relationship data is processed on-device.
- No dedicated follower-tracking backend is required.
- No Peel account is required.
- Instagram login takes place on Instagram's website through WebKit.
- Peel does not provide a native password-entry form.
- Live website browsing and profile previews may communicate with external services.
- Exported backups contain usernames and review decisions and should be treated as private information.

Local processing does not mean the entire application operates offline. Website browsing and profile previews require network access.

## Documentation

- [Testing and verification](Docs/Testing.md)
- [Instagram integration](Docs/Instagram-Dependencies.md)
- [Release readiness](Docs/Release-Readiness.md)

## An Honest Project reflection

As an aspiring software engineer, I welcome opportunities to challenge my current abilities through independent technical assessments, constructive feedback and practical learning. I am prepared to be evaluated on my own knowledge, reasoning and problem-solving skills rather than solely on the capabilities of this application.

My ambition is not simply to produce working software, but to become an engineer who understands, takes responsibility for and can confidently maintain what they build.

Peel is a personal exploration of native iOS development, driven by my interest in building software that solves everyday problems.

The project was developed with assisted coding, which contributed to its implementation, architecture, testing and documentation. My contributions focused on product requirements, interface decisions, manual testing and troubleshooting, while maintaining all the feedback to properly guide and produce the expected results.
## License

[MIT License](LICENSE)

[GitHub](https://github.com/gnkian) · [LinkedIn](https://www.linkedin.com/in/ioannisgnk)

## FAQ

**How can i verify the app is not malicious?**  
Inspect the source code, the whole point of this project to be open is for the users to confirm its code safe to use, if you don't know anything about the code you may seek help from experienced engineers to help you understand it.

**Is Peel safe to use?**  
Peel tries to take the safest approach possible, it does not automate Instagram account actions. Safety Limits encourage responsible usage but cannot guarantee a 100% protection against Instagram restrictions.

**Is my data private?**  
Correct, everything is local, Imported lists and review progress remain stored locally. Peel does not require a separate account or backend service.

**Does Peel access my Instagram credentials?**  
Νο, You only login to Webkit, Authentication takes place directly through Instagram's website. Peel does not request your password.

**How do i protect my Instagram Account?**
In Menu, Tap Safety Limits and then Safety Guidelines, there you can find out recommended information regarding protection for your account, do not use this tool or any other tool if you have been flagged, contact me, open an issue here, and i can proceed with further investigation.

**Can I try Peel without personal data?**  
Absolutely. Tap the version number five times to unlock Debug and select **Load Sample Lists**.

**Can I lose my progress?**  
Replacing lists, resetting data or uninstalling Peel may remove saved progress. Create a backup of your progress in Menu > Backup.

**Is Peel affiliated with Instagram?**  
No. Peel is an independent, open-source project, distributed under the MIT License.
