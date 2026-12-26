 rem ** asmshell - a game written mostly in 6502 assembly, on the 7800basic runtime.
 rem **
 rem ** this basic program only sets things up and runs the frame loop. 7800basic
 rem ** provides the display setup, graphics import, controller and console
 rem ** handling, and the runtime routines; the game itself is in game.asm, which
 rem ** calls those routines (see docs/runtime_api.md, and the CALLPLOTSPRITE and
 rem ** CALLPLOTCHARS macros in includes/7800macro.h).
 rem **
 rem ** you only pay for the runtime features your set options and statements use.

 displaymode 160A
 set zoneheight 16
 set doublewide on

 incgraphic gfx/hero.png
 incgraphic gfx/alphabet_8_wide.png 160A 0 2 1 3
 characterset alphabet_8_wide

 BACKGRND = $00
 P0C1 = $36 : P0C2 = $1A : P0C3 = $0F
 P1C1 = $82 : P1C2 = $86 : P1C3 = $8A

 rem ** variables the assembly code uses. a-z are in zero page.
 dim shipx = a
 dim shipy = b

 asm
 jsr gameinit
end

main
 clearscreen
 asm
 jsr gameframe
end
 drawscreen
 goto main

 rem ** text for the assembly code to plot (2 = a, 4 = b ... with doublewide)
 alphadata title alphabet_8_wide
 'assembly inside'
end

 rem ** the game code. it goes after "goto main", so the program never runs into it.
 inline game.asm
