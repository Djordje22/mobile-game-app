# Owner checklist

What only the owner can do, in order. Nothing earns money before steps 1 to 5
are done. Fees and rules were checked on 2026-12-31.

## 0. Decide what becomes public

Google shows some of the developer's details to everyone on Google Play. For a
personal account these are your **legal name, country and developer email**. For
an app that earns money, Google also shows your **full home address**, and
traders must show a **phone number** too. It comes from the payments profile.

- A **personal account** is the quickest way, with the address above in public.
- An **organization account** shows the company's address and phone instead. It
  needs a registered business and a free D-U-N-S number. It also skips the test
  with 12 testers.

Every account must declare whether it is a trader. New accounts do it at once,
older ones by 2027-02-01. Someone who earns money with a game regularly is
usually a trader. Ask an accountant how to register this income in Serbia.

Sources: [required information](https://support.google.com/googleplay/android-developer/answer/13628312),
[trader status](https://support.google.com/googleplay/android-developer/answer/17594752).

## 1. Google Play developer account

1. Open <https://play.google.com/console/signup> and create a **personal**
   account. Google charges a one-time registration fee and verifies your
   identity.
2. Open **Setup > Payments profile** and create one. Google pays developers in
   Serbia, in USD.
3. A new personal account must run a closed test with at least **12 testers for
   14 days in a row** before the game can go public. Start collecting testers
   now. 15 or more is safer.

## 2. AdMob account

1. Open <https://admob.google.com> and sign in with the same Google account.
2. **Apps > Add app > Android**. The game is not in a store yet, so answer "No".
   Name: `Gluggle`.
3. Create one ad unit of each kind, with these names:

   | Kind | Name | Setting |
   |---|---|---|
   | Banner | `game_banner` | |
   | Interstitial | `level_win` | |
   | Rewarded | `rewarded` | Reward: 1 `reward` |

4. **Privacy & messaging > European regulations**: create and publish a message
   for the app. Without it, ads in Europe are limited or missing.
5. **Settings > Test devices**: add your own phone. Clicking your own real ads
   can get the account banned.
6. Copy `config/secrets.example.json` to `config/secrets.json` and fill in the
   IDs. The app ID contains `~`, and the unit IDs contain `/`. Leave
   `ADMOB_ANDROID_APP_OPEN_ID` empty. The file is gitignored.

The next version made with `tool/release.sh` then shows real ads.

7. **Apps > app-ads.txt** shows a line with your publisher ID. Send it to the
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
