# Movies & TV (Silo)

**Address:** <https://silo.f9.casa>

**Works:** anywhere, at home or away.

Silo is our own streaming service. It plays the films and TV shows stored on the server, on any device.

## Watching

1. Open the site and sign in with your F9 login (your passkey).
2. Pick a library such as **Movies** or **TV Shows**.
3. Choose something and press play.

Silo remembers where you stopped, so you can carry on from another device.

## Which app should I use?

The website works anywhere, but a dedicated app is nicer on a TV or phone. **The official Silo TV and mobile app is preferred.**

| Which app | Server address to enter |
| --------- | ----------------------- |
| The official Silo app (TV and mobile) | <https://silo.f9.casa> |
| A Jellyfin-compatible app: Wholphin, Swiftfin, Streamyfin or the Jellyfin app | <https://jellyfin.f9.casa> |

### Get the official Silo app

| Device | Where to get it |
| ------ | --------------- |
| iPhone and iPad | [Silo on the App Store](https://apps.apple.com/app/silo-media-player/id6784878771) |
| Apple TV | [Silo on the App Store](https://apps.apple.com/app/silo-media-player/id6784878771) (the same listing) |
| Android phone | Test build, not in the Play Store yet: [download the APK](https://github.com/Silo-Server/silo-android/releases/download/beta-latest/silo-android-latest-beta.apk) |
| Android TV and Google TV | Test build, not in the Play Store yet: [download the APK](https://github.com/Silo-Server/silo-android/releases/download/beta-latest/silo-android-tv-latest-beta.apk), or install **Downloader by AFTVnews** on the TV and enter the code `6033910` |
| Roku | Not in the Roku Channel Store yet: [test builds](https://github.com/Silo-Server/silo-roku/releases) can be sideloaded (needs a Roku in developer mode) |
| Any browser | <https://silo.f9.casa> |

The Android and Roku apps are early test builds, so expect some rough edges. If you want the more settled option on those devices, use a Jellyfin-compatible app instead (below).

Third-party Jellyfin clients connect through Silo's Jellyfin-compatible endpoint, which is the second address. Don't use `silo.f9.casa` in a Jellyfin app, or `jellyfin.f9.casa` in the Silo app.

### Signing in on the apps

The apps can't open the F9 sign-in page, so you sign them in from a device where you are already signed in:

1. In the app, choose to sign in with a code. It shows a short code.
2. On a device where you are signed in to Silo, choose **Sign in a TV or device** in the Silo app, or open <https://silo.f9.casa/activate> in a browser, and type the code in.
3. The app signs in. The code only lasts a few minutes, so do this straight away.

See [Your account](../getting-started/your-account.md) for more.

### Android TV, Google TV and Fire TV: Wholphin

[Wholphin](https://github.com/damontecres/Wholphin) is a modern, fast TV app with a much nicer interface than most TV apps. It works well with a remote and has good subtitle and audio options.

<p class="store-badges">
<a href="https://play.google.com/store/apps/details?id=com.github.damontecres.wholphin"><img src="../../assets/badges/google-play.png" alt="Get it on Google Play"></a>
</p>

**Fire TV:** Wholphin is in the Amazon Appstore. You can also install it from the [GitHub releases](https://github.com/damontecres/Wholphin/releases).

### iPhone, iPad and Apple TV: Swiftfin

[Swiftfin](https://github.com/jellyfin/Swiftfin) is a Jellyfin-compatible app for iOS and Apple TV.

<p class="store-badges">
<a href="https://apps.apple.com/app/id1604098728"><img src="../../assets/badges/app-store.svg" alt="Download on the App Store"></a>
</p>

### Phones (Android and iPhone): Streamyfin

[Streamyfin](https://github.com/streamyfin/streamyfin) is a polished phone app with downloads for offline watching.

<p class="store-badges">
<a href="https://apps.apple.com/app/id6593660679"><img src="../../assets/badges/app-store.svg" alt="Download on the App Store"></a>
<a href="https://play.google.com/store/apps/details?id=com.fredrikburmester.streamyfin"><img src="../../assets/badges/google-play.png" alt="Get it on Google Play"></a>
</p>

### Anything else

Smart TVs and other devices can use the official Jellyfin app from their app store (it works with Silo), or just open the website in a browser.

## Can't find something?

Request it in Silo itself, on the website at <https://silo.f9.casa> or in the official Silo app: select your **User icon**, then **Requests**. Search for the title and request it, and Silo passes it to the server, which finds and downloads it automatically. It usually appears within a few hours.

Very new or obscure titles can take a while or may not be available. Please search first, so the same thing isn't requested twice.

## Tips

- Use **Continue Watching** on the home screen to resume.
- During playback, use the subtitle or language button to change them.
- If playback stutters on Wi-Fi, try lowering the quality.
