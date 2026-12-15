#include <metal_stdlib>
using namespace metal;
struct Frame {int w,h,f,k,seed;};
constexpr sampler tex(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
float sq(float x){return x*x;}
float rand2(float2 p){float3 v=fract(p.xyx*float3(.1031,.1030,.0973));v+=dot(v,v.yzx+33.33);return fract((v.x+v.y)*v.z);}
float noise(float2 p){float2 a=floor(p),b=fract(p);b=b*b*(3.-2.*b);return mix(mix(rand2(a),rand2(a+float2(1,0)),b.x),mix(rand2(a+float2(0,1)),rand2(a+1),b.x),b.y);}
float3 square(float3 x){return x*x;}
float ease(float t,float t0,float l){return smoothstep(t0,t0+l,t);}
float falloff(float x){return exp(-x*x);}
constant float floorY=858.;
constant float horizon=810.;
constant float focal=1750.;
constant float height=2.8;
constant float farZ=height*focal/(floorY-horizon);
// x and y are in pixels of the undistorted original. Follow the actual
// bays and eave lines of the timber facade to time the three circuits.
float ignition(float2 uv,float frame){
 float x=uv.x,y=uv.y;
 float lintel=x<1030.?778.+(1030.-x)*.135:778.+(x-1030.)*.184;
 if(x>1260.)lintel=752.+abs(x-1460.)*.232;
 if(x<405.)lintel=878.+(405.-x)*.185;
 float upper=1.-smoothstep(lintel-8.,lintel+9.,y);
 float r=noise((uv-float2(0.,lintel))/float2(51.,39.));
 float window=r*1.79;
 float c0=smoothstep(648.,726.,x)*(1.-smoothstep(1168.,1218.,x));
 float jamb=528.-118.*smoothstep(1003.,1026.,y);
 float c1=smoothstep(jamb-28.,jamb+28.,x)*(1.-smoothstep(1242.,1292.,x));
 float c2=smoothstep(331.,354.,x)*(1.-smoothstep(1542.,1574.,x));
 float c3=smoothstep(130.,165.,x)*(1.-smoothstep(1694.,1726.,x));
 float core=mix(c1,c0,upper);
 float near=mix(c3,c2,upper);
 float start=-2.56+abs(x-938.)*.0085-.013*clamp(789.-y,-240.,200.)+window*.84;
 float middle=9.32+(.007*abs(x-950.)-1.94)+window-.96*upper;
 float edge=16.72+(abs(x-950.)-723.)*.007+window+.35*upper;
 return mix(mix(ease(frame,edge,3.28),ease(frame,middle,3.43),near),ease(frame,start,4.04),core);
}
kernel void bank(texture2d<float,access::sample> base [[texture(0)]],texture2d<float,access::write> front [[texture(1)]],constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float2 p=(float2(id)+.5)*.5-float2(64.,64.);
 float x=p.x,y=p.y;
 float dy=y-507.;
 float2 src=float2(x+64.,514.+dy*1.665+.87*max(0.,-dy-75.));
 float3 c=base.sample(tex,src/float2(2048,1152)).rgb;
 float3 result=c;
 if(y<665.){
   float3 sky=mix(float3(.018,.043,.097),float3(.056,.13,.257),smoothstep(-80.,721.,y));
   sky+=float3(.004,.01,.014)*(noise(p/float2(258.,102.))-.5);
   result=mix(sky,c,smoothstep(321.,539.,y));
 }
 if(y>392.){
   float on=ignition(src,float(v.f));
   float warm=smoothstep(-.098,.178,c.r-c.b*.85);
   float3 night=float3(.026,.044,.083)+float3(.136,.13,.111)*c;
   float boost=on+.023*sin(on*3.14159);
   result=mix(result,mix(night,c,boost),warm);
 }
 float3 radiance=square(result)*mix(float3(1.),float3(.84,.787,.755),smoothstep(.1,.56,result.r));
 // Highlight headroom keeps the reflected eaves incandescent.
 radiance*=1.+smoothstep(.63,1.,result.r)*(.162+.42*sq(result.g));
 if(y>813.){
   float dy=858.-y;
   float deck=16.+floor(noise(float2(x*.00235,19.))*3.)*1.25;
   float rail=dy-deck;
   float g=rand2(floor(p*float2(.7,1.)));
   float f=fract((x+3.)/26.);
   float post=abs(f-.5)*26.;
   float shadow=1.-smoothstep(-.28,.28,rail);
   shadow=max(shadow,(1.-smoothstep(.63,1.18,post))*step(rail,12.));
   shadow=max(shadow,(1.-smoothstep(.33,.89,min(abs(rail-5.),abs(rail-11.))))*step(rail,12.));
   float3 material=float3(.0011,.0012,.00154)*(.28+g*.59);
   material+=float3(.019,.006,.001)*(.62+g*.32)*falloff((rail+.45)/.89);
   material+=float3(.007,.0019,.00034)*g*(post<3.5?1.:.23);
   radiance=mix(radiance,material,shadow);
   float u=(x+3.-13.)/104.;float index=round(u);
   float light=(u-index)*104.;
   float power=.65+.65*rand2(float2(index,28.));
   if((rail<17.&&abs(light)<1.35)||(rail>11.5&&rail<17.86&&abs(light)<3.4))radiance=material;
   float drop=sq(light*.52)+sq((rail-14.)*.72);
   radiance+=float3(1.,.46,.136)*power*(5.6*exp(-drop)+.11*exp(-drop*.058));
   if(dy<-1.)radiance=float3(.00035,.00043,.00065);
 }
 front.write(float4(radiance,1),id);
}
// Directional gravity spectrum in river coordinates. Each frequency has
// its own phase velocity and slope. Short waves fade below pixel scale.
float2 gradient(float2 q,float time,float footprint){
 float2 deriv=0.;
 float k=1.52,amp=.0174;
 float2 point=q-float2(.52,.06)*time;
 for(int i=0;i<24;i++){
   float a=.73*sin(float(i)*7.46)+.42*cos(float(i)*3.39)+.064;
   float2 d=float2(sin(a),cos(a));
   float phase=dot(d,point)*k+sqrt(9.81*k)*time*(i%5==2?-1.:1.)+39.6*i;
   float scale=amp*rsqrt(1.+sq(footprint*k*1.27));
   deriv+=d*scale*(cos(phase)+.177*cos(2.*phase+1.28));
   amp*=.923;k*=1.168;
 }
 return deriv;
}
// A single oblique packet passes the camera, outside the vessel's track.
float2 wake(float2 q,float t){
 float2 dir=normalize(float2(-.426,1.));
 float z=dot(q,dir)-14.76-3.44*(t-2.88)+.012*sq(q.x-4.);
 float env=falloff(z/(z>0.?1.18:2.91)) * smoothstep(2.13,2.79,t);
 float choppiness=.51+.79*noise(q*float2(.52,.25)+.53*t);
 float2 micro=float2(noise(q*float2(3.,6.)-1.4*t)-.5,noise(q*float2(6.,4.)+1.7*t)-.5);
 z+=.17*micro.x+.11*sin(q.x*2.2-.7*t);
 float packet=cos(2.51*z-.11*z*z+.69*t)-.34*cos(z*4.84+1.74*t);
 return env*(dir*(.114*choppiness*packet)+.068*micro);
}
float3 river(texture2d<float,access::sample> front,float2 p,float t){
 float2 ray=(p-float2(960.,horizon))/focal;
 float depth=height/max(ray.y,.00003);
 float2 q=float2(ray.x,1.)*depth;
 float footprint=depth*depth/(height*focal);
 float2 slope=gradient(q,t,footprint)+wake(q,t);
 float3 n=normalize(float3(-slope.x,1.,-slope.y));
 float3 incoming=float3(ray.x,-ray.y,1.);
 float3 refl=reflect(incoming,n);
 float path=(farZ-depth)/refl.z;
 float2 hit=float2(960.,horizon)+float2(q.x+path*refl.x,height-path*refl.y)*(focal/farZ);
 float bias=2.24+min(1.2,.6*footprint);
 float3 light=front.sample(tex,(hit+64.)/float2(2048.,1024.),level(bias)).rgb;
 float cosi=clamp(-dot(n,normalize(incoming)),.0,1.);
 float fresnel=.021+.979*pow(1.-cosi,5.);
 float3 col=float3(.00058,.0011,.00243)*(1.-cosi)*(.84+.7*noise(q*.91+t*.41));
 float visible=smoothstep(-.01,.038,cosi);
 return col+light*(.708*fresnel*visible)*float3(1.,.918,.86);
}
kernel void expose(texture2d<float,access::sample> front [[texture(1)]], device uchar4 *out [[buffer(0)]],constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float scale=1920./float(v.w);
 float2 uv=(float2(id)+.5)*scale;
 float t=float(v.f)/25.,rt=t/4.68;
 float2 center=float2(960.,540.);
 float2 p=(uv-center)*(1.0-.009*rt)+center+float2(-19.+37.*rt+1.3*sin(3.14*rt),.93*sin(1.96*t)+.29*cos(4.14*t)-1.7*rt);
 float3 color=0.;
 if(p.y<floorY-1.){
   color=front.sample(tex,(p+64.)/float2(2048.,1024.),level(log2(scale)+.89)).rgb;
 }else{
   const int count=20;
   for(int j=0;j<count;j++){
      float2 off=float2(fract(.5+.618034*j)-.5,(float(j)+.5)/float(count)-.5);
      float2 loc=p+off*scale;
      float3 a=river(front,loc,t+.018*(fract(j*.414)-.5));
      color+=a/float(count);
   }
 }
 float vig=dot((uv-center)/1050.,(uv-center)/1050.);
 color*=1.085-.132*vig;
 float3 c=sqrt(color);
 c=min(c,.773+.227*(1.-exp(-max(float3(0.),c-.773)/.227)));
 c+=.009*(rand2(float2(id)+float(v.f)*.37)-.5);
 out[id.y*v.w+id.x]=uchar4(uchar3(clamp(c*255.+.5,0.,255.)),255);
}
