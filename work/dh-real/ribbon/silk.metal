#include <metal_stdlib>
using namespace metal;
struct Frame { int w,h,f,s,count; };
typedef texture2d<float,access::sample> Plate;
constexpr sampler lin(coord::normalized,filter::linear,address::clamp_to_edge);
float bell(float v){return exp(-v*v);}
float grain(float2 p){
 float3 a=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33); return fract((a.x+a.y)*a.z);
}
float noise(float2 p){
 float2 i=floor(p), f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(grain(i),grain(i+float2(1,0)),f.x),mix(grain(i+float2(0,1)),grain(i+1),f.x),f.y);
}
float phase(Frame b){return (float(b.f)+.43*((b.s+.5)/b.count-.5))/47.;}
float jitterX(Frame b){return fract((b.s+1)*.618034)-.5;}
float jitterY(Frame b){return fract((b.s+1)*.414214)-.5;}
float sq(float x){return x*x;}
// The camera is orthographic. Each column is one transverse section, with
// y downwards and z towards the camera. Drive a gust across the upper hem,
// the following edge and finally the second length of fabric.
kernel void bend(device float4 *mesh [[buffer(2)]],constant Frame& b [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 int x=id.x, sheet=id.y;
 float s=float(sheet), u=(x+.5+jitterX(b))/b.w, t=phase(b);
 int offset=(x*2+sheet)*145;
 float roll=u-.53*t;
 float wave=7.9*roll+1.4*s;
 float lift=sin(3.141593*saturate(t));
 float swell=lift*(.75+.25*cos(4.2*roll));
 float c=.5+.031*(1.-s)*cos(t*4.)+.052*lift*sin(4.93*t+3.*s);
 float arch=.488+(.65+1.16*s)*sq(u-c);
 arch+=.023*s-.022*bell(t*4.)-.017*(1.-s)*sin(4.*u);
 arch-=swell*((.061+.043*s)*sin(wave+.58)+.048+.05*s);
 arch+=.022*lift*sin(wave*1.61+.6+s);
 arch+=.011*(.28+lift)*sin(21.*u-11.*t+3.2*s);
 arch+=.006*lift*sin(34.8*u-19.*t+.4*s);
 // The opening gust starts on the mural cut and propagates to screen right.
 arch+=smoothstep(.72,1.,t)*(.028-.218*sq(u-.5));
 float impulse=1.-exp(-t*9.8-65.*sq(t));
 arch-=.095*impulse*bell((t-.068)/.19)*bell((u-.25-.93*t)/.29);
 arch-=.019*impulse*bell((t-.18)/.18)*bell((u-.74-.57*t)/.24);
 // Integrate a moving angle field, preserving arclength per cross-section.
 float2 yz=float2(0.,-.71+.78*s+.047*cos(wave));
 float phi=1.93+1.72*s+3.12*u-3.6*t+.72*sin(wave*.69);
 float tilt=.71+.17*impulse*bell((t-.08)/.17)*sin(7.4*(u-.62*t))-.087*s+.29*sin(wave+1.1)+.16*sin(10.2*roll-3.9*s);
 float lengthCloth=.677-.063*s;
 float2 points[129], normals[129];
 points[0]=yz;
 float softMin=1e5;
 for(int i=0;i<=128;i++){
   float v=i/128.;
   float ripple=19.8*v+phi+1.18*sin(4.1*v+wave*.66);
   float curl=.79*sin(7.51*v+phi+.27*sin(8.1*u-3.7*t))
       +.476*sin(ripple)+.21*sin(35.*v+2.12*phi+1.17*cos(9.*v+wave))
       +.103*sin(69.6*v+3.19*phi+1.7*sin(10.*v+wave*.51)+1.53*sin(wave*1.6+v*6.4))
       +.061*sin(124.3*v+5.65*phi+1.16*cos(14.*v-wave)+.84*sin(21.*roll+v*8.4))
       +.022*sin(241.*v+12.*phi+1.78*cos(9.88*v+wave));
   float theta=1.47*tanh((tilt+curl)*.874);
   float2 dir=float2(sin(theta),cos(theta));
   normals[i]=dir;
   if(i>0) {
    yz+=normalize(dir+normals[i-1])*(lengthCloth/128.);
    points[i]=yz;
   }
   softMin=min(softMin,yz.x);
 }
 float mean=0.;
 for(int i=0;i<=128;i++) mean+=exp((softMin-points[i].x)*97.);
 arch-=softMin-log(mean*.13)/97.;
 // Bounds per group of eight segments accelerate ray-surface intersections.
 float lo=1e5,hi=-1e5;
 for(int i=0;i<=128;i++){
    float2 yz0=points[i]+float2(arch,0.);
    mesh[offset+i]=float4(yz0,normals[i]);
    lo=min(lo,yz0.x);hi=max(hi,yz0.x);
    if(i>0 && (i%8==0)){
      mesh[offset+128+i/8]=float4(lo,hi,0,0);lo=hi=yz0.x;
    }
 }
}
// Estimate direct transmission to each vertex through all of the material
// between the vertex and the sun. Sample equal arc lengths in small bundles
// and broaden each shadow with distance to approximate a finite light.
kernel void solar(device const float4 *mesh [[buffer(2)]],device float *lux [[buffer(4)]],constant Frame& b [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 int x=id.x, sheet=id.y/129, k=id.y%129;
 int idx=(x*2+sheet)*145+k;
 float2 h=mesh[idx].xy;
 float occlusion=0.;
 for(int layer=0;layer<=sheet;layer++){
   int end=layer==sheet?k:129;
   int off=(x*2+layer)*145;
   for(int i=1;i<end;i+=3){
     float2 srcPos=mesh[off+i].xy;
     float dz=h.y-srcPos.y;
     float r=.011+.052*dz;
     float dy=(h.x-srcPos.x-.118*dz)/r;
     occlusion+=.0086*bell(dy)*smoothstep(.005,.049,dz)/r;
   }
 }
 lux[idx]=exp(-.73*occlusion);
}
float3 sky(Plate src,float2 p,float t){
 float y=.412-abs(p.y*.789-.412);
 float3 c=src.sample(lin,float2(.014+.97*p.x-.006*t,.009+y)).rgb;
 float r=p.y-y;
 c+=r*float3(.276,.201,.138);
 c+=float3(.34,.227,.123)*bell((p.x-.67+.075*t)/.186)*bell((p.y-.708)/.245);
 c+=float3(.355,.098,-.114)*smoothstep(.71,1.08,t)*(.18+p.y);
 return c;
}
// Extract irregular threads and slub from a strip of the original painting.
// Map in material coordinates so the weave turns with each fold.
float weave(Plate src,float2 uv){
 float2 c=uv*float2(4.8,1.54)+float2(.031*sin(uv.y*4.+uv.x*12.),.032*sin(uv.x*6.+uv.y*3.));
 float2 w=abs(2.*fract(c*.5)-1.);
 float x=2030.+w.x*456.;
 float y=832.+(x-2030.)*.375+w.y*147.;
 float2 q=float2(x,y)/float2(2716.,1520.);
 float2 d=float2(.0016,.0022);
 float3 contrast=src.sample(lin,q).rgb-.25*(src.sample(lin,q+d).rgb+src.sample(lin,q-d).rgb+src.sample(lin,q+d*float2(1,-1)).rgb+src.sample(lin,q-d*float2(1,-1)).rgb);
 float h=dot(contrast,float3(.22,.56,.22));
 float warp=noise(uv*float2(6.,106.))-.5;
 float weft=noise(uv*float2(464.,1.39))-.5;
 float threads=noise(uv*float2(35.,197.))-.5;
 float bobble=noise(uv*float2(954.,242.))-.5;
 return clamp(1.12*h,-.108,.086)+.060*warp+.035*weft+.083*threads+.060*bobble;
}
float3 transmit(Plate src,float3 behind,float2 p,float t,float s,float v,float4 h,float2 slope,float distance,float direct){
 float3 along=normalize(float3(1.,slope.xy));
 float3 across=float3(0.,h.zw);
 float3 n=normalize(cross(along,across));
 float mu=abs(n.z);
 float2 uv=float2(p.x-.19*t+.4*s+.013*sin(v*6.3+t),v*2.2+.4*s);
 float yarn=weave(src,uv);
 float rim=min(v,1.-v);
 float seam=bell((rim-.006)/.003)+.23*bell((rim-.013)/.0017);
 float edge=bell(rim/.0027);
 float glimmer=bell(distance*714.)+.13*bell(distance*125.);
 float thickness=(.94+.4*seam-1.6*yarn)/max(.15,mu);
 float sun=(1.+.28*bell((t-.101)/.078))*bell((p.x-.675+.100*t)/.165)*bell((p.y-.694+.115*t)/.264);
 float facing=abs(dot(n,normalize(float3(-.24,.24,1.))));
 float glow=sun*powr(facing,1.61)*(.288+1.089*direct);
 float scatter=powr(abs(dot(n,normalize(float3(.24,.5,.65)))),7.);
 float3 shade=float3(.347,.049,.061)+float3(.317,.083,.026)*mu;
 shade+=float3(.18,.061,.025)*direct;
 shade+=float3(.107,.085,.064)*powr(abs(dot(n,normalize(float3(-.16,.43,.51)))),20.)*(.38+direct);

 shade+=float3(.049,.03,.048)*n.y+.065*scatter;
 shade+=float3(.41,.39,.23)*glow+float3(.077,.027,.003)*seam;
 shade+=yarn*float3(.75,.47,.37);
 float3 trans=exp(-thickness*float3(.515,1.07,1.16));
 float3 result=mix(shade,behind,trans)+float3(.69,.50,.398)*glow*exp(-.17*thickness);
 result*=1.-.22*smoothstep(.73,1.04,t)*smoothstep(.49,.85,p.y);

 // The sun behind the gauze catches the rolled seam and tangent rays.
 float ray=bell((p.x-.719+.21*t)/.263);
 result+=float3(.77,.45,.201)*(glimmer*.76+edge*.51)*(.081+ray)*(.89+2.7*yarn)*(.48+.63*direct);
 return result;
}
kernel void expose(Plate src [[texture(0)]],constant Frame& b [[buffer(1)]],device const float4 *mesh [[buffer(2)]],device float4 *accum [[buffer(3)]],device const float *lux [[buffer(4)]],uint2 id [[thread_position_in_grid]]){
 float t=phase(b);
 float2 p=(float2(id)+.5+float2(jitterX(b),jitterY(b)))/float2(b.w,b.h);
 float3 color=sky(src,p,t);
 if(p.y>.144)for(int sheet=0;sheet<2;sheet++){
   int offset=(int(id.x)*2+sheet)*145;
   float top=1e5;
   for(int j=0;j<16;j++)top=min(top,mesh[offset+129+j].x);
   if (p.y<top)continue;
   for(int group=0;group<16;group++){
     float2 bound=mesh[offset+129+group].xy;
     if(p.y<bound.x||p.y>bound.y)continue;
     for(int i=group*8;i<group*8+8;i++){
       float4 a=mesh[offset+i],z=mesh[offset+i+1];
       if((p.y<a.x)==(p.y<z.x))continue;
       float m=(p.y-a.x)/(z.x-a.x);
       float4 h=mix(a,z,m);
       float2 neighbor=mix(mesh[offset+i+290].xy,mesh[offset+i+291].xy,m);
       float2 slope=(neighbor-h.xy)*float(b.h);
       color=transmit(src,color,p,t,float(sheet),(float(i)+m)/128.,h,slope,p.y-top,mix(lux[offset+i],lux[offset+i+1],m));
     }
   }
 }
 int k=id.x+b.w*id.y;
 float4 exposure=float4(color,1.);
 if(b.s>0)exposure+=accum[k];
 accum[k]=exposure;
}
kernel void printFrame(device uchar4* dst [[buffer(0)]],constant Frame& b [[buffer(1)]],device const float4 *accum [[buffer(3)]],uint2 id [[thread_position_in_grid]]){
 int k=id.x+b.w*id.y;
 float3 c=accum[k].rgb/float(b.count);
 float g=(grain(float2(id)+float2(b.f*173,b.f*233))-.5)*.014;
 c+=g;
 dst[k]=uchar4(float4(saturate(c)*255.+.5,255.));
}
