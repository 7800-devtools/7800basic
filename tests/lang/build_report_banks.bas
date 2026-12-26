 rem @desc the build report of a bankswitched ROM with banked cart RAM: banks, RAM, space per bank
 rem @no-run
 rem @report ^romsize: 128k$
 rem @report ^banks: 8 of 16K; bank 8 \(the last\) is always present$
 rem @report ^cart ram: 2 banks of 16K at \$4000 \(loadrambank\)$
 rem @report ^BANKRAM = 1$
 rem @report ^main area of bank 1: \d+ bytes$
 rem @report ^main area of bank 2: \d+ bytes$
 set romsize 128kBANKRAM
 gosub sub2 bank2
testdone
 goto testdone
 bank 2
sub2
 return otherbank
