#!/bin/sh
# Draws the "Brasa" icon theme into ./Brasa: files are cartridges, folders are
# boxes of them, and the trash burns. What isn't here comes from Adwaita.
#   ./make.sh
set -e
cd "$(dirname "$0")"
T=Brasa; rm -rf "$T/scalable"; mkdir -p "$T/scalable/mimetypes" "$T/scalable/places" "$T/scalable/devices" "$T/scalable/status"

YELLOW='#ffc531' GOLD='#d9981a' RED='#ff4a3d' INK='#f6eee3' DARK='#1c0e08' BODY='#4a3f39' EDGE='#8d8076'
BLUE='#7fb2e5' GREEN='#a5c46b' ORANGE='#ff9a3d' PINK='#f08bb4' VIOLET='#b79be8'

l() { printf '  <path d="%s" stroke="%s" stroke-width="%s"/>\n' "$2" "$1" "${3:-1.9}"; }   # line
f() { printf '  <path d="%s" fill="%s"/>\n' "$2" "$1"; }                                    # fill
o() { printf '  <circle cx="%s" cy="%s" r="%s" fill="%s"/>\n' "$2" "$3" "$4" "$1"; }        # dot
svg() {
    printf '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none" stroke-linecap="round" stroke-linejoin="round">\n%s\n</svg>\n' "$2" >"$T/scalable/$1.svg"
}
also() { from=$1; shift; for to; do ln -sf "$(basename "$from").svg" "$T/scalable/$(dirname "$from")/$to.svg"; done; }

# a box with two cartridges looking out. $2: the mark on its front, around 16,20
box() { svg "$1" "$(f $RED 'M9.500 4H14a1.500 1.500 0 0 1 1.500 1.500V13H6V7.500Z'; f $INK 'M20 6.500h4.500a1.500 1.500 0 0 1 1.500 1.500V13H17V9.500Z'; f $YELLOW 'M7 11.500H27a2 2 0 0 1 2 2V23.500L24.500 28H5a2 2 0 0 1-2-2V15.500Z'; echo "$2")"; }
# a cartridge: $2 the colour of the label, $3 what's on it, around 16,13.5
cart() { svg "$1" "$(f $BODY 'M11 2.500H23.500a2 2 0 0 1 2 2V21.500L21 26H8.500a2 2 0 0 1-2-2V7Z'; l $EDGE 'M11 2.500H23.500a2 2 0 0 1 2 2V21.500L21 26H8.500a2 2 0 0 1-2-2V7Z' 1.1; f $YELLOW 'M9 27.200h2.400V30H9ZM12.800 27.200h2.400V30H12.800ZM16.600 27.200H19V30H16.600Z'; f "$2" 'M12.500 5.500H21.500a1.200 1.200 0 0 1 1.200 1.200V20.300a1.200 1.200 0 0 1-1.200 1.200H10.500a1.200 1.200 0 0 1-1.200-1.200V8.700Z'; echo "$3")"; }

