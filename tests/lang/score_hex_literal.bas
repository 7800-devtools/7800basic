 rem @desc assigning a $-prefixed BCD literal to a score variable
 rem @xfail the score assignment splits the literal text including the "$": "score0 = $012345" emits "lda #$-120" (assembled as $88), $12, $34
 rem @expect score0 = $01 $23 $45
 rem @expect score1 = $00 $10 $00
 score0 = $012345
 score1 = $001000
testdone
 goto testdone
