 rem @desc loadrambank in a format with plain cart RAM (128kRAM) is an error
 rem @compile-error ERROR +line 4: loadrambank requires a BANKRAM romsize
 set romsize 128kRAM
 loadrambank bank1
