
/* Independent certificate for the equal-bit block constant gamma_16.
 *
 * Bounds  sup_{s real, c in [2/3,1]}  sum_paths W * ((1+c|s|)/(1+c|P s - Q|))^(1/16)
 * and the slope-one case (integer translation t, |t|>=1) from above.
 *
 * Endpoint method: for fixed c each path ratio is fractional linear in s between the
 * breakpoints 0 and Q/P, and for fixed s it is monotone in c. On a cell its maximum is
 * attained at a corner, at s=0 (smallest c) or at the cusp s=Q/P (largest c).
 *
 * Rigour: the program runs in the IEEE 754 mode "round toward +infinity". Upper bounds are
 * evaluated directly, lower bounds as negated upper bounds of the negative. The 16th root is
 * four correctly rounded square roots. P, Q, W are exact dyadic doubles for K=16.
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <fenv.h>
#include <string.h>
#include <time.h>
#define K 16
#define N (1<<K)
static double P[N], Q[N], W[N], cuspU[N], cuspL[N], invP[N];
typedef struct { double s0,s1,c0,c1; } cell;

static void paths(void){
  P[0]=1; Q[0]=0; W[0]=1; int n=1;
  for(int k=0;k<K;k++){                       /* all operations below are exact */
    for(int i=0;i<n;i++){ P[n+i]=3*P[i]/2; Q[n+i]=3*(Q[i]+1)/2; W[n+i]=3*W[i]/4;
                          P[i]=P[i]/2; Q[i]=Q[i]/2; W[i]=W[i]/4; }
    n*=2; }
}
/* r = upper bound of (1+c|s|)/(1+c|P s-Q|), maximised into R */
static void corner(double *restrict R, double s, double c){
  const double as=fabs(s), num=1.0+c*as, mc=-c;
  #pragma omp simd
  for(int i=0;i<N;i++){
    double nlo=((-P[i])*s)+Q[i];              /* >= Q-Ps, so -nlo <= Ps-Q */
    double hi =(P[i]*s)-Q[i];                 /* >= Ps-Q                  */
    double a=-nlo, b=-hi, d=a>b?a:b; d=d>0?d:0;   /* d <= |Ps-Q|           */
    double nden=(mc*d)-1.0;                   /* >= -(1+c d)               */
    double r=num/(-nden); R[i]=R[i]>r?R[i]:r;
  }
}
static double total(const double *restrict R){
  double t=0;
  #pragma omp simd reduction(+:t)
  for(int i=0;i<N;i++) t+=W[i]*sqrt(sqrt(sqrt(sqrt(R[i]))));
  return t;                                   /* every rounding is upward  */
}
static double bound(cell z, double *restrict R){
  memset(R,0,sizeof(double)*N);
  corner(R,z.s0,z.c0); corner(R,z.s0,z.c1); corner(R,z.s1,z.c0); corner(R,z.s1,z.c1);
  if(z.s0<=0 && 0<=z.s1) corner(R,0.0,z.c0);
  #pragma omp simd
  for(int i=0;i<N;i++){
    double v=1.0+z.c1*cuspU[i];
    int in=(cuspU[i]>=z.s0)&(cuspL[i]<=z.s1);
    v=in?v:0.0; R[i]=R[i]>v?R[i]:v; }
  return total(R);
}
int main(int argc,char**argv){
  double target=atof(argv[1]); long budget=argc>2?atol(argv[2]):400000;
  paths();
  /* exact sanity checks: weights sum to one, mean of the path data */
  double sw=0; for(int i=0;i<N;i++) sw+=W[i];
  fesetround(FE_UPWARD);
  volatile double one=1.0, three=3.0, up3=one/three; volatile double dn3=-((-one)/three);
  if(!(up3>dn3)){ puts("rounding mode not active"); return 2; }
  double S=50;
  for(int i=0;i<N;i++){ cuspU[i]=Q[i]/P[i]; cuspL[i]=-((-Q[i])/P[i]); invP[i]=1.0/P[i];
                        if(2*cuspU[i]+1>S) S=2*cuspU[i]+1; }
  double cl=nextafter(2.0/3.0,0.0); cl=nextafter(cl,0.0); double ch=1.0;
  double *R=aligned_alloc(64,sizeof(double)*N);
  /* tail |s|>=S : monotone in |s|, limit 1/P */
  memcpy(R,invP,sizeof(double)*N);
  corner(R,S,cl);corner(R,S,ch);corner(R,-S,cl);corner(R,-S,ch); double tail=total(R);
  /* slope one: ratio (1+t)/(1+P t), convex in t/(1+t): endpoints t=1 and infinity */
  for(int i=0;i<N;i++){ double nd=-1.0-P[i]; R[i]=2.0/(-nd); } double q01=total(R);
  double q0i=total(invP);
  /* branch and bound */
  size_t cap=1<<20, sp=0; cell *st=malloc(cap*sizeof(cell)); st[sp++]=(cell){-S,S,cl,ch};
  long cells=0; double worst=0; clock_t t0=clock(); int ok=1;
  while(sp){
    cell z=st[--sp]; if(++cells>budget){ ok=0; break; }
    double b=bound(z,R);
    if(b<=target){ if(b>worst) worst=b; continue; }
    if(z.s1-z.s0>(z.c1-z.c0)*30){ double m=(z.s0+z.s1)/2; if(!(z.s0<m&&m<z.s1)){ok=0;break;}
      st[sp++]=(cell){z.s0,m,z.c0,z.c1}; st[sp++]=(cell){m,z.s1,z.c0,z.c1}; }
    else { double m=(z.c0+z.c1)/2; if(!(z.c0<m&&m<z.c1)){ok=0;break;}
      st[sp++]=(cell){z.s0,z.s1,z.c0,m}; st[sp++]=(cell){z.s0,z.s1,m,z.c1}; }
  }
  ok = ok && tail<=target && q01<=target && q0i<=target;
  printf("{\"K\": %d, \"target\": %.17g, \"weights_sum\": %.17g, \"cells\": %ld, \"interior_upper\": %.17g, "
         "\"tail_upper\": %.17g, \"q0_t1_upper\": %.17g, \"q0_inf_upper\": %.17g, \"S\": %.17g, \"success\": %s, \"cpu_seconds\": %.1f}\n",
         K,target,sw,cells,worst,tail,q01,q0i,S,ok?"true":"false",(double)(clock()-t0)/CLOCKS_PER_SEC);
  return ok?0:1;
}
