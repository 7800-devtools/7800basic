 rem @desc an undefined variable: dasm fails and 7800filter names the basic line
 rem @compile-error likely source is line 4 in your basic source code:\s+a = undefinedvar
 a = 1
 a = undefinedvar + 1
