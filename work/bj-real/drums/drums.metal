#include <metal_stdlib>
using namespace metal;
constexpr sampler lin(coord::normalized,filter::linear,address::clamp_to_edge);
float grain(float2 p) {
 float3 a=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33); return fract((a.x+a.y)*a.z);
}
float noise(float2 p){
 float2 i=floor(p), f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(grain(i),grain(i+float2(1,0)),f.x),mix(grain(i+float2(0,1)),grain(i+1),f.x),f.y);
}
float sq(float x){return x*x;}
float g(float x){return exp(-x*x);}
struct Stick{float3 tip,shaft; float r;float rise;};
// Kinematics. The projected tip traces a wrist arc and loses energy after impact.
float rim(float x,bool stage){float u=x-960.;return (stage?404.:557.5)+sq(u)*(stage?.000273:.000253);}
Stick motion(float t,bool stage,int right) {
 float x,h,pitch,side=right?1.:-1.;
 if(!stage) {
   x=1010.-50.*smoothstep(10.,21.,t)+30.*smoothstep(21.,32.,t);
   if(t<10.) h=191.-191.*sq((t-3.)/7.);
   else if(t<21.) h=213.*sin(pow((t-10.)/11.,.85)*M_PI_F);
   else if(t<32.) h=157.*sin(pow((t-21.)/11.,.82)*M_PI_F);
   else h=130.*(1.-exp(-.44*(t-32.)))+64.*smoothstep(36.,44.,t);
   pitch=.319-h/1050.;
 }else{
   if(right) {
     x=1090.;
     h=t<314.?139.-139.*sq((t-309.)/5.):137.*sin(pow((t-314.)/13.,.78)*M_PI_F);
   }else{
     x=837.+28.*smoothstep(308.,319.,t);
     h=t<308.?100.*(308.-t):t<319.?143.*sin(pow((t-308.)/11.,.84)*M_PI_F):139.*sin(pow((t-319.)/12.,.79)*M_PI_F);
   }
   pitch=.26-h/890.;
 }
 float r=stage?25.:72.;
 x+=side*(sq(h/190.)*21.-h*.18);
 float y=rim(x,stage)-r+(stage?11.:18.)-h;
 return {float3(x,y,0),normalize(float3(side,-pitch,-.38+.04*sin(t*.18))),r,h};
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
 float varnish=stage?0.:smoothstep(10.71,10.76,q.z+chip*.07);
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
 albedo=mix(albedo,float3(.117,.015,.007),varnish*(1.-.096*chip-.39*scratch-.22*dents));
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
kernel void drum(texture2d<float,access::sample> still [[texture(0)]],
 device uchar4 *dst [[buffer(0)]],constant int &frame [[buffer(1)]],device const float *dust [[buffer(2)]],
 uint2 id [[thread_position_in_grid]]){
 int i=id.y*1920+id.x;
 float f=frame;
 bool stage=f>=308.;
 float zoom=stage?1.145+(f-308.)*.002:1.045+f*.00175;
 float2 offset=float2(stage?(f-316.)*2.5:(f-20.)*1.45,stage?-59.:-39.);
 float dt=stage?(f<314.?f-308.:f<319.?f-314.:f-319.):(f<21.?f-10.:f<32.?f-21.:f-32.);
 float cx=stage?(f<314.?837.:f<319.?1090.:865.):(f<21.?1010.:f<32.?960.:990.);
 float impact=dt>=0.?exp(-.42*dt)*(stage?.76:f<32.?1.:.59):0.;
 offset.y+=impact*2.7*cos(dt*2.35);
 offset.x+=impact*1.4*sin(dt*1.78);
 float2 centre=float2(960,540);
 float2 p=centre+(float2(id)+.5-centre+offset)/zoom;
 float lip=rim(p.x,stage);
 float r=length(float2(p.x-cx,(p.y-lip)*2.2));
 float wave=impact*(5.6*g(r/92.)*cos(2.59*dt)+2.7*g((r-112.*dt)/100.)*cos(r*.037-dt*3.1));
 float2 coord=p-float2(0,wave);
 lip+=wave;
 float2 uv=(coord-centre)/float2(1920.,stage?1080.:1151.57)+.5;
 float3 plate=pow(still.sample(lin,uv).rgb,float3(2.2));
 float glow=impact*.095*g((r-dt*108.)/104.)*sin(r*.031-2.6*dt);
 plate*=1.+glow;
 int sides=stage?2:1;
 for(int k=0;k<sides;k++){
    Stick b=motion(f,stage,k);
    float dx=p.x-b.tip.x;
    float penumbra=g((dx+32.+.38*b.rise)/(1.3*b.r+65.+.25*b.rise))*g((p.y-lip-8.)/(stage?76.:40.));
    float ao=g((dx+7.)/(b.r*.94))*g((p.y-lip)/23.)*.65;
    float amt=(penumbra*.48+.55*ao)*exp(-.018*b.rise)*smoothstep(-3.,1.,p.y-lip);
    plate*=1.-amt;
 }
 float3 rgb=plate;
 if(p.y<lip+2.&&p.y<655.) {
  float jitter=grain(float2(id)), seed=grain(float2(id)+428.);
  int samples=48;float3 sum=0.;
  for(int j=0;j<samples;j++){
    float frac=(float(j)+jitter)/samples;
    float t=f+(frac-.5)*(dt==0.?.165:.285);
    float theta=6.283185*fract(seed+.61803399*j);
    float2 delta=float2(cos(theta),sin(theta))*sqrt(fract(jitter+.381966*j));
    float3 col=plate;
    for(int k=0;k<sides;k++){
      Stick b=motion(t,stage,k);
      col=cast(p+delta*(stage?2.2:1.2),delta,b,stage,col,lip);
    }
    sum+=col;
  }
  rgb=sum/samples;
 }
 rgb+=dust[i]*float3(1.,.67,.34);
 float3 hot=max(float3(.77),rgb);
 rgb=min(rgb,float3(.77))+.23*(1.-exp(-(hot-.77)/.23));
 float n=(grain(float2(id)+f*3.72)-.5)*.009;
 dst[i]=uchar4(uchar3(saturate(pow(max(0.,rgb),float3(1./2.2))+n)*255.+.5),255);
}
