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
kernel void expose(Plate src [[texture(0)]],Plate aux [[texture(1)]],device uchar4 *dst [[buffer(0)]],constant Frame& v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float2 uv=(float2(id)+.5)/float2(v.w,v.h),p=uv*D;
 float f=v.f,s=f/max(1.,float(v.L-1)),t=f/25.;
 int a=v.A; float3 c=tex(src,p);
// One bridge. The river moves behind the pinned steelwork and independently lit flock.
if(a==0){
 float2 q=(p-float2(352,188))*(.977-.065*s)+float2(353.-7.*s,179.-5.3*s);
 c=tex(src,q);
 float z=ramp(218.,388.,q.y);
 if(q.y>211.){
  float2 w=float2((q.x-340.)/(18.+18.*z),-392./(q.y-95.)*27.);
  float h=swell(w,t),h2=swell(w*1.88+3.,t*.84);
  float3 aqua=tex(src,q+z*float2(1.5*h,2.9*h+1.42*h2));
  float3 l=tex(src,q+float2(-1.7,0)),r=tex(src,q+float2(1.7,0));
  float open=ramp(.38,.59,min(min(l.g,r.g),min(aqua.g,c.g)))*ramp(82.,119.,q.x)*ramp(620.,581.,q.x);
  float shine=bell((q.x-351.)/(39.+74.*z))*(h+.46*h2);
  aqua+=float3(.19,.174,.117)*shine*z+float3(.086,.079,.06)*h*z;
  aqua=glint(aqua,1.9*ramp(.43,.85,shine)*z,float3(1,.73,.25));
  c=mix(c,aqua,open);
 }
 // Five separate flight cycles taken from the existing 3D bridge render.

 float2 motion=float2((uv.x+.044)/1.06,(uv.y-.072)*1.17+.072+(.293+.074*s));
 float4 flock=aux.sample(lin,motion);
 float aBird=flock.a;
 c=c*(1.-.85*aBird)+float3(.082,.059,.074)*.85*aBird;
 float beam=bell((q.x-351.)/70.)*bell((q.y-185.)/26.);
 c=glint(c,(.075+.084*ramp(.1,.7,s))*beam,float3(1,.58,.18));
}
if(a==42){
 // Capstan cam. The rope winds round the bollard, loads up and snaps tight on frame ten.
 float2 hub=float2(352.,801.);
 float advance=.106*ramp(-9.,10.6,f)+.012*s-.010*exp(-max(0.,f-10.)*.27)*sin(max(0.,f-10.)*1.22);
 float snap=ramp(1.,10.,f);float load=23.*(1.-snap)-5.1*exp(-max(0.,f-10.)*.30)*sin(max(0.,f-10.)*1.26);
 float2 q=(p-float2(352.,190.))*(.814-.037*s)+float2(359.-20.*s,181.);
 float2 h=q-hub;
 float2 arcUV=hub+rot(h,.083-advance);
 float bottom=287.+arc(q.x-359.,612.);
 float top=181.+arc(q.x-352.,678.);
 float split=ramp(bottom-8.,bottom+15.,q.y);
 float2 sheave=arcUV+float2(0.,load);
 float2 fg=sheave;
 float3 cable=mix(tex(src,fg),tex(src,q),ramp(bottom-15.,bottom+5.,q.y));
 float2 bgUV=float2(q.x+10.*s, q.y-44.+8.*s);
 bgUV.y+=5.2*sin(.133*q.y+1.87*t)+4.1*noise(q*.094+t);
 float3 bg=tex(src,bgUV);
 float outside=ramp(top+18.-load,top-16.-load,q.y);
 c=mix(cable,bg,outside);
 float light=.11*sin(q.x*.072+q.y*.15+5.9*t)+.085*sin(q.y*.081+4.1*t);
 c+=outside*light*ramp(.62,.93,c.r)*float3(1,.83,.54);
 c*=1.-.12*bell((q.y-bottom-7.)/16.)*snap;
 float beam=bell((q.x-201.-t*210.)/42.);
 c=glint(c,beam*.29*ramp(.34,.85,c.r)*ramp(137.,220.,q.y),float3(1,.78,.56));
 // Beads of river water carried off at contact: ballistic arcs and shutter streaks.
 if(f>9.&&p.y>64.){
   for(int j=0;j<51;j++){
    float k=float(j),u=dice(float2(k,31)),v1=dice(float2(k,5)),r=dice(float2(k,111));
    float dt=(f-9.65-2.2*u)/25.;
    float2 vel=float2((u-.33)*261.,-125.-v1*330.);
    float2 start=float2(95.+433.*r,182.+arc(95.+433.*r-352.,626.));
    float2 d=p-start-vel*dt-float2(0,728.*dt*dt);
    if(dt<0.||abs(d.x)>6.||abs(d.y)>9.)continue;
    vel.y+=1456.*dt;
    float2 axis=normalize(vel);
    float2 z=float2(dot(d,axis),dot(d,axis.yx*float2(-1,1)));
    float rho=.29+1.28*powr(r,4.);
    float a1=lens(z,float2(0.),float2(rho+length(vel)*.0052,rho));
    c=mix(c,float3(.96,.88,.73),a1*.85*ramp(.43,.18,dt)*ramp(0.,.05,dt));
   }
 }
}
if(a==67){
 // Two co-rotating cylinders. Project the strands on the outer race and the rusty hub below.
 float k=.28*s+.72*s*s;
 float2 ctr=float2(351.,1004.);
 float2 q=(p-float2(352.,190.))*.708+float2(390.-22.*s,180.);
 float theta=.069-.110*k;
 float2 z=rot(q-ctr,theta)+ctr;
 float rim=179.7+arc(q.x-351.,816.);
 float2 bg=float2(p.x*.72+38.+9.*s, p.y*.68+34.);
 float3 far=tex(src,bg);
 float3 close=tex(src,z);
 if(q.y<rim+13.){
    float3 bt=tex(src,float2(z.x,min(z.y,179.+arc(z.x-350.,828.)-3.)));
    float alpha=ramp(rim-3.3,rim+2.8,q.y);
    alpha=mix(alpha,ramp(.76,.34,close.g),.50*bell((q.y-rim+1.)/3.));
    close=mix(far,close,alpha);
 }
 c=close;
 c=glint(c,.36*bell((p.x+110.-908.*s)/108.)*bell((q.y-rim-19.)/22.)*ramp(.25,.7,c.r),float3(.85,.95,1.));
}
// A long-lens view over the river. Keep the skyline low and the cabin identifiable against sky.
if(a==158){
 float progress=.785-.651*s+.025*sin(s*3.14159);
 float levee=397.;
 float lensScale=.931-.049*s;
 float2 st=(p-float2(352.,levee))*lensScale+float2(340.+41.*s,378.);
 float2 wq=p;
 float sky=ramp(200.,136.,p.y);
 if(p.y<levee){
   st.y-=6.*sky;
   st.x+=3.8*s*sky;
   c=bokeh(src,st,3.15+.59*cos(3.14*s));
   c+=float3(.135,.09,.056)*ramp(174.,36.,p.y);
   c=mix(c,float3(.98,.57,.32),.074*bell((p.x-202.)/252.));
 }
 // Sag, counterweight side, steel suspension cables
 float d=(uv.x-.52);
 float y=180.6-36.*d*d-4.*d;
 float yy=180.6-36.*sq(progress-.52)-4.*(progress-.52);
 float slope=-(72.*(progress-.52)+4.)/704.;
 float cable=1.-ramp(.61,1.01,abs(p.y-y));
 float small=1.-ramp(.21,.73,abs(p.y-y+3.85));
 c=mix(c,mix(float3(.084,.071,.071),float3(.48,.30,.19),.33+.19*sin(p.x*2.1+t*26.)+.16*(p.y-y)),cable);
 c=mix(c,float3(.16,.134,.14),small*.89);
 // The suspended car is the animated Cycles layer from the shot series, counter-travel across the cut.
 float2 dp=p-float2(progress*704.,yy);
 float fac=.335+.023*sin(3.14159*s);
 float2 hit=float2(219.,55.8)+dp/fac;
 if(abs(hit.x-219.)<205.&&hit.y>0.&&hit.y<309.){
   hit.y-=(slope*dp.x/fac)*ramp(120.,72.,hit.y);
   float4 car=0.;
   for(int j=-3;j<=3;j++){
    float2 loc=hit+float(j)*float2(.91,.91*slope);
    car+=aux.sample(lin,loc/float2(438.,312.))/7.;
   }
   float3 body=car.rgb*float3(.93,.99,1.09)+float3(.029,.022,.029)*car.a;
   float glow=bell((hit.x-432.+515.*s)/58.)*bell((hit.y-186.)/31.);
   body+=float3(.24,.115,.036)*glow*car.a;

   float glass=ramp(163.,169.,hit.y)*ramp(204.,197.,hit.y)*ramp(58.,64.,hit.x)*ramp(384.,376.,hit.x);
   float3 reflection=bokeh(src,float2(70.+398.*s+.44*hit.x,212.+(hit.y-168.)*.65),1.3);
   float pillar=ramp(.35,.073,body.r-body.g);
   body=mix(body,mix(c,reflection,.81)*.84+float3(.035,.042,.068),pillar*glass*.43*car.a);
   body+=float3(.22,.145,.061)*bell((hit.x-116.+.39*(hit.y-183.)+262.*(s-.39))/22.)*glass*car.a;
   body+=float3(.115,.037,.009)*car.a*ramp(.23,.55,body.r)*ramp(167.,243.,hit.y);
   c=c*(1.-car.a)+body;
 }
 float mist=lens(p,float2(109.,200.),float2(162.,51.));
 c=glint(c,mist*.123,float3(1.,.49,.30));
}
// Bamboo chair and palm-leaf fan: a moving foreground occluder attached to a pivot below the frame.
if(a==224){
 float2 seat=(p-float2(352,185))*(.96-.051*s)+float2(344.+17.*s,181.);
 float3 room=tex(aux,seat);
 float beam=bell((p.x-164.-72.*t)/116.)*.28;
 float phase=air(p*.012+float2(t*.17,t*.28));
 room=glint(room,beam*(.68+phase),float3(1,.63,.32));
 c=room;
 for(int j=0;j<34;j++){
  float k=float(j),u=dice(float2(k,5.8)),r=dice(float2(k,2.1));
  float2 center=float2(20.+r*640.+14.*sin(t+17*u),416.*u-t*(8.+17.*r));
  float dust=lens(p,center,float2(.47+2.3*sq(r)));
  c+=float3(.75,.53,.27)*dust*(beam+.04)*(.57+.43*cos(5.*t+u*6.));
 }
 float3 acc=0.;
 for(int j=-2;j<=2;j++){
  float fi=f+float(j)*.115;
  float enter=ramp(3.,10.,fi);
  float lower=ramp(10.,17.,fi);
  float up=ramp(16.,22.,fi);
  float curve=enter-.322*lower+.352*up-.051*ramp(23.,31.,fi);
  float wobble=.195*(1.-enter)-.046*enter+.157*lower-.118*up-.067*ramp(22.,36.,fi);
  float2 focus=float2(352.+20.*(1.-s),788.);
  float2 z=p-focus;
  float tilt=.87-.72*curve;
  z.y/=cos(tilt);
  z=rot(z,-wobble);
  float2 leaf=z*.768+float2(352.,637.-192.*(1.-curve));
  float rim=175.+arc(leaf.x-353.,565.);
  float alpha=ramp(rim-1.9,rim+1.4,leaf.y);
  float3 mat=tex(src,leaf);
  float cord=ramp(.052,.21,mat.r-mat.g)*ramp(.2,.05,mat.g);
  alpha=max(alpha,cord*bell((leaf.y-rim)/7.));
  float sheen=bell((leaf.x-152.-220.*s+201.*(1.-curve))/141.);
  mat*=.79+.14*curve+.113*sheen;
  mat=glint(mat,.154*sheen*curve,float3(.91,.49,.22));
  acc+=mix(c,mat,alpha)*.20;
 }
 c=acc;
}
// Short, accelerating changes of flavour keep the hot edge of the arc close to the same screen position.
if(a>=257&&a<=290){
 float h= a==257 ? 172. : a==268 ? 166. : a==277 ? 177. : a==284 ? 179. : 182.;
 float u=(float(a)+f-257.)/51.;
 float depth=a==257?.932:a==268?.884:a==277?.916:a==284?.912:.903;
 float2 q=(p-float2(352.,191.))*(depth-.050*s)+float2(352.+(s-.5)*27.,h-2.5*s);
 float2 far=q;
 float2 vq=q*float2(.012,.009)+float2(-.19*t,1.92*t);
 float mist=air(vq+float2(4.*air(vq),.87));
 float cook=ramp(180.,126.,q.y)*(a==290?1.:a==277?ramp(261.,376.,q.x):0.);
 far.x+=cook*(17.*(mist-.5)+4.*sin(q.y*.04-t*4.));
 far.y+=cook*(50.*t-4.);
 float3 bg=tex(src,far); if(a==284)bg*=1.-.38*ramp(218.,114.,q.y);
 c=bg;
 if(a>=277){
  float steam=air(vq*.53+float2(mist*1.9,1.02*t));
  float density=ramp(.48,.86,steam*.6+.4*mist);
  float plume=(.74+.3*cos(p.x*.039+3.*u+mist*4.))*lens(p,float2(371.,162.),float2(234.,133.));
  c=glint(c,.51*density*plume,float3(1.,.88,.69));
 }
 float band=bell((q.x-289.-371.*u)/130.);
 c=glint(c,.254*band*ramp(.42,.86,c.r)*ramp(125.,174.,p.y),float3(1,.74,.46));
 if(a==290){
   float impact=bell((f-.55)/1.5)+.88*bell((f-11.45)/1.4);
   // Convection fields behind the copper dividers.
   float2 q1=q*float2(.062,.111);
   float2 current=float2(swell(q1,t*2.),swell(q1.yx+7.,t*2.6));
   float mask=ramp(230.,268.,q.y)*ramp(.08,.44,abs(c.r-c.g));
   float3 boil=tex(src,q+current*float2(3.4,4.6));
   c=mix(c,boil,mask);
   c+=mask*(current.x*.15+impact*.126)*float3(1.,.50,.15);
   float shine=ramp(.9,.98,boil.r)*ramp(.48,.84,boil.g);
   c=glint(c,shine*mask*.9,float3(1,.88,.67));
   for(int j=0;j<43;j++){
    float k=float(j);
    float r0=dice(float2(k,3)),r1=dice(float2(k,9)),r2=dice(float2(k,11));
    float dt=(f-(j<22?0.:11.)-r0*1.8)/25.;
    if(dt<0.||dt>.385)continue;
    float2 vel=float2((r1-.5)*394.,-268.-488.*r2);
    float2 sp=float2((j<22?212.:494.)+145.*(r0-.5),277.+32.*r2);
    float2 delta=p-sp-dt*vel-float2(0,2090.*dt*dt);
    if(abs(delta.x)>12.||abs(delta.y)>12.)continue;
    vel.y+=4180.*dt;float2 n=normalize(vel);
    float2 o=float2(dot(n,delta),dot(n.yx*float2(-1,1),delta));
    float R=1.+3.6*sq(r0);
    float2 z=o/float2(R+length(vel)*.0035,R);
    float bead=ramp(1.13,.65,length(z));
    float gold=bell((z.x+.16)/.46)*bell((z.y+.39)/.29);
    c=mix(c,float3(.78,.19,.035)+gold*float3(.53,.8,.56),bead*ramp(.37,.205,dt));
   }
 }
}
if(a==309){
 float dt=max(f-3.,0.);
 float hit=sin(dt*2.82)*exp(-dt*.42);
 float2 q=(p-float2(352.,191.))*(.966-.017*s)+float2(356.-5.*s,179.+2.*hit);
 c=tex(src,q);
 float light=bell((f-3.26)/1.63);
 c=glint(c,.35*light*bell((p.x-510.)/154.)*ramp(128.,226.,p.y),float3(1,.61,.20));
 // The red felt beater with its own shutter exposure, extracted from the previous 3D performance.
 float d=abs(f-3.);
 float2 center=float2(536.+22.82*powr(d,1.72),329.+18.78*powr(d,1.72));

 float4 mallet=aux.sample(lin,uv);
 c*=1.-.46*lens(p,center+float2(-8.,12.),float2(66,53));
 c=c*(1.-mallet.a)+mallet.rgb;
}
// Lanterns are lit in three depth planes. Each pendulum rotates about its own tie.
if(a==318){
 float2 q=(p-float2(352.,185.))*(.936-.101*s)+float2(363.+1.6*s,182.);
 float2 pivots[5]={float2(102,223),float2(225,202),float2(364,181),float2(477,194),float2(601,220)};
 float on[5]={20.5,14.8,5.,17.9,23.3};
 float3 tint=float3(1.,.59,.215);
 float2 ray=q;
 float eman=0.,fire=0.,paper=0.;
 for(int j=0;j<5;j++){
    float2 point=pivots[j];
    float2 delta=q-point;
    if(abs(delta.x)>111.||delta.y< -60.||delta.y>146.)continue;
    float lift=ramp(-1.,9.,delta.y);
    float ph=2.8*t+j*.541;
    float2 local=rot(delta,.057*sin(ph-.64));
    float ignore=ramp(52.,42.,abs(local.x))*ramp(99.,70.,local.y);
    float pull=1.-ramp(90.,106.,local.y);
    float3 prev=tex(src,q);
    float fade=ramp(111.,81.,delta.y)*ramp(61.,43.,abs(delta.x))*lift;
    ray+=fade*(local-delta);
    float rate=ramp(-4.5,1.3,f-on[j]);
    rate=rate*1.11-.11*ramp(1.,6.,f-on[j]);
    float sphere=length((local-float2(0,35.))/float2(43.5,34.));
    float d=ramp(1.42,1.,sphere);
    paper+=d;
    fire+=d*rate;
    eman+=rate*exp(-.79*sq(sphere));
 }
 c=tex(src,ray);
 float scene=ramp(9.,24.,f);
 float lit=max(ramp(.055,.34,c.r-c.b),ramp(.44,.79,c.r));
 float close=saturate(paper);
 float cross=clamp(fire+(1.-close)*(.37+.63*scene),.0,1.2);
 c*=mix(float3(.79,.82,.91),float3(1),scene);
 c*=mix(float3(1.),mix(float3(.252,.15,.21),float3(.994,1,1),cross),lit);
 c=glint(c,.305*eman,tint);
 c+=tint*.016*scene;
}
if(a==345){
 if(f<13.){
  float k=f/12.;
  float2 q=(p-float2(352.,187.))*(.89+.086*k)+float2(366.-8.*k,175.);
  c=tex(aux,q);
  float flash=bell((f-1.)/3.);
  c*=1.-.16*(1.-k);
  c=glint(c,(.30+flash*.58)*lens(p,float2(214.+138.*k,372.),float2(203.,143.)),float3(1,.61,.19));
 }else{
  float k=(f-13.)/23.;
  float2 q=(p-float2(352.,189.))*(.814+.15*k)+float2(354.-5.*k,175.);
  float rad=abs(q.x-350.);
  float lid=175.+.00056*sq(rad)+ramp(144.,162.,rad)*12.+ramp(162.,346.,rad)*73.;
  float below=ramp(lid-2.,lid+1.,q.y);
  float2 back=q+float2(-2.5*k,1.4*sin(k*3.));
  float2 front=q+float2(2.*sin(2.*k),1.8*cos(k*3.));
  float3 shade=tex(src,front);
  float3 world=tex(src,back);
  float sheen=.12*sin(t*8.+back.x*.086)+.054*sin(back.y*.17+10.*t);
  world+=ramp(.52,.91,world.r)*sheen*float3(1,.81,.47);
  c=mix(world,shade,below);
  float halo=bell((f-19.)/4.)+.7*k;
  c=glint(c,(.31+.36*halo)*lens(p,float2(335.+62.*k,349.),float2(215.,123.)),float3(1,.51,.16));
 }
}
 c*=1.0-.095*dot(uv-.5,uv-.5);
 float grit=(dice(float2(id)+float(v.f)*5.2)-.5)*.009;
 c+=grit;
 dst[id.y*v.w+id.x]=uchar4(uchar3(saturate(c)*255.+.5),255);
}
