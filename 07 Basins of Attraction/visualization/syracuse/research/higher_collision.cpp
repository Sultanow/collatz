// g++ -O3 -std=c++17 integer_shells.cpp -o integer_shells
// ./integer_shells 16 30 > integer_shells_raw.csv
#include <cstdint>
#include <cmath>
#include <iomanip>
#include <omp.h>
#include <vector>
#include <iostream>
#include <string>
#include <stdexcept>
#include <algorithm>
using U=uint64_t; using W=__uint128_t;
constexpr U SCALE=U(1)<<63;
std::string decimal(W a){if(!a)return "0"; std::string s;while(a){s.push_back('0'+a%10);a/=10;}std::reverse(s.begin(),s.end());return s;}
std::vector<U> advance(const std::vector<U>& p){
  U q=3*p.size(), L=2*q/3; std::vector<U> out(q,0);
  U boundary=0; unsigned sweeps=0;
  for(;;){
    U x=1, r=boundary;
    for(U k=L;k>0;--k){
      U b=x%3==1?p[(x-1)/3]:0;
      r=U((W(b)+r)/2);
      x=(x&1)?(x+q)/2:x/2;
      out[x]=r;
    }
    if(x!=1||r<boundary)throw std::runtime_error("invalid cyclic sweep");
    ++sweeps;
    if(r==boundary)break;
    boundary=r;
    if(sweeps>128)throw std::runtime_error("cyclic integer fixed point not reached");
  }
  return out;
}

// Use a 32-term boundary for each block of the cyclic geometric filter.
// This includes all shifts up to periodic-boundary error <= (2/3)*4^-32*max(v).
int main(int argc,char**argv){
 int nmax=argc>1?std::stoi(argv[1]):14;
 if(nmax<1||nmax>17) throw std::runtime_error("1<=nmax<=17");
 bool tails=argc>2&&std::string(argv[2])=="tails";
 const double ps[]={1.,1.05,1.15,1.25,1.35,std::log(3.)/std::log(2.25),1.36,1.5};
 std::cout<<(tails?"n,t,marginal,balanced_weighted,scaled_balanced\n":"n,p,Jp,j1_weighted,full_tail30_bound,filter_error_bound\n")<<std::setprecision(16);
 std::vector<U> p{SCALE};
 for(int n=1;n<=nmax;++n){
   p=advance(p); U q=p.size(); std::vector<double> z(q); U x=1; double norm=double(q)/double(SCALE);
   for(U k=0;k<q;++k){z[k]=p[(x-1)/3]*norm;x=(4*x)%(3*q);}
   if(x!=1)throw std::runtime_error("chart");
   if(tails){
     for(double t=1;t<=1024;t*=2){
       std::vector<unsigned char> mask(q);U count=0;
       #pragma omp parallel for reduction(+:count) schedule(static)
       for(U i=0;i<q;++i){mask[i]=z[i]>t;count+=mask[i];}
       double total=0;constexpr U BLOCK=65536;
       #pragma omp parallel for reduction(+:total) schedule(static)
       for(U start=0;start<q;start+=BLOCK){
         U end=std::min(q,start+BLOCK), k=end%q;double r=0,weight=.5;
         for(U j=1;j<=32;++j){if(++k==q)k=0;r+=weight*mask[k];weight*=.25;}
         for(U i=end;i-->start;){U next=(i+1==q?0:i+1);r=.5*mask[next]+.25*r;total+=mask[i]*r;}
       }
       std::cout<<n<<','<<t<<','<<double(count)/q<<','<<total/q<<','<<t*t*total/q<<'\n';
     }
     std::cout.flush();std::cerr<<"level "<<n<<" tails complete\n";continue;
   }
   std::vector<double> v(q);
   for(double power:ps){
     double vmax=0, ss=0;
     #pragma omp parallel for reduction(max:vmax) reduction(+:ss) schedule(static)
     for(U i=0;i<q;++i){v[i]=std::pow(z[i],power);vmax=std::max(vmax,v[i]);ss+=v[i]*v[i];}
     double total=0,j1=0;
     constexpr U BLOCK=65536;
     #pragma omp parallel for reduction(+:total,j1) schedule(static)
     for(U start=0;start<q;start+=BLOCK){
       U end=std::min(q,start+BLOCK), k=end%q; double r=0, weight=.5;
       for(U j=1;j<=32;++j){if(++k==q)k=0;r+=weight*v[k];weight*=.25;}
       for(U i=end;i-->start;){U next=(i+1==q?0:i+1);r=.5*v[next]+.25*r;total+=v[i]*r;j1+=.5*v[i]*v[next];}
     }
     std::cout<<n<<','<<power<<','<<total/q<<','<<j1/q<<','<<(2./3)*std::pow(4.,-30)*ss/q<<','<<(2./3)*std::pow(4.,-32)*vmax*vmax<<'\n';
   }
   std::cout.flush();std::cerr<<"level "<<n<<" complete\n";
 }
}
