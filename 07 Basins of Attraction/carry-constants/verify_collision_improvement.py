from mpmath import iv
iv.dps=55
f=iv.mpf
mu=iv.log(3)-f(4)/3*iv.log(2)
L2=f(4)*2**(-f('.001'))*iv.log(2)**2/(4*2**(-f('.001'))-1)**2
assert L2.b<f('.215').a
assert (mu*f('1e-10')/8).a>f('1e-12').b
print('L2 maximum for |t| <= .001:',L2)
print('Original g=1e-12 passes conservative mu*w^2/8:',mu*f('1e-10')/8)
for K,gs,ths,rs,ws,ts,gsave,ksave,psave in [
 (12,'.95696','.05845','.99744','.000245','.0001987','2.4e-8','1.15e-8','2e-9'),
 (14,'.94149','.05805','.99651','.00028','.0002271','3.1e-8','1.5e-8','3e-9'),
 (16,'.93077','.05775','.99587','.00030','.0002433','3.6e-8','1.75e-8','3.5e-9')]:
 gamma,theta,rho,w,t,g,k,p=map(f,[gs,ths,rs,ws,ts,gsave,ksave,psave])
 alpha=delta=f('1e-7'); e0=f('1e-5'); eps=f('1e-11'); zeta=f('1e-5'); a=f('.9'); q=2-f('1e-10')
 A=gamma**theta; B=iv.sqrt(3)/2*4**theta
 assert A.b<rho.a and (theta*A+B).b<rho.a
 assert t.b<f('.001').a and w.b<f('.25').a
 rate=t*w-(1+w)*f('.215')*t*t/(2*mu)
 assert g.b<rate.a and g.b<alpha.a
 M=(1-w)*iv.log(3)/iv.log(2)/mu-1/iv.log(2)-2*e0
 assert M.a>0
 # endpoint constant (2|j|+1) log 2 of Lemma 6.1(3); before 26 December 2026: (4|j|+3) log 2
 raw=M*(-iv.log(rho))/K-2*theta*e0*iv.log(2)/K
 xi=delta+(1+delta)*alpha+(2*w+delta+w*delta)*iv.log(3)/(2*mu)
 assert (raw-xi).a>zeta.b and (e0*iv.log(4)).a>zeta.b
 assert ((2*w+delta+w*delta)*iv.log(3)/mu/f('1e7')).b<(zeta/2).a
 for margin in (delta/2-(2+delta)*eps,g/2-(2+delta)*eps,zeta/2): assert margin.a>k.b
 assert ((1-a)*f(30)+a).a>(2+a*k).b
 s=q*(2+a*k)/(q+2+a*k)
 assert s.a>(1+p).b
 pc=2*(2+k)/(4+k)
 print('\nK',K,'input gamma',gamma,'theta',theta,'rho',rho)
 for nm,val in [('A',A),('thetaA+B',theta*A+B),('rate',rate),('g',g),('M',M),('raw',raw),('xi',xi),('raw-xi',raw-xi),('g/2-(2+delta)*eps',g/2-(2+delta)*eps),('kappa',k),('s-1',s-1),('pc bound minus 1',pc-1)]: print(nm,val)
 print('PASS J_(1+%s) conditional on manuscript inputs and gamma certificate'%psave)
