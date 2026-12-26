 rem @desc savescreen/restorescreen keep the background and drop objects plotted after the save
 rem @screenshot
 rem @expect frames = 3
 displaymode 320A
 set zoneheight 8
 incgraphic atascii.png 320A
 characterset atascii
 alphachars ASCII
 BACKGRND = $00
 P0C2 = $0F
 P1C2 = $46
 dim frames = var0
 clearscreen
 plotchars 'Background, saved' 0 0 1
 savescreen
 plotchars 'Plotted after save: gone' 1 0 3
 drawscreen
 restorescreen
 plotchars 'Plotted after restore' 1 0 5
 drawscreen
 rem ** restoring repeatedly gives the same screen
 restorescreen
 plotchars 'Plotted after restore' 1 0 5
 frames = 3
testdone
 drawscreen
 goto testdone
