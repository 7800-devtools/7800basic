 rem @desc a literal string needs a characterset first
 rem @compile-error ERROR +line 5: the characterset statement needs to precede
 displaymode 320A
 incgraphic atascii.png 320A
 plotchars 'hi' 0 0 0
