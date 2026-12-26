 rem @desc #ifconst/#else/#endif conditional compilation
 rem @expect a = 1
 rem @expect b = 2
 rem @expect c = 3
 const featureon = 1
 a = 0 : b = 0 : c = 0
 #ifconst featureon
 a = 1
 #else
 a = 99
 #endif
 #ifconst featureoff
 b = 99
 #else
 b = 2
 #endif
 c = 3
testdone
 goto testdone
