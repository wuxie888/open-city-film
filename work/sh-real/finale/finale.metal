#include <metal_stdlib>
using namespace metal;
constexpr sampler lens(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
struct Frame {int w,h,f,k,seed;};
constant float2 size=float2(1672.,941.);
constant float edge=729.0;
float sq(float x){return x*x;}
float gauss(float x){return exp(-x*x);}
float rnd(float2 p){
 float3 v=fract(p.xyx*float3(.1031,.1030,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float window(float x,float a,float b,float blur){
 return smoothstep(a-blur,a+blur,x)*(1.-smoothstep(b-blur,b+blur,x));
}
float red(float2 d,float width){return exp(-dot(d,d)/sq(width));}
float luma(float3 c){return dot(c,float3(.26,.65,.09));}

// Towers are registered against native source pixels. All cues are in 25 fps local time.
// A bank of warm lamps has a small initial overshoot and a finite rise time.
float circuit(float f,float delay){
 float x=f-delay;
 return smoothstep(-.9,1.3,x)*(1.+.16*gauss((x-1.25)/2.56));
}
float districts(float2 p,float f){
 float x=p.x,y=p.y;
 float bank=smoothstep(676.,705.,y);
 float axial=abs(x-360.45);
 float shaft=(1.-smoothstep(20.,24.,axial))*(1.-smoothstep(682.,694.,y));
 float sphere=1.-smoothstep(.95,1.08,sq(axial/42.)+sq((y-571.)/35.));
 float leg=window(y,595.,685.,4.)*(1.-smoothstep(6.2,10.,abs(axial-18.-.462*(y-593.))));
 float tv=max(max(shaft,leg),sphere);
 if(y<359.)tv=window(x,309.,411.,6.);
 float west=window(x,32.,462.,10.);
 float middle=window(x,472.,997.,9.);
 float east=window(x,1099.,1459.,5.);
 float group=rnd(floor(p/float2(13.,9.)));
 float delay=group*1.42-.65;
 float timing=24.+delay+1.22*abs(x-1164.)/1164.;
 timing=mix(timing,8.+delay+.0051*abs(x-361.),west);
 timing=mix(timing,16.+delay+.0029*abs(x-869.),middle);
 timing=mix(timing,24.+delay+((y-480.)*.0042),east);
 // The riverside line runs out from the Pearl, while the highest crown
 // answers the second chord. The district below it holds until the tutti.
 timing=mix(timing,8.+.013*abs(x-363.)+delay*.44,bank);
 timing=mix(timing,16.+delay,window(x,1363.,1437.,3.)*(1.-smoothstep(238.,272.,y)));
 timing=mix(timing,-3.,tv);
 float lit=circuit(f,timing);
 float live=rnd(floor((p+float2(149.,89.))/float2(6.,4.)));
 float standBy=.253*step(.91,live);
 return mix(standBy,1.,lit);
}
float3 beacon(float2 p,float2 pos,float f,float offset){
 float u=fract((f+offset)/41.)*41.;
 float fuel=gauss((u-4.)/2.45)+.76*gauss((u-12.)/2.11);
 float2 d=p-pos;
 return float3(1.,.064,.008)*fuel*(2.2*red(d,1.05)+.33*red(d,3.1)+.044*red(d,8.4));
}

kernel void city(texture2d<float,access::sample> base [[texture(0)]],
 texture2d<float,access::write> front [[texture(1)]],
 constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float2 uv=(float2(id)+.5)/float2(1920.,1080.);
 float2 p=uv*size;
 float3 c=base.sample(lens,uv).rgb;
 float f=float(v.f),x=p.x,y=p.y;
 float3 power=c*c;
 // Keep the sky and deep blue glass. Warm halation, white lamps and cold
 // architectural strips are independently controllable over this base.
 float brightness=max(c.r,max(c.g-.04,c.b-.39));
 float atmosphere=smoothstep(.15,.242,c.b-c.g)*(1.-smoothstep(.27,.51,c.r))*smoothstep(.26,.45,c.b);
 float lit=1.-atmosphere;
 float on=districts(p,f);
 float y0=luma(c);
 float3 cold=.022+float3(.105,.145,.222)*pow(y0,.53)+.12*c;
 float3 lamp=power*(1.+.475*smoothstep(.66,.98,brightness));
 float3 radiance=mix(power,mix(cold*cold,lamp,on),lit);
 float pearl=window(x,315.,406.,6.)*(1.-smoothstep(659.,688.,y));
 float orb=gauss((y-298.)/39.)+gauss((y-571.)/38.);
 float glint=gauss((y-591.+f*17.)/37.);
 float redLed=pearl*smoothstep(.02,.25,c.r-c.g);
 radiance*=1.+redLed*(.3*orb+.72*glint+.12*gauss((f-24.)/3.7));
 // Low frequency scintillation is restricted to small points of light.
 float phase=rnd(floor(p/float2(4.,3.)))*6.283185;
 radiance*=1.+lit*.035*sin(phase+f*.235);
 radiance+=beacon(p,float2(360.3,27.7),f,4.);
 radiance+=beacon(p,float2(1395.,117.),f,18.);
 radiance+=beacon(p,float2(1296.,232.),f,27.);
 radiance+=beacon(p,float2(1019.,448.),f,11.);
 front.write(float4(radiance,1.),id);
}

// The eye looks down across the river. Evaluate a directional gravity-wave
// spectrum in metres on its surface. Short ripples fade at a distance.
float2 slopes(float2 q,float t,float footprint){
 float2 u=q-float2(.49,.12)*t;
 float2 s=0.;
 float k=.574,amp=.01235;
 for(int j=0;j<24;j++){
   float a=1.31*sin(float(j)*1.426+1.82)+.199*cos(float(j)*2.71);
   float2 d=float2(sin(a),cos(a));
   float phase=k*dot(d,u)+sqrt(9.81*k)*t*(j%5==0?-1.:1.)+28.32*j;
   float rolloff=rsqrt(1.+sq(footprint*k*.55));
   s+=d*amp*rolloff*(cos(phase)+.16*cos(2.*phase+.47));
   k*=1.158;amp*=.990;
 }
 return s;
}
float3 water(texture2d<float,access::sample> front,float2 p,float t,float f){
 const float focal=1445.,eye=8.1,horizon=704.,farZ=eye*focal/(edge-horizon);
 float2 ray=(p-float2(size.x*.5,horizon))/focal;
 float depth=eye/ray.y;
 float2 surface=depth*float2(ray.x,1.);
 float footprint=depth*depth/(focal*eye);
 float2 s=slopes(surface,t,footprint);
 float3 n=normalize(float3(-s.x,1.,-s.y));
 float3 incoming=float3(ray.x,-ray.y,1.);
 float3 reflected=reflect(incoming,n);
 float dist=(farZ-depth)/reflected.z;
 float2 hit=float2(size.x*.5,horizon)+float2(surface.x+dist*reflected.x,eye-dist*reflected.y)*(focal/farZ);
 float cosi=clamp(-dot(n,normalize(incoming)),.0,1.);
 float fresnel=.021+.979*pow(1.-cosi,5.);
 float roughness=1.11+.48*smoothstep(.3,3.,footprint);
 float3 light=front.sample(lens,hit/size,level(roughness)).rgb;
 float visible=smoothstep(-.016,.042,cosi)*(1.-smoothstep(727.,731.,hit.y));
 float3 base=float3(.002,.0051,.014);
 float flare=gauss((f-33.-.021*(p.y-807.))/3.55);
 return base+(light*visible*fresnel)*float3(.91,.81,.78)*(1.+.51*flare);
}
kernel void expose(texture2d<float,access::sample> front [[texture(1)]],
 device uchar4 *out [[buffer(0)]],constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float2 uv=(float2(id)+.5)/float2(v.w,v.h);
 float2 p=uv*size;
 float scale=1920./v.w;
 float f=float(v.f),t=f/25.;
 float3 radiance=front.sample(lens,uv,level(log2(scale))).rgb;
 if(p.y>edge-1.){
   float3 integral=0.;
   constexpr int samples=12;
   for(int j=0;j<samples;j++){
     float2 dp=float2(fract(.5+.618034*j)-.5,(j+.5)/float(samples)-.5);
     integral+=water(front,p+dp*(scale*.87),t+.018*(fract(j*.414)-.5),f)/float(samples);
   }
   // A broad, soft colour envelope retains the reflection of shore lighting
   // hidden from this viewpoint by trees or neighbouring buildings.
   float3 spill=front.sample(lens,float2(uv.x,clamp(uv.y,.80,.98)),level(4.2)).rgb;
   float3 river=integral+.19*spill;
   radiance=mix(radiance,river,smoothstep(edge-1.,edge+8.,p.y));
 }else{
   float3 small=front.sample(lens,uv,level(2.)).rgb;
   float3 large=front.sample(lens,uv,level(4.6)).rgb;
   float3 halo=.055*max(float3(0.),small-.092)+.039*max(float3(0.),large-.08);
   radiance+=halo;
 }
 float3 c=sqrt(max(radiance,float3(0.)));
 c=min(c,.765+.235*(1.-exp(-max(float3(0.),c-.765)/.235)));
 c+=.006*(rnd(float2(id)+f*.47)-.5);
 out[id.y*v.w+id.x]=uchar4(uchar3(clamp(c*255.+.5,0.,255.)),255);
}
