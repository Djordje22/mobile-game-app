# Play Console answers

What to enter in the Play Console for Gluggle, checked against Google's help
pages on 2026-12-31. The order of the owner's steps is in
[MANUAL_STEPS.md](MANUAL_STEPS.md). The texts and pictures are described in
[STORE_LISTING.md](STORE_LISTING.md).

These answers fit version 0.5.0: AdMob, UMP consent and Google Play Billing, no
accounts, no server, no analytics. **Update the Data safety form and the privacy
policy before a version with Firebase goes out.**

## Create app

| Field | Answer |
|---|---|
| App name | Gluggle: Water Sort Puzzle |
| Default language | English (United States) |
| App or game | Game |
| Free or paid | Free. A free app can never become a paid one. |

## Store settings

| Field | Answer |
|---|---|
| Category | Puzzle |
| Tags | Puzzle, Logic, Casual, Offline: pick what the list offers |
| Email | The public contact address on the developer website |
| Website | `https://djordje22.github.io` (exactly this: AdMob looks for `app-ads.txt` there) |

## Policy > App content

| Form | Answer |
|---|---|
| Privacy policy | `https://djordje22.github.io/gluggle/privacy.html` |
| Ads | Yes, the app contains ads |
| App access | All functionality is available without special access |
| Target audience | 13-15, 16-17, 18 and over. **Never tick an age below 13**: the ads and the consent form are not set up for children. |
| Appeals to children | No. The look is colorful, but there are no characters, toys or stories for children. |
| News, government, health, financial features | No |
| Advertising ID | Yes. Reasons: advertising or marketing, analytics, fraud prevention |

### Content rating

Category **Game**. Answer **No** to violence, fear, sexuality, language, drugs,
gambling, simulated gambling, user interaction, sharing location and unrestricted
web access. Answer **Yes** to "digital purchases". There are no random items:
every pack says exactly what is in it.

### Data safety

1. Does the app collect or share user data? **Yes.**
2. Is all of it encrypted in transit? **Yes.**
3. Can users create an account? **No.**
4. Can users request that data is deleted? **No.** We hold no player data.

Then declare these four groups, which the Google Mobile Ads SDK
[collects and shares](https://developers.google.com/admob/android/privacy/play-data-disclosure).
All of them: **collected and shared, not processed ephemerally, required**, for
**advertising or marketing, analytics, and fraud prevention, security and
compliance**.

| Group | Type | Why |
|---|---|---|
| Location | Approximate location | Google can estimate it from the IP address |
| App activity | App interactions | App launches, taps, video views |
| App info and performance | Crash logs, Diagnostics | Crashes, launch time, energy use |
| Device or other IDs | Device or other IDs | Advertising ID, app set ID |

Not declared, on purpose:

- **Purchases.** Google Play handles them, and the game keeps the receipt only
  on the phone. Data that stays on the device does not count as collected.
- **Progress and settings.** They stay on the phone.
- **The daily reminder.** The phone plans and shows it itself. Nothing is sent.

## The first upload

1. `tool/bundle.sh` builds `build/play/gluggle-v<version>.aab` and starts the
   same code on the emulator.
2. **Testing > Closed testing > Create track**, then a release with this file.
3. **Play App Signing**: choose to use your own key and upload the existing one,
   as decided in [PLAN.md](PLAN.md). Copies installed from GitHub can then update
   to the Google Play version without losing progress.
4. Upload the folder `build/play/symbols-v<version>` for readable crash reports.
   Keep a copy: it cannot be made again later.
5. Read the **pre-launch report** a few hours later. Google tries the app on real
   phones and lists crashes, slow starts and accessibility problems.

**The first upload fixes the application ID `com.djordjebojovic.gluggle`
forever.**

## Closed test

New personal accounts need **at least 12 testers who stay opted in for 14 days in
a row**. Someone who leaves and comes back starts at zero, so invite 15 to 20.

1. Add their Gmail addresses to an email list on the track.
2. Send them the opt-in link. They must accept it **and** install the game.
3. Ask them to play a little every few days, and collect what they say. Google
   asks about it.
4. Release at least one update during the two weeks that fixes something they
   reported.
5. After 14 days: **Dashboard > Apply for production**. Google asks how you found
   the testers, how they used the game, what they said, what you changed, who the
   game is for and how many installs you expect. The review usually takes up to
   7 days.

## Launch

1. **Production > Countries**: all of them.
2. Start with a staged rollout of 20%. Raise it when the crash rate stays below
   1% for two days.
3. In AdMob, link the app to its store page and check that `app-ads.txt` is
   verified. That takes up to 24 hours.
