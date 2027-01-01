# Owner checklist

What only the owner can do, in order. Nothing earns money before steps 1 to 5
are done. Fees and rules were checked on 2027-01-01.

## 0. Decide first

No registered company is needed. A personal account
[can earn money](https://support.google.com/googleplay/android-developer/answer/13634885)
on Google Play, and AdMob treats individuals and organizations the same.

**What becomes public.** For a personal account Google shows your **legal name,
country and developer email**. For an app that earns money it also shows your
**full address**, and for a trader a **phone number**. An organization account
shows the company instead. It needs a registered business and a free D-U-N-S
number, and skips the test with 12 testers.

**What can never be changed:**

| Choice | Answer | If it was wrong |
|---|---|---|
| Play: account type | Personal | Open a new account and transfer the game |
| Play: country | Serbia | A new, verified payments profile |
| AdMob: country | Serbia | No way described by Google |
| AdMob: account type | Individual | No way described by Google |
| AdMob: payment currency | USD, like Google Play in Serbia | No way described by Google |

Developer name, email, phone, trader status and the AdMob time zone can be
changed at any time.

**Tax.** Ask an accountant before the first payout whether ad income and in-app
purchases can be declared by an unregistered person in Serbia, and what to do
about VAT: for buyers in Serbia, Google leaves it
[to developers located in Serbia](https://support.google.com/googleplay/android-developer/answer/138000).

Sources: [public details](https://support.google.com/googleplay/android-developer/answer/13628312),
[trader status](https://support.google.com/googleplay/android-developer/answer/17594752),
[account details](https://support.google.com/googleplay/android-developer/answer/13634081).

## 1. Google Play developer account

Use a private Google account that will stay yours, with two-step verification.

1. Open <https://play.google.com/console/signup> and choose **Personal**.
2. Create the payments profile: individual, Serbia, name and address **exactly as
   on your ID**.
3. Enter the developer name, email and phone number.
4. Pay the one-time fee of $25. The card must be in your name and not prepaid.
   Google does not return the fee when the identity check fails.
5. Upload an ID for the identity check.
6. Install the **Play Console** app on a real phone with Android 10 or newer, not
   rooted, and sign in with the same account. This proves that you have a device.
   Then confirm the phone number.
7. Trader status: **trader**, because the game sells things regularly. New
   accounts answer at once, older ones by 2027-02-01.
8. Add a bank account. Google pays developers in Serbia in USD, around the 15th
   of the next month.
9. Enroll in the **15% service fee** if the console offers it. It is
   [not automatic](https://support.google.com/googleplay/android-developer/answer/10632485).

**Testers.** A new personal account needs **12 testers who stay opted in for 14
days in a row** before the game can go public. Collect 15 to 20 Gmail addresses
now. Testers need a Google account and an Android phone. Google asks for no
earlier activity on their accounts, nor on yours. It does not say whether the
owner counts, so do not count yourself. They should really play: Google can
extend the test when they barely do.

## 2. AdMob account

Possible right away, before the Play account is verified.

1. Open <https://admob.google.com> with the same Google account. Country Serbia,
   time zone Belgrade, currency USD. Confirm your phone number.
2. **Payments > Set up payments**: **Individual**, the same name and address. A
   letter with a PIN comes to this address after the first $10. Payouts start at
   $100, around the 21st of the month.
3. **Apps > Add app > Android**. The game is not in a store yet, so answer "No".
   Name: `Gluggle`.
4. Create one ad unit of each kind, with these names:

   | Kind | Name | Setting |
   |---|---|---|
   | Banner | `game_banner` | |
   | Interstitial | `level_win` | |
   | Rewarded | `rewarded` | Reward: 1 `reward` |

5. **Privacy & messaging > European regulations**: create a message for the app,
   with the "Do not consent" button and the privacy policy
   `https://djordje22.github.io/gluggle/privacy.html`, and publish it. Without
   it, ads in Europe are limited or missing.
6. **Settings > Test devices**: add your own phone. Clicking your own real ads
   can get the account banned.
7. Copy `config/secrets.example.json` to `config/secrets.json` and fill in the
   IDs, or send them to the developer. The app ID contains `~`, and the unit IDs
   contain `/`. Leave `ADMOB_ANDROID_APP_OPEN_ID` empty. The file is gitignored.

The next version made with `tool/release.sh` then shows real ads. AdMob limits
them until the game is in the store and approved.

8. **Apps > app-ads.txt** shows a line with your publisher ID. Send it to the
   developer, or put it into
   [app-ads.txt](https://github.com/Djordje22/Djordje22.github.io/blob/main/app-ads.txt)
   yourself. Without it, many advertisers do not bid.

## 3. Upload the game to a closed test

1. Download `gluggle-store-assets.zip` from the
   [latest release](https://github.com/Djordje22/mobile-game-app/releases). It
   has the icon, the banner, and the texts and screenshots in nine languages.
2. Create the app and fill in the forms with [PLAY_CONSOLE.md](PLAY_CONSOLE.md).
   It has an answer for every question.
3. Ask the developer for the AAB after step 2, so that it contains your ad IDs.
   Upload it to a closed test.

Products can only be bought after a version with billing is on a testing track.

**The first upload fixes the application ID `com.djordjebojovic.gluggle`
forever.** Confirm it before you upload.

## 4. Products

**Monetize with Play > Products > One-time products**. The IDs must match
exactly. They can never be changed or reused.

| Product ID | Name | Price |
|---|---|---|
| `remove_ads` | No Ads | $2.99 |
| `no_ads_bundle` | No Ads bundle | $4.99 |
| `coins_small` | 500 coins | $0.99 |
| `coins_medium` | 1,800 coins | $2.99 |
| `coins_large` | 3,500 coins | $4.99 |
| `coins_huge` | 8,000 coins | $9.99 |
| `coins_mega` | 18,000 coins | $19.99 |

Let Play convert the prices for all countries, then **activate** every product.
The game reads prices from Play, so later price changes need no update.

## 5. Test a purchase for free

1. **Settings > License testing**: add your Gmail address.
2. Install the game from the test link and buy something. The payment sheet says
   "Test card, always approves". You are not charged.
3. Check that coins arrive, that No Ads removes the banner, and that No Ads is
   still there after you reinstall the game.

## Always

- Keep a copy of the signing key folder outside this Mac.
- Never tap ads in your own copy of the game, except in the preview app.
