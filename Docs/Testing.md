# Testing

## Final verification and release review, 28 November 2026 at 19:36

Applied the approved visibility and hittability correction only in PeelUITests.swift, immediately before the existing Cancel tap. The helper requires the complete Cancel frame to lie below the current navigation bar and above the tab bar and to be hittable. A bounded, geometry-directed scroll exposes an obstructed target before tapping. No coordinate tap, arbitrary delay, retry of Cancel, application change or relaxed functional assertion was introduced. The three-tab loop, keyboard availability guard, drag dismissal, query preservation and semantic cancellation checks remain intact.

Build-for-testing succeeded. Reran only testKeyboardDraggingAcrossTabs on the physical iPhone 14 Pro Max, iOS 27.2.1. It passed across Unfollowers, Followers and Mutual. Selection totals: one passed, zero failed, zero skipped, zero canceled and zero unexecuted. The result reports no runtime warnings. Native evidence: `/Users/iangnk/Library/Developer/Xcode/DerivedData/Peel-evdiygeexlilrlejndkjteqazrbt/Logs/Test/Test-Peel-2026.11.28_19-36-15-+0200.xcresult`.

The earlier Mutual failure is classified as a test interaction defect. XCTest synthesized a top-edge tap on a target it considered hittable. Requiring usable-content visibility corrected the interaction while retaining the original behavioral expectations. The earlier nil accessibility value mismatch is a separate test representation defect, addressed by the previously approved empty-state check. Neither investigation established an application cancellation defect.

### Keyboard test device requirement

Run `PeelUITests.testKeyboardDraggingAcrossTabs()` on a real iPhone. It verifies keyboard dismissal by dragging, preservation of the search query and clearing the query and filtering with Cancel across Unfollowers, Followers and Mutual. The final verified run passed on a physical iPhone.

DeviceHub may not properly launch the simulator software keyboard. When the keyboard is unavailable, the existing keyboard availability guard may skip this test. Record that outcome as an infrastructure-related skip, not a pass or an application failure. Complete the check on a real iPhone rather than removing the guard or weakening the assertions.

### Consolidated latest applicable results

These totals combine retained successful runs with targeted reruns. They do not represent a repeated full suite or execution of every test on a physical device. Historical failures below are superseded by these latest applicable results.

| Suite | Passed definitions | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native iPhone unit tests | 203 | 0 | 0 | 0 | 0 |
| iPhone UI, 19 simulator methods and one physical-device method | 20 | 0 | 0 | 0 | 0 |
| Focused iPad checks | 4 | 0 | 0 | 0 | 0 |
| Supplemental host regressions | 42 | 0 | 0 | 0 | 0 |

Parameterized execution totals retained from prior evidence are 259 native unit executions across 28 suites and 66 supplemental host executions. No passing suites were repeated for this correction. Automated verification is complete and testing has stopped.

Safety Limits, raised-limit recovery, history tracking, persistence recovery, sample import and replacement safeguards, Debug activation and exit, update preview isolation, reset, search, navigation and accessibility coverage remain represented by the retained passing tests. The final physical test verifies drag dismissal, retained query and canceled filtering on all three account tabs. The four focused iPad checks remain passing. This is evidence of the tested workflows, not a claim that every possible device or account state was exercised.

Remaining release verification limits: no Release archive or distribution installation was produced, no live Instagram authentication or live update installation was exercised, and every localization was not manually inspected. Earlier picker and accessibility-server incidents did not recur in the latest applicable coverage, but their retrospective environmental causes are not conclusively established.

### Staging reconciliation review

The original index is preserved byte-for-byte against the pre-correction binary staged patch. Automatic localization extraction effects were restored from the exact pre-run copy. There are 43 changed paths relative to HEAD, including 31 staged paths and 30 unstaged paths with overlap. No untracked paths are present. No application source changed for the final correction.

The staged snapshot is not the final verified implementation. In particular, PeelDemoMode.swift remains present in the index while intentionally deleted in the working tree. Other shared files contain superseded staged implementations and later intentional corrections. Committing the current index alone would reintroduce obsolete work. A future approved staging operation must reconcile the latest working versions and intentional deletion, with hunk-level splitting for shared files. No staging, commits, pushes or history changes were performed during this review. The working tree intentionally remains dirty pending commit approval.

### Proposed logical commits for approval

The combined working tree is verified. These are proposed boundaries, not created commits or separately verified intermediate trees. Shared files require hunk-level separation and dependency review before committing.

| Proposed title | Affected files and scope |
| --- | --- |
| feat(safety): add daily review limits and account safety guidance | SafetyLimits.swift, PeelSafetyLimitsView.swift, PeelSafetyGuidelinesView.swift, PeelPrivacyView.swift, SafetyLimitsTests.swift, SafetyLimitsModelTests.swift, SafetyLimitsUITests.swift, and relevant PeelModel, BrowserSheet, Menu, project and localization hunks |
| feat(navigation): refine review tabs and account navigation | PeelTabs.swift, ContentView.swift, RelationshipListView.swift, UnfollowDetailView.swift and corresponding UI test hunks |
| fix(search): clear queries and dismiss keyboards consistently | Search hunks in RelationshipListView.swift and UnfollowDetailView.swift, with corresponding PeelUITests.swift coverage |
| feat(debug): import sample lists into the normal workspace | PeelModel.swift, PeelTabs.swift, PeelMenuView.swift, InstagramLoginGuide.swift, ImportResult.swift, OperationState.swift, PeelDemoAccounts.swift, PeelPreferences.swift, ProgressFile.swift, SavedStateValidator.swift, TemporaryExportStore.swift, Peel-Sample-Archive.zip, intentional deletion of PeelDemoMode.swift, HardResetTests.swift, SampleArchiveTests.swift, SessionFailureTests.swift, OperationRaceTests.swift, PeelTests.swift, ControlledImporter.swift, and relevant project, localization and UI test hunks |
| feat(updates): present release notes in the update sheet | PeelApp.swift, ReleaseUpdateChecker.swift, PeelUpdateSheet.swift, ReleaseUpdateCheckerTests.swift and relevant Menu, project, localization and UI test hunks |
| test(ui): verify review workflows on iPhone and iPad | Remaining PeelUITests.swift and SafetyLimitsUITests.swift infrastructure and approved interaction corrections, DocumentImportPickerTests.swift, Peel.xcscheme, Peel-Full.xctestplan and Peel-iPad-Focused.xctestplan |
| chore(release): set version 1.1.0 build 4 | Application version hunks in project.pbxproj and Info.plist |
| docs(testing): record verified release results | Docs/Testing.md |

The shared scheme includes Xcode-generated formatting, scheme version and launcher metadata changes from native verification. No recommended project settings were applied. No new dependencies or unrelated application refactoring are proposed.

## Mutual Cancel tap-delivery investigation, 28 November 2026 at 19:31

Inspected the existing 19:23:51 physical-device result without modifying application or test code and without rerunning any tests. The user independently verified the exact Mutual workflow manually and reported correct cancellation and full-list restoration. Native diagnostics, not just the high-level assertion, identify the automated interaction problem.

Concrete evidence from the exported runner Session log:

- Mutual is the selected tab. The target is the unique button with identifier cancelUsernameSearch and label Cancel search. There is no wrong-tab or alternate-navigation destination indication.
- Immediately before the failing tap, XCTest fetches the Cancel frame: x=355.3333, y=56.6667, width=13.3333, height=13.3333 points on a 430 by 932 point portrait display.
- XCTest asks for a visible activation point and receives x=356.6667, y=58.0000. It logs this as “hittable” and synthesizes down/up at those coordinates. The exported XCSynthesizedEventRecord independently confirms the same point.
- The successful Followers Cancel tap in the same run occurred at x=362.0000, y=159.6667. That path included “Scroll element to visible”. The failed Mutual tap has no equivalent visibility correction.
- Thus a tap was synthesized, but at the very top of the display rather than a safely exposed search control. The button's frame after dragging is at the status/navigation chrome boundary. XCTest hittability alone did not provide a reliable usable-content precondition. The existing helper asserts Cancel exists before the drag but never verifies its post-drag position before tapping.
- The subsequent query remains “a”. There is no retained evidence that the Cancel action handler received the tap. A missed or obstructed automated tap is supported by the geometry and successful manual workflow. No application cancellation root cause is established.

Minimal proposed test-only correction, not applied: after the existing drag, keyboard-dismissal and query-preservation assertions, inspect Cancel against the actual navigation bar bottom and tab bar top. If it is above the unobstructed content area, swipe down the containing scroll view in a bounded loop, then require the whole target frame to be inside that area and hittable before the existing tap. Use measured frames rather than hard-coded coordinates. Preserve the current nil-aware semantic cleared-state expectation, all three tabs, keyboard guard and every functional assertion. Do not retry Cancel until an assertion passes, bypass the drag, reset navigation, change application code or add a time delay. The generic reveal helper currently checks only the lower viewport boundary and always swipes up, so calling it unchanged would not correct this top-edge case. A targeted pre-tap visibility step in the search helper avoids changing unrelated test behavior.

