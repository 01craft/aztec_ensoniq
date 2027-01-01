# Aztec "gS" for ProDOS 8

## About this game

Aztec was a groundbreaking game for what it did back in 1982, but one thing I've always felt was missing was audio.  So I wondered how the best Apple II sound chip, the Ensoniq in the IIGS, could help remedy things. 

It turned out the source code to Aztec was recovered and posted to archive.org.  From there I was able to cobble together a way to patch the game to insert sound queues at (most of) the appropriate spots.  And thanks to NinjaForce's awesome NinjaTracker+, I was able to use their audio streaming routines to put in some pretty nice sounds.  You'll find stereo panning is there as well.

This is the original 8-bit Aztec game with my Ensoniq audio work for the Apple IIgs as presented at Kansasfest 2023. Gameplay uses the original Apple II Hi-Res graphics. 



## Running it

The disk is bootable and you can otherwise launch the SYSTEM from it mounted in ProDOS BYE.  Don't expect to be able to quit cleanly back to ProDOS once launched though...

## AI
AI contributions to this code are mostly limited to the credits SHR art and a recent tweak to collect the 2023 code into a convenient single launcher.

The two songs (theme, and credits) are original and not AI generated.



**[Release disk](dist/aztec_ensoniq.po)** · **[Review the Codex additions](release/REVIEW.md)** · **[Build-only assembly diff](release/compat.patch)**

