 rem @desc inline assembly blocks share variables with basic code
 rem @expect a = 40
 rem @expect b = 10
 rem @expect c = 41
 a = 40
 asm
 lda a
 lsr
 lsr
 sta b
end
 c = a + 1
testdone
 goto testdone
