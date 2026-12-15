#include <metal_stdlib>
using namespace metal;
struct Frame{int w,h,f,k,seed;};
using Plate=texture2d<float,access::sample>;
float3 tex(Plate src,float2 p){
 constexpr sampler s(coord::pixel,address::clamp_to_edge,filter::linear);
 return src.sample(s,p).rgb;
}
float sq(float v){return v*v;}
float fall(float d,float r){return exp(-sq(d/r));}
// Geometry survey of the crest and approach. Heights are in plate pixels.
float road(float x){
 return 568.40+.000088*sq(x-1008.)+.85*fall(x-1350.,130.)-1.1*fall(x-1598.,120.)+1.0*fall(x-820.,120.);
}
float rail(float x){
 return road(x)+.45*fall(x-757.,120.)+.42*fall(x-1120.,93.);
}
float3 clean(Plate base,float2 p){
 float3 col=tex(base,p);
 if(p.x<908.||p.x>1216.||p.y<485.||p.y>605.)return col;
 float y=p.y-rail(p.x);
 float cover=smoothstep(913.,953.,p.x)*(1.-smoothstep(1190.,1214.,p.x));
 float3 sky=tex(base,float2(p.x,998.-p.y));
 float dx=595.+(p.x-898.5)*(303.5/339.);
 float2 donor=float2(dx,y+rail(dx));
 float3 patch=tex(base,donor);
 patch=mix(sky,patch,smoothstep(-4.,.1,y));
 return mix(col,patch,cover*smoothstep(490.,515.,p.y)*(1.-smoothstep(22.,27.,y)));
}
// Restore the paint hidden by the original railing.
float3 paint(Plate base,float2 st){
 float line=568.1+.013*(st.x-1060.)+.000100*sq(st.x-1060.);
 float3 c=tex(base,st);
 if(abs(st.y-line-1.)<6.){
   float3 cap=tex(base,float2(st.x,line-3.1));
   float3 foot=tex(base,float2(st.x,line+6.));
   c=mix(c,mix(cap,foot,smoothstep(-3.,6.,st.y-line)),1.-smoothstep(3.7,5.2,abs(st.y-line-1.)));
 }
 return c;
}
float3 car(Plate base,float2 p,float3 c,float t){
 float cx=1071.+465.*t;
 if(abs(p.x-cx)>170.||p.y<498.||p.y>640.)return c;
 float y=p.y-rail(p.x);
 float a=atan((road(cx+64.)-road(cx-64.))/128.)-.010;
 float2 delta=p-float2(cx,road(cx)+21.);
 float2 axis=float2(cos(a),sin(a));
 float2 st=float2(dot(axis,delta),dot(float2(-axis.y,axis.x),delta))+float2(1071.,589.3);
 // Contact shadow on the exposed lip, with longer penumbra towards the east.
 c*=1.-.215*fall(y-20.7,2.)*fall(p.x-cx-23.,106.);
 if(st.x<957.||st.x>1190.||st.y<516.||y>24.)return c;
 float3 ref=tex(base,st);
 float3 rgb=paint(base,float2(st.x,min(st.y,588.65+.008*(st.x-1071.))));
 float shine=smoothstep(.71,.92,min(rgb.r,rgb.g))*(1.-smoothstep(997.,1014.,st.x));
 rgb=mix(rgb,float3(.898,.746,.46),.47*shine);
 float m=smoothstep(.035,.124,length(ref-float3(.555,.631,.663)));
 float left=967.-.121*(st.y-566.);
 float right=1163.+.345*(st.y-569.);
 float body=smoothstep(left-1.4,left+1.3,st.x)*(1.-smoothstep(right-1.,right+1.,st.x));
 m=mix(m,body,smoothstep(564.,567.,st.y));
 // Keep glass tint, allow warm sky bounce to migrate across the passenger window.
 float glass=smoothstep(.015,.16,ref.b-ref.r)*smoothstep(1002.,1010.,st.x)*(1.-smoothstep(1093.,1102.,st.x))*smoothstep(534.,541.,st.y)*(1.-smoothstep(553.,559.,st.y));
 rgb+=glass*float3(.115,.099,.065)*fall(st.x-1104.+116.*t,13.);
 rgb+=float3(.20,.134,.06)*fall(st.y-531.5,2.2)*fall(st.x-1078.+58.*t,12.);
 float2 hub=st.x<1065.?float2(1005.,591.):float2(1137.,590.);
 float2 wheel=st-hub;
 float rad=length(wheel);
 if(rad<16.){
   float alpha=atan2(wheel.y,wheel.x)-465.*t/16.;
   float spoke=pow(.5+.5*cos(6.*alpha),3.);
   float rim=(.14+.19*spoke+.092*fall(rad-8.6,1.2)+.21*fall(rad,2.1))*(1.-smoothstep(7.,10.,rad));
   float3 tire=float3(.054,.092,.124)+float3(.78,.89,.97)*rim;
   rgb=mix(rgb,tire,1.-smoothstep(11.,16.,rad));
 }
 // The lower rail is behind the vehicle. The top bar and its posts are foreground.
 float post=(1.-smoothstep(.12,.48,c.g))*(1.-smoothstep(.13,.51,c.r));
 if(y>9.0){
   float sample=clean(base,float2(p.x,rail(p.x)+9.)).g;
   post=mix(post,1.-smoothstep(.10,.55,sample),smoothstep(9.,12.,y));
 }
 float mask=max((1.-smoothstep(3.1,5.8,y))*smoothstep(-1.6,.9,y),post*smoothstep(-2.,.5,y));
 float lip=smoothstep(19.65,22.0,y);
 return mix(c,rgb,m*(1.-max(mask,lip)));
}
float3 shot(Plate base,float2 uv,float t){
 float2 p=uv*float2(1440.,810.)+float2(279.+133.8*t,128.+8.2*t);
 // Camera tracking from a parallel road. The distant ridges move more slowly.
 float2 distant=p-float2(80.*t,0.);
 distant.y=min(distant.y,rail(distant.x)-5.5);
 float3 c=clean(base,p);
 float sky=1.-smoothstep(rail(p.x)-5.,rail(p.x)-2.,p.y);
 if(sky>0.) c=mix(c,clean(base,distant),sky);
 return car(base,p,c,t);
}
kernel void expose(Plate base [[texture(0)]],device uchar4 *out [[buffer(0)]],constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 if(id.x>=v.w||id.y>=v.h)return;
 float2 uv=(float2(id)+.5)/float2(v.w,v.h);
 float3 result=0.;
 int n=uv.y>.41&&uv.y<.655&&uv.x>.38&&uv.x<.91?13:5;
 for(int j=0;j<n;j++){
   float time=(float(v.f)+((j+.5)/float(n)-.5)*.285)/21.;
   float3 rgb=shot(base,uv,time);
   result+=rgb*rgb;
 }
 result=sqrt(result/float(n));
 out[id.y*v.w+id.x]=uchar4(uchar3(clamp(result*255.+.5,0.,255.)),255);
}
