 rem @desc memset with a character that isn't in alphachars is an error (it used to write $FF)
 rem @compile-error ERROR +line 4: memset character 'A' is missing from alphachars
 dim buf = $2200
 memset buf 'A' 8
