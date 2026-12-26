 rem @desc the build report NAME.bas.report.txt: ROM format, features, constants, variables with addresses, space left
 rem @no-run
 rem @report ^romsize: 32k \(the default\)$
 rem @report ^cart ram: none$
 rem @report ^DOUBLEWIDE = 1$
 rem @report ^\[constants\]\nSpeed = 3$
 rem @report ^\[variables\]\nplayerx = a  \(\$00e6\)\nbuffer = \$2200  \(\$2200\)$
 rem @report ^main area: \d+ bytes$
 rem @report ^7800basic reserved area: \d+ bytes$
 rem @report ^display objects per zone: \d+$
 rem @report ^stack depth: \d+ nested subroutines$
 set doublewide on
 const Speed = 3
 dim playerx = a
 dim buffer = $2200
 playerx = Speed
testdone
 goto testdone