Recording handling: exported the actual failure movie to `/private/tmp/peel-mutual-failure.mp4` and generated a lossless passthrough excerpt at seconds 59–63, `/private/tmp/peel-mutual-tap-clip.mov`. Local Quick Look thumbnail rendering was blocked by the execution sandbox with “sandbox_extension_issue_file failed … Operation not permitted” and “sandbox initialization failed”. No repeated rendering attempts were made and visual playback is not claimed. The root-cause assessment uses the runner's target frame, computed hittability and independently decoded synthesized tap coordinates. The retained excerpt can be reviewed in QuickTime or Xcode outside this restriction.

Test counts remain unchanged: 19 iPhone UI definitions passed and one failed in latest mixed-device evidence. Units, host regressions and focused iPad results remain passing and were not repeated. Existing staging was verified unchanged. No application or test correction, commit or push was made during this investigation. Approval of the targeted visibility correction and rerun of only testKeyboardDraggingAcrossTabs is the proposed next step.

## Approved empty-state correction and physical rerun, 28 November 2026 at 19:25

Applied only the approved UI test correction in verifySearchAcrossTabs. The post-Cancel assertion now uses a bounded semantic expectation that requires the field to exist, its placeholder to remain Search usernames, its value to represent empty text, the Cancel control to disappear and the complete expected result count to return. Nil is accepted only with that combined evidence. Existing empty String and placeholder String representations remain supported. Arbitrary other values still fail. Expected unfiltered counts are 60 Unfollowers, 20 Followers and 20 Mutual. Raw value and runtime type are included in failures.

The original query-preservation-after-drag assertion, keyboard visibility guard, drag gesture, keyboard-dismissal assertions and three-tab loop remain unchanged. No application code changed. Build-for-testing passed. Reran only testKeyboardDraggingAcrossTabs on the physical iPhone, iOS 27.2.1. Result bundle: `Test-Peel-2026.11.28_19-23-51-+0200.xcresult`.

Result: zero passed, one failed, zero skipped, zero canceled and zero unexecuted test definitions within the selection. The test successfully verified drag dismissal and query preservation on all three tabs. The new cancellation checks passed on Unfollowers and Followers, confirming that the nil representation correction works without false login or application changes. Mutual then failed the cancellation expectation at `PeelUITests.swift:566`: fieldExists=true, value=Optional(a), type=NSTaggedPointerString after the bounded cleared-state observation timed out.

This is a different failure from the original nil accessibility mismatch. The current text value is a non-empty bridged String, correctly rejected by the stronger assertion. Retained text after an automated Cancel tap is confirmed, but application cancellation behavior versus automation tap delivery or layout movement has not yet been established. The device log also includes accessibility-query retries near the failure. Do not classify it as an application root cause, loosen accepted values or lengthen waits without investigation. The next proposed investigation should inspect the Mutual tap coordinates, current hierarchy and recording to determine whether Cancel received the intended tap and whether filtering remained active.

| Latest applicable evidence | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Physical keyboard test, approved correction | 0 | 1 | 0 | 0 | 0 |
| Consolidated iPhone UI definitions, latest mixed-device evidence | 19 | 1 | 0 | 0 | 0 |
| Retained native unit definitions | 203 | 0 | 0 | 0 | 0 |
| Retained focused iPad checks | 4 | 0 | 0 | 0 | 0 |
| Retained host definitions | 42 | 0 | 0 | 0 | 0 |

No passing suites were repeated. Automated verification is not complete. The conditional release-readiness review, staging reconciliation and commit proposals were not performed because the final test did not pass. Existing staging was verified byte-for-byte unchanged. Catalogue extraction side effects were restored from the pre-run copy. No commits or pushes occurred.

## Physical iPhone Cancel assertion root cause, 28 November 2026 at 19:22

Investigated the retained failure and performed one diagnostic reproduction of only the failing test on the same physical iPhone. Temporary test logging captured the raw values at the original two reads while preserving the original accepted values, keyboard guard and three-tab loop. It did not relax the failing assertion. A condition-based diagnostic observation after failure checked whether cancellation later reached the original expected string representation. All temporary instrumentation has been restored byte-for-byte to the pre-investigation test file. No application code or permanent test correction was applied.

The initial diagnostic launch at 19:19:54 was blocked by an untrusted Developer App certificate. The tool surfaced the preceding assertion result, but its console contains no diagnostic execution and records a runner launch failure. This attempt is infrastructure evidence, not a fresh application assertion failure. After the user resolved trust, the test target was built successfully and the 19:20:44 diagnostic run actually executed. It failed the unchanged semantic assertion with new evidence.

Confirmed observations from `Test-Peel-2026.11.28_19-20-44-+0200.xcresult`:

- Both original field.value reads returned nil. This is absence of a value, with no dynamic runtime type, not an unexpected String or NSNull object.
- The field still exists. The hierarchy contains TextField identifier usernameSearch and placeholderValue Search usernames, with no value attribute.
- Cancel disappears, and the initial post-assertion hierarchy reports 60 accounts shown. It includes @google and other accounts that do not match the former query “a”, proving filtering is restored.
- The value remained nil through the five-second condition-based diagnostic observation. Its expectation timed out because it required a String. This was diagnostic observation of the failed state, not an arbitrary sleep or an accepted test pass.
- The synchronous Cancel action in UnfollowDetailView.swift:189 clears search and focus. RelationshipListView.swift:134 does the same. No application branch assigns an alternate nil query.

Confirmed root cause: the test assumes that a valid empty text field always returns either an empty String or its placeholder through XCUIElement.value. On this physical device the empty field exposes a separate placeholderValue and returns nil for value. The query and filtering were genuinely cleared. The retained values do not support a cancellation-transition race as the cause of this reproduction. Adding a delay would not turn the stable nil value into one of the accepted Strings.

Minimal proposed correction, not implemented: explicitly require that the field still exists, inspect value once, and accept nil as an empty-field representation only alongside the existing placeholder and cleared-state evidence. Retain support for the existing empty String and placeholder String representations. Assert that Cancel disappears and the expected unfiltered count returns, 60 Unfollowers, 20 Followers and 20 Mutual. Retain the keyboard-hidden assertion, the query-preservation-after-drag assertion, the keyboard availability guard and the complete three-tab loop. Any synchronization should wait for this semantic cleared state using the existing bounded expectation mechanism, without arbitrary delays. Report the raw value and type on any subsequent failure.

This correction addresses the observed representation and strengthens actual filtering verification rather than accepting arbitrary additional values. It needs approval before implementation and then only testKeyboardDraggingAcrossTabs should run again. The diagnostic stopped on Unfollowers because the original assertion still fails, so Followers and Mutual drag/cancel behavior is not claimed verified on the physical device.

Latest verification remains 19 passing iPhone UI methods and one assertion failure, with zero skips or cancellations in mixed latest evidence. Previously passing native units, host regressions and iPad checks were not repeated. Existing staging was verified unchanged, no commit or push occurred, and temporary diagnostics are retained only in external evidence backups.

## Physical iPhone keyboard verification, 28 November 2026 at 19:15

At the user's direction, ran only testKeyboardDraggingAcrossTabs on the selected physical device “Ian Gnk’s iPhone”, iOS 27.2.1. No simulator keyboard toggle was performed. The existing keyboard availability guard remained intact and passed. The test was executed last after the accessibility comparison test. No passing suite was repeated.

Result: zero passed, one failed, zero skipped, zero canceled and zero unexecuted within this selection. Native result: `Test-Peel-2026.11.28_19-13-45-+0200.xcresult`. The run passed keyboard visibility, drag dismissal and retention of the query “a” on Unfollowers. It then failed at `PeelUITests.swift:556` after tapping cancelUsernameSearch, where the field must report either an empty value or the existing Search usernames placeholder. The boolean assertion does not record the actual field value, so retained text, a changed placeholder/value representation, accessibility-query state and an application cancellation regression are not yet distinguished. This is a confirmed assertion failure, not a keyboard availability skip or a confirmed application root cause. Followers and Mutual drag checks were not reached because continueAfterFailure is false.

| Latest applicable evidence | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Physical iPhone keyboard test only | 0 | 1 | 0 | 0 | 0 |
| iPhone UI methods, mixed latest simulator and physical-device results | 19 | 1 | 0 | 0 | 0 |
| Simulator-only iPhone UI evidence, retained | 19 | 0 | 1 | 0 | 0 |
| Retained native iPhone unit definitions | 203 | 0 | 0 | 0 | 0 |
| Retained focused iPad checks | 4 | 0 | 0 | 0 | 0 |
| Retained host definitions | 42 | 0 | 0 | 0 | 0 |

The consolidated twenty-method row replaces the earlier keyboard skip with this later physical-device failure. It does not imply that all twenty ran on the physical phone. Automated verification is not complete, and the conditional release-readiness and staging reconciliation review remains pending. The next investigation should inspect the recorded field value and post-Cancel hierarchy, distinguish test representation from actual uncleared filtering, and reproduce only this affected flow before proposing a correction. No automatic correction or retry was performed.

Existing staging was verified byte-for-byte unchanged. Catalogue extraction effects were restored from the exact pre-run copy. No application or test code, assertions, commits or pushes changed during this physical-device check.

## Accessibility edge comparison verification, 28 November 2026 at 19:12

