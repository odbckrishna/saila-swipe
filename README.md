# Saila Swipe

An iPhone app for clearing out your photo library by swiping, like a dating app:

- **Swipe left** to send a photo or video to the **delete bin**.
- **Swipe right** to **keep** it.
- Open the bin, check the thumbnails, tap any you want to rescue, then **delete them all with one tap**.

Everything happens on the iPhone. No photos are uploaded anywhere.

## Features in this first version

- Swipe screen with a card stack, KEEP / DELETE stamps while dragging, undo and a gentle buzz on each swipe
- Duplicates screen: finds similar shots on the phone (Apple Vision), keeps the best one in each group, and sends the extras to the bin with one tap
- Delete bin with rescue (tap a thumbnail), rescue all and delete all
- Deleted items go to **Recently Deleted** in Photos, where iOS keeps them for 30 days
- Five colour themes (Sunset, Ocean, Lavender, Forest, Rose); one choice changes every screen
- The Saila Swipe logo: glossy orange "Saila", glossy blue "Swipe" and a smiling photo-card mascot
- Adventure-game feel: raised "chunky" buttons, coins for each photo cleared, a delete combo counter, a daily quest (clear 50 photos) and a "Level complete!" screen
- Calm background music with an on/off button (stays quiet when the iPhone is on silent)

## Install on your own iPhone (free, with a Mac)

You need a Mac with Xcode 15 or later and your Apple ID.

1. On the Mac, install XcodeGen: `brew install xcodegen`
2. Download this repository, open Terminal in its folder and run `xcodegen`. This creates `SailaSwipe.xcodeproj`.
3. Open `SailaSwipe.xcodeproj` in Xcode. In *Xcode › Settings › Accounts*, add your Apple ID.
4. Click the SailaSwipe target, open *Signing & Capabilities*, tick *Automatically manage signing* and choose your Apple ID as the Team. If Xcode says the bundle ID is taken, change `com.sailaswipe.app` to something unique, for example `com.yourname.sailaswipe`.
5. Plug your iPhone into the Mac and unlock it. Choose it at the top of Xcode and press Run (▶).
6. On the iPhone, turn on *Settings › Privacy & Security › Developer Mode* when asked, and restart.
7. The first time, go to *Settings › General › VPN & Device Management*, tap your Apple ID and tap *Trust*.

With a free Apple ID the app stops opening after 7 days; press Run again to renew it. A paid Apple Developer account removes that limit and lets you share the app with friends through TestFlight.

### Background music

Add a royalty-free track you are allowed to use, named `calm.mp3`, to the `SailaSwipe` folder, then run `xcodegen` again. Without it, the music button simply does nothing.

## Next ideas

- Smart piles: screenshots, large videos, blurry shots
- Sort by month and remember where you stopped
- Swipe up for favourites
- Home Screen widget with today's quest
- Face ID lock on the delete bin