# boxes
box places/folder ''
box places/folder-documents "$(l $DARK 'M11 17.500h10M11 22h6' 2.2)"
box places/folder-download "$(l $DARK 'M16 15v8.500M12.300 20.200l3.700 3.700l3.700-3.700' 2.2)"
box places/folder-pictures "$(l $DARK 'M9.500 24l4.500-5.500l3 3.500l2-2l3.500 4' 2.1; o $RED 21.300 16.400 1.900)"
box places/folder-music "$(l $DARK 'M14 23v-7l6.500-1.300v7' 2; o $DARK 12.400 23 2.100; o $DARK 18.900 21.700 2.100)"
box places/folder-videos "$(f $DARK 'M12.800 15.600v8.300a.7.7 0 0 0 1 .6l7.300-4.150a.7.7 0 0 0 0-1.200l-7.300-4.150a.7.7 0 0 0-1 .6Z')"
box places/folder-projects "$(l $DARK 'M12.500 16l-4 3.800l4 3.800M19.500 16l4 3.800l-4 3.800' 2.2)"
box places/folder-templates "$(l $DARK 'M9.500 16h5.500v7.500H9.500ZM18.500 16h4.500M18.500 19.750h4.500M18.500 23.500h2.500' 2)"
box places/folder-publicshare "$(l $DARK 'M11.500 19.800l9-3.800M11.500 19.800l9 3.800' 1.9; o $DARK 11.500 19.800 2.300; o $DARK 20.700 15.900 2.300; o $DARK 20.700 23.700 2.300)"
box places/folder-remote "$(l $DARK 'M10.500 23.500a9 9 0 0 1 9-8.500M15 23.500a4.500 4.500 0 0 1 4.500-4.200' 2.2; o $RED 20 23.300 1.900)"
box places/folder-drag-accept "$(l $DARK 'M11 19.800l3.600 3.600l7-7' 2.6)"
# open: the cartridge comes out
svg status/folder-open "$(f $RED 'M12.500 2H19a1.500 1.500 0 0 1 1.500 1.500V14H9V5.500Z'; l $DARK 'M12.500 7.500h4.500' 1.8; f $YELLOW 'M7 13.500H27a2 2 0 0 1 2 2V23.500L24.500 28H5a2 2 0 0 1-2-2V17.500Z'; l $DARK 'M12 20.800l4-3.500l4 3.500' 2.2)"
cp "$T/scalable/places/folder.svg" "$T/scalable/mimetypes/inode-directory.svg"

# cartridges
cart mimetypes/text-x-generic $INK "$(l $DARK 'M12.500 11h7M12.500 14.300h7M12.500 17.600h4' 1.6)"
cart mimetypes/x-office-document $BLUE "$(l $DARK 'M12.500 10.300h7' 2.4; l $DARK 'M12.500 14.300h7M12.500 17.600h4' 1.6)"
cart mimetypes/application-pdf $RED "$(l $INK 'M12 18c3.200-2.200 4.300-5.300 3.700-8.200c-1.300 2.500.7 6.600 4.500 7.200c-2.800-.8-5.600-.3-8.200 1' 1.6)"
cart mimetypes/x-office-spreadsheet $GREEN "$(l $DARK 'M12.200 10.200h7.600v7.600h-7.600ZM16 10.200v7.600M12.200 14h7.600' 1.5)"
cart mimetypes/x-office-presentation $ORANGE "$(l $DARK 'M12.600 18v-2.800M16 18v-7.500M19.400 18v-5' 2.1)"
cart mimetypes/x-office-drawing $PINK "$(l $DARK 'M12.300 18l.8-2.800l5-5l2 2l-5 5Z' 1.6)"
cart mimetypes/x-office-addressbook $BLUE "$(o $DARK 16 11.600 2.200; l $DARK 'M12.300 18a3.800 3.800 0 0 1 7.400 0' 1.8)"
cart mimetypes/image-x-generic $PINK "$(l $DARK 'M11.800 18l3-4.200l2 2.500l1.200-1.300l2.200 3' 1.7; o $DARK 19 10.800 1.400)"
cart mimetypes/audio-x-generic $VIOLET "$(l $DARK 'M12 12.500v3M14.700 10.200v7.600M17.400 11.800v4.400M20 13v2' 1.8)"
cart mimetypes/video-x-generic $RED "$(f $INK 'M13.200 10.200v7.600a.6.6 0 0 0 .9.500l6.400-3.800a.6.6 0 0 0 0-1l-6.400-3.800a.6.6 0 0 0-.9.500Z')"
cart mimetypes/package-x-generic $YELLOW "$(l $DARK 'M9.500 13.500h4.200M18.300 13.500h4.200' 1.6; l $DARK 'M13.900 11.300h4.200v4.600h-4.200Z' 1.7)"
cart mimetypes/text-html $ORANGE "$(l $DARK 'M14.200 10.700l-2.700 3.300l2.700 3.300M17.800 10.700l2.700 3.300l-2.700 3.300' 1.8)"
cart mimetypes/text-x-script $DARK "$(l $GREEN 'M12 10.500l3.200 3.200l-3.200 3.200' 1.9; l $YELLOW 'M16.700 17.300h3' 1.9)"
cart mimetypes/font-x-generic $INK "$(l $DARK 'M12.500 18.200L16 9.800l3.500 8.400M13.800 15.600h4.400' 1.7)"
cart mimetypes/model $VIOLET "$(l $DARK 'M16 9.300l4 2.300v4.700l-4 2.300l-4-2.300v-4.700ZM12.200 11.800L16 14l3.800-2.200M16 14v4.400' 1.4)"
cart mimetypes/application-certificate $GREEN "$(l $DARK 'M12.200 14l2.600 2.700l5-5.400' 2)"
cart mimetypes/application-x-generic $EDGE "$(l $DARK 'M14 11.800a2.100 2.100 0 1 1 3 1.900c-.7.400-1 .8-1 1.500' 1.8; o $DARK 16 17.900 1.100)"
cart mimetypes/inode-symlink $INK "$(l $RED 'M12.500 17.800v-1.600a3 3 0 0 1 3-3h4M17 10.500l2.700 2.700l-2.700 2.700' 1.8)"
also mimetypes/text-x-generic text-x-preview
also mimetypes/x-office-document x-office-document-template
also mimetypes/x-office-spreadsheet x-office-spreadsheet-template
also mimetypes/x-office-presentation x-office-presentation-template

