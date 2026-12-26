 rem @desc a RAM character map: memset/memcpy fill, pokechar/peekchar, plotmap from RAM
 rem @screenshot
 rem @expect a = 6
 rem @expect b = 4
 rem @expect c = 0
 rem @expect $2200 = 2 4 6 8 10 0 0 0
 rem @expect $220A = 6
 rem @expect $221F = 52
 displaymode 160A
 set zoneheight 8
 set doublewide on
 incgraphic alphabet_8_wide.png 160A 0 2 1 3
 characterset alphabet_8_wide
 BACKGRND = $00
 P2C1 = $62
 P2C2 = $86
 P2C3 = $AC
 dim map = $2200
 rem ** an 8x4 map; doublewide chars use even indexes (2 bytes each): 2=a 4=b ... 52=z
 memset map 0 32
 memcpy map row0 5
 pokechar map 2 1 8 4 6
 pokechar map 7 3 8 4 52
 a = peekchar(map, 2, 0, 8, 4)
 b = peekchar(map, 1, 0, 8, 4)
 c = peekchar(map, 0, 2, 8, 4)
 clearscreen
 plotmap map 2 16 4 8 4
testdone
 drawscreen
 goto testdone

 data row0
 2, 4, 6, 8, 10
end
