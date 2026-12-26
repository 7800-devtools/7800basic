 rem @desc plotsprite placement: corners, zone-straddling y, partly off the left/right edges (x wraps at 256), draw order
 rem @screenshot
 displaymode 160A
 set zoneheight 8
 incgraphic face1.png
 BACKGRND = $00
 P0C1 = $82
 P0C2 = $48
 P0C3 = $FB
 P1C1 = $C4
 P1C2 = $18
 P1C3 = $0F
 clearscreen
 plotsprite face1 0 0 0
 plotsprite face1 0 152 0
 plotsprite face1 0 0 174
 plotsprite face1 0 152 174
 rem ** y values that start mid-zone
 plotsprite face1 0 20 3
 plotsprite face1 0 30 13
 plotsprite face1 1 40 100
 rem ** overlapping: the later sprite is on top
 plotsprite face1 0 80 80
 plotsprite face1 1 84 84
 rem ** partly off screen (x wraps at 256)
 plotsprite face1 1 252 40
 plotsprite face1 1 156 60
testdone
 drawscreen
 goto testdone
