// Exact threshold decisions; downward fixed-point arithmetic at scale 2^63.
// g++ -O3 -std=c++17 maximum_tail.cpp -o maximum_tail
#include <vector>
#include <map>
#include <memory>
#include <iostream>
#include <iomanip>
#include <algorithm>
#include <cstdint>
#include <stdexcept>
#include <string>
using U=uint64_t; using W=__uint128_t; using V=std::vector<U>;
const U P=U(1)<<63;
std::string dec(W x){if(!x)return "0";std::string s;while(x){s.push_back('0'+x%10);x/=10;}std::reverse(s.begin(),s.end());return s;}
V advance(const V&p){U q=3*p.size(), L=2*q/3;V out(q);U boundary=0;for(int pass=0;pass<128;++pass){U x=1,r=boundary;for(U k=0;k<L;++k){U b=x%3==1?p[(x-1)/3]:0;r=U((W(b)+r)/2);x=(x&1)?(x+q)/2:x/2;out[x]=r;}if(x!=1||r<boundary)throw std::runtime_error("cycle");if(r==boundary)return out;boundary=r;}throw std::runtime_error("iteration");}
struct Engine{
 int n,logq;std::vector<U> q;std::vector<std::shared_ptr<V>> full;std::map<std::pair<int,int>,std::shared_ptr<V>> cache;
 Engine(int N):n(N),q(n+1),full(n+1){q[0]=1;for(int i=1;i<=n;++i)q[i]=3*q[i-1];logq=63-__builtin_clzll(q[n]);full[0]=std::make_shared<V>(V{P});for(int i=1;i<n;++i)full[i]=std::make_shared<V>(advance(*full[i-1]));}
 // A history with current level k and exponent e (including log2 b)
 // has crossed iff 3^k>2^e; if not, all future exponents a are >=1.
 // nullptr denotes identically zero. No exponent truncation of surviving branches.
 std::shared_ptr<V> get(int k,int e){
  int m=n-k;if(e<63 && q[k]>(U(1)<<e))return full[m];
  if(e+m>logq || m==0)return nullptr;
  auto key=std::make_pair(k,e);if(k>=2){auto it=cache.find(key);if(it!=cache.end())return it->second;}
  auto out=std::make_shared<V>(q[m],0);U inv=1, Q=q[m];
  for(int a=1;e+a+m-1<=logq;++a){inv=(inv&1)?(inv+Q)/2:inv/2;auto v=get(k+1,e+a);if(!v)continue;U x=inv,step=(3*inv)%Q;for(U y=0;y<q[m-1];++y){(*out)[x]+=(*v)[y]>>a;x+=step;if(x>=Q)x-=Q;}}
  if(k>=2)cache[key]=out;return out;
 }
 void run(int s){auto r=get(0,s);U Q=q[n];if(!r){std::cout<<n<<','<<(U(1)<<s)<<','<<Q<<",0,0,0\n";return;}W mass=0;for(U value:*r)mass+=value;
  V vchart; if(n<17 || s>=4){vchart.resize(Q);U x=1;for(U i=0;i<Q;++i){vchart[i]=(*r)[(x-1)/3];x=(4*x)%(3*Q);}r.reset();if(x!=1)throw std::runtime_error("chart");}
  U boundary=0;W dot=0,dot1=0;for(int pass=0;pass<128;++pass){U R=boundary,x=1,M=3*Q,vnext=vchart.empty()?(*r)[0]:vchart[0];dot=0;dot1=0;for(U i=Q;i-->0;){U v;if(vchart.empty()){x=(x&1)?(x+M)/2:x/2;x=(x&1)?(x+M)/2:x/2;v=(*r)[(x-1)/3];}else v=vchart[i];R=U((W(2)*vnext+R)/4);dot+=W(v)*R;dot1+=W(v)*vnext;vnext=v;}if(x!=1)throw std::runtime_error("chart");if(R==boundary){std::cout<<n<<','<<(U(1)<<s)<<','<<Q<<','<<dec(mass)<<','<<dec(dot)<<','<<dec(dot1)<<'\n';return;}if(R<boundary)throw std::runtime_error("mixture monotone");boundary=R;}throw std::runtime_error("mixture iteration");
 }
};
int main(int argc,char**argv){int n=argc>1?std::stoi(argv[1]):10;int lo=argc>2?std::stoi(argv[2]):1,hi=argc>3?std::stoi(argv[3]):6;if(n<1||n>17||lo<0||hi>20||lo>hi)throw std::runtime_error("arguments");Engine E(n);for(int s=lo;s<=hi;++s){E.run(s);std::cout.flush();std::cerr<<"level "<<n<<", threshold "<<(U(1)<<s)<<" complete\n";}}
