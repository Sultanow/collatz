import math
for K,g,label in [(12,.95696,'cert input'),(14,.94149,'reported cert input'),(16,.93077,'reported cert input'),(18,.9229254893183274,'sample ONLY'),(20,.917216100020526,'sample ONLY')]:
 def rho(t):
  a=g**t
  return max(a,t*a+math.sqrt(3)/2*4**t)
 lo,hi=0.,.1
 for _ in range(60):
  t=(lo+hi)/2;a=g**t
  if a>t*a+math.sqrt(3)/2*4**t:lo=t
  else:hi=t
 t=(lo+hi)/2
 print(K,label,*[(x,rho(x)) for x in [.04,.05,.055,.06]], 'intersection',t,rho(t), 'rate_per_bit',-math.log(rho(t))/K)
