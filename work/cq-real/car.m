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
