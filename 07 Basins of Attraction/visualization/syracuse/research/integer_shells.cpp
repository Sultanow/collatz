// g++ -O3 -std=c++17 integer_shells.cpp -o integer_shells
// ./integer_shells 16 30 > integer_shells_raw.csv
#include <cstdint>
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
W correlation(const std::vector<U>& z,U j){
  U q=z.size();j%=q;W sum=0;
  for(U i=0;i<q-j;++i)sum+=W(z[i])*z[i+j];
  for(U i=q-j;i<q;++i)sum+=W(z[i])*z[i-(q-j)];
  return sum;
}
int main(int argc,char**argv){
  int nmax=argc>1?std::stoi(argv[1]):13, J=argc>2?std::stoi(argv[2]):30;
  if(nmax<1||nmax>18||J<1||J>10000)throw std::runtime_error("require 1<=nmax<=18, 1<=J<=10000; check memory for n>=17");
  std::cout<<"n,q,j,scale_bits,probability_sum,correlation_numerator\n";
  std::vector<U> p{SCALE};
  for(int n=1;n<=nmax;++n){
    p=advance(p);U q=p.size(); std::vector<U> z(q);U x=1; W mass=0;
    for(U k=0;k<q;++k){z[k]=p[(x-1)/3];mass+=z[k];x=(4*x)%(3*q);}
    if(x!=1||mass>SCALE)throw std::runtime_error("invalid chart or probability mass");
    for(int j=0;j<=J;++j)std::cout<<n<<','<<q<<','<<j<<",63,"<<decimal(mass)<<','<<decimal(correlation(z,j))<<'\n';
    std::cout.flush();std::cerr<<"level "<<n<<" complete; q="<<q<<"\n";
  }
}
