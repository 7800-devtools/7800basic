 rem @desc plotchars in 320A: literal strings, all palettes, x/y placement, first and last rows
 rem @screenshot
 displaymode 320A
 set zoneheight 8
 incgraphic atascii.png 320A
 characterset atascii
 alphachars ASCII
 BACKGRND = $00
 P0C2 = $0F
 P1C2 = $46
 P2C2 = $C8
 P3C2 = $1C
 P4C2 = $86
 P5C2 = $36
 P6C2 = $A8
 P7C2 = $58
 clearscreen
 plotchars 'Row 0 at x=0, palette 0' 0 0 0
 plotchars 'Palette 1' 1 0 2
 plotchars 'Palette 2' 2 0 3
 plotchars 'Palette 3' 3 0 4
 plotchars 'Palette 4' 4 0 5
 plotchars 'Palette 5' 5 0 6
 plotchars 'Palette 6' 6 0 7
 plotchars 'Palette 7' 7 0 8
 plotchars 'x=40' 0 40 10
 plotchars 'x=80' 0 80 11
 plotchars '!"#$%&()*+,-./0123456789:;<=>?@' 0 0 13
 plotchars 'ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_' 0 0 14
 plotchars 'abcdefghijklmnopqrstuvwxyz' 0 0 15
 plotchars 'Two strings' 1 0 17
 plotchars 'on one row' 2 64 17
 plotchars 'Last row (23)' 0 0 23
testdone
 drawscreen
 goto testdone
