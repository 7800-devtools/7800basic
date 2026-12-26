 rem @desc 128kBANKRAM: MARIA reads a character map from the selected RAM bank ("vwxyz" from bank 2, not "abcde" from bank 1)
 rem @screenshot
 rem @cart EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem @expect a = 2 44
 set romsize 128kBANKRAM
 displaymode 160A
 set zoneheight 8
 set doublewide on
 incgraphic alphabet_8_wide.png 160A 0 2 1 3
 characterset alphabet_8_wide
 BACKGRND = $00
 P2C1 = $62
 P2C2 = $86
 P2C3 = $AC
 dim map = $4000
 rem ** the same address in both RAM banks: doublewide chars use even indexes, 2=a ... 52=z
 loadrambank bank1
 memcpy map row1 5
 loadrambank bank2
 memcpy map row2 5
 loadrambank bank1
 a = map[0]
 loadrambank bank2
 b = map[0]
 clearscreen
 plotmap map 2 16 4 5 1
 goto testdone

 bank 8
testdone
 drawscreen
 goto testdone

 data row1
 2, 4, 6, 8, 10
end
 data row2
 44, 46, 48, 50, 52
end
