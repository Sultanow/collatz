// g++ -O3 -std=c++17 terminal_fibers.cpp -o terminal_fibers
// ./terminal_fibers 15 > terminal_fibers_raw.csv
#include <cstdint>
#include <vector>
#include <array>
#include <iostream>
#include <stdexcept>
#include <algorithm>
#include <string>
using U=uint64_t;using W=__uint128_t;
using Pairs=std::array<std::vector<U>,2>;
constexpr U P=U(1)<<63;
std::string decimal(W a){if(!a)return "0";std::string s;while(a){s.push_back('0'+a%10);a/=10;}std::reverse(s.begin(),s.end());return s;}
Pairs advance(const Pairs& p){
 U q=3*p[0].size(), L=2*q/3; Pairs out{std::vector<U>(q),std::vector<U>(q)};
 std::array<U,2> boundary{0,0};
 for(unsigned sweep=0;sweep<128;++sweep){
  U x=1;auto r=boundary;
  for(U i=0;i<L;++i){
   U b0=x%3==1?p[0][(x-1)/3]:0,b1=x%3==1?p[1][(x-1)/3]:0;
   r={U((W(b1)+r[1])/2),U((W(b0)+r[0])/2)};
   x=(x&1)?(x+q)/2:x/2;out[0][x]=r[0];out[1][x]=r[1];
  }
  if(x!=1||r[0]<boundary[0]||r[1]<boundary[1])throw std::runtime_error("invalid pair sweep");
  if(r==boundary)return out;boundary=r;
 }
 throw std::runtime_error("pair boundary did not stabilize");
}
std::vector<U> mixed(const std::vector<U>& p,bool single){
 U q=p.size();std::vector<U> out(q);
 if(single){for(U x=0;x<q;++x)out[(4*x+1)%q]=p[x];return out;}
 U boundary=0;
 for(unsigned sweep=0;sweep<128;++sweep){
  U x=0,r=boundary;
  for(U i=0;i<q;++i){r=U((2*W(p[x])+r)/4);x=(4*x+1)%q;out[x]=r;}
  if(x!=0||r<boundary)throw std::runtime_error("invalid mixture sweep");
  if(r==boundary)return out;boundary=r;
 }
 throw std::runtime_error("mixture boundary did not stabilize");
}
W dot(const std::vector<U>& a,const std::vector<U>& b,U shift){
 U q=a.size();shift%=q;W sum=0;
 for(U x=shift;x<q;++x)sum+=W(a[x])*b[x-shift];
 for(U x=0;x<shift;++x)sum+=W(a[x])*b[x+q-shift];return sum;
}
int main(int argc,char**argv){
 int kmax=argc>1?std::stoi(argv[1]):10;if(kmax<0||kmax>16)throw std::runtime_error("0<=kmax<=16; check available RAM");
 Pairs p{std::vector<U>(3),std::vector<U>(3)};p[0][0]=P;
 std::cout<<"k,q,kind,u,t,scale_bits,numerator\n";
 for(int k=0;k<=kmax;++k){
  U q=p[0].size(),coarse=q/3;W mass=0;for(auto& a:p)for(auto x:a)mass+=x;if(mass>P)throw std::runtime_error("mass > 1");
  for(bool single:{false,true}){
   std::array<std::array<W,3>,2> vals{};
   for(int a=0;a<2;++a){auto r=mixed(p[a],single);for(int b=0;b<2;++b)for(U t=0;t<3;++t){U z=(b?2*t:t)%3;vals[(a+b)%2][t]+=dot(r,p[b],coarse*z);}}
   for(int u=0;u<2;++u)for(int t=0;t<3;++t)std::cout<<k<<','<<q<<','<<(single?"g2":"energy")<<','<<u+1<<','<<t<<",63,"<<decimal(vals[u][t])<<'\n';
  }
  std::cout.flush();std::cerr<<"prefix "<<k<<" complete q="<<q<<'\n';if(k<kmax)p=advance(p);
 }
}
