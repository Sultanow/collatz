from c2_gamma import paths,G,G0
import json, numpy as np, time
for K in [12,14,16,18,20]:
 start=time.time(); P,Q,W=paths(K)
 best=(-1,None,None)
 for c in [2/3,8/9,1.]:
  for s in [0.,2.,4.,5.8,5.9,5.95,5.96,5.97,5.98,5.985,5.99,5.995,6.,6.01,6.02,6.05,6.1,6.2,7.,8.,10.,20.,100.]:
   v=float(G(s,c,P,Q,W,K))
   if v>best[0]:best=(v,s,c)
 print(json.dumps(dict(K=K,sampled_max=best[0],s=best[1],c=best[2],q0_t1=float(G0(1,P,W,K)),q0_limit=float(np.sum(W*P**(-1/K))),elapsed=time.time()-start,certified=False)),flush=True)
