// Dune ridge, dawn. Software z-buffer renderer. X right, Y down, Z towards lens.
// Dimensions in calibrated plate-space units, approx. 103 units/metre.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdint>
#include <vector>
#include <thread>
#include <cstdlib>
using namespace std;
constexpr float TWO=6.28318530718f;
constexpr int W=2732,H=1536, OW=1920,OH=1080;
struct V {
 float x,y,z;
 V operator+(V r) const{return {x+r.x,y+r.y,z+r.z};}
 V operator-(V r) const{return {x-r.x,y-r.y,z-r.z};}
 V operator*(float r) const{return {x*r,y*r,z*r};}
 V unit()const{return *this*(1.f/sqrtf(x*x+y*y+z*z+.00001f));}
 V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
};
inline V mix(V a,V b,float f){return a+(b-a)*f;}
inline float sat(float t){return clamp(t,0.f,1.f);}
inline float ease(float a,float b,float t){t=sat((t-a)/(b-a));return t*t*(3-2*t);}
inline float sq(float x){return x*x;}
inline float frac(float x){return x-floorf(x);}
inline float rnd(int i){uint32_t r=i;r^=r>>16;r*=0x7feb352du;r^=r>>15;r*=0x846ca68bu;r^=r>>16;return float(r&65535)/65536;}
inline float noise(float x){int i=floorf(x);return rnd(i)+(rnd(i+1)-rnd(i))*ease(0,1,x-i);}
float crest(float x){
 constexpr float a[]={992,984,979,970,964,958,954.5,951,947,944,941,937,936,934,933,932,931.6,931,931,931,932.3,933.6,934.4,936.5,938.7,940.5,944.7,950,953,957,960,965,970.4,976.5,982.5,988.2,994.1,1000,1006.3,1012,1018.5,1025,1032,1040};
 float u=clamp((x-500)/50,1.f,41.99f);int k=u; u-=k;
 float p=a[k],q=a[k+1],d=(a[k+1]-a[k-1])*.5f,e=(a[k+2]-a[k])*.5f;
 return p+u*(d+u*(3*(q-p)-2*d-e+u*(2*(p-q)+d+e)));
}
uint8_t source[W*H*3];
V raw(int x,int y){
 auto p=source+3*(y*W+x);return {float(p[0]),float(p[1]),float(p[2])};
}
V sky[W*H];
V lookup(V *p,float x,float y){
 int i=x,j=y; x-=i;y-=j;p+=i+j*W;
 return mix(mix(*p,p[1],x),mix(p[W],p[W+1],x),y);
}
void plate(){
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
  V col=raw(x,y);
  float w=ease(543,647,x)*ease(2200,2100,x)*ease(633,721,y);
  if (w && y<1010){
   float h=y-crest(x),r=ease(565,2150,x);
   V dusk={min(255.f,237.f+.021f*(x-540)+.042f*(y-800)),186+.0134f*(x-540)+.018f*(y-800),133+13*r+(.003f*(y-800))-5*sinf(r*4)};
   dusk=dusk+V{18,20,15}*expf(-sq((h+3)/6)) + V{.8f,.75f,.8f}*(noise(.021f*x+.016f*y)+noise(.08f*x-.08f*y)-1);
   // Replace old foot contacts by uncontaminated grains just down the slip face.
   V grain=raw(x, int(crest(x)+6)+int(max(0.f,h)*.52f));
   float repair=ease(1490,1520,x)*ease(1680,1630,x)*ease(28,9,h);
   if(repair>0 && h>=-4){
    V sand=raw(x+77,int(crest(x+77)+max(3.f,h)));
    grain=mix(grain,sand,repair); col=mix(col,sand,repair);
   }
   col=mix(col,mix(dusk,mix(grain+V{11,6,0},col,ease(4,17,h)),ease(-2,1.6,h)),w);
  }
  sky[y*W+x]=col;
 }
}
struct Vertex {V p,c;};
struct Point {V p;float r;};
struct Foot {V p;float flight;};
struct Track {float x,age,weight;};
struct Render {
 static constexpr int S=2, X=2000*S,Y=365*S;
 float t,xoff,angle,shift,zoom;
 vector<V> image=vector<V>(X*Y);
 vector<float> depth=vector<float>(X*Y);
 vector<Track> tracks;
 V lens(V p){return {(p.x-xoff+angle*p.z)*S,(p.y-688+p.z*.012f)*S,p.z};}
 void triangle(Vertex a,Vertex b,Vertex c){
  V A=a.p,u=b.p-A,v=c.p-A;
  int x0=max(0,int(ceil(min(A.x,min(b.p.x,c.p.x))))),x1=min(X-1,int(floor(max(A.x,max(b.p.x,c.p.x)))));
  int y0=max(0,int(ceil(min(A.y,min(b.p.y,c.p.y))))),y1=min(Y-1,int(floor(max(A.y,max(b.p.y,c.p.y)))));
  float d=u.x*v.y-u.y*v.x;
  if (fabsf(d)<1e-5f) return;
  float inv=1/d;
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
   float s=((x-A.x)*v.y-(y-A.y)*v.x)*inv,r=((y-A.y)*u.x-(x-A.x)*u.y)*inv;
   if(s<-.0001f||r<-.0001f||s+r>1.0001f)continue;
   float z=A.z+s*u.z+r*v.z;
   int i=y*X+x;
   if(z>depth[i]){
    image[i]=a.c+(b.c-a.c)*s+(c.c-a.c)*r;
    depth[i]=z;
   }
  }
 }
 template<class F>void surface(int n,int m,F vertex){
  vector<Vertex> prev(m+1),cur(m+1);
  for(int i=0;i<=n;i++){
   for(int j=0;j<=m;j++){
    auto a=vertex(i,j,TWO*j/m);a.p=lens(a.p);cur[j]=a;
    if(i&&j){triangle(prev[j-1],prev[j],cur[j-1]);triangle(cur[j-1],prev[j],cur[j]);}
   }
   swap(cur,prev);
  }
 }
 // Swept cross sections for bones, muscle, boots, tails and hemp leads.
 void sweep(const vector<Point>&source,V base,float warm=1,int m=12){
  vector<Point> p;
  p.reserve(source.size()*3);
  // Round the joint contours without altering contact coordinates.
  p.push_back(source.front());
  for(int i=1;i+1<int(source.size());i++){
   for(float f:{-.31f,0.f,.31f}){
    Point l=source[i-1],mid=source[i],h=source[i+1];
    float a=.5f*sq(.5f-f),b=.5f*sq(.5f+f);
    p.push_back({l.p*a+mid.p*(1-a-b)+h.p*b,l.r*a+mid.r*(1-a-b)+h.r*b});
   }
  }
  p.push_back(source.back());
  int n=p.size()-1;
  surface(n,m,[&](int i,int j,float a){
   auto dir=(p[min(i+1,n)].p-p[max(i-1,0)].p).unit();
   V u=V{0,0,1}.cross(dir).unit(),v=dir.cross(u);
   V normal=u*cosf(a)+v*sinf(a);
   float rim=powf(sat(normal.x*.91f-normal.y*.26f),4.f);
   V col=base*(.93f+normal.x*.13f-.12f*normal.y+.04f*sin(6*a+1.31f*i))+V{56,27,4}*(warm*rim);
   return Vertex{p[i].p+normal*p[i].r,col};
  });
 }
 void line(V a,V b,float sag,float d,V col,float wave=0){
  vector<Point> p;
  for(int k=0;k<=32;k++){
   float f=k/32.f,tension=f*(1-f)*4;
   p.push_back({mix(a,b,f)+V{0,sag+wave*sinf(f*8-6*t),wave*4*cosf(f*6-4*t)}*tension,d});
  }
  sweep(p,col,.24,8);
 }
 // Each foot locks in world coordinates through stance, then follows a swing arc.
 Foot step(float center,float phase,float stride,float rate,float z,bool human,float fore){
  float stance=human?.625f:.665f,f=frac(phase),r=sat((f-stance)/(1-stance));
  float reach=stance*stride,home=center+reach*.5f-f*stride;
  float lift=sinf(r*TWO*.5f);
  float x=home+stride*ease(0,1,r);
  float y=crest(x)+z*.041f+1.55f-lift*(human?11.f:14.f+2*fore)*(1.17f-.45f*r);
  for(int k=0;k<=1;k++){
   float age=(f+k)/rate;
   if(age<1.9)tracks.push_back({home-k*stride,age,human?.76f:1.f});
  }
  return {{x,y,z},r};
 }
 // Check rendered coverage on the same depth buffer used by the compositor.
 void coverage(V at,int radius,const char* what){
  V s=lens(at);
  int x=int(s.x+.5f),y=int(s.y+.5f);
  for(int j=-radius;j<=radius;j++)for(int i=-radius;i<=radius;i++)
    if(x+i>=0 && x+i<X && y+j>=0 && y+j<Y && depth[(y+j)*X+x+i]>-999)return;
  fprintf(stderr,"Missing %s at %.4fs (%.3f,%.3f)\n",what,t,at.x,at.y);
  exit(3);
 }
 void pad(Foot foot,bool human,V color){
  float r=foot.flight;
  float pitch=sinf(TWO*r)*.39f+sinf(r*TWO*.5f)*.28f;
  V f={cosf(pitch),sinf(pitch),0},up={f.y,-f.x,0},base=foot.p;
  float l=human?1.22f:1.f;
  sweep({{base-f*(8*l)+up*4,0},{base-f*(5*l)+up*4.8f,4.7f},{base+up*5,5.2f},{base+f*(6*l)+up*3.65f,3.9f},{base+f*(10*l)+up*3.4f,3.3f},{base+f*(14*l)+up*2,1.3f},{base+f*(14.5f*l)+up*1.1f,0}},color,.5f);
  if(r==0){
   // Ankle, instep and ridge must touch in a supporting pose.
   coverage(base+V{-2,-8,0},2,"ankle");
   coverage(base+V{0,-4,0},1,"foot");
   coverage({base.x,crest(base.x),base.z},4,"ground contact");
  }
 }
 void leg(V root,Foot foot,bool front,bool near){
  V color=near?V{67,28,7}:V{50,16,4};
  float swing=sinf(TWO*.5f*foot.flight),early=swing*(1-foot.flight);
  V ankle=foot.p+V{-3,-9,0},delta=ankle-root;
  V elbow=root+delta*.284f+V{front?-6.f:9.f,-1,0};
  V knee=root+delta*.586f+V{front?3.f:-9.f,-1,0};
  if(front){
   knee=knee+V{early*32,-swing*3,0};elbow=elbow+V{swing*9,-swing*2,0};
  }else{
   knee=knee+V{swing*4,-swing*5,0};elbow=elbow+V{swing*11,-swing*4,0};
  }
  float fat=front?1:1.09f;
  sweep({{root+V{0,-24,0},.1f},{root+V{0,-17,0},10*fat},{root,19.4f*fat},
   {mix(root,elbow,.53f),16.5f*fat},{elbow,12.8f*fat},{mix(elbow,knee,.39f),9.1f},
   {mix(elbow,knee,.83f),5.6f},{knee,7.7f},{mix(knee,ankle,.15f),5.1f},
   {mix(knee,ankle,.58f),3.7f},{mix(knee,ankle,.88f),3.5f},{ankle,4.3f},
   {foot.p+V{0,-4,0},3.7f},{foot.p+V{1,-3,0},0}},color,near?.58f:.24f);
  pad(foot,false,color);
 }
 struct Mount {V mouth,rig;};
 Mount camel(int id){
  struct Profile {int a,b;float ha,fa,hy,fy,period,offset;};
  static const Profile forms[]={{699,995,718,835,840,839,1.60f,.05f},
   {1031,1307,1052,1167,825,822,1.51f,.32f},{1341,1617,1366,1478,817,822,1.58f,.68f},
   {1652,1907,1672,1779,813,821,1.63f,.17f}};
  auto p=forms[id];
  float center=(p.ha+p.fa)*.5f,phase=t/p.period+p.offset,omega=TWO*phase;
  float advance=shift;
  float bob=2.7f*cosf(2*omega-.37f);
  float slope=(crest(center+advance+64)-crest(center+advance-64)-crest(center+64)+crest(center-64))/128;
  float pitch=.018f*sinf(omega-1)+.009f*cosf(2*omega-.5f)+.64f*slope;
  float roll=.048f*sinf(omega-.56f),yaw=.044f*cosf(omega-.4f);
  float nod=.049f*sinf(2*omega+1.1f)+.029f*cosf(omega)+.025f*sinf(t*4+id);
  float high=crest(center+advance)-crest(center)+bob;
  auto pose=[&](V pt){
   float w=ease(p.fa+8,p.fa+82,pt.x);
   V q=pt-V{center,p.fy,0};
   float ang=nod*w;
   V neck={pt.x-p.fa-21,pt.y-p.fy-4,pt.z};
   q=q+V{neck.x*(cosf(ang)-1)-neck.y*sinf(ang),neck.x*sinf(ang)+neck.y*(cosf(ang)-1),sinf(.6f*omega+id)*7*w};
   V d={q.x*cosf(pitch)-q.y*sinf(pitch),q.x*sinf(pitch)+q.y*cosf(pitch),q.z};
   V e={d.x,d.y*cosf(roll)-d.z*sinf(roll),d.y*sinf(roll)+d.z*cosf(roll)};
   return V{center+advance,p.fy+high,0}+V{e.x*cosf(yaw)+e.z*sinf(yaw),e.y,e.z*cosf(yaw)-e.x*sinf(yaw)+sinf(omega)*5};
  };
  // Reconstruct body as sections of a 3D volume. Reuse saddle, coat and mane colours.
  int n=p.b-p.a;
  vector<float> top(n+1),bottom(n+1);
  for(int i=0;i<=n;i++){
   int x=i+p.a,a=710;
   while(a<905 && raw(x,a).y>117)a++;
   int b=a;
   for(int y=a;y<=904;y++)if(raw(x,y).y<110)b=y;
   if(x<p.ha+28)b=min(b,int(p.hy+10+(x-p.ha)*.44f+4*ease(p.ha,p.ha+27,x)));
   if(abs(x-p.fa)<=31)b=min(b,int(p.fy+36-.006f*sq(x-p.fa)));
   if(x>=1128&&x<=1137)b=861;
   if(x>=1392&&x<=1398)b=836;
   if(a>=903){a=int(top[i-1]+2);b=int(bottom[i-1]-1);}
   top[i]=a;bottom[i]=max(float(a)+2,float(b));
  }
  for(int k=0;k<4;k++){
   auto prev=bottom;
   for(int i=1;i<n;i++)bottom[i]=(prev[i-1]+prev[i]+prev[i+1])/3;
  }
  surface(n,40,[&](int i,int j,float a){
   float x=i+p.a,lo=top[i],hi=bottom[i],y=lo+(hi-lo)*(.5f+.5f*cosf(a));
   float width=min((hi-lo)*.495f,37.f)*sqrtf(ease(0,22,i)*ease(n,n-10,i));
   float z=sinf(a)*width;
   float edge=powf(fabsf(cosf(a)),8.f);
   V c=raw(x,clamp(int(y+.5f),int(lo+1),max(int(lo+1),int(hi-1))));
   if(c.y>105)c={108,40,6};
   c=c*(.94f+.06f*sinf(a)+.025f*cosf(omega+a))+V{47,19,1}*(edge*(.54f-.46f*cosf(a)));
   float fuzz=(rnd(i+id*567)-.5f)*edge*(y<p.fy-30?2.9f:1.1f);
   return Vertex{pose({x,y+fuzz,z}),c};
  });
  for(int side:{-1,1})for(int front:{0,1}){
   float rootx=front?p.fa:p.ha,rooty=front?p.fy:p.hy;
   float z=side*22.f;
   V base=pose({rootx,rooty,z});
   Foot f=step(rootx+advance+(front?6:-5),phase+(side>0?.5f:0)-front*.13f,p.period*95,1/p.period,z,false,front);
   leg(base,f,front,side>0);
  }
  V tail=pose({float(p.a)+7,p.hy-17,2});
  vector<Point> brush;
  for(int i=0;i<=14;i++){
   float f=i/14.f;
   brush.push_back({tail+V{-15*(1-expf(-7*f))-sq(f)*(9+8*sinf(omega-2*f)),63*f,12*f*cosf(omega+f)},(2.7f-.8f*f+2*ease(.6f,.93f,f))*ease(1.04f,.95f,f)});
  }
  sweep(brush,{69,30,7},.4f);
  float mouthY[]={834,806,798,797};
  V mouth=pose({p.b-11.f,mouthY[id],6});
  V rig=pose({p.ha+22,p.hy-43,25});
  line(pose({p.b-29.f,mouthY[id]-16,12}),mouth,1,1.45,{56,16,3});
  line(mouth,mouth+V{-7+5*sinf(omega),28+6*cosf(omega),1},3,.75f,{146,65,14});
  return {mouth,rig};
 }
 V guide(){
  float period=1.24f,phase=t/period+.23f,o=TWO*phase;
  float Xc=2040+shift,h=crest(Xc),baseY=h-88+3.1f*cosf(2*o-.64f);
  V root={Xc,baseY,0};
  V hands;
  float fwd=0,back=0;
  for(int side:{-1,1}){
   float z=side*6.f;
   Foot f=step(Xc+1,phase+(side>0?.5f:0),95*period,1/period,z,true,0);
   V hip=root+V{0,0,z},heel=f.p+V{-3,-8,0};
   V knee=mix(hip,heel,.48f)+V{4+11*sinf(f.flight*TWO*.5f),-1,0};
   fwd=max(fwd,f.p.x-Xc);back=min(back,f.p.x-Xc);
   sweep({{mix(knee,heel,.53f),5.8f},{heel,5},{f.p+V{1,-3,0},4}},V{58,21,4},.9f);
   pad(f,true,{57,22,5});
   V shoulder=root+V{5.f+side*4.f*cosf(o),-57,side*15.f};
   V elbow=shoulder+V{side>0?-14+3*cosf(o):1-13*cosf(o),34,side*3.f};
   V hand=elbow+V{side>0?-14+2*sinf(o):14-6*cosf(o),side>0?25.f:27.f,side*1.f};
   if(side>0) hands=hand;
   sweep({{shoulder+V{0,-8,0},0},{shoulder,10},{elbow,9},{hand,7},{hand+V{1,7,0},3},{hand+V{2,8,0},0}},side>0?V{95,37,7}:V{76,28,5},1.2f);
  }
  // Turban, coat and the robe, built as closed rings with longitudinal folds.
  surface(177,36,[&](int i,int j,float a){
   int y=782+i;float l=2040,r=2060;
   if(y<810){
    int x=2040;while(x<2075 && raw(x,y).y>132)x++;
    l=x;while(x<2075 && raw(x,y).y<132)x++;
    r=x;
   }else{
    l=2042-19*ease(807,828,y)-23*ease(866,957,y);
    r=2061+4*ease(810,840,y)-4*ease(840,859,y)+12*ease(859,943,y);
   }
   float w=ease(849,956,y),flutter=sin(4*a+2.7f*w-o*.8f)*w;
   float x=(l+r)*.5f+cosf(a)*(r-l)*.5f;
   float xf=x+cosf(a)*flutter*2+cosf(a)*w*(max(fwd,-back)-22)*.71f+
            w*(fwd+back)*.38f+sin(o)*ease(850,790,y)*2;
   float yy=y-876+w*(1.7f*flutter-1.5f*cosf(o*2));
   yy-=w*(6+3*flutter+1.5f*sinf(a+o));
   if(i>171)yy+=ease(171,177,i)*1.3f*cosf(a*2);
   float z=sinf(a)*(min((r-l)*.5f,16.f)+w*(9+flutter*2));
   V c=raw(int(x),min(y,949));if(c.y>139)c={143,58,7};
   c=c*(.84f+.15f*flutter+.12f*sin(6*a+w*3))+V{128,75,15}*powf(sat(cosf(a)),5);
   if(i>=174) c=c*.74f;
   return Vertex{root+V{xf-2040,yy,z},c};
  });
  return hands;
 }
 void dust(){
  for(auto p:tracks){
   float g=crest(p.x);
   auto cloud=[&](float x,float y,float w,float h,float opacity,V color){
    int u=S*(x-xoff),v=S*(y-688);
    int dx=2.5f*w*S+1,dy=2.5f*h*S+1;
    for(int j=max(0,v-dy);j<min(Y,v+dy);j++)for(int i=max(0,u-dx);i<min(X,u+dx);i++){
     float l=sq((i-u)/(w*S))+sq((j-v)/(h*S));
     if(l>6.25f)continue;
     V& a=image[j*X+i];a=mix(a,color,opacity*expf(-l));
    }
   };
   cloud(p.x-6,g+2,19,2.8f,.62f*ease(.87,.33,p.age),{76,30,6});
   for(int j=0;j<9;j++){
     float d=j*4.5f,xx=p.x-d;
     cloud(xx,crest(xx)+d*.14f+1.6f,7+j*.7f,1.6f+j*.21f,.36f*ease(1.04,.47,p.age)*ease(10,1,j),{85,31,7});
   }
   float age=p.age;
   if(age>=1.85f)continue;
   for(int i=0;i<6;i++){
    int seed=int(p.x*5+.5f)+i*577;
    float speed=24+48*rnd(seed);
    float x=p.x-age*speed,y=g-(3+20*rnd(seed+1))*sqrtf(age)+4*cosf(seed+2*age);
    float a=.165f*p.weight*ease(1.8,.08,age)*ease(0,.12,age);
    cloud(x,y,6+22*age,3.3f+9*age,a,{255,222,154});
   }
   // Sparse backlit grains, ballistic immediately after contact.
   if(age<.60f)for(int k=0;k<48;k++){
    int seed=int(p.x*5+.5f)+7081*k;
    float u=age-rnd(seed)*.08f;
    if(u<0)continue;
    float x=p.x-(10+rnd(seed+1)*78)*u+(rnd(seed+3)-.5f)*12;
    float y=g-(22+rnd(seed+2)*94)*u+208*u*u;
    if(y<g+1)cloud(x,y,.67f,.54f,.51f*ease(.60f,.09f,age),{255,244,184});
   }
  }
 }
 void render(float time,vector<uint8_t>& output){
  t=time;shift=95*t-95;angle=.034f-.024f*t;
  float cx=1289+66*t,cy=825+.95f*t;
  zoom=.886f+.0105f*t;
  xoff=420+shift;
  fill(depth.begin(),depth.end(),-1000);
  tracks.clear();
  for(int y=0;y<Y;y++)for(int x=0;x<X;x++) image[y*X+x]=lookup(sky,xoff+x*.5f,688+y*.5f);
  Mount prev{};
  for(int i=0;i<4;i++){
   auto b=camel(i);if(i)line(prev.mouth,b.rig,12+4*sinf(t*3+i),.96f,{140,64,13},1.6);
   prev=b;
  }
  V hand=guide();
  coverage(prev.mouth,5,"bridle");
  coverage(hand,2,"hand");
  float dip=21+5*sinf(4.3f*t);
  line(prev.mouth,hand,dip,1.f,{122,56,14},1.8f);
  for(int k=0;k<=64;k++){
   float f=k/64.f;
   coverage(mix(prev.mouth,hand,f)+V{0,dip+1.8f*sinf(f*8-6*t),0}*(4*f*(1-f)),2,"lead");
  }
  dust();
  // Film response. Low angle light and warm lens scatter around the silhouettes.
  for(int j=0;j<OH;j++)for(int i=0;i<OW;i++){
   float x=cx+(i-960)/zoom,y=cy+(j-540)/zoom;
   float sx=(x-xoff)*S,sy=(y-688)*S;
   V c=lookup(sky,x,y);
   if(sx>6 && sy>6 && sx<X-7 && sy<Y-7){
    V a={};
    for(int v=-3;v<=3;v++)for(int u=-3;u<=3;u++){
     float w=(4-abs(u))*(4-abs(v))*(1.f/256);
     int k=(int(sy)+v)*X+int(sx)+u;
     a=a+mix(mix(image[k],image[k+1],frac(sx)),mix(image[k+X],image[k+X+1],frac(sx)),frac(sy))*w;
    }
    // Scattered sunlight wraps the backlit hair at the crest.
    V halo={};
    for(int v=-5;v<=5;v+=2)for(int u=-5;u<=5;u+=2){
      halo=halo+image[(int(sy)+v)*X+int(sx)+u]*(1.f/36);
    }
    c=mix(a,halo,.19f);
    c=c+V{.39f,.27f,.13f}*fabsf(halo.x-a.x);
   }
   float glow=expf(-sq((x-2340)/440)-sq((y-890)/340));
   float n=rnd(i+j*OW+int(25*t+.5f)*7363)+rnd(97777+i+j*OW+int(25*t+.5f)*2971)-1;
   c=c+V{14,11,6}*glow+V{1,1,1}*(n*2.1f);
   int k=(j*OW+i)*3;
   output[k]=clamp(c.x+.5f,0.f,255.f);output[k+1]=clamp(c.y+.5f,0.f,255.f);output[k+2]=clamp(c.z+.5f,0.f,255.f);
  }
 }
};
int main(int argc,char**argv){
 if(fread(source,1,sizeof(source),stdin)!=sizeof(source))return 1;
 plate();
 const int threads=4;
 array<Render,threads> state;
 array<vector<uint8_t>,threads> samples;
 int end=argc>1?atoi(argv[1]):67;
 for(int i=0;i<end;i+=threads){
  vector<thread> workers;
  for(int k=0;k<threads&&i+k<end;k++)workers.emplace_back([&,k,i]{
   // Three-point shutter integration for the fast part of each stride.
   float t=(i+k)*.04f;
   auto &center=samples[k]; center.resize(OW*OH*3);
   vector<uint8_t> before(center.size()),after(center.size());
   state[k].render(t-.0064f,before);state[k].render(t,center);state[k].render(t+.0064f,after);
   for(size_t j=0;j<center.size();j++)center[j]=(int(before[j])+int(center[j])+int(after[j])+1)/3;});
  for(auto& u:workers)u.join();
  for(int k=0;k<threads&&i+k<end;k++)if(fwrite(samples[k].data(),1,samples[k].size(),stdout)!=samples[k].size())return 2;
 }
}
