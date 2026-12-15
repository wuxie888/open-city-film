// Beijing roof. Software rasterizer with articulated remiges and sampled shutter.
#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
#include <cmath>
#include <algorithm>
#include <vector>
#include <cstdio>
using namespace std;
constexpr int W=1920,H=1080,S=2,N=19,sw=W*S,sh=H*S;
using F=float;
struct V {
 F x=0,y=0,z=0;
 V operator+(V b)const{return{x+b.x,y+b.y,z+b.z};}
 V operator-(V b)const{return{x-b.x,y-b.y,z-b.z};}
 V operator*(F b)const{return{x*b,y*b,z*b};}
 F dot(V b)const{return x*b.x+y*b.y+z*b.z;}
 V cross(V b)const{return{y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
 V unit()const{return *this*(1/sqrtf(dot(*this)+1.e-15));}
 V pitch(F a)const{return{x*cosf(a)-z*sinf(a),y,x*sinf(a)+z*cosf(a)};}
 V roll(F a)const{return{x,y*cosf(a)-z*sinf(a),y*sinf(a)+z*cosf(a)};}
 V yaw(F a)const{return{x*cosf(a)-y*sinf(a),x*sinf(a)+y*cosf(a),z};}
};
F sat(F t){return clamp(t,0.f,1.f);}
F sm(F t){t=sat(t);return t*t*(3-2*t);}
V blend(V a,V b,F t){return a+(b-a)*t;}
const V sun={1,.64,.34},sky={212,201,200},ink={36,32,35},down={111,101,99},mantle={108,105,118};
V rgb[sw*sh],sum[H*W];
F depth[sw*sh],alpha[H*W];
vector<int> touched;
struct P{V p,c;};
void tri(P a,P b,P c){
 V u=b.p-a.p,v=c.p-a.p; F k=u.x*v.y-v.x*u.y;
 if(fabsf(k)<.001)return;
 k=1/k;
 int x0=max(0,(int)ceilf(min({a.p.x,b.p.x,c.p.x}))),x1=min(sw-1,(int)max({a.p.x,b.p.x,c.p.x}));
 int y0=max(0,(int)ceilf(min({a.p.y,b.p.y,c.p.y}))),y1=min(sh-1,(int)max({a.p.y,b.p.y,c.p.y}));
 for(int y=y0;y<=y1;++y)for(int x=x0;x<=x1;++x){
   F l=((x-a.p.x)*v.y-(y-a.p.y)*v.x)*k,m=(u.x*(y-a.p.y)-u.y*(x-a.p.x))*k;
   if(l<0||m<0||l+m>1)continue;
   int i=y*sw+x;F d=a.p.z+l*u.z+m*v.z;
   if(d>depth[i]){
    if(!depth[i])touched.push_back(i);
    depth[i]=d;rgb[i]=a.c*(1-l-m)+b.c*l+c.c*m;
   }
 }
}
F zoom,ox,oy;
struct Bird{
 F x,y,size,yaw,pitch,roll,fog;
 F compression=0;
 V rot(V p){return p.roll(roll).pitch(pitch).yaw(yaw).roll(.185);}
 P pt(V p,V n,V color,F glow=1){
  p=rot(p);n=rot(n);
  F warm=max(0.f,n.x*.98f+n.y*.2f+n.z*.19f);
  F rim=powf(sat(1+min(0.f,n.y)),3)*sat(.3+.7*n.x);
  V shade=color*(.67+.20*n.z+.115*warm)+sun*((115*warm*warm+115*rim)*glow);
  return {{((x+p.x*size-ox)*zoom)*S-.5f,((y-p.z*size-oy)*zoom)*S-.5f,1000+size*(100-p.y)},blend(shade,sky,fog)};
 }
 void quad(P a,P b,P c,P d){tri(a,b,c);tri(a,c,d);}
 void oval(V o,V r,V color,F tilt=0,int a=18,int b=12){
  P ring[24]={},last{},prev{};
  for(int j=0;j<=b;j++){
   F t=3.141593*j/b;
   for(int i=0;i<=a;i++){
    F f=6.283185*i/a; V n={cosf(f)*sinf(t),sinf(f)*sinf(t),cosf(t)};
    V p={n.x*r.x,n.y*r.y,n.z*r.z};
    P q=pt(o+p.pitch(tilt),V{n.x/r.x,n.y/r.y,n.z/r.z}.unit().pitch(tilt),color);
    if(i&&j)quad(prev,ring[i],q,last);
    prev=ring[i];ring[i]=last=q;
   }
  }
 }
 void rod(V a,V b,F r,F t,V c){
  V u=(b-a).unit(),v=u.cross({0,1,0}).unit(),w=u.cross(v);
  P q,h;
  for(int i=0;i<=8;++i){
   F f=i*.785398;
   V n=v*cosf(f)+w*sinf(f);
   P m=pt(a+n*r,n,c),l=pt(b+n*t,n,c);
   if(i)quad(q,h,l,m);
   q=m;h=l;
  }
 }
 // Each vane bends down at the tip, with a convex shaft and a dark terminal bar.
 void plume(V a,V b,V axis,F width,V col,F bend,F bar=0,F glow=1){
  V n=(b-a).cross(axis).unit();if(rot(n).y>0)n=n*(-1);
  P row[4]={},prev{},last{};
  for(int i=0;i<=9;++i){
   F t=i<8?i/8.f:(i==8?.958f:1.f);
   V mid=blend(a,b,t)+V{0,0,-bend*t*t};
   F w=width*(.48+.52*sm(3*t))*(1-.71*sm((t-.94)/.072));
   for(int j=0;j<=3;++j){
    F h=(j-1.5)/1.5;
    V p=mid+axis*(w*h)+n*(.78*(1-h*h));
    V c=blend(col,ink,bar*(sm((t-.51)*9)-sm((t-.79)*9)))*(.9+.11*(1-h*h));
    P q=pt(p,(n+axis*(h*.18)).unit(),c,glow);
    // sunlight passing through the translucent edges of the flight feathers
    if(glow>1.3f){
      F light=sm((rot(b-a).x+20)/81)*(.45f+.55f*max(0.f,rot(b-a).z/74))*(.73f+.27f*abs(h));
      q.c=q.c+sun*((84*light+29*sm((rot(b-a).z+20)/68))*t);
    }
    if(i&&j)quad(prev,row[j],q,last);
    prev=row[j];row[j]=last=q;
   }
  }
 }
 void wing(F s,F phase,F spread,F flying){
  // folded tips sweep behind the rump, wrists flex during recovery.
  F p=spread,stroke=.20+(.76+.24*flying)*cosf(phase)+.26*(1-flying),flex=.58*sinf(phase)-.18;
  V shoulder={6,15*s,11};
  V elbow=blend({-12,24*s,10},shoulder+V{-10,33*s,1}.roll(s*stroke),p);
  V wrist=blend({8,26*s,8},elbow+V{29,46*s,0}.roll(s*(stroke+.08)),p);
  V ex={1,0,0};
  V span=V{0,s,0}.roll(s*(stroke+flex));
  V fold={0,0,1};
  // Folded wing sections narrow to a single swept primary, following the flank.
  if(p<.88){
   P row[17]={},prev{},last{};
   for(int i=0;i<=24;++i){
    F t=i/24.f;
    F l=sin(3.14159f*powf(t,1.7));
    F w=sqrtf(l)*17.2;
    for(int j=0;j<=16;++j){
     F a=(j/16.f-.5f)*3.14159;
     V pos={-85+109*t,s*(9+9*sm(t*2.1f)+10*cosf(a)*sqrtf(l)), -11+20*t+w*sinf(a)};
     pos=blend(pos,elbow+V{36*(t-.48f),0,12*sqrtf(l)*sinf(a)},sm(p/.88));
     V n=V{.6f*(t-.78f),s*cosf(a),sinf(a)}.unit();
     F u=t+.055f*sinf(a);
     F band=sm((u-.36f)*23)*(1-sm((u-.43f)*24))+sm((u-.49f)*27)*(1-sm((u-.54f)*25));
     V c=blend(ink,mantle,sm((u-.22f)*6)*(1-band*.85f));
     P q=pt(pos,n,c*(1+.033f*sinf(a*21-t*3)),.43);
     if(i&&j)quad(prev,row[j],q,last);
     prev=row[j];row[j]=last=q;
    }
   }
   if(p<.035)return;
  }
  for(int i=0;i<14;++i){
   F t=i/13.f;
   V a=blend(shoulder,wrist,t);a.x-=15*sinf(3.14*t)*p;
   V b=blend({-48-17*t,(18+4*t)*s,-18+26*t},a+V{-49+8*t,10*s,0}.roll(s*stroke),p);
   V across=blend(fold,V{0,s,0}.roll(s*stroke),p).unit();
   plume(a,b,across,6.7,mantle*(.9+.1*cosf(i*4)),2,.95);
  }
  for(int i=0;i<11;++i){
   F t=i/10.f;
   V dir=(span*(.24+.75*t)+ex*(-.95+.98*t)).unit();
   V b=blend({-49-37*t,(17-8*t)*s,-13+12*t},wrist+dir*(58+31*sinf(t*2.02)),p); b.z+=35*t*sinf(p*3.14159);
   V a=wrist+ex*(-18*(1-t));
   V across=blend(fold,(ex*dir.dot(span)-span*dir.x),p).unit();
   plume(a,b,across,9.4,blend(V{69,64,68},V{45,42,48},t),2+6*p,.3,1.45);
  }
  // coverts along the leading edge
  for(int i=0;i<18;++i){
   F t=i/17.f;
   V a=blend(shoulder,wrist,t);a.z+=2;
   V b=a+blend({-26,1*s,-16+14*t},V{-24,7*s,-1}.roll(s*stroke),p);
   plume(a,b,blend(fold,V{0,s,0}.roll(s*stroke),p).unit(),4.7,mantle*(1+.08*sinf(i*6.7)),1,0,1.2);
  }
  rod(shoulder,wrist,6,3,mantle);
 }
 void draw(F phase,F opened,F flying,F feet,F bob){
  for(int i=0;i<12;++i){
   F t=(i-5.5f)/5.5f;
   plume({-20,t*10,0},{-95+8*t*t,(11+30*flying)*t,-9+5*flying},{0,1,0},5,V{73,68,76},3,.9);
  }
  V head={32+24*flying+bob,0,47-31*flying};
  // Continuous rings from the rump through breast and iridescent nape to the crown.
  struct Section{V o;F a,w,h;V color;};
  V neck=blend({22+10*flying,0,20-12*flying},head,.45f);
  F sweep=1.37f-.93f*flying;
  V bronze={85,65,72},peacock={42,63,65},slate={48,47,54};
  Section section[]={
   {{-50,0,-5},.16f,1,1,ink},
   {{-45,0,-4},.1f,9,7,mantle},
   {{-33,0,-2},.15f,16,14,down},
   {{-18,0,-1},.26f,21,21,down},
   {{-4,0,0},.42f-.23f*flying,25,25,down},
   {{8,0,4},.78f-.57f*flying,24,29-5*flying,down},
   {{17+4*flying,0,10-7*flying},1.02f-.77f*flying,21,27-5*flying,blend(down,bronze,.53)},
   {{22+10*flying,0,20-12*flying},1.15f-.75f*flying,19,23-4*flying,bronze},
   {neck,sweep,16.2f,18.6f,peacock},
   {head-V{cosf(sweep),0,sinf(sweep)}*7,sweep,13,13,blend(peacock,slate,.5f)},
   {head,sweep,14,15,slate},
   {head+V{cosf(sweep),0,sinf(sweep)}*7,sweep,13,13,slate},
   {head+V{cosf(sweep),0,sinf(sweep)}*12,sweep,9,9,slate},
   {head+V{cosf(sweep),0,sinf(sweep)}*15,sweep,.1f,.1f,slate}};
  auto node=[&](int i,int j){
   auto l=section[clamp(i,0,13)];
   F theta=j*(6.283185f/24);
   return l.o+V{0,l.w*cosf(theta),l.h*sinf(theta)}.pitch(l.a);
  };
  P prev{},last{},row[25]={};
  for(int i=0;i<14;i++)for(int j=0;j<=24;j++){
   V mid=node(i,j);
   V n=(node(i,j+1)-node(i,j-1)).cross(node(i+1,j)-node(i-1,j)).unit();
   V color=section[i].color*(1+.027*sinf(3.71f*i+4.41f*j));
   P q=pt(mid,n,color,i>=8?.67f:1.4f);
   if(i&&j)quad(prev,row[j],q,last);
   prev=row[j];row[j]=last=q;
  }
  V bill=head+V{11,0,-2};
  rod(bill,bill+V{15,0,-5},5,1,V{75,60,50});
  oval(bill+V{3,0,1},{5,4,3},V{166,148,129},-.2,8,5);
  for(F s:{1.f,-1.f}){
   V eye=head+V{6,s*12,3};
   oval(eye,{2.8,1.8,2.8},V{166,77,37},0,9,6);
   oval(eye+V{0,s*1,0},{1.6,1.4,1.6},V{12,10,9},0,8,6);
   V knee={-7-5*s,8*s,-18},ankle=blend({-1-6*s,10*s,-42.55f+3.1f*s+compression},{-33,9*s,-13},feet);
   V toes=ankle+blend({11,0,-2},{-10,0,2},feet);
   V red={159,65,46};rod(knee,ankle,2.4,1.55,red);
   for(F k:{-1.f,0.f,1.f})rod(ankle,toes+V{0,k*6,0},1.5,.35,red);
   rod(ankle,ankle+V{-7,0,0},1.35,.4,red);
   wing(s,phase,opened,flying);
  }
 }
};
constexpr int bw=2730,bh=1535;
unsigned char plate[bw*bh*4],frame[W*H*4];
CFURLRef url(const char *path){
 return CFURLCreateFromFileSystemRepresentation(nullptr,(const UInt8*)path,strlen(path),false);
}
CGColorSpaceRef cs=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
CGContextRef bitmap(unsigned char *p,int w,int h){
 return CGBitmapContextCreate(p,w,h,8,w*4,cs,kCGImageAlphaPremultipliedLast|kCGBitmapByteOrder32Big);
}
void setup(){
 auto f=url("roof.png");auto src=CGImageSourceCreateWithURL(f,nullptr);
 auto im=CGImageSourceCreateImageAtIndex(src,0,nullptr);
 auto c=bitmap(plate,bw,bh);CGContextDrawImage(c,CGRectMake(0,0,bw,bh),im);
 CGContextRelease(c);CGImageRelease(im);CFRelease(src);CFRelease(f);
}
void save(int i){
 auto c=bitmap(frame,W,H);auto im=CGBitmapContextCreateImage(c);CGContextRelease(c);
 char name[128];snprintf(name,sizeof name,"out/%03d.png",i);
 auto f=url(name);auto dst=CGImageDestinationCreateWithURL(f,CFSTR("public.png"),1,nullptr);
 CGImageDestinationAddImage(dst,im,nullptr);
 if(!CGImageDestinationFinalize(dst))abort();
 CFRelease(dst);CFRelease(f);CGImageRelease(im);
}
void birdpair(F t){
 for(int i=0;i<2;i++){
  F dt=t-11*i,r=max(0.f,dt);
  F rise=sm((dt+.4)/5.9),feet=sm((dt-.1)/4.1),bank=sm((dt-4)/11);
  F flap=1.51*r-.004*r*r-.04+.09*i*r;
  F arc=(i?.056f:.073f)*r;
  F sc=(1.09f-.06f*i)/(1+.021f*r+.00068f*r*r);
  F px=(i?1819:2052)+(i?428:342)*sinf(arc);
  F py=(i?660:701)-(i?370:470)*(1-expf(-r*.062f));
  py+=sc*(5*sm((dt+5)/3)*(1-sm((dt+1.2)/1.5))+rise*5*cosf(flap-.2));
  Bird a={px,py,sc,.42f+.76f*arc,.045f+.18f*rise-.18f*bank,.39f*bank,.035f+.23f*(1-sc)};
  a.compression=5*sm((dt+5)/3)*(1-sm((dt+1.2)/1.5));
  a.draw(flap,sm((dt+3.2)/3),rise,feet,5*sinf(.6f*t)*(1-rise));
 }
}
void flock(F t){
 // Circling further behind the ridge. Leftmost branch remains in front.
 constexpr F f[][5]={{0,0,0,0,0},{94,37,1.4,.035,.05},{136,-22,2,-.02,.065},{192,19,.8,.04,.07},
 {263,46,2.7,-.035,.034},{236,-66,3,.03,.09},{293,-17,4.2,-.022,.056},{427,56,5.9,.03,.081},
 {444,-18,6.1,0,-.012},{555,42,.4,.05,.115},{645,-10,3.1,.03,.076}};
 for(auto &a:f){
  F ph=a[2]+t*(1.38f+a[3]*5);
  F u=(t-10)*.041f+a[3]*5;
  F v=.205f-a[4];
  F x=2660+a[0]-665*sinf(u)+31*sinf(u+a[2]);
  F y=384+a[1]-155*sinf(.82f*u)+16*cosf(a[2]+u*2)+2*cosf(ph);
  if(x>ox+W/zoom+85)continue;
  Bird b={x,y,v,2.32f+u*.84f,.08f,.29f+.19f*cosf(u+a[2]),.40f+a[4]};
  b.draw(ph,1,1,1,0);
 }
}
void exposure(F t){
 flock(t);birdpair(t);
 constexpr F w=1.f/(N*S*S);
 for(auto j:touched){
   int k=j/(sw*S)*W+(j%sw)/S;
   alpha[k]+=w;sum[k]=sum[k]+rgb[j]*w;depth[j]=0;
 }
 touched.clear();
}
V sample(int x,int y){
 auto p=plate+4*(bw*y+x);return{F(p[0]),F(p[1]),F(p[2])};
}
V back(F x,F y){
 int a=x,b=y;
 return blend(blend(sample(a,b),sample(a+1,b),x-a),blend(sample(a,b+1),sample(a+1,b+1),x-a),y-b);
}
void drift(F t){
 // A few out-of-focus ice crystals in the soft light.
 for(int i=0;i<79;++i){
  F d=0.5f+0.5f*sinf(i*3.581f);
  F px=fmodf(i*754.49f,2800)-t*(.34f+1.22f*d)+4*sinf(.082f*t+i);
  F py=fmodf(i*377.13f,1390)+t*(.25f+.76f*d)+6*sinf(.117f*t+8*i);
  F X=(px-ox)*zoom,Y=(py-oy)*zoom;
  F a=sm(.49f+.46f*cosf(t*.13f+i))*(.08f+d*.19f);
  F r=.54f+d*d*1.36f;
  if(X<6||X>W-7||Y<6||Y>H-7)continue;
  for(int x=X-5;x<=X+5;++x)for(int y=Y-5;y<=Y+5;++y){
   F d2=(x-X)*(x-X)+(y-Y)*(y-Y);F b=a*expf(-d2/(r*r));
   auto p=frame+4*(y*W+x);
   for(int c=0;c<3;++c)p[c]=p[c]+b*((255-11*c)-p[c])+.5f;
  }
 }
}
void render(int f){
 F t=f;
 F u=t/54.f,m=.14f*u+.86f*sm(u);
 zoom=.872-.074*m;ox=258+51*m;oy=220-212*m;
 for(int i=0;i<N;i++)exposure(t+.285f*((i+.5f)/N-.5f));
 for(int y=0;y<H;++y)for(int x=0;x<W;++x){
  F px=ox+(x+.5f)/zoom,py=oy+(y+.5f)/zoom;
  int j=y*W+x;
  V base=back(px,py);
  for(int k=0;k<2;++k)if(t<11*k+3){
   F dx=px-(k?1806:2038);
   F dy=py-(k?706:750)-dx*(k?.14f:.24f);
   if(dy>-3&&fabsf(dx)<120)base=base*(1-.52f*sm((dy+3)/3)*expf(-dx*dx*.00075f-dy*dy*.021f)*(1-sm((t-11*k)/3)));
  }
  V add=sum[j]*.48f;
  F a=alpha[j]*.48f;
  if(x>0&&x<W-1&&y>0&&y<H-1){
   for(int z:{1,-1,W,-W}){add=add+sum[j+z]*.105f;a+=alpha[j+z]*.105f;}
   for(int z:{1+W,-1+W,1-W,-1-W}){add=add+sum[j+z]*.025f;a+=alpha[j+z]*.025f;}
  }
  V c=base*(1-a)+add;
  auto q=frame+j*4;
  q[0]=clamp(c.x+.5f,0.f,255.f);q[1]=clamp(c.y+.5f,0.f,255.f);q[2]=clamp(c.z+.5f,0.f,255.f);q[3]=255;
 }
 memset(sum,0,sizeof sum);memset(alpha,0,sizeof alpha);
 drift(t);save(f);fprintf(stderr,"Wrote %03d\n",f);
}
int main(int argc,char**argv){
 setup();
 if(argc>1){for(int i=1;i<argc;i++)render(atoi(argv[i]));}
 else for(int i=0;i<55;i++)render(i);
}
