 rem @desc a 160A doublewide scene: plotmap of alphadata tiles, plotchars from alphadata, plotvalue, a framed sprite
 rem @screenshot
 rem @expect score0 = $01 $23 $45
 rem @expect score1 = $98 $76 $54
 set doublewide on
 displaymode 160A
 P1C1 = $12
 P1C2 = $F6
 P1C3 = $FC
 P2C1 = $62
 P2C2 = $86
 P2C3 = $AC
 incgraphic tileset_blanks.png 160A 3 0 1 2
 incgraphic tileset_rocks.png
 incgraphic scoredigits_8_wide.png
 incgraphic alphabet_8_wide.png 160A 0 2 1 3
 incgraphic herodown1.png
 incgraphic herodown2.png
 P0C1 = herodown1_color1
 P0C2 = herodown1_color2
 P0C3 = herodown1_color3
 characterset tileset_blanks
 clearscreen
 plotmap screen1map 1 0 0 20 12
 plotchars demotext 2 64 3 4
 score0 = 12345
 score1 = 987654
 plotvalue scoredigits_8_wide 2 score0 6 56 11
 plotvalue scoredigits_8_wide 2 score1 6 56 10
 rem ** second frame of the hero animation
 x = 1
 plotsprite herodown1 0 40 100 x
 plotsprite herodown1 0 100 60
testdone
 drawscreen
 goto testdone

 alphadata demotext alphabet_8_wide
 'demo'
end

 alphachars ' abcdefghijklmnopqrstuvwxyz'

 alphadata screen1map tileset_blanks
 'hifgfg        fgfghi'
 'hi                hi'
 'hi                hi'
 'fg                fg'
 '                    '
 '                    '
 '                    '
 '                    '
 'hi                hi'
 'hi                hi'
 'hi              dehi'
 'fgfgfg        fgfgfg'
end