Applied only the approved numerical correction in the UI test's Debug row-order setup. The tolerance is max(debugTop.ulp, versionBottom.ulp), one representable CGFloat rounding step at the observed coordinates, approximately 1.14e-13 points. The assertion still requires Debug to start at or below the Version row's bottom edge apart from that rounding step. No pixel-sized allowance, accessibility behavior change or application change was introduced. All account, filter, exclusion and alignment assertions remain unchanged, and the keyboard availability guard is unchanged.

Reran only testAccountRowsAtAccessibilityTextSize on iPhone 17 under Peel-Full. It passed, zero failures, skips, cancellations or unexecuted tests in that selection. Result: `Test-Peel-2026.11.28_19-08-45-+0200.xcresult`. The test reached and passed its functional accessibility-size account checks after the numerical comparison. No passing unit, host, iPad or other iPhone UI test was repeated.

Consolidated latest iPhone UI evidence is now 19 passed, zero failed, one skipped, zero canceled and zero unexecuted definitions. The one retained skip is testKeyboardDraggingAcrossTabs, pending the user's software-keyboard toggle. Retained units remain 203 passed, focused iPad checks four passed and host subset 42 passed. The keyboard test has not been rerun. Execution is explicitly stopped awaiting the user, and it must run last after the user confirms the toggle. Automated verification and release-readiness review are not yet complete.

Existing staging was verified unchanged and automatic catalogue extraction side effects were restored from the exact pre-run copy. No application modifications, commits or pushes occurred.

## Remaining iPhone UI verification, 28 November 2026 at 19:03

Executed only the fourteen previously unexecuted iPhone UI definitions, using their existing definitions under Peel-Full on iPhone 17, iOS 27.2. No application code, test assertions, test cases or simulator settings changed. No previously passing iPhone, unit, host or iPad test was repeated. Native result bundle: `Test-Peel-2026.11.28_18-52-11-+0200.xcresult`.

| Evidence | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| This remaining iPhone UI selection | 12 | 1 | 1 | 0 | 0 |
| Consolidated iPhone UI inventory, latest applicable results | 18 | 1 | 1 | 0 | 0 |
| Retained native iPhone unit definitions | 203 | 0 | 0 | 0 | 0 |
| Retained focused iPad definitions | 4 | 0 | 0 | 0 | 0 |
| Retained supplemental host definitions | 42 | 0 | 0 | 0 | 0 |

All twenty iPhone UI definitions have now been attempted. Combined latest native iPhone evidence totals 221 passing definitions, one failure and one skip across 223 definitions. The native unit result retains 259 expanded passing executions and the host subset retains 66. These consolidated rows combine targeted runs and are not a newly repeated full test suite.

### Confirmed test defect requiring approval before correction

`testAccountRowsAtAccessibilityTextSize` failed at `PeelUITests.swift:614` in the common sample-loading setup's assertion that Debug starts at or below the Version row's bottom edge. The reported values are 677.6666666666666 and 677.6666666666667 points, a difference of approximately 1.14e-13 points. Exact CGFloat edge comparison therefore fails on floating-point representation noise. This confirms a numerical test defect and does not establish visible layout overlap or an application defect. The functional accessibility-row and filter assertions later in that method were not reached and remain unverified.

Proposed correction, not applied: express this row-order comparison at the simulator's physical-pixel precision, preserving the requirement that the Debug row follows Version. Review and approve the exact comparison before editing. Do not alter the account alignment, filter, exclusion or accessibility behavior assertions. After approval, rerun only this failed method to reach its functional checks and classify any later failures independently.

### Existing keyboard environment skip

`testKeyboardDraggingAcrossTabs` was skipped by its pre-existing guard at `PeelUITests.swift:542`: “Enable the simulator software keyboard to verify drag dismissal.” The run could not obtain a usable visible software keyboard. This is an environment coverage limitation, not a confirmed application failure. No new skip, disabled test or simulator configuration change was introduced. Enable the simulator software keyboard through its UI, then run only this method. Search cancellation itself passed in this run and on the earlier iPad run.

### Passed functionality

The twelve passing methods cover navigation, corrupt-storage recovery and Retry, large text and rotation, repeated document-picker cancellation, privacy navigation, backup sharing and cancellation, exclusions and number-column consistency, cache-clear confirmation and cancellation, logout and subsequent login availability, the reusable login guide, search cancellation across tabs, and Safety Limits presets, opt-out confirmation and relaunch persistence.

The earlier corrupt-storage picker assertion, document-picker termination and default-size exclusion failures did not recur. These passing executions verify current behavior but do not retrospectively establish the historical infrastructure failure root causes. Accessibility-size account controls remain unverified because setup stopped at the numerical comparison. The result summary records no runtime warnings and simulator connectivity succeeded throughout this run.

The conditional final release-readiness review and staging reconciliation were not started because the selection did not fully pass. No automatic corrections or retries were made. Existing staging was verified byte-for-byte unchanged. Xcode's automatic catalogue extraction changes were restored from the exact pre-run copy. No commit or push occurred. The next work requires approval of the numerical test correction and an available software keyboard, then execution of only those two outstanding checks.

## Debug navigation test correction, 28 November 2026 at 18:50

Corrected only the three approved outdated navigation assumptions in PeelUITests.swift. After loading samples, selecting Menu preserves its Debug destination. The failure hierarchy shows the Menu Back button alongside Load Sample Lists, Preview Fake Update, Hard Reset and Exit Debug Mode. The tests had searched for the root debugMenu row even though Debug was already open. They now reuse the existing reveal helper on the visible Debug controls and then execute the original actions. No application code, timeout, functional assertion or expected behavior changed. A before/after comparison verified every existing XCTAssert line in the complete UI test file is identical. The added reveal call for Exit verifies the existing control is visible and hittable before tapping.

Only the three corrected iPhone methods were rerun, under Peel-Full on iPhone 17, iOS 27.2. All three passed, zero failed, skipped, canceled or unexecuted within that selection. Native result bundle: `Test-Peel-2026.11.28_18-47-03-+0200.xcresult`. The result summary contains no runtime warnings. No unit, supplemental host or iPad tests were repeated.

Passed methods and retained behaviors:

- testDebugUpdatePreviewAndHardReset: changelog and fake Download presentation, reset cancellation, confirmed reset, relocking and cleared-state relaunch
- testExitDebugPreservesImportedListsAndRequiresFiveTapsAgain: Exit, relocking, four-tap nonactivation, fifth-tap activation and retained lists with honest login state
- testSampleReplacementConfirmationAndRestrictedProfileActions: excluded-account persistence on cancellation, backup guidance, explicit replacement, restored sample account and honest login state

### Reconciled counts and consolidated latest evidence

There were six original iPhone UI failures, not seven. The seventh failed device execution was `PeelUITests/testSearchCancelAcrossTabs()` on iPad (A16), in the 18:13:49 focused result. That iPad method passed in the 18:40:26 rerun after the metadata correction. The original iPhone 18:19:08 run had exactly six failures. Of those six, three passed at 18:36:06 after the metadata correction and the remaining three passed in this test-only rerun. No seventh iPhone test is missing. Describing all seven as iPhone failures was a reporting error.

| Suite, latest applicable evidence | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native iPhone unit definitions, retained result | 203 | 0 | 0 | 0 | 0 |
| Native iPhone UI definitions, combined targeted runs | 6 | 0 | 0 | 0 | 14 |
| Focused iPad definitions, combined targeted runs | 4 | 0 | 0 | 0 | 0 |
| Supplemental host definitions, retained result | 42 | 0 | 0 | 0 | 0 |

The native units retain 259 passing expanded executions and the host subset retains 66. Combined rows represent the latest applicable result for each test, not a newly repeated full suite. The fourteen unexecuted iPhone UI definitions include the separate picker/recovery and accessibility investigations. This targeted success does not establish completion of the full UI suite or resolve those historical investigations.

Recording evidence limitation: the prior failing screen recording was exported to `/private/tmp/peel-ipad-search.mp4`, but the host AVFoundation decoding attempt returned -11821 Cannot Decode. It was not visually verified and that established tool restriction was not retried. The navigation classification rests on the explicit failure hierarchy, unchanged application navigation source and successful rerun of the identical functional assertions after only correcting navigation setup. Older DerivedData result bundles may be pruned by Xcode. Historical tool summaries and documentation retain their counts, and the latest result bundle supplies the final native evidence. Review recordings in Xcode Report Navigator if visual confirmation is needed.

Existing staging remains byte-for-byte unchanged. Catalogue extraction side effects were restored from the exact pre-run copy. No commit, push or unrelated application modification occurred. Only the three test navigation setup sequences and this documentation were intentionally changed in this step.

## Application version correction verification, 28 November 2026 at 18:42

Applied only the approved application-target configuration correction: MARKETING_VERSION = 1.1.0 and CURRENT_PROJECT_VERSION = 4 in both Debug and Release. No assertions, application logic or test cases were modified. The generated Debug simulator application Info.plist was inspected and contains CFBundleShortVersionString = 1.1.0 and CFBundleVersion = 4. Effective Release application settings were independently verified using native xcodebuild showBuildSettings. A Release archive was not built. Native build-for-testing succeeded, log `BuildProject-Log-20261128-183557.txt`.

Exactly seven affected device executions were rerun, six iPhone UI methods and the one outstanding iPad search method. The phrase “seven affected UI tests and the outstanding iPad check” refers to those same seven previously failed device executions, not an additional unidentified test. The 203 passing native unit definitions and 42 supplemental host definitions were not repeated because the metadata correction does not invalidate their results.

