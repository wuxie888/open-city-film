// Snow on the wall. The echo carries to a flock beyond the battlements.
if(a==43){
 float z=.804+.12*s;
 float2 q=(p-float2(352.,192.))*z+float2(327.+41.*s,225.-18.*s);
 float edge=222.+.000509*sq(q.x-346.);
 float3 wall=tex(src,q);
 float2 bg=(q-float2(350.,175.))*.95+float2(352.-17.*s,183.);
 float3 sky=tex(src,bg);
 float patch=ramp(1.21,.71,length((bg-float2(578.,141.))/float2(89.,41.)));
 // Replace the defocused birds in the plate with the same flight, in motion.
 float3 airColor=mix(tex(src,float2(bg.x,96.)),tex(src,float2(bg.x,185.)),ramp(95.,182.,bg.y));
 sky=mix(sky,airColor,patch);
 for(int j=0;j<5;j++){
  float i=float(j);
  float2 b=float2(445.+144.*t+31.*cos(i*4.87)+i*22.,91.+i*14.+19.*sin(i*2.1+t*1.9));
  float2 d=(bg-b)/(.52+.056*i);
  if(abs(d.x)<15.&&abs(d.y)<15.){
   float m=smallbird(d,29.*t+i*1.91,.28*sin(i+t*7.),1.75);
   sky*=1.-.33*m;
  }
 }
 c=mix(sky,wall,ramp(edge-29.,edge-4.,q.y));
 float wave=bell((q.x-507.+175.*s)/100.)*bell((q.y-edge-14.)/39.);
 c=glint(c,.43*wave*ramp(.48,.89,c.r),float3(1.,.71,.38));
 c*=1.-.039*bell((q.y-edge-50.)/55.)*(1.-s);
}
if(a==77){
 float2 q=(p-float2(352.,181.))*(.905-.105*s)+float2(345.+8.*s,167.-9.*s);
 float lip=150.+.001003*sq(q.x-350.);
 float3 tile=tex(src,q);
 float2 background=q+float2(-6.*s,2.*s);
 float mask=ramp(.06,.29,tile.b)*ramp(116.,143.,q.y);
 c=mix(tex(src,background),tile,max(mask,ramp(lip-36.,lip-11.,q.y)));
 float drift=air(float2(q.x*.014-3.56*t,q.y*.048+2.46*t));
 float haze=bell((q.y-lip+5.+17.*s)/20.)*ramp(.28,.72,drift)*ramp(.03,.22,t)*ramp(.86,.43,t);
 c=glint(c,.51*haze,float3(1.,.955,.909));
 float sun=bell((q.x-523.+73.*s)/52.)*ramp(.38,.88,tile.r)*ramp(lip+14.,lip+55.,q.y);
 c=glint(c,.63*sun,float3(1.,.67,.25));
}
if(a==99){
 float z=.883-.182*s;
 float2 q=(p-float2(352.,175.))*z+float2(344.+24.*s,156.+13.*s);
 float radius=377.;
 float2 h=q-float2(347.,513.);
 float cap=ramp(radius-1.,radius-18.,length(h));
 float depth=sqrt(max(.0,sq(radius)-dot(h,h)));
 float phi=-.217+.412*s;
 float2 samplePt=float2(347.+h.x*cos(phi)+depth*sin(phi),q.y);
 float3 door=tex(src,q);
 float3 bronze=tex(src,samplePt);
 float2 r=samplePt;
 float shell=bell((q.y-214.)/55.)*bell((q.x-356.)/173.)*cap;
 for(int i=0;i<6;i++){
   float n=float(i);
   float2 b=float2(99.+n*27.+t*339.,226.+12.*sin(n*2.19)-14.*s+9.*cos(n*1.65+t*4.));
   float2 d=(r-b)/(.62+.083*n);
   if(abs(d.x)<12.&&abs(d.y)<14.){
    float m=smallbird(d,29.*t+2.59*n,-.17+.24*sin(t*6.+n),.61);
    bronze*=1.-m*.59*shell;
   }
 }
 c=mix(door,bronze,cap);
 float burst=bell((f-23.)/2.35);
 float2 hot=float2(558.-120.*s,279.-36.*s);
 float3 amber=float3(1.,.74,.38);
 c=glint(c,cap*burst*(1.03*lens(q,hot,float2(52.,44.))+.27*lens(q,hot,float2(147.,2.2))),amber);
 c*=.958+.046*burst;
}
// A quick strike rings the nickel dome, a moving lane follows it in reflection.
if(a==187){
 float chime=sin(f*2.56)*exp(-.28*f);
 float2 q=rot((p-float2(352.,141.))*(.796+.084*s),.033*sin(t*4.06-.3))+float2(339.+18.*s,128.+1.8*sin(15.*t));
 float crest=157.+arc(q.x-349.,461.);
 float2 center=float2(348.,616.);
 float2 h=q-center;
 float depth=sqrt(max(.0,459.*459.-dot(h,h)));
 float3 still=tex(src,q);
 float3 dome=tex(src,float2(348.+h.x*cos(.32*s-.159)+depth*sin(.32*s-.159),q.y+chime));
 float m=ramp(crest+6.,crest+24.,q.y);
 float rim=ramp(crest-9.,crest-2.,q.y);
 c=mix(still,dome,m);
 float3 sun=float3(1.,.829,.513);
 float strike=bell((q.x-375.+115.*s)/34.)*ramp(.16,.58,c.r);
 c=glint(c,(.22+.46*exp(-.17*f))*strike*rim,sun);
}
