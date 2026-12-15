// Reuse the lathed hardwood shader from the Beijing watch drum. Two offset strikes
// recoil on independent arcs so that the far beater does not pass through the near one.
float g(float x){return exp(-x*x);}
struct Stick{float3 tip,shaft;float r;float rise;};
float rim(float x,bool stage){return 382.+.000202*sq(x-960.);}
Stick motion(float t,bool stage,int right){
 float side=right?1.:-1.;
 float u=t-(right?5.:0.);
 float h=u<0.?max(0.,240.-9.6*sq(u+5.)):u<12.?197.*sin(3.14159*powr(u/12.,.78)):267.*(1.-exp(-.32*(u-12.)));
 float x=right?1197.:753.;
 x+=side*(h*.17+24.*smoothstep(8.,13.,t));
 float y=rim(x,true)-41.+9.-h;
 return {float3(x,y,0),normalize(float3(side,-.35+.0011*h,-.41)),41.,h};
}
// Radius along the axis of a turned hardwood beater in units of its tip radius.
// A shallow ogee at the shoulder leads to the narrower shank.
float profile(float s,bool stage){
 float a=max(0.,s);
 if(stage)return 1.+.225*smoothstep(.15,24.,a)-.025*g((a-13.)/.12);
 return 1.-.352*smoothstep(.1,3.5,a)-.092*smoothstep(3.2,11.,a)
       -.027*g((a-3.68)/.048)-.02*g((a-3.84)/.046)-.025*g((a-10.7)/.043);
}
float mapWood(float3 q,bool stage) {
 return length(float3(q.xy,min(q.z,0.)))-profile(q.z,stage);
}
float3 wood(float3 q,float3 n,float3 rd,float3 axis,bool stage) {
 // The log centre is offset from the spindle. Growth rings continue onto
 // the end grain and slowly drift along the shaft.
 float3 x=q*(stage?36.:78.)+float3(stage&&axis.x>0.?97.:0.,0.,0.);
 float2 core=x.xy+float2(-32.,27.)+float2(sin(.006*x.z)*3.,x.z*.023);
 float warp=noise(x.yz*float2(.04,.008))*5.+noise(x.xz*float2(.035,.009))*3.
           +noise(x.xy*.041)*2.5+noise(x.yz*float2(.15,.03))*.63;
 float rad=length(core*float2(1.,1.21))+warp;
 float2 fiber=float2((x.y*.7+x.x*.42+rad*.37)+warp,x.z);
 float streak=noise(fiber*float2(.55,.04));
 float speck=noise(fiber*float2(2.,.18));
 float broad=noise(fiber*float2(.054,.006));
 float chip=noise(float2(x.x*.06+x.y*.092,x.z*.11));
 float rings=sin(.79*rad+.95*sin(.31*rad)+1.45*noise(float2(.13*rad,1.)));
 float late=pow(.5+.5*rings,5.);
 float band=stage?0.:smoothstep(3.51,3.56,q.z)*(1.-smoothstep(3.96,4.,q.z));
 float carving=stage?0.:g((q.z-3.68)/.06)+g((q.z-3.84)/.05)+g((q.z-10.7)/.07);
 float varnish=stage?smoothstep(1.5,1.64,q.z):smoothstep(10.71,10.76,q.z+chip*.07);
 float pores=smoothstep(.66,.91,streak)*speck;
 float value=.7+.59*broad-.235*late+.4*(streak-.5)+.23*(speck-.5)+.15*(chip-.5)-.45*pores;
 float2 v=float2(x.x*.27+.81*x.y+x.z*.08,x.z-.37*x.y-.32*x.x);
 float scat=noise(v*.11)*.65+noise(v*.305)*.35;
 float patina=noise(v*float2(.041,.014))+.32*(scat-.5);
 float dents=smoothstep(.68,.76,scat)*smoothstep(.55,.78,patina);
 float openPores=smoothstep(.67,.78,noise(v*float2(.27,.032))*.76+scat*.24);
 float scratch=smoothstep(.72,.84,noise(v*float2(.66,.011))*.81+scat*.19);
 float weather=.735+.345*patina-.33*dents-.36*openPores+.32*scratch;
 weather*=1.-.09*smoothstep(.35,.95,q.y)*smoothstep(-1.5,-.2,-q.z);
 value=max(.067,value*weather);
 value*=1.-.31*band-.39*carving;
 float wear=smoothstep(.15,.69,q.y*.65-q.z*.59+.16*chip-.13*scat);
 float3 albedo=mix(float3(.36,.132,.048),float3(.59,.284,.112),broad);
 albedo*=stage?float3(1.08,1.20,1.31):float3(1.);
 albedo=mix(albedo,float3(.32,.018,.012),varnish*(1.-.096*chip-.39*scratch-.22*dents));
 albedo*=mix(float3(1.),float3(.44,.43,.51),wear);
 albedo*=value;
 float3 view=-rd, up=float3(0,-1,0);
 float3 k=normalize(float3(.84,-.44,.23));
 float3 sun=normalize(float3(.68,-.49,-.58));
 float3 tangent=normalize(cross(axis,n)+.001);
 float3 N=normalize(n+tangent*(.092*(speck-.5)+.032*(late-.5))+.028*axis*(chip-.5));
 float cosTheta=saturate(dot(N,view));
 float edge=pow(1.-cosTheta,3.);
 float key=max(0.,dot(N,k));
 float back=max(0.,dot(N,sun));
 float sky=.26+.74*saturate(.5+.5*dot(N,up));
 float bounce=saturate(N.y);
 float3 irradiance=float3(.066,.051,.044)+sky*float3(.28,.305,.42)
                  +float3(.215,.094,.068)*bounce+float3(1.27,.815,.475)*key
                  +float3(2.62,1.76,.99)*back;
 float3 H=normalize(view+k);
 float spec=pow(saturate(dot(H,N)),28.)*.083
           +pow(saturate(dot(normalize(view+sun),N)),36.)*.34;
 float3 sunDir=normalize(float3(.51,-.38,-.81));
 float3 skyDir=normalize(float3(-.25,-.89,-.44));
 float narrow=pow(saturate(dot(normalize(view+sunDir),N)),32.);
 float skyGlint=pow(saturate(dot(normalize(view+skyDir),N)),14.);
 float3 gloss=(spec*.7+.225*narrow+.14*skyGlint+1.36*edge*back*back)*float3(1.,.78,.56)*(.2+.64*speck+.44*streak)*(1.-.77*dents-.47*openPores);
 float3 c=(albedo*irradiance+gloss);
 return c;
}
// Perspective sphere tracing in the beater's local frame. The entrance plane
// of the enclosing cylinder is tested before walking the contoured surface.
float3 cast(float2 p,float2 lens, Stick b,bool stage,float3 plate,float lip) {
 float3 camera=float3(960,540,3700.);
 float3 eye=camera+float3(lens*33.,0.);
 float3 rd=normalize(float3(p,0.)-eye);
 float3 Z=b.shaft, X=normalize(cross(float3(0,1,0),Z)), Y=cross(Z,X);
 float3x3 basis=float3x3(X,Y,Z);
 float3 O=(eye-b.tip)*basis/b.r, D=rd*basis;
 float tClosest=-dot(O.xy,D.xy)/dot(D.xy,D.xy);
 float3 C=O+D*tClosest;
 if(dot(C.xy,C.xy)>1.57||C.z< -2.)return plate;
 float t=-1.7;
 float3 Q;
 bool hit=false;
 for(int j=0;j<34;j++){
   Q=C+D*t;
   float sd=mapWood(Q,stage);
   if(sd<.001){hit=true;break;}
   t+=sd*.92;
   if(t>1.52)break;
 }
 if(!hit)return plate;
 float e=.003;
 float slope=(profile(Q.z+e,stage)-profile(Q.z-e,stage))/(2.*e);
 float3 normal=normalize(basis*float3(Q.xy,Q.z<0.?Q.z:-slope*length(Q.xy)));
 float3 rgb=wood(Q,normal,rd,Z,stage);
 float occ=g((p.y-lip)/18.)*exp(-.022*b.rise);
 return mix(plate,rgb*(1.-.46*occ),1.-smoothstep(-2.,.95,p.y-lip));
}
float3 beat(Plate src,float2 p,float f){
 float dt=f<5.?f:f<12.?f-5.:f<17.?f-12.:f-17.;
 float force=exp(-dt*.39);
 float2 u=(p-float2(352.,198.))*(.918-.0033*f)+float2(352.+6.*sin(f*.16),189.+2.2*force*cos(2.65*dt));
 u*=1920./704.;
 float border=rim(u.x,true);
 float3 col=powr(tex(src,u*(704./1920.)),float3(2.2));
 for(int j=0;j<2;++j){
  Stick stick=motion(f,true,j);
  float d=u.x-stick.tip.x;
  float pen=g((d+15.+stick.rise*.25)/(125.+stick.rise*.36))*g((u.y-border-8.)/42.);
  float ao=g((d+1.)/42.)*g((u.y-border)/27.);
  col*=1.-(.45*pen+.38*ao)*exp(-.019*stick.rise)*ramp(-2.,4.,u.y-border);
 }
 float3 rgb=col;
 if(u.y<border+2.){
  float jitter=dice(p),seed=dice(p+428.);
  const int K=19; float3 sum=0.;
  for(int j=0;j<K;++j){
   float moment=f+((j+jitter)/K-.5)*(dt==0.?.123:.31);
   float phi=6.283185*fract(seed+.61803399*j);
   float2 delta=float2(cos(phi),sin(phi))*sqrt(fract(jitter+.381966*j));
   float3 lit=col;
   for(int k=0;k<2;k++)lit=cast(u+delta*1.16,delta,motion(moment,true,k),true,lit,border);
   sum+=lit;
  }
  rgb=sum/K;
 }
 return powr(max(0.,rgb),float3(1./2.2));
}
// Wavelets on the projected surface of the tea. Rays refract against the slope
// and the rim only occludes water where porcelain is in front of the surface.
float ripple(float r,float age,float speed,float amp){
 if(age<=0.)return 0.;
 float d=r-age*speed;
 return (sin(.172*d)+.24*sin(.306*d-.3))*bell(d/65.)*amp*exp(-.028*age)*ramp(0.,11.,r);
}
float3 tea(Plate src,float2 q,float f){
 float t=f/25.;
 float2 basin=(q-float2(352.,348.))/float2(320.,123.);
 float wet=ramp(1.03,.94,length(basin));
 float2 axis=float2(457.-29.*ramp(0.,17.,f),296.);
 float flow=1.-ramp(17.,23.,f);
 float2 d=(q-axis)*float2(.88,2.66);
 float r=length(d);
 float u=.19*r-13.*t;
 float n=(sin(u)+.34*sin(1.42*u+.7))*bell(r/168.)*(1.-ramp(20.,33.,f));
 n+=ripple(r,f+3.,8.2,1.15)+ripple(r,f-11.,7.4,.87)+ripple(r,f-21.,8.3,.74)+ripple(r,f-31.,6.8,1.48);
 n+=.211*sin(.15*r-4.4*t)*exp(-r*.003)*(1.-ramp(45.,72.,f));
 float ring=wet*tanh(.79*n);
 float2 bend=float2(4.2*ring*d.x/(r+1.),6.3*ring*d.y/(r+1.));
 float3 c=tex(src,q+bend);
 float spec=ramp(.33,1.19,n)*wet;
 c=glint(c,(.24*spec+.065*wet*bell(r/170.))*bell((q.x-366.)/133.),float3(1.,.74,.22));
 c=glint(c,.24*spec*bell((r-31.)/92.),gold);
 // The narrowing column accelerates downwards. Overturning eddies create a bright
 // filament at the edge, a darker refracted core and a small bowl of aerated tea.
 float h=296.-q.y;
 float tail=327.-max(0.,f-18.)*67.;
 float alive=ramp(tail+5.,tail-4.,h)*ramp(-5.,2.,h);
 float x0=axis.x+.178*h+.00042*h*h+.77*sin(h*.068+f*1.32)+.31*sin(h*.212+f*1.69);
 float z=q.x-x0;
 float rad=(6.9+.008*h+.38*sin(h*.073+f*1.82)+noise(float2(h*.22+f,3.))*1.56)*(1.-.54*ramp(13.,20.,f));
 if(abs(z)<22.&&alive>0.){
  float b=z/max(1.,rad);
  float lens=sqrt(saturate(1.-b*b));
  float3 reflection=tex(src,float2(x0-b*(52.+94.*lens),q.y+h*.34+15.*lens));
  float caustic=1.67*bell((b-.67)/.121)+.54*bell((b+.81)/.102);
  caustic*=.44+.93*noise(float2(h*.142+f*1.92,b*2.6));
  float3 water=reflection*.52+float3(.29,.137,.024)*(.57+lens*.39);
  water=glint(water,caustic+1.45*bell((b+.25)/.14)*noise(float2(f*1.2+h*.056,1.)),float3(1.,.796,.48));
  c=mix(c,water,alive*ramp(1.1,.87,abs(b)));
 }
 float burst=flow+.93*bell((f-32.)/1.97);
 float foam=air(d*.081+float2(f*.201,-f*.092));
 c=glint(c,burst*(1.91*bell((r-19.+foam*18.)/7.)+.61*bell(r/26.))*foam,mist);
 for(int i=0;i<7;++i){
  float j=i,dt=f-31.;
  float life=fract(j*1.824+t*2.12);
  float a=j*2.399;
  float2 ctr=axis+float2(cos(a)*life*42.,-18.*sin(life*3.14159)+sin(a)*life*9.);
  c=glint(c,burst*1.5*lens(q,ctr,float2(1.14,1.65)),gold);
 }
 float dt=f-31.;
 if(dt<.2&&dt>-10.)c=drop(src,c,q,float2(axis.x+1.2*dt*dt,296.+dt*41.+dt*dt*.91),float2(5.4,6.9)*ramp(.55,-.58,dt));
 c=heat(c,q,t*.73,213.,512.,47.,.24);
 return c;
}