| Verification | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| This rerun, six affected iPhone UI methods | 3 | 3 | 0 | 0 | 0 |
| This rerun, outstanding iPad search check | 1 | 0 | 0 | 0 | 0 |
| Current iPhone UI inventory including fourteen unselected methods | 3 | 3 | 0 | 0 | 14 |
| Focused iPad plan, latest evidence combined with three earlier passes | 4 | 0 | 0 | 0 | 0 |
| Retained native unit definitions, 259 expanded executions | 203 | 0 | 0 | 0 | 0 |
| Retained host definitions, 66 expanded executions | 42 | 0 | 0 | 0 | 0 |

The metadata defect is corrected. Five-tap activation, populated sample lists, imported relationships and sample persistence across relaunch now pass on iPhone. Search cancellation across tabs now passes on iPad. No simulator connectivity failure occurred in this rerun.

### Confirmed remaining test navigation defects

Three iPhone methods still fail after successfully completing initial Debug activation and sample loading:

- `testDebugUpdatePreviewAndHardReset`, `PeelUITests.swift:577`
- `testSampleReplacementConfirmationAndRestrictedProfileActions`, `PeelUITests.swift:577`
- `testExitDebugPreservesImportedListsAndRequiresFiveTapsAgain`, `PeelUITests.swift:587`

Their setup helper opens Debug, loads samples and selects Review. Selecting Menu again correctly preserves its navigation stack with the Debug page already open. The tests incorrectly search for the root `debugMenu` row. The failure hierarchy explicitly lists the Menu Back button and `loadDemoAccounts`, `fakeUpdate`, `hardReset` and `exitDebugMode`, proving the Debug destination is present. These are confirmed test navigation assumptions, not evidence of unavailable Debug functionality or a simulator connection failure.

Proposed correction, not applied: when returning to Menu, operate on the already open Debug page, or explicitly use the Menu Back button before locating its Debug row. Preserve every existing behavioral assertion and expected result. No delays, skipped tests or application state resets are indicated. The update preview, reset, replacement confirmation and Exit feature assertions in those three tests remain outstanding until this test-only correction is approved and executed. The old “RestrictedProfileActions” method name is historical and does not describe the approved normal sample browsing behavior.

Native result bundles under the original DerivedData Logs/Test directory:

- `Test-Peel-2026.11.28_18-36-06-+0200.xcresult`, iPhone 17, six methods, three passes and three failures
- `Test-Peel-2026.11.28_18-40-26-+0200.xcresult`, iPad (A16), search cancellation passed

Existing staging was verified byte-for-byte unchanged. Xcode catalogue extraction side effects were restored from the exact pre-verification catalogue. No commits or pushes were performed. The prior records below remain historical evidence and must not be interpreted as the latest results.

## Targeted native verification, 28 November 2026 at 18:25

Latest verification supersedes the earlier unexecuted counts. The existing schemes and plans were reused. The previously passing 42-definition host subset was not repeated. No application logic, assertions or test cases were changed during this verification. Xcode's automatic catalogue extraction removals were restored to preserve existing entries. No staging, commit or push occurred.

| Suite | Passed definitions | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Existing supplemental host subset, retained evidence | 42 | 0 | 0 | 0 | 0 |
| Native iPhone 17 unit suite | 203 | 0 | 0 | 0 | 0 |
| Native iPhone 17 UI suite, six selected of twenty | 0 | 6 | 0 | 0 | 14 |
| Native iPad (A16) focused plan | 3 | 1 | 0 | 0 | 0 |

The native unit suite produced 259 passing expanded executions across 28 suites. The host subset retains its earlier 66 passing expanded executions. The native result summary uses 203 unit definitions while the Xcode tool's expanded report shows 259 passing unit cases plus six failing UI cases. Both represent the same iPhone run. The focused iPad counts are separate device executions and must not be added as unique iPhone definitions.

Build succeeded with no warnings reported by GetBuildLog. The deprecated Debug NavigationLink warning is resolved at compile time. Both simulator destinations connected and executed tests, so the historical connectivity blocker did not recur. No retry of either test run was performed. Result bundles are retained in the original DerivedData Logs/Test directory:

- `Test-Peel-2026.11.28_18-13-49-+0200.xcresult`, Peel-iPad-Focused, iPad (A16), iOS 27.2
- `Test-Peel-2026.11.28_18-19-08-+0200.xcresult`, selected Peel-Full tests, iPhone 17, iOS 27.2

### Confirmed application configuration defect

All six iPhone Debug/sample UI tests and iPad `testSearchCancelAcrossTabs` fail at `PeelUITests.swift:577`, in the reveal helper looking for `debugVersion`. They fail before sample importing or their feature assertions. This is not evidence that search cancellation, sample persistence or reset logic itself fails.

Root cause is confirmed by the built `Debug-iphonesimulator/Peel.app/Info.plist`: both CFBundleShortVersionString and CFBundleVersion are absent. Source `Peel/Info.plist:16` and `:18` now reference MARKETING_VERSION and CURRENT_PROJECT_VERSION. However, the application target's Debug and Release build settings at `Peel.xcodeproj/project.pbxproj:670` and `:691` define neither setting. The occurrences set to 1.1.0 and 4 belong to test targets. The earlier version correction introduced this mismatch. `PeelMenuView.swift:76` only renders the Version button when the bundle version exists, which removes the Debug entry route. The live updater also depends on the installed version, so missing metadata can prevent actual update checking.

Minimal proposed correction, not applied: define MARKETING_VERSION = 1.1.0 and CURRENT_PROJECT_VERSION = 4 in both application target configurations. Then build once, inspect the processed app plist for both values, and rerun only the six affected iPhone UI tests and the failed iPad search test. The 203 passing native units and three passing iPad tests do not require repeating for that metadata-only correction unless another relevant change occurs. No assertion changes are indicated by this finding.

Six failed iPhone definitions:

- testVersionFiveTapsAndPopulatedLists
- testSampleArchiveReviewAndImportedRelationships
- testSampleListsPersistWithoutASeparateRetentionFlow
- testSampleReplacementConfirmationAndRestrictedProfileActions
- testDebugUpdatePreviewAndHardReset
- testExitDebugPreservesImportedListsAndRequiresFiveTapsAgain

### Verified behavior and remaining limits

Native units passed for sample ZIP parsing, atomic replacement and failed save preservation, optional provenance and backup compatibility, normal browser review and persistence without false login, Safety Limits history and raised limits, startup reset recovery, active export ownership and preview updater isolation. The normal photo loader sample regression also passed natively. Some negative image fixtures log CRC errors, but their tests passed and are not application failures.

On iPad, navigation including the explicit Back selector, large text and rotation, and Safety Limits presets, confirmed opt-out and relaunch persistence passed. The search test remains failed because of missing version metadata, not a confirmed search defect. Real login, activation popup, backup acknowledgement, Debug exit, preview sheet and hard reset presentation still need native UI verification after correcting metadata. Fourteen other iPhone UI definitions were deliberately left unexecuted to avoid unrelated repetitions while the confirmed entry-route defect remains. The picker investigations remain separate.

Both result bundles report no runtime warnings. The affected Debug UI flows never reached activation, so this does not establish warning-free execution of those flows. The logs contain ignored SpringBoard accessibility-server warnings but testing continued. An extracted failure hierarchy contained only the app root. Attempting to decode the retained screen recording with host AVFoundation returned error -11821 Cannot Decode, a separate evidence-viewing limitation. Neither overrides the directly confirmed missing-version cause.

Manual follow-up after approving the metadata correction: scheme Peel, plan Peel-Full, iPhone 17, select the six named UI methods and run them from Test Navigator. For iPad select iPad (A16), plan Peel-iPad-Focused and run only testSearchCancelAcrossTabs. Review recorded failures in Report Navigator. The remaining fourteen iPhone UI methods can then be executed without rerunning the passing unit suite.

## Debug refinements, 28 November 2026 at 17:58

This approved refinement supersedes the sample-browser restrictions described in the earlier section. Sample lists are an imported preset. Provenance remains compatible metadata and does not restrict normal profile browsing, review counting or progress persistence. Genuine Instagram login remains unchanged and is never falsely confirmed. Removed both the sample-only error guard and the sample-specific browser invalidation during saved-state publication.

Five Version taps show “Debug mode activated”. OK reveals the native Debug navigation link with its chevron. Debug contains Load Sample Lists, Preview Fake Update, Hard Reset and Exit Debug Mode with the door-out symbol. Exit hides and relocks Debug without deleting imported lists. Every UI sample load requires the replacement warning and explicit I Have Backed Up acknowledgement. Cancel preserves the workspace. The warning explains that lists and exclusions are replaced and review progress resets, provides backup guidance and states that login, Safety Limits configuration and daily usage remain unchanged.

Native application and test targets build successfully, final log `BuildProject-Log-20261128-175811.txt`. Supplemental host results: 42 definitions and 66 expanded executions passed, zero failed, skipped or canceled. The three new parameterized cases verify normal browser navigation, successful review persistence, unchanged browser identity after save and honest login state for Unfollowers, Followers and Mutual. Existing Safety Limits, race, malformed input, reset and updater regressions remain passing.

