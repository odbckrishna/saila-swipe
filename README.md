# Saila Swipe

An iPhone app for clearing out your photo library by swiping, like a dating app:

- **Swipe left** to send a photo or video to the **delete bin**.
- **Swipe right** to **keep** it.
- Open the bin, check the thumbnails, tap any you want to rescue, then **delete them all with one tap**.

Everything happens on the iPhone. No photos are uploaded anywhere.

## Features in this first version

- Swipe screen with a card stack, KEEP / DELETE stamps while dragging, undo and a gentle buzz on each swipe
- Delete bin with rescue (tap a thumbnail), rescue all and delete all
- Deleted items go to **Recently Deleted** in Photos, where iOS keeps them for 30 days
- Five colour themes (Sunset, Ocean, Lavender, Forest, Rose); one choice changes every screen
- The Saila Swipe logo: glossy orange "Saila", glossy blue "Swipe" and a smiling photo-card mascot
- Adventure-game feel: raised "chunky" buttons, coins for each photo cleared, a delete combo counter, a daily quest (clear 50 photos) and a "Level complete!" screen
- Calm background music with an on/off button (stays quiet when the iPhone is on silent)

## Run it

You need a Mac with Xcode 15 or later.

1. Install XcodeGen: `brew install xcodegen`
2. In this folder, run `xcodegen` to create `SailaSwipe.xcodeproj`
3. Open the project in Xcode, choose your team under *Signing & Capabilities*, and run it on your iPhone

### Background music

Add a royalty-free track you are allowed to use, named `calm.mp3`, to the `SailaSwipe` folder, then run `xcodegen` again. Without it, the music button simply does nothing.

## Next ideas

- Duplicates and similar-shots screen (pick the best shot in each group)
- Smart piles: screenshots, large videos, blurry shots
- Sort by month and remember where you stopped
- Swipe up for favourites
- Home Screen widget with today's quest
- Face ID lock on the delete bin
