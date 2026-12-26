 rem @desc macro definitions and callmacro with arguments
 rem @expect a = 7
 rem @expect b = 9
 rem @expect c = 12
 macro setvar
 {1} = {2}
end
 macro addto
 {1} = {1} + {2}
end
 callmacro setvar a 7
 callmacro setvar b 9
 callmacro setvar c 2
 callmacro addto c 10
testdone
 goto testdone
