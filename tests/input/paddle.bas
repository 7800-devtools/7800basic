 rem @desc paddles: a paddle turned fully right (charged at the first check) reads steady at the top of the range
 rem ** pixy doesn't emulate 7800 paddles. Two-button mode makes the buttons drive INPT0-INPT3
 rem ** instead (1 = INPT0, 4 = INPT1, 2 = INPT2, 8 = INPT3; pressed reads charged), and pixy
 rem ** holds each input for the whole frame: a paddle that's charged at once, or never.
 rem @session 40 ff 3f 0
 rem @session 60 ff 3f f
 rem @session 60 ff 3f 5
 rem @session 100 ff 3f 5
 rem ** range 60, doubled, then averaged with the last reading: 119 when held
 rem @expect low = 0 0 0 0
 rem @expect high = 119 119 119 119 119 119 119 119 119 119 119 119 119 119 119 119
 rem @expect last = 119 119 0 0
 set paddlerange 60
 set paddlescalex2 on
 set paddlepair on
 dim low = var0
 dim high = var4
 dim last = var20
 dim frames = var24
 dim slot = var25
 changecontrol 0 paddle
 changecontrol 1 paddle
 asm
 ldx #0
 jsr settwobuttonmode
 ldx #1
 jsr settwobuttonmode
end
main
 drawscreen
 frames = frames + 1
 if frames = 35 then low[0] = paddleposition0 : low[1] = paddleposition1 : low[2] = paddleposition2 : low[3] = paddleposition3
 if frames = 75 || frames = 80 || frames = 85 || frames = 95 then gosub record
 if frames < 200 then goto main
 last[0] = paddleposition0 : last[1] = paddleposition1 : last[2] = paddleposition2 : last[3] = paddleposition3
testdone
 goto testdone
record
 high[slot] = paddleposition0 : slot = slot + 1
 high[slot] = paddleposition1 : slot = slot + 1
 high[slot] = paddleposition2 : slot = slot + 1
 high[slot] = paddleposition3 : slot = slot + 1
 return
