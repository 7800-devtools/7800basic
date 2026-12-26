; game.asm - the game part of asmshell, written in 6502 assembly.
;
; It uses the variables the basic program dims (shipx, shipy), the graphics it
; imports (hero, alphabet_8_wide, and the "title" alphadata), and runtime routines
; described in docs/runtime_api.md.

gameinit
    lda #76
    sta shipx
    lda #96
    sta shipy
    rts

gameframe
    ; move with the joystick. SWCHA bits 7/6/5/4 are P0 right/left/down/up, 0 = pressed.
    lda SWCHA
    asl
    bcs notright
    inc shipx
notright
    asl
    bcs notleft
    dec shipx
notleft
    asl
    bcs notdown
    inc shipy
notdown
    asl
    bcs notup
    dec shipy
notup

    ; the title text: palette 1, 15 characters, x = 20, zone 2
    CALLPLOTCHARS title, 1, 15, #20, #2

    ; the sprite: palette 0, at shipx, shipy
    CALLPLOTSPRITE hero, 0, shipx, shipy
    rts
