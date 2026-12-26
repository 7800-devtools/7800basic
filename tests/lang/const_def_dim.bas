 rem @desc const, def textual substitution (incl. bit defs), dim aliases of variables and RAM
 rem @expect a = 5
 rem @expect myvar = 5
 rem @expect b = $AB
 rem @expect c = 3
 rem @expect gameflags = %10100011
 rem @expect d = 1
 rem @expect e = 0
 rem @expect f = 1
 rem @expect $2400 = 42
 const Five = 5
 const Mask = $0F
 dim myvar = a
 myvar = Five
 b = $AB
 rem ** def substitutes text before compiling
 dim gameflags = var10
 def level = gameflags & Mask
 def showtitle = gameflags{5}
 def gameover = gameflags{7}
 gameflags = 3
 c = level
 showtitle = 1
 gameover = 1
 d = 0
 if showtitle || gameover then d = 1
 e = 0 : if gameflags{6} then e = 1
 f = 0 : if level = 3 then f = 1
 dim ramvar = $2400
 ramvar = 42
testdone
 goto testdone