Final discovery lists 203 unit definitions and 20 UI definitions, all enabled. All 223 remain unexecuted natively for this refinement, with zero observed passes, failures, skips or canceled test bodies. The four focused iPad checks also remain unexecuted. Native UI execution remains unverified under the previously established simulator connection failure. No repeated launch attempts or simulator configuration changes were made. UI coverage now expects the approved activation popup and backup acknowledgement, retains replacement cancellation and adds Exit Debug preservation and five-tap reactivation coverage. The unrelated filter, picker and iPad selector assertions are unchanged. Real Instagram login, runtime warning absence and iPhone/iPad presentation require native follow-up. The previous sample-restriction assertions were changed because the user explicitly replaced that requirement with normal imported-preset behavior.

No staging, commit, push or existing-work discard was performed. The current feature was extended under the user's explicit instruction to preserve all uncommitted work until whole-work approval.

## Debug sample workspace verification, 28 November 2026

The approved single-workspace implementation is present, but native runtime verification remains incomplete. No commit or push has been made. Results below supersede the historical Demo workflow descriptions, not the historical test evidence.

Five taps on Menu Version reveal Debug directly below Version. Load Demo Accounts uses the existing ZIP importer, validator and save-before-publish persistence path. A non-empty workspace requires explicit replacement confirmation with backup guidance. Parse, validation and persistence failures retain the prior workspace. Sample provenance is optional saved and backup metadata, with recognition of the exact legacy bundled relationships. Login confirmation remains real and separate. All live profile entry points reject sample workspaces, including after an actual login. Lists, filtering, exclusions and backups use the normal interface.

The separate model, identity switching, activation alert and exit/retention flow have been removed. This removes the previously identified `PeelDemoMode.showsActivationNotice` setter path responsible for publishing during a view update. Absence of the warning at runtime is not yet verified. Update preview is a local immutable value presented in the existing sheet, with no download URL and no live checker mutation. Hard Reset reuses the existing reset mechanism and protects active share consumers while discarding unshared process-owned exports.

### Exact current verification results

| Verification | Passed | Failed | Skipped | Canceled test bodies | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native iPhone unit selection at 16:42, 201 selected definitions | 0 | 0 | 0 | 0 | 201 |
| Final native iPhone inventory, 202 unit definitions | 0 | 0 | 0 | 0 | 202 |
| Final native iPhone UI inventory, 19 definitions | 0 | 0 | 0 | 0 | 19 |
| Focused iPad plan, four definitions | 0 | 0 | 0 | 0 | 4 |
| Final supplemental host subset, 41 definitions, 63 expanded executions | 41 | 0 | 0 | 0 | 0 |

The native test action was canceled before any test body started. Its finalized `Test-Peel-2026.11.28_16-42-48-+0200.xcresult` reports zero total tests and an unknown result, not passing verification. The initial selection preceded the final added regression definition. Final discovery reports 221 enabled definitions and zero disabled tests, comprising 202 units and 19 UI tests. The final application and test targets compiled successfully at 16:52, with no build errors. Build log: `BuildProject-Log-20261128-165218.txt` in the retained verification artifacts.

A separate native device launch and capture both reported: “The device simulator cannot be connected. Make sure the simulator is available and booted. For recently booted devices, try again in a while.” Zero interactive checks executed. The pending launch was stopped and the session closed without changing simulator configuration or terminating Xcode. Repeated attempts were stopped after establishing the infrastructure restriction.

The supplemental macOS Swift Testing harness links the actual model, persistence, validation, Safety Limits and update-checker sources, substituting platform avatar/session services. It runs outside the repository and introduces no application dependency. Final log: `host-focused-regressions-final.log`. Its 41 passing definitions cover Safety Limits history/counting and increased limits, import races, invalid and unreadable sample input, startup reset recovery, temporary export ownership and update-preview isolation. They do not establish UIKit, WebKit, SwiftUI presentation or iPad behavior.

An attempted broader host run was not acceptance evidence. Direct Data reading of the fixture succeeded with 2,785 bytes, but native `NSFileCoordinator` returned Cocoa error 256 without invoking its accessor. Sample import therefore failed and a dependent test indexed an empty relationship list, aborting that attempt. A second broad selection completed with two dependent import failures. These are host harness limitations, not confirmed application regressions. The final subset excludes file-coordination-dependent executions without disabling or changing any application test. The avatar loader test remains enabled in the iOS target. Reset and legacy-provenance tests now require a successful initial import before evaluating their behavior, preventing false positives.

### Preservation and coverage

| Requirement | Affected implementation | Verification | Remaining limitation |
| --- | --- | --- | --- |
| Five taps reveal Debug below Version | PeelMenuView, PeelTabs | Native compile and UI test source review | Device assertions unexecuted |
| Atomic sample replacement and backup guidance | PeelModel, SavedStateValidator, SampleArchiveTests | Controlled invalid/unreadable input and import-race regressions pass | Real ZIP/save failure and confirmation UI await iOS execution |
| Saved-data and JSON compatibility, sample provenance | PeelPreferences, ProgressFile, ImportResult | Optional Codable fields and legacy recognition reviewed, native tests compile | End-to-end backup and relaunch await native execution |
| Honest login and sample profile safeguards | PeelModel, InstagramLoginGuide, normal list views | All browser entry and callback guards reviewed | Native login and sample-action UI unexecuted |
| Safety Limits settings, thresholds and daily usage | Existing SafetyLimits source unchanged | All portable Safety Limits definitions pass | Native focused iPad checks unexecuted |
| Preview isolation | ReleaseUpdateChecker, existing PeelUpdateSheet | Preview regression passes with mock request counts and unchanged real checker state | Sheet interaction unexecuted |
| Confirmed reset and active export protection | PeelModel, TemporaryExportStore, HardResetTests | Reset failure recovery and export ownership regressions pass | Sample reset, cookies and device lifecycle require native tests |
| Guidelines, search and refined tabs | Existing views retained, mode wrappers removed | Task diff inspected, assertions retained | Runtime preservation remains unverified |

All 19 current UI definitions remain enabled. Three obsolete Demo UI method names were replaced by tests for persistent sample lists, explicit replacement and restricted actions, and Debug preview/reset. Five-tap activation now expects menu disclosure, with no load before the action, rather than a separate mode or notice. Old exit and retention expectations were replaced only where the approved workflow removed those actions. The mutual-account search uses `corsair`, which belongs to the actual mutual fixture. The existing filter, layout, picker, recovery and Safety Limits expected outcomes were not weakened. The previously authorized explicit iPad Back selector remains unchanged.

The earlier accessibility filter occlusion, corrupt-storage recovery picker, document-picker termination and accessibility-server investigations remain separate and unresolved where previously stated. No picker code, simulator settings or unrelated test corrections were introduced here. No Release v1.2.0 ref or pre-Superpowers ref was available for an equivalent historical comparison. Recommended Xcode settings remain unapplied.

### Manual native follow-up

In Xcode select scheme Peel and plan Peel-Full on iPhone 17, then run all tests. Select Peel-iPad-Focused on iPad (A16) and run its four enabled checks. Preserve result bundles and report cancellations separately from assertion failures. Verify sample replacement Cancel and confirm, failed save preservation, relaunch and backup provenance, actual login remaining unconfirmed, blocked sample profile actions after real login, preview Download behavior and reset Cancel/confirm. Do not infer success from this build or the host subset.

Pre-task tracked files, index and working patches are retained under `Peel-Work-Backups/20261128-debug-workspace` in Downloads and Documents. The Git index remains untouched and therefore still contains superseded Demo implementations. It must be reconciled to the reviewed final working tree before an approved commit. Do not commit the existing index as-is. AGENTS.md remains local-only.

## Historical verification records

## Restoration verification, 27 November 2026

Verification remains incomplete. The reviewed candidate corrections have been reconciled into the original project at `/Users/iangnk/Downloads/Peel-Final`. The original location and intentional implementations are preserved. No application code or test assertions were changed during this verification run.

The earlier command-line pseudo-terminal restriction is historical. Native Xcode test execution now works and produced the results below. A sandboxed `simctl` query still reported a disconnected CoreSimulator service, while the elevated query succeeded and confirmed both simulators booted. Do not interpret that sandbox error as proof that the host simulator service is down.

Counts use test definitions, separating cancellation from failure. Parameterized executions are reported separately.

| Run | Passed | Failed | Skipped | Canceled | Unexecuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Historical original iPhone run before corrections, 215 definitions | 196 | 2 | 0 | 1 | 16 |
| Reconciled original, fresh Peel-Full iPhone run, 217 definitions | 200 | 4 | 0 | 1 | 12 |
| Focused iPad (A16), four definitions | 3 | 1 | 0 | 0 | 0 |
| Portable production-model host subset, 18 definitions | 18 | 0 | 0 | 0 | 0 |

All 198 iOS unit definitions passed, producing 250 passing parameterized executions across 28 suites. Two UI tests passed: `testBackupShareCancellationAndRepeat` and `testDashboardLargeTextAndRotation`. The raw result summary includes the canceled test among five failures. This document separates four failures and one cancellation. Across expanded executions, 252 passed, four failed, one was canceled and 12 were unexecuted.

