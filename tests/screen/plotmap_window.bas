 rem @desc plotmap of a window into a larger map, with row offsets below and above 256 bytes
 rem @screenshot
 displaymode 160A
 set zoneheight 8
 set doublewide on
 incgraphic alphabet_8_wide.png 160A 0 2 1 3
 characterset alphabet_8_wide
 BACKGRND = $00
 P0C1 = $62
 P0C2 = $86
 P0C3 = $AC
 dim map = $2200
 rem ** a 40x8 map: row r is all the letter r+1 (doublewide indexes: 2=a, 4=b ... 52=z)
 memset $2200 2 40
 memset $2228 4 40
 memset $2250 6 40
 memset $2278 8 40
 memset $22A0 10 40
 memset $22C8 12 40
 memset $22F0 14 40
 memset $2318 16 40
 rem ** mark row 7, column 5 with "z"
 pokechar map 5 7 40 8 52
 clearscreen
 rem ** rows 1-3 ("b", "c", "d"): offset 40
 plotmap map 0 8 2 6 3 3 1 40
 rem ** row 7 ("h"), from column 3: offset 280, so "z" is the third character
 plotmap map 0 8 7 6 1 3 7 40
testdone
 drawscreen
 goto testdone
