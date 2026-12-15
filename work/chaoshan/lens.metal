#include <metal_stdlib>
using namespace metal;
struct Frame {int w,h,f,A,L;};
typedef texture2d<float,access::sample> Plate;
constant float2 D=float2(704.,396.);
constexpr sampler lin(coord::normalized,filter::linear,address::clamp_to_edge);
float3 tex(Plate a,float2 p){return a.sample(lin,p/D).rgb;}
float luma(float3 c){return dot(c,float3(.234,.692,.074));}
float sq(float a){return a*a;}
float bell(float a){return exp(-a*a);}
float lens(float2 p,float2 ctr,float2 width){float2 d=(p-ctr)/width;return exp(-dot(d,d));}
float ramp(float a,float b,float x){float t=saturate((x-a)/(b-a));return t*t*(3.-2.*t);}
float dice(float2 p){
 float3 a=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33); return fract((a.x+a.y)*a.z);
}
float noise(float2 p){
 float2 i=floor(p), f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(dice(i),dice(i+float2(1,0)),f.x),mix(dice(i+float2(0,1)),dice(i+1),f.x),f.y);
}
float air(float2 p){return .55*noise(p)+.28*noise(p*2.09+4)+.12*noise(p*4.2)+.05*noise(p*8.3);}
float2 rot(float2 p,float a){float x=cos(a),y=sin(a);return float2(x*p.x-y*p.y,y*p.x+x*p.y);}
float3 bokeh(Plate a,float2 p,float r){
 float3 acc=0.;float tot=0.;
 for(int k=0;k<24;k++){
  float2 z=rot(float2(0,r*sqrt((float(k)+.5)/24.)),2.399963*k);
  float3 c=tex(a,p+z);float w=1.+3.*powr(luma(c),3.);
  acc+=c*w;tot+=w;
 }
 return acc/tot;
}
float arc(float x,float r){return r-sqrt(max(0.,r*r-x*x));}
float swell(float2 p,float t){
 float a=noise(p+float2(t*.58,t*.9));
 float b=noise(p*float2(3.1,2.21)+float2(-1.1,.67)*t);
 return (a-.5)*.84+.58*(b-.5)+.32*sin(p.x*.8+p.y+t*3.2+a*4.);
}
float3 glint(float3 c,float intensity,float3 hue){
 return c+(1.-c)*(1.-exp(-hue*intensity));
}
// A flock viewed at a great distance, also seen in the door studs.
// Project each wing through the roll of the body, then blur to match the focus.
float smallbird(float2 p,float phase,float bank,float def){
 float2 q=rot(p,bank);
 float2 body=(q-float2(.0,.37))/float2(3.,1.13);
 float r=bell(length(body));
 float wing=abs(q.x)*.14;
 float vertical=sin(phase);
 float elbow=-3.76*vertical;
 float tip=elbow-3.45*sin(phase-.93);
 float y=mix(.0,elbow,min(1.,wing*1.94))+ramp(.46,1.05,wing)*(tip-elbow);
 float thick=.89+.57*(1.-wing);
 float m=bell((q.y-y)/(thick+def))*ramp(1.1,.56,wing);
 return saturate(m+r);
}
// Interleaved light and dark folds in convecting steam.
float steam(float2 pos,float time,float seed){
 float2 flow=pos*float2(.019,.015)+float2(seed,-seed+1.91*time);
 float2 w=float2(air(flow+time*.14),air(flow*.942+23.7-float2(.18*time,.55*time)));
 float2 drift=1.24*flow+2.42*w;
 float curl=air(drift)+.11*noise(drift*4.21);
 return ramp(.27,.768,curl)*(.64+.44*bell((w.y-.46)/.064));
}
// Lens, water and steam shared by the films.
constant float3 gold=float3(1.,.72,.39), mist=float3(1.,.94,.8);
float3 halo(float3 c,float2 d,float power){
 float k=length(d);
 float b=bell(d.x/.54)*bell(d.y/10.)+bell(d.y/.7)*bell(d.x/17.)+.14*bell(k/32.)+.9*bell(k/3.);
 return glint(c,power*b,gold);
}
float3 ray(float3 c,float2 p,float x,float w,float a){
 float beam=bell((p.x-x+.34*(p.y-204.))/w);
 return glint(c,beam*a*ramp(.13,.76,c.r*.56+c.g*.44),gold);
}
// Refraction through a clear sphere with a bright rear caustic and a secondary reflection.
float3 drop(Plate src,float3 c,float2 q,float2 center,float2 r){
 float2 d=(q-center)/r;
 float k=length(d);
 if(k>1.22)return c;
 float h=sqrt(max(.0,1.-k*k));
 float3 ref=tex(src,center-d*r*(1.8+h*.94));
 float fres=powr(saturate(1.-h),2.);
 ref=ref*(.61+.49*h)+fres*.18;
 float l=2.*lens(d,float2(-.39,-.54),float2(.29,.14))+.9*lens(d,float2(.29,.54),float2(.46,.22));
 l+=bell((k-.82)/.084)*ramp(-.37,.68,d.x*.45+d.y)*1.44;
 ref=glint(ref,l,mist);
 return mix(c,ref,ramp(1.02,.94,k));
}
float3 heat(float3 c,float2 q,float t,float ridge,float x,float seed,float power){
 float plume=steam(q,t*1.21,seed)*bell((q.x-x+39.*sin(q.y*.021+t*2.1))/126.);
 float swirl=steam(q*1.4,t*1.93,seed+22.)*bell((q.x-x-78.+24.*cos(q.y*.014+t*3.1))/102.);
 float v=ramp(ridge+26.,ridge-19.,q.y)*ramp(-56.,ridge,q.y);
 return glint(c,power*(.67*plume+.47*swirl)*v,mist);
}
float3 simmer(Plate src,float2 q,float t,float y,float seed){
 float area=ramp(y-3.,y+12.,q.y);
 float2 r=q+area*float2(swell(q*.055,t*2.4),.62*swell(q*.081+33.,t*2.9))*1.37;
 float3 c=tex(src,r);
 float2 cell=float2(27,24),i=floor(q/cell);
 float k=dice(i+seed);
 float u=fract(t*(1.6+1.27*k)+k*23.);
 float2 ctr=(i+.32+.39*float2(k,dice(i+2.21)))*cell;
 float2 d=(q-ctr)/float2(8.3,4.92);
 float sz=.05+.93*ramp(.09,.76,u);
 float a=length(d)/sz;
 float shine=bell((a-.8)/.13)*(.24+.71*saturate(-d.x-d.y));
 float pop=ramp(.95,.66,u)*area*ramp(.12,.7,k);
 c=mix(c,tex(src,ctr-d*7.)*.81+shine*.58*mist,pop*ramp(1.12,.92,a));
 return c;
}
float3 firelight(Plate src,float2 q,float t,float y,float energy){
 float2 gas=q*float2(.029,.014)+float2(t*.926,t*4.9);
 float m=air(gas),w=bell((q.x-354.)/228.);
 float heat=ramp(y+26.,y+98.,q.y)*w;
 float3 c=tex(src,q+float2(swell(gas,t),m-.48)*heat*7.);
 c=glint(c,(.46+energy)*heat*m*2.6,float3(1.,.316,.058));
 return c*(.94+.063*energy);
}
