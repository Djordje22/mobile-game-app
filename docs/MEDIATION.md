# Ad mediation

Mediation lets several ad networks compete for every ad, which usually raises
revenue. Add it once AdMob alone earns steadily, because each network needs its
own account, review and payout threshold.

No adapter is in `pubspec.yaml` yet: an adapter without an account only makes
the app bigger and changes the Data safety answers.

| Network | Package (2026-12-31) | Notes |
|---|---|---|
| AppLovin | `gma_mediation_applovin` 2.7.1 | Start here |
| Unity Ads | `gma_mediation_unity` 1.13.0 | Strong in games |
| Liftoff | `gma_mediation_liftoffmonetize` 1.6.0 | |
| Meta | `gma_mediation_meta` 1.7.3 | Bidding only, needs a Business account |

All four work with `google_mobile_ads` 9.1 and up. Check on each network's
AdMob page which formats support bidding before relying on it for banners.

## Adding a network

1. Create the account and an app with rewarded, interstitial and banner units.
2. AdMob: **Mediation > Create mediation group**, one per format. Add the
   network under **Bidding** where it is offered, otherwise under **Waterfall**.
3. AdMob: **Privacy & messaging > European regulations > Ad partners**: add the
   network, or it gets no consent in Europe.
4. `flutter pub add <package>`. The adapter registers itself.
5. Follow the consent section of the network's AdMob page. Networks that read
   the IAB TCF string need nothing. Others need a call in `AdMobAdService`
   before `MobileAds.instance.initialize()`.
6. Add the network's lines to `app-ads.txt`.
7. Test with `MobileAds.instance.openAdInspector`, then start a release build on
   the emulator. R8 can break an adapter that works in debug builds.
8. Update the Data safety form in Play Console.

Replacing AdMob with AppLovin MAX only needs another `AdService`.