The fresh full run is `Test-Peel-2026.11.27_18-05-30-+0200.xcresult` under the original project's DerivedData test logs. The preceding `17-49-45` run was interrupted and is not acceptance evidence. Reports, hashes, failure attachments and diagnostics are retained in both `Downloads/Peel-Work-Backups/20261127-174808` and `Documents/Peel-Work-Backups/20261127-174808`.

### Failures and remaining investigation

- `testAccountRowsAtAccessibilityTextSize` failed at `PeelUITests.swift:460` because the Excluded menu item did not appear after tapping the filter. Its recorded filter frame extended above and below the navigation bar, despite `isHittable` being true. Full visibility is a proposed test correction requiring approval. Independently, the shared helper expects `@apple0`, which is absent from the current demo fixture. Its tenth handle is `@figma`. At the end of that full run, neither proposed change had been applied. The obsolete selector was subsequently corrected before the investigation freeze, as recorded below. Filter-visibility changes remain unapplied.
- `testCorruptStorageShowsRecoveryAndRetry` reached the recovery alert, Retry and document picker, then failed at line 48 waiting for Cancel. Logs record an animation-idle timeout and the app main thread being busy for 30 seconds. This run progressed beyond the earlier launch cancellation. The cause of picker unresponsiveness remains unresolved and does not establish a persistence recovery defect.
- `testDemoDebugUpdatePreviewAndHardReset` failed during app launch with `kAXErrorServerNotFound`. Its feature assertions did not run.
- `testDocumentPickerCancellationAndRepeat` failed while terminating the app during launch. Its feature assertions did not run.
- `testExclusionsAndNumberColumnStayConsistentAcrossTabs` was canceled when the recurring blocked launch sequence was stopped. Twelve subsequent UI definitions were unexecuted.

The console recorded “Publishing changes from within view updates is not allowed” associated with `PeelDemoMode.swift`. The responsible setter and activation-alert dismissal are now confirmed in the investigation below. No application correction has been applied.

Side-by-side review against the sealed original retains the original five-tap Demo expectations and adds a full-row visibility precondition. Share cancellation still requires disappearance within the original five-second bound using fresh queries. Recovery and reopening checks are additional. Both affected UI tests passed in the fresh iPhone run. No original UI method was removed, disabled, expected-failed or newly skipped. The existing keyboard environment skip remains and has not been reached in this run.

The portable host subset reproduces both Safety Limits defects against the old model and passes against the reconciled model, including increasing the daily limit. It substitutes platform services and is supplemental to the passing native unit suite. Passing unit tests and two UI checks do not establish complete preservation or release readiness.

### Focused iPad verification

The iPad initially failed boot with `NSPOSIXErrorDomain` code 60 and `launchd_sim` session binding failure. After the permission approval, boot and migration completed without erasing the simulator or terminating Xcode. All four selected checks executed: three passed, one failed, zero skipped, zero canceled and zero unexecuted. Passing checks were baseline navigation, large text and rotation, and search cancellation across tabs. The result bundle is `Test-Peel-2026.11.27_18-35-22-+0200.xcresult`.

The Safety Limits check failed at `SafetyLimitsUITests.swift:66`. Its persisted disabled state and configured value of 100 had already passed after relaunch. All three official resource links were present, hittable and enabled. At line 64, `app.navigationBars.buttons.firstMatch.tap()` selected “Hide Sidebar”, as recorded in the action log, rather than Back. The final hierarchy remained on Safety Guidelines with a BackButton labeled Safety Limits. The switch was therefore correctly absent from that screen. This is a confirmed test navigation defect. The recommended correction is to select that explicit back button and assert arrival on Safety Limits before looking up the switch. The explicit Back selector was applied under the preceding approval before the subsequent investigation freeze. Its rerun did not start a test body because the runner launch stalled. The final re-enable assertion remains unverified.

The native tool's inline result summary mixed historical UI results with this focused run. Counts above come from this run's own finalized result bundle through `xcresulttool`, which contains exactly four tests. Xcode has been returned to Peel-Full and iPhone 17. Native enumeration confirms all 217 definitions enabled and zero disabled.

## Runtime root-cause investigation and modification freeze

The user paused further test corrections after the first two one-line selector changes. No application code, test, assertion, project setting, commit or branch was changed after that freeze. This documentation update is authorised. The existing staged snapshot is preserved exactly, with SHA256 `727fe083967ffe8bc19b8804f38994a4f65a5ebaa082321fdb19e85c30c521f8` for its binary patch. The two earlier test edits remain unstaged for review, not committed or silently reverted:

- `SafetyLimitsUITests.swift:64` selects the Safety Guidelines navigation bar's Back button labeled Safety Limits. Every original assertion remains unchanged.
- `PeelUITests.swift:475` selects `@figma` instead of nonexistent `@apple0`. The fixture's first 60 handles form the unfollower queue, apple is first and figma is tenth. The All filter preserves that order, and the original one-digit versus two-digit alignment assertion and 0.5-point tolerance remain unchanged.

### Confirmed application lifecycle defect

Severity: medium. Both finalized result bundles contain a runtime warning stack identifying `PeelDemoMode.showsActivationNotice.setter`, not merely a filename hint:

| Run | Warning timestamp | Recorded responsible symbol |
| --- | --- | --- |
| iPhone accessibility account rows | 27 November 2026, 18:06:29.317 +0200 | `PeelDemoMode.showsActivationNotice.setter` |
| iPad search cancellation | 27 November 2026, 18:42:26.520 +0200 | `PeelDemoMode.showsActivationNotice.setter` |

The responsible state is `@Published var showsActivationNotice = false` at `PeelDemoMode.swift:7`. `toggle()` sets it true at line 13. `PeelTabs.swift:87` directly binds it to `.alert("Demo Mode Activated", isPresented: $demoMode.showsActivationNotice)` with an empty OK action. Both test action logs place the warning immediately after tapping OK. The dismissal binding writes back to the published property while SwiftUI is updating the view. The setter is confirmed by the stacks. The false value is inferred from alert dismissal, since no Demo exit action occurs in either sequence.

An isolated native device session using a fresh disposable storage domain and accessibility XXXL reproduced two warning messages immediately on activation-notice dismissal at 19:01:10. This is a confirmed application presentation-lifecycle defect, independent of the original UI suite's sequencing. Its downstream impact is not fully established. The iPad search test passed after the warning, and the isolated Mutual filter also worked after the warning. Corrupt-storage recovery does not activate Demo Mode and reproduced without it. These observations do not support attributing every failure to this warning.

Minimal proposed correction, not applied: keep activation-alert presentation state local to its SwiftUI presenter and drive it from the existing Demo activation transition. Preserve the five Version taps, activation notice, OK dismissal and exit behaviour. Review this targeted ownership change in `PeelTabs.swift` and `PeelDemoMode.swift` and verify both affected tests without runtime warnings. Do not add arbitrary dispatches, delays, warning suppression or a wholesale observation-model migration.

### Git provenance and architecture comparison

The available v1.0.2 commit is `1db20be3f20cb6f0148f010c86730ece76d1abe2`, and the clean GitHub-main baseline is `2ef6f6cd5da14554a0f21f8a09f67d4a62fd7766`. Neither has the activation-notice property or alert. The retained original index, `55c08d1^2`, also lacks them. The retained original working snapshot, `55c08d1`, has them and matches the current Demo mode file. This proves the path was added in preserved local work, before the current restoration investigation. It does not identify which assistant or session authored it.

The existing `ObservableObject`, `StateObject` ownership of live and demo models, conditional environment injection and `.id(demoMode.isEnabled ? "demo" : "live")` already exist in GitHub main. They were not introduced by the current reconciliation. New hard-reset identity state, sample-replacement confirmation and update-sheet changes are separate local functionality. The recorded warning stack identifies the activation-notice setter, and the failing sequences do not invoke hard reset. No evidence justifies replacing the existing architecture or claiming those unrelated changes caused the warning. Demo notice and Debug additions are not prerequisites for Safety Limits and should remain independently reviewable.

No local or remote v1.2.0 tag or identified pre-Superpowers checkpoint was available during this investigation. GitHub advertises v1.0.0, v1.0.1 and v1.0.2. The requested v1.2.0 comparison remains blocked pending the exact reference. The original index is a known snapshot, not a certified pre-Superpowers revision. No attribution or v1.2.0 acceptance claim is made.

### Account filter and accessibility mismatch

Severity: medium, confirmed test target-visibility defect with a separate framework diagnostic. The failed accessibility-size test successfully opened Excluded and recovered adobe in Unfollowers and fujifilmx_us in Followers. It failed on Mutual after excluding corsair. Its recorded filter frame was y=52.7 through 130, while the navigation bar occupied y=62 through 116. The filter's centre lay under the navigation bar, despite `isHittable` being true. The helper stopped scrolling on existence and hittability alone.

In the isolated accessibility-XXXL run, the fully revealed Mutual filter occupied approximately y=202 through 279. Tapping its hierarchy hit point opened an accessible Excluded menu button. Selecting it showed corsair in the excluded list. The app's exclusion functionality therefore works in that tested configuration. This interactive verification supplements the failed automated test and is not counted as a passing rerun.

