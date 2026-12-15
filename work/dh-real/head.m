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
float2 bristle(float y){
 float3 edges[14]={float3(0,382,446),float3(69,356,421),float3(82,353,418),float3(102,346,411),float3(121,343,404),float3(143,339,393),float3(165,335,381),float3(185,332.5,371),float3(202,330.5,361),float3(216,329.5,352),float3(228,327.,343.),float3(232,326.,338.),float3(236,328.,336.),float3(237,331.,332.)};
 float2 w=edges[0].yz;
 for(int i=1;i<14;i++){
   float3 row=edges[i],prev=edges[i-1];
   w=mix(w,row.yz,saturate((y-prev.x)/(row.x-prev.x)));
 }
 return w;
}
float brushCover(float2 p,float bias){
 float2 b=bristle(p.y);
 return ramp(-1.,.72,min(min(p.x-b.x,b.y-p.x),236.-p.y)+bias);
}
kernel void expose(Plate src [[texture(0)]],Plate aux [[texture(1)]],device uchar4 *dst [[buffer(0)]],constant Frame& v [[buffer(1)]],device const uchar4 *dust [[buffer(2)]],uint2 id [[thread_position_in_grid]]){
 float2 uv=(float2(id)+.5)/float2(v.w,v.h),p=uv*D;
 float f=v.f,s=f/max(1.,float(v.L-1)),t=f/25.;
 int a=v.A; float3 c=tex(src,p);