# programs: a button between the two corners of the logos
prog() { svg "$1" "$(l $INK 'M3.500 11.500V7.500L7.500 3.500H11.500M28.500 20.500V24.500L24.500 28.500H20.500' 2.2; f "$2" 'M11 7H23a2 2 0 0 1 2 2V21L21 25H9a2 2 0 0 1-2-2V11Z'; echo "$3")"; }
prog mimetypes/application-x-executable $RED "$(f $INK 'M17.800 9.500L11.300 17h4l-1.200 5.500L20.700 15h-4Z')"
prog mimetypes/application-x-sharedlib $VIOLET "$(l $DARK 'M12 12.500h8M12 16h8M12 19.500h8' 1.9)"
prog mimetypes/application-x-addon $GREEN "$(l $DARK 'M16 11.500v9M11.500 16h9' 2.4)"
prog mimetypes/application-x-firmware $ORANGE "$(l $DARK 'M13 13h6v6h-6Z' 2.2)"
also mimetypes/application-x-addon x-package-repository

# places
svg places/user-home "$(f $YELLOW 'M16 4L28 14.500V26a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V14.500Z'; f $RED 'M21.500 4H25.500V10.500L21.500 7Z'; f $DARK 'M14.500 18H20V28H12V20.500Z')"
# a tiled desktop
svg places/user-desktop "$(f $BODY 'M7 4.500H27a2 2 0 0 1 2 2V19.500L25.500 23H5a2 2 0 0 1-2-2V8.500Z'; f $YELLOW 'M8.500 7H15V20.500H5.500V10Z'; f $RED 'M17 7h9.500v5.500H17Z'; f $INK 'M17 14.500h9.500V18.500L24.500 20.500H17Z'; l $EDGE 'M11 27.500h10' 2.2)"
cp "$T/scalable/places/user-desktop.svg" "$T/scalable/devices/computer.svg"
svg places/user-bookmarks "$(f $RED 'M11 3.500H22a2 2 0 0 1 2 2V28.500L16 23L8 28.500V6.500Z'; o $INK 16 12 2.600)"
svg places/network-server "$(f $BODY 'M7 4H27a2 2 0 0 1 2 2V14H3V8ZM3 17H29V24L25 28H5a2 2 0 0 1-2-2Z'; l $YELLOW 'M8 9.500h8M8 22h8' 2.2; o $GREEN 24 9.500 1.700; o $RED 24 22 1.700)"
svg places/network-workgroup "$(l $EDGE 'M16 12v5M8 21v-4h16v4' 2; f $YELLOW 'M13 3.500H21V12H11V5.500Z'; f $RED 'M5 20H12.500V28.500H3V22Z'; f $INK 'M19.500 20H29V26L26.500 28.500H19.500Z')"

