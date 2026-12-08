# Module 2 device test checklist

Unit and widget tests (`flutter test`) cover the logic and the screens in
both languages. These checks need a real phone or emulator, because they
depend on the operating system, Firebase or the camera. Run each on
Android, and on the iPhone for the iOS rows. Do each one in English and in
Arabic, and in dark and light where it says so.

Install a fresh build first: `flutter run` or the new debug APK. An APK
built before a change does not have it.

## App icon and launch (tasks 1.4, 2.1)

| # | Check | Android | iOS |
|---|---|---|---|
| 1 | The home-screen icon is the white 3 on blue, filling the icon shape with no white ring or corners | ☐ | ☐ |
| 2 | Long-press the icon on Android 13+: the themed (monochrome) icon is acceptable | ☐ | - |
| 3 | Cold start (swipe the app away first): navy screen with the blue 3, never white, then the 3addad logo animates and fades into Login or Home | ☐ | ☐ |
| 4 | Same with the phone in light mode: still no white flash | ☐ | ☐ |
| 5 | Android 12+: the system splash shows the blue 3 on navy, the same size as the in-app splash (no jump) | ☐ | - |

## Sign up, verification, login (tasks 2.1, 2.3)

| # | Check | Android | iOS |
|---|---|---|---|
| 6 | Sign up with a common password (qwerty123), Arabic letters, aaaaaaaa, abcdefgh, your email name, 7 characters, and passwords missing an uppercase letter, a lowercase letter, a number or a symbol: each shows its message and no account is created (check Firebase console, Authentication) | ☐ | ☐ |
| 7 | The strength meter rises as you add length; the four required ticks (uppercase, lowercase, number, symbol) tick as you type and the missing ones turn red after leaving the field or pressing Create account | ☐ | ☐ |
| 8 | Sign up with a good password: the verification email arrives (check spam) and the app shows Verify your email | ☐ | ☐ |
| 9 | Tap I've verified before opening the link: "not verified yet". Open the link, tap again: Add your first car | ☐ | ☐ |
| 10 | Resend email is disabled for 60 seconds, then sends another email | ☐ | ☐ |
| 11 | Close and reopen the app before verifying: it returns to Verify your email | ☐ | ☐ |
| 12 | Login and Sign up do not move when you drag them; with the keyboard up the form scrolls to the field | ☐ | ☐ |
| 13 | Password managers: Android autofill and iCloud Keychain offer to save and fill the password | ☐ | ☐ |
| 14 | Too many wrong logins: "Too many attempts" message | ☐ | ☐ |

## Home (tasks 2.2, 2.5)

| # | Check | Android | iOS |
|---|---|---|---|
| 15 | The car name is large (28 on Android, 34 on iOS) and collapses into the bar when scrolling | ☐ | ☐ |
| 16 | iOS: the glass tab bar lens follows your finger, springs onto a tab, shrinks while scrolling down | - | ☐ |
| 17 | Switching car from the ⇄ button changes Home and More | ☐ | ☐ |

## More and account (task 2.6)

| # | Check | Android | iOS |
|---|---|---|---|
| 18 | More shows your name and email; changing the name (1 to 40 characters) updates it in the Firestore console | ☐ | ☐ |
| 19 | Change password: the dialog names your email, the email arrives, the link's page sets a new password, and Login works with it (Firebase's page does not apply the app's four-tick rule) | ☐ | ☐ |
| 20 | Notifications switch: the first time it asks for permission (Android 13+ and iOS); deny, then the row says it is off in the phone's settings and offers to open them | ☐ | ☐ |
| 21 | Delete account: wrong phrase or wrong password deletes nothing; with airplane mode on it says nothing was deleted | ☐ | ☐ |
| 22 | Delete account with the right phrase and password: Login opens, users/{uid} and everything under it is gone in the Firestore console, and the user is gone in Authentication | ☐ | ☐ |
| 23 | About shows the 3 icon edge to edge in the row and the dialog | ☐ | ☐ |
| 24 | Log out: Back does not return to the app | ☐ | ☐ |

## Both languages and themes

| # | Check | Android | iOS |
|---|---|---|---|
| 25 | Every screen above in Arabic: right to left, nothing cut off, arrows point the right way | ☐ | ☐ |
| 26 | Every screen in dark and light (More, Appearance) | ☐ | ☐ |
| 27 | Large text (phone settings, biggest font): nothing overlaps | ☐ | ☐ |
| 28 | Offline (airplane mode): Home and More still open from the phone's copy | ☐ | ☐ |

To see the iOS look on the Android emulator: in the `flutter run` terminal
press `o` to switch the platform (press it again to go back). This only
changes the look; the iOS launch screen, icon, permission prompts and
email links still need a real iPhone or the simulator on a Mac.