The app uses a native SwiftUI Picker, with no custom accessibility element-type override. The failure report describes legacy Button versus modern PopUpButton metadata for the same SwiftUI node. Apple's XCUIAutomation documentation defines PopUpButton as a supported element type. The legacy Button query successfully operated the same control in two tabs and the isolated hierarchy exposed Button. The mismatch alone does not prove malformed app accessibility or a universally invalid test query. No accessibility trait override or blanket query substitution is justified by that message. Minimal proposed correction, not applied: require the filter to be fully below the navigation bar and above the bottom navigation before tapping, retain all Excluded and alignment assertions, then rerun at the original accessibility size. Actual VoiceOver operation remains a manual check.

### Corrupt storage, document picker and termination investigation

The corruption alert and Retry assertions passed. The failure at `PeelUITests.swift:48` occurs after Restore Backup, when Cancel is not found. The full-run logs record picker construction, an animation-idle timeout and a main-thread-busy response after 30 seconds. This is not evidence that the queue was lost or that Retry itself failed.

An isolated fresh-domain run reproduced a visibly blank native backup-picker sheet after Retry and Restore Backup. A recapture remained blank, with no Cancel control in the hierarchy. Demo Mode was never activated, and no Demo publishing warning occurred. The defect is observable in the UI and cannot be dismissed as only an obsolete Cancel selector.

The existing clean GitHub-main worktree was rebuilt successfully using native `xcodebuild` for the same iPhone 17 UUID, iOS 27.2 runtime and Debug configuration. No source, branches or project settings were changed. Its fresh-domain corrupt-store path reproduced the same blank picker in captures at 19:04:16 and 19:04:24. This is a provisional clean-main comparison, not the requested unavailable v1.2.0 release. `DocumentImportPicker.swift` and `OperationFeedback.swift` are byte-identical across current code, GitHub main, available v1.0.2, and both retained original snapshots. The core failure predates recent local changes in this available baseline.

A separate current-app fresh-domain archive import exposed the native picker, Cancel worked, and the dashboard returned with the same application PID. The native hierarchy represented Cancel as Other rather than Button in that capture. That role discrepancy merits an automation-query check, but cannot explain the visibly blank recovery picker. Document-manager type/icon warnings appeared during the successful cancellation as well, so those messages alone are not the root cause.

The clean-main app's termination command also stalled after the blank recovery picker. This reproduces a lifecycle problem outside the UI-test runner and without the new Demo path. It does not identify whether the root cause is common app alert-to-sheet coordination or the simulator's document-service runtime. A workspace tool reporting Crashed after replacing its debugged process with the baseline app was not accepted as crash evidence, because a live baseline PID and hierarchy were still available. No data recovery, picker or termination correction is approved or applied on this evidence alone. Further inspection must distinguish backup versus archive types and alert-origin versus ordinary backup presentation, then obtain a useful blocked-thread or system-service diagnostic before changing application code.

The clean-main ordinary archive comparison and ordinary backup comparison could not execute because app termination stalled. Restoring the reviewed app through native installation then failed with Launch session has not been found. A single command-line install attempt also stalled, and only its command client was canceled. The simulator's currently installed binary is unconfirmed and may still be the clean-main baseline. The original project, source files and staged work are unaffected. No simulator reset, erasure, service restart or Xcode termination occurred. The device interaction session was closed. Resolve this runtime state before further acceptance runs.

### iPad Back selector and runner infrastructure

The original iPad action log explicitly identifies the first navigation-bar button as Hide Sidebar. The final hierarchy remained on Safety Guidelines and contained a BackButton labeled Safety Limits. This independently confirms the test navigation defect. The persisted disabled state, limit value of 100 and all three official resource-link assertions had passed before it. The final re-enable assertion remains unverified.

The one-test rerun after the authorised Back selector correction built successfully but spent approximately 333 seconds launching the runner. No test body or debugger session started. The pending launch was stopped through Xcode's Stop button, leaving Xcode open. Exact body counts: zero passed, failed, skipped or canceled, one selected test unexecuted. The overall action was canceled. This does not validate or invalidate the selector change. An independent elevated pseudo-terminal check still returned `PermissionError: [Errno 1] Operation not permitted`. Native interactive device launch subsequently worked. These are distinct execution paths and must not be conflated.

### Recommended project settings

Xcode's Issue Navigator reports the configuration warning Update to recommended settings. Read-only inspection found `LastUpgradeCheck = 1600`, `LastSwiftUpdateCheck = 2720`, Swift language mode 5, deployment target iOS 17, and the existing Debug and Release configuration values. The recent `project.pbxproj` diff adds file references, groups and source membership only. It does not change build-setting values. The native build log reports no compiler warning entries. No recommendation was applied, and the project file remained unchanged during this investigation.

The tools exposed the recommendation warning but did not successfully expose a detailed proposed-settings checklist. The exact proposed setting changes therefore remain unverified and require review in Xcode. Updating a recommendation marker is not a correction for the confirmed published-state lifecycle defect.

Evidence is retained under both external backup roots in `Investigation-20261127`, including the result-summary warning stacks, exact Git snapshot sources and differences, preserved staged patch, pending one-line test edits, native baseline build log and isolated device captures. Original archives remain unchanged. No complete verification or release-readiness claim is made. The canceled full-suite test and twelve unexecuted definitions remain outstanding from that run, and no interactive check is relabeled as an automated test pass.

## Setup and manual completion

Open the **original project's** `/Users/iangnk/Downloads/Peel-Final/Peel.xcodeproj`. Select the shared **Peel** scheme. Product → Test Plan offers:

- **Peel-Full** (default): all tests in `PeelTests` and `PeelUITests`, with no selection or skip list.
- **Peel-iPad-Focused**: exactly the four checks below, as a supplemental run rather than a replacement for the full suite.

Both targets run without parallelization. Test timeouts are enabled using Xcode defaults so a stalled test fails with diagnostics rather than running indefinitely. No assertion delay or expected-failure exception is added. Xcode recognizes both shared test plans. Recorded toolchain: Xcode 27.2 (27B52), Swift 5 language mode, iOS 27.2 simulators. Deployment target 17 does not establish execution on iOS 17.

1. Select iPhone 17 and Peel-Full. First run `testCorruptStorageShowsRecoveryAndRetry` alone from the Test navigator to inspect its launch/recovery behavior. Retain its failure diagnostics if it stalls.
2. Run the entire Peel-Full plan with Product → Test (⌘U), regardless of the isolated outcome. Enable the Simulator software keyboard for the keyboard-drag check. Its existing environment skip must be counted and rerun with a visible keyboard before claiming that behavior verified.
3. After the full run finishes, select iPad (A16), choose Peel-iPad-Focused, and run all four tests. Do not run destinations concurrently.
4. Export each result bundle from Xcode's Report navigator. Record passed, failed, skipped, canceled and unexecuted counts separately, including expanded parameterized counts. Investigate failures without deleting tests or weakening assertions. Update this section only from those artifacts.

The four iPad checks are:

- `PeelUITests/testNavigationAndCaptureBaseline()`
- `PeelUITests/testDashboardLargeTextAndRotation()`
- `PeelUITests/testSearchCancelAcrossTabs()`
- `SafetyLimitsUITests/testPresetsSliderAndConfirmedOptOutSurviveRelaunch()`

Alternatively run from a Terminal session that permits test-runner pseudo terminals, using new result-bundle paths for each attempt:

```sh
xcodebuild -project Peel.xcodeproj -scheme Peel -testPlan Peel-Full \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -resultBundlePath /tmp/Peel-Full-manual.xcresult test

xcodebuild -project Peel.xcodeproj -scheme Peel -testPlan Peel-iPad-Focused \
  -destination 'platform=iOS Simulator,name=iPad (A16)' \
  -resultBundlePath /tmp/Peel-iPad-Focused-manual.xcresult test
```

## Recorded results

On **23 November 2026**, focused iPad navigation passed **1/1**. Complete iPad Air 11-inch (M4) and iPhone 17 suites then ran sequentially and passed **144/144 each**: **138 expanded unit cases and six UI tests**, with zero failures, skips, expected failures or tests not run. Swift Testing's method count differs from the expanded parameterized-case total.

Result identifiers:

- Focused iPad: `Test-Peel-2026.11.23_04-25-50-+0200.xcresult`. Summary `5C6410B1-D2E3-42ED-92AC-B5C34C740F56.txt`.
- Complete iPad: `Test-Peel-2026.11.23_04-28-06-+0200.xcresult`. Summary `CF7194BD-7CA6-43D6-B61F-B7EE739E2E13.txt`.
- Complete iPhone: `Test-Peel-2026.11.23_04-30-40-+0200.xcresult`. Summary `22E621D7-4283-48E8-9303-D2182154BC71.txt`.

These are recorded outcomes, not new runs following documentation changes. Raw results are not shipped in the repository. Historical temporary bundles may no longer be available. `Verification/implementation-sha256.txt` is a historical inventory, not a verification manifest for the current candidate.

## Coverage

`PeelTests` uses Swift Testing with fictional ZIP/HTML/JSON/text examples and injected importer, persistence and HTTP mocks. Unit fixtures and mocked HTTP tests make no live Instagram requests. Demo UI screens can use the normal network photo loader. Their execution is not an offline guarantee. Fixtures use `peel_fixture_*` usernames. Model tests use disposable defaults domains and clean up their files.