# the trash: embers when it's empty, on fire when it isn't
bin() { f $BODY 'M6 14H26L24.500 26a2.500 2.500 0 0 1-2.500 2.200H10A2.500 2.500 0 0 1 7.500 26Z'; l $EDGE 'M4.500 14H27.500' 2.4; l "$1" 'M12.500 18.500l.4 5M19.500 18.500l-.4 5M16 18.500v5' 1.900; }
svg places/user-trash "$(f $GOLD 'M12.500 13.500l1.700-3l1.500 1.700l1.600-3.200l2.700 4.500Z'; bin $EDGE)"
svg status/user-trash-full "$(f $RED 'M8 14C6.500 9.500 10.500 8 11 3.500C13 4.800 14 6.300 14.200 8C16 6.500 16.800 4 16 1.500C20.500 3.500 21.500 7 21.300 9C22.300 8.500 22.800 7.500 22.800 6.300C25.500 9 25.300 12 24 14Z'; f $YELLOW 'M12 14c-.8-2.500 1.300-3.200 1.700-5.200c1.500 1 1.900 2 1.900 3c1-.7 1.600-2 1.500-3.300c2.600 1.700 3.200 3.700 2.500 5.500Z'; bin $YELLOW)"

# drives
svg devices/drive-harddisk "$(f $BODY 'M8 7H26.500a2.500 2.500 0 0 1 2.500 2.500V21.500L25 25.500H5.500A2.500 2.500 0 0 1 3 23V12Z'; l $EDGE 'M8 7H26.500a2.500 2.500 0 0 1 2.500 2.500V21.500L25 25.500H5.500A2.500 2.500 0 0 1 3 23V12Z' 1.1; f $YELLOW 'M9.500 10.500H25V14.500H7V13Z'; l $INK 'M8 20h7' 2.200; o $RED 23.500 20 1.800)"
svg devices/drive-removable-media "$(f $INK 'M11.500 3H20.500V12H11.500Z'; f $DARK 'M13.300 5.500h1.900v3h-1.900ZM16.800 5.500h1.900v3h-1.900Z'; f $RED 'M10.500 11H22a2 2 0 0 1 2 2V25.500L20.500 29H10a2 2 0 0 1-2-2V13.500Z'; l $INK 'M13 20h6' 2.200)"
cp "$T/scalable/devices/drive-removable-media.svg" "$T/scalable/devices/media-removable.svg"
svg devices/drive-optical "$(o $VIOLET 16 16 13; f $INK 'M16 16L26 7.700A13 13 0 0 1 28.900 14.200Z'; o $DARK 16 16 4.600; o $INK 16 16 1.800)"
cp "$T/scalable/devices/drive-optical.svg" "$T/scalable/devices/media-optical.svg"
svg devices/phone "$(f $BODY 'M12 2.500H22.500a2 2 0 0 1 2 2V25.500L20.500 29.500H9.500a2 2 0 0 1-2-2V7Z'; f $YELLOW 'M12.800 5.500H21.500V14H10.500V7.800Z'; f $RED 'M10.500 16h5v7.500h-5Z'; f $INK 'M17.500 16h4v7.500h-4Z')"

cat >"$T/index.theme" <<THEME
[Icon Theme]
Name=Brasa
Comment=Cartridges, boxes of them and a trash that burns
Inherits=Adwaita
Directories=scalable/mimetypes,scalable/places,scalable/devices,scalable/status
$(for d in mimetypes:MimeTypes places:Places devices:Devices status:Status; do printf '\n[scalable/%s]\nContext=%s\nSize=32\nMinSize=8\nMaxSize=512\nType=Scalable\n' "${d%:*}" "${d#*:}"; done)
THEME
