 rem @desc multiplying by a decimal is an error; v0.41 looped forever writing a huge 7800.asm
 rem @compile-error ERROR +line 7: decimal values can only be added or subtracted, not used with *
 dim Ypos = a
 dim Yvelocity = b
 Ypos = 200
 Yvelocity = 3
 if Ypos > 184 && !Yvelocity{7} then Ypos = 184 : Yvelocity = 0 - Yvelocity * .8