Coverage includes comparison, ordering and deduplication, exclusion semantics across all three modes, review progress and counts, stale import completion/cancellation, malformed ZIP/JSON and resource bounds, failed writes and saved-data recovery, backup compatibility, temporary-export ownership, website/metadata policies and avatar request contracts, HTTP/redirect failures and rate limits, browser state, logout record selection, demo isolation, localization and the privacy manifest.

Cancellation tests synchronize with an actual worker start. Avatar rate-limit tests hold responses until the initial batch starts. Other operation-race tests use controlled continuations and bounded polling. The suite is not completely free of timing assumptions.

There are now 19 UI test methods across `PeelUITests` and `SafetyLimitsUITests`. Peel-Full includes both complete targets. Coverage includes navigation, corrupt-storage recovery, large text/rotation, Demo activation and retention, sample import, picker/share cancellation, privacy, exclusions/alignment, cache clearing, login/logout/reset navigation, search/keyboard dismissal and Safety Limits configuration/guidelines. Presence is not a passing result. Use the current verification table above.

UI tests use `XCUIApplication()` with Target Application set to Peel and unique defaults domains through the Debug-only harness. This isolates their stored lists from normal app state.

## Known intermittent failures

- **Historical ten-second Demo gesture (superseded by five Version taps):** an earlier iPad run missed activation after a 10.2-second press. Three isolated repeats on each simulator and later complete passes did not establish its cause. That historical outcome does not verify the current five-tap Version interaction.
- **Launch/accessibility failures:** earlier complete runs had different UI failures on iPhone and iPad. Isolated passes did not prove an environment-only cause or shared-state interference.
- **Daemon setup:** a later iPad attempt timed out after 120 seconds initiating a control session, before executing tests. It was canceled. A subsequent focused run selected the correct app but failed during relaunch.
- **Termination-state mismatch:** Xcode recorded a signal-9 death notice for the app PID while XCTest continued reporting it foreground and timed out waiting for termination. This supports a process-state observation problem but does not establish its ultimate cause.

In the historical November 23 session, after a non-erasing restart of Xcode and the affected simulator, the focused check and both complete suites passed as recorded above. That demonstrates recovery, not a resolved root cause. Inspect result logs and runner state before retries. Do not infer concurrency from interleaved console output or change production behavior solely to satisfy a failing runner.

## Coverage limits

Physical iPhone/iPad, iOS 17, full VoiceOver/Dynamic Type/contrast coverage, live Split View/Stage Manager resizing, real share-extension consumers, low-storage/process interruption and memory/performance stress remain incompletely verified. Genuine Instagram login/2FA/challenges/logout, current exports, avatars, offline recovery and observed throttling need authorized manual testing. Fixture success cannot establish live-service compatibility or authorization.

See [release requirements](Release-Readiness.md) for the manual verification matrix. No additional tests are implied by the current documentation or release status.

### Demo Mode evaluation

Sample-company accounts use the normal network profile-photo loader, including its placeholder, cache, retry and rate-limit handling. Fictional peeldemo_ usernames remain placeholders without network requests. Sample archive parsing itself remains offline. The built-in demo company lists and imported sample archive are both eligible for Keep Sample Lists. No archive import is required for the built-in lists. Blocked live actions show an exit alert. Cancel leaves Demo Mode and personal data intact. Exit Without Sample Lists returns to the existing workspace. Keep Sample Lists saves directly into an empty normal workspace. Existing lists and review progress require a separate Replace Saved Lists confirmation. Cancel preserves both workspaces. Unreadable data and active imports block replacement. A failed save must leave Demo Mode active with both workspaces unchanged.

After keeping sample lists, confirm your own Instagram login and check profile browsing on a physical device with internet access. Demo login confirmation must not transfer. Sample relationships are fictional. Peel does not automatically follow or unfollow accounts.

Focused simulator verification on 25 November 2026: 49 unit tests passed across sample archives, avatar failures and request contracts, import races and persistence failures. Sample photo loading for all 50 accounts was verified through the production loader using mock HTTP responses, without live Instagram requests during the tests. Both updated sample-exit UI flows passed, including cancellation, retention, relaunch and existing-data protection, with no SwiftUI state-update warnings. Live Instagram browsing still requires a physical-device check.

### Review-list regression checks

Exclusions skip Remaining lists and automatic review traversal in Unfollowers, Followers and Mutual. All and Excluded filters keep imported accounts recoverable. Exclusions never delete imported relationships. Regression checks cover saved exclusions, remaining counts and re-inclusion.

Row-layout checks compare username positions across tabs and one- and two-digit row numbers, including accessibility text sizes. The shared number column retains its width after queue trimming and filtering.

Verification on 25 November 2026: focused exclusion and alignment unit tests and both normal-size and accessibility-size review-list UI tests passed. Exclusions and alignment were also confirmed by manual device testing.

### Profile-photo recovery

Profile photos retry automatically while their rows remain on screen, including after queue trimming, temporary connection failures and server cooldowns. Retry Photo explains when requests can resume. Automatic recovery stops after three consecutive failed attempts. An explicit retry allows another bounded attempt cycle. Displayed thumbnails remain visible when the shared cache evicts their entries. Fictional Demo Mode usernames and network-disabled rows never make photo requests.

Hosted SwiftUI regression checks exercise retained rows during trimming and retry expiry without manually starting replacement requests. Additional checks cover shared-request cancellation, cache eviction, duplicate prevention and bounded retries.

For a device check, trim while photos are loading, keep the remaining rows visible and confirm recovery. Capture the `AvatarTiming` logging category in Xcode or Console to distinguish `queue`, `profileHTML` and `image` durations. These measurements contain no usernames, URLs or response bodies. Controlled simulator delays verify the measurement boundaries. They do not establish live Instagram latency. The four-operation limit and 150-image shared cache policy remain unchanged.

### Saved profile photos

Downloaded thumbnails are stored in the app’s private cache directory, outside the Files document-sharing area and excluded from backups. The photo cache has a 32 MiB limit. IOS may also purge it. Saved photos are reused without network requests, including during Instagram cooldowns. Photos can remain unchanged until the cache is cleared or iOS removes them.

Menu → Your Data → Reset Data → Clear Cache displays the saved thumbnail size. Confirming removal clears memory and saved thumbnails. Peel rebuilds the photo library as accounts are viewed. This requires internet access. Cancel leaves the cache intact. Imported lists, exclusions, login sessions and review progress are unaffected, and photos remain excluded from JSON backups.

Regression checks cover persistence across store recreation, memory-to-disk saving, exact file-byte accounting, cache capacity, corruption, failed writes/removal, and clearing during an active download. Native UI coverage checks both Cancel and confirmed clearing.

Reset Data groups Reset Lists, Log Out of Instagram and Clear Cache. The session row is last: Log Out of Instagram when logged in, and Login to Instagram when logged out, including after sign-out completes. Login opens the same native login guide used by the orange Review button. Cancelling it leaves the session unchanged. UI coverage checks the grouped navigation, the concise cache confirmation and both logout states.

In Demo Mode, Import Sample Archive appears on Review rather than Menu. It uses the bundled archive and production import pipeline. UI checks cover its absence outside Demo Mode and in Menu, imported relationships and sample-retention isolation.

### Release notifications

Each launch checks GitHub’s latest published stable release once. A newer numeric version opens the existing changelog sheet with Download and Close controls. Updates are installed manually. There is no automatic asset download or installation. An equal or older version, a draft/prerelease, malformed metadata, cancellation, an offline connection or an API error does not show a prompt or block startup. Close dismisses the notice for that launch. A later launch checks again.

Check for Updates appears in Menu’s About Peel section before Version. Manual checks report that the latest version is installed when no update is available, or an explicit failure message when the service cannot be reached. They can be repeated after completion and never overlap an active startup check.

Isolated regression checks cover version ordering, trusted release-page links, metadata-only requests, concurrent calls, dismissal, subsequent launches, manual checks and failure handling. Existing UI tests with disposable storage skip the live GitHub request. The About version row reads the installed application version.

Demo coverage (27 November 2026): the initial demo and bundled sample archive contain the same 100 public company handles with fictional relationships: 60 unfollowers, 20 mutual accounts and 20 followers. The initial demo leaves at least 50 unfollower rows unreviewed and unexcluded. Photos use the normal remote Instagram loader. No company logos are bundled. Tests use mock HTTP responses rather than live Instagram. Safety Limits UI coverage includes opening and reading Safety Guidelines while limits are disabled.

Demo entry now uses Menu → Version: tap five times to activate Demo Mode. Holding the Review logo no longer changes modes. VoiceOver users can activate the Version button five times. Exit Demo retains the confirmation and sample-retention options.

Safety Limits regression coverage: revisiting an already reviewed profile through browser history does not consume daily allowance. The first successful review after an interrupted history visit must count once. Raising the limit above today’s usage re-enables Unfollowers. Lowering it to the usage count blocks again. The current mechanism counts profile reviews, not verified Instagram unfollows.

Search controls: Unfollowers, Followers and Mutual show Cancel while focused or filtered. Cancel clears the query and dismisses the keyboard. Dragging the scroll view dismisses the keyboard without clearing the query. No Done button is added. The keyboard-drag UI test requires a visible simulator software keyboard and skips when only an off-screen keyboard accessibility element is available.
