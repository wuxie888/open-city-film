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
