 rem @desc 8.8 fixed point variables: assignment, fractional add/sub, carry between bytes
 rem @expect px.pxf = 1.5
 rem @expect py.pyf = 2.25
 rem @expect pz.pzf = 0.75
 rem @expect pw.pwf = 3.0
 rem @expect a = 3
 rem @expect qx.qxf = 254.5
 rem @expect qy.qyf = 4.0
 dim px = var0.var1
 dim pxf = var1
 dim py = var2.var3
 dim pyf = var3
 dim pz = var4.var5
 dim pzf = var5
 dim pw = var6.var7
 dim pwf = var7
 dim qx = var8.var9
 dim qxf = var9
 dim qy = var10.var11
 dim qyf = var11
 dim pv = var12.var13
 px = 1.5
 py = 1.5
 py = py + 0.75
 pz = 1.5
 pz = pz - 0.75
 rem ** fractional parts carry into the integer part
 pw = 0.0
 for x = 1 to 12
 pw = pw + 0.25
 next
 rem ** comparisons and plain use only look at the integer part
 a = pw
 qx = 255.0
 qx = qx - 0.5
 rem ** 8.8 + 8.8
 qy = 1.5 : pv = 2.5
 qy = qy + pv
testdone
 goto testdone
