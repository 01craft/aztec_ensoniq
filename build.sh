#! /bin/bash

# Build script for aztecsoniq

proj_path="/Volumes/Home/dev/appleii/proj/aztec_soniq/"

echo 
echo
echo "-_Building --->"
echo

destination_image="/Volumes/Home/dev/appleii/served_disks/aztecgs.po"
emulation_image="/Volumes/Home/dev/appleii/emulator_disks/aztecgs.po"
# cadius createfolder $destination_image /XSLINGER/XS.DATA
# cadius replacefile $destination_image /XSLINGER build_extra/PRODOS#FF0000
# cadius replacefile $destination_image /XSLINGER build_extra/BASIC.SYSTEM#FF2000

# cadius replacefile $destination_image /XSLINGER/XS.DATA xs.data/CREDITS.NTP\#D50008


cadius replacefile $destination_image /AZTECGS graphics/ad_title_c1_1/TITLESCRN\#C10000
cadius replacefile $emulation_image /AZTECGS graphics/ad_title_c1_1/TITLESCRN\#C10000

# echo "************ converting MOD"
# php /Volumes/Home/dev/appleii/ntpsources/ntpconverter.php '/Volumes/Home/dev/appleii/proj/aztec_soniq/sounds/aztec.mod' STREAM_ENFORCE
# echo "Copying aztec.ntp to remote"
./build_sound_list.sh $proj_path/sounds/aztec1.mod 1 > soundfx_list.s
./build_sound_list.sh $proj_path/sounds/aztec2.mod 2 >> soundfx_list.s

cadius replacefile $destination_image /AZTECGS/SND.DATA SOUNDS/AZTEC1.NTP #sounds/aztec/aztec1.ntp
cadius replacefile $emulation_image /AZTECGS/SND.DATA SOUNDS/AZTEC1.NTP #sounds/aztec/aztec1.ntp
# cadius addfile $destination_image /DEV8/PROJ/SND.DATA sounds/aztec1.ntp
# cadius addfile $emulation_image /DEV8/PROJ/SND.DATA sounds/aztec1.ntp
# cadius deletefile $destination_image /DEV8/PROJ/SND.DATA/AZTEC2.NTP #sounds/aztec/aztec2.ntp
# cadius deletefile $emulation_image /DEV8/PROJ/SND.DATA/AZTEC2.NTP #sounds/aztec/aztec2.ntp
cadius replacefile $destination_image /AZTECGS/SND.DATA SOUNDS/AZTEC2.NTP
cadius replacefile $emulation_image /AZTECGS/SND.DATA SOUNDS/AZTEC2.NTP

cadius replacefile $destination_image /AZTECGS/SND.DATA MUSIC/TITLE.NTP\#D50008
cadius replacefile $emulation_image /AZTECGS/SND.DATA MUSIC/TITLE.NTP\#D50008

cadius replacefile $destination_image /AZTECGS/SND.DATA MUSIC/CREDITS.NTP\#D50008
cadius replacefile $emulation_image /AZTECGS/SND.DATA MUSIC/CREDITS.NTP\#D50008



echo "********* copying ART"
for artfile in graphics/ART/*; 
do
    cadius replacefile $destination_image /AZTECGS/ART $artfile
    cadius replacefile $emulation_image   /AZTECGS/ART $artfile
done



# cadius deletefile $destination_image  /XSLINGER/xs.data/TITLESONG.NTP
# cadius replacefile $destination_image /XSLINGER/XS.DATA xs.data/TITLESONG.NTP\#D50008
# cadius replacefile $destination_image /XSLINGER/XS.DATA xs.data/ENDGAME.NTP\#D50008

# cadius replacefile $destination_image /XSLINGER/XS.DATA xs.data/SPLASH.SHR\#C10000

# cadius replacefile $destination_image /XSLINGER VIEW.README\#FC0801
# cadius replacefile $destination_image /XSLINGER README\#040000

# echo "************ Building A2.FONT.BIG"
# merlin_build.sh font_a2_big.s A2.FONT.BIG ${destination_image} /XSLINGER/XS.DATA 06 2000 > /dev/null
# #cadius REPLACEFILE $destination_image /XSLINGER/DATA A2.FONT.BIG\#062000

# echo "************ Building CONTROLS.SCRN"
# merlin_build.sh controls_screen.s CONTROLS.SCRN ${destination_image} /XSLINGER/XS.DATA 06 2000 # > /dev/null
# #cadius REPLACEFILE $destination_image /XSLINGER/XS.DATA CONTROLS.SCRN\#062000

# echo "************ Building ABOUT.SCRN"
# merlin_build.sh about_screen.s ABOUT.SCRN ${destination_image} /XSLINGER/XS.DATA 06 2000 # > /dev/null
# #cadius REPLACEFILE $destination_image /XSLINGER/XS.DATA ABOUT.SCRN\#062000

# echo "************ Building LARGESPR"
# merlin_build.sh largespr.s LARGESPR ${destination_image} /XSLINGER/XS.DATA 06 2000 > /dev/null
# #cadius REPLACEFILE $destination_image /XSLINGER/XS.DATA LARGESPR\#062000




echo "************ Building PATCHER"
merlin_build.sh patcher.s PATCHER ${destination_image} /AZTECGS 06 2000 #> /dev/null
merlin_build.sh patcher.s PATCHER ${emulation_image} /AZTECGS 06 2000 #> /dev/null
#cadius REPLACEFILE $destination_image /XSLINGER/XS.DATA LARGESPR\#062000


echo "************ Building NTPPLAYER"
merlin_build.sh ninjatrackerplus.s NTPPLAYERA /Volumes/Home/dev/appleii/served_disks/aztecgs.po /AZTECGS FF 2000 > /dev/null
merlin_build.sh ninjatrackerplus.s NTPPLAYERA /Volumes/Home/dev/appleii/emulator_disks/aztecgs.po /AZTECGS FF 2000 > /dev/null


echo "************ Building SYS"
merlin_build.sh aztecsoniq.s AZTECGS.SYSTEM /Volumes/Home/dev/appleii/served_disks/aztecgs.po /AZTECGS FF 2000 #> /dev/null
merlin_build.sh aztecsoniq.s AZTECGS.SYSTEM /Volumes/Home/dev/appleii/emulator_disks/aztecgs.po /AZTECGS FF 2000 #> /dev/null
# mv XSLINGER\#FF2000 XSLINGER.SYSTEM\#FF2000
# cadius replacefile /Volumes/Home/dev/appleii/served_disks/xslingerHD.po /XSLINGER XSLINGER.SYSTEM\#FF2000
#cadius renamefile /Volumes/Home/dev/appleii/served_disks/xslingerHD.po /XSLINGER/XSLINGER XSLINGER.SYSTEM


# update AZTEC.1 image from emulator disk to served disk
# cadius extractfile aztecgs.po /AZTECGS/AZTEC.1 .
# cadius replacefile ../served_disks/aztecgs.po /AZTECGS AZTEC.1\#000000






date