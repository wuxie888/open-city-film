// Refraction at a single impact with the crema. Foreshortening is measured on the cup.
if(a==218){
 float2 q=(p-float2(352.,151.))*(.884-.092*s)+float2(352.-5.*s,171.+18.*s);
 float age=(f-16.)/25.;
 float2 impact=float2(414.,296.);
 float2 sl=float2(1.,.433);
 float2 d=(q-impact)/sl;
 float r=length(d), h=atan2(d.y,d.x);
 float inside=ramp(239.+.00090*sq(q.x-352.),249.+.00094*sq(q.x-352.),q.y);
 float lip=171.+.000689*sq(q.x-352.);
 float3 white=float3(1.,.788,.551);
 c=tex(src,q);
 if(inside>0.){
  float u=max(age,0.),phase=r-(226.*u+49.*sqrt(u));
  float amp=exp(-2.1*u)*ramp(0.,.039,age);
  float wd=12.+9.*u;
  float disp=amp*(bell(phase/wd)-.65*bell((phase+16.)/wd)+.48*bell((phase+35.)/wd)-.33*bell((phase+55.)/wd));
  float slope=amp*(sin(phase*.161)*bell((phase+14.)/38.)+.72*bell((phase-7.)/8.));
  float2 plane=(q-float2(353.,370.))/sl;
  float2 fluid=rot(plane,-(.115*t+.15*u)*ramp(329.,88.,length(plane))) *sl+float2(353.,370.);
  float2 liquid=mix(q,fluid,inside)+sl*d/max(1.,r)*(disp*5.5+slope*1.8);
  liquid.y=mix(liquid.y,q.y,ramp(382.,396.,liquid.y));
  float3 coffee=tex(src,liquid);
  float caustic=(cos(h-1.)*.6+.63)*slope;
  coffee*=1.+caustic*.52+.27*disp;
  coffee=glint(coffee,.23*sq(max(.0,caustic+.21*disp)),white);
  coffee*=1.-.49*bell(r/(18.+u*120.))*ramp(-.09,0.,age)*exp(-5.*u);
  coffee+=float3(.28,.122,.062)*bell((r-24.-u*26.)/7.)*ramp(-.015,.018,age)*exp(-4.*u);
  c=mix(c,coffee,inside);
 }
 c=glint(c,bell((q.y-lip)/6.)*bell((q.x-459.+151.*s)/53.)*.89,white);
 // A window is reflected on the resting surface, the incoming drop and the crown beads.
 for(int j=0;j<10;j++){
   float b=float(j),l=dice(float2(b,31.));
   float u=age-.014*l;
   float3 V=float3(cos(b*2.4)*(73.+120.*l),sin(b*2.4)*(87.+58.*l),134.+204.*l);
   float2 pos=impact+float2(V.x*u,V.y*u*sl.y-V.z*u+982.*u*u);
   float2 sz=float2(1.14+1.24*l,1.78+1.59*l);
   float visibility=ramp(.0,.027,u)*ramp(V.z/982.,V.z/982.-.024,u);
   if(j==0){
     pos=impact+float2(-age*28.,1150.*age+552.*age*age);
     sz=float2(8.75,11.04);visibility=ramp(.015,-.003,age);
   }
   if(j==1){
     pos=impact+float2(-2.*u,812.*u*u-301.*u+2.);
     sz=float2(6.5,7.2);visibility=ramp(.03,.072,u)*ramp(.38,.34,u);
   }
   if(visibility>0.){
    if(abs(q.x-pos.x)>14. || abs(q.y-pos.y)>26.)continue;
    int ns=j==0?15:3;float3 sum=0.;
    for(int tap=0;tap<ns;tap++){
    float shutter=(((tap+.5)/float(ns))-.5)*.0075;
    float2 blurV=j==0?float2(-28.,1150.+1104.*age):float2(V.x,-V.z+1964.*u);
    float2 n=(q-pos-shutter*blurV)/sz;
    float m=ramp(1.04,.88,length(n));
    if(m>.0){
     float z=sqrt(max(.0,1.-dot(n,n)));
     float3 reflection=tex(src,float2(379.,145.)-n*float2(201.,122.));
     float3 drop=float3(.132,.041,.009)*(.69+z)+reflection*float3(.26,.19,.15);
     drop+=white*(1.48*lens(n,float2(-.36,-.44),float2(.24,.145))+.67*lens(n,float2(.48,.51),float2(.28,.21)));
     drop+=white*.38*bell((z-.36)/.105)*ramp(-.9,.7,n.y);
     sum+=mix(c,drop,visibility*m);
    }else sum+=c;
    }
    c=sum/float(ns);
   }
 }
}
// Rotating dust follows a circular groove. The needle and the lit room remain fixed in world space.
if(a==256){
 float2 q=(p-float2(352.,148.))*(.891-.066*s)+float2(348.+22.*s,135.+8.*s);
 float2 groove=(q-float2(355.,533.))/float2(1.,.636);
 float rr=length(groove),u=atan2(groove.x,-groove.y);
 float angle=u-t*3.49066;
 float top=121.+.00063*sq(q.x-351.);
 float record=ramp(top-1.,top+4.,q.y);
 float stylus=ramp(1.76,.82,length((q-float2(568.,239.))/float2(26.,22.)))+ramp(520.,592.,q.x)*ramp(267.,180.,q.y);
 float region=record*(1.-saturate(stylus));
 float wobble=.45*sin(angle)+.15*sin(2.*angle);
 float2 Q=q;
 Q.y+=region*(wobble+.16*cos(angle*3.)+.33*bell((f-1.1)/1.4));
 Q.y+=saturate(stylus)*(4.4*bell(f/.645)-.84*bell((f-1.45)/.58));
 c=tex(src,Q);
 float dust=noise(float2(angle*39.,rr*.5));
 float scratch=powr(noise(float2(angle*21.+53.,rr*.259)),6.)*noise(float2(angle*6.,rr*1.8));
 float sheen=sin(rr*2.06+angle*.98)*(.33+.26*dust);
 c*=1.+region*(.06*sheen+.04*sin(angle*3.9+rr*.024)+.225*scratch+.18*(dust-.5));
 c+=region*float3(.56,.39,.38)*(scratch*.55+.05*sheen);
 float pink=bell((q.x-270.-.23*(q.y-263.)-31.*sin(4.*t))/43.);
 c=glint(c,region*pink*(.29*scratch+.23*c.r),float3(.98,.198,.41));
 c=glint(c,lens(q,float2(559.,250.),float2(16.,13.))*(.96*bell((f-1.)/1.7)+.119),float3(1.,.687,.32));
}
// Plucked strings and metal keys. A glint traverses the two instruments.
if(a==284){
 float2 q=(p-float2(352.,152.))*(.876-.043*s)+float2(375.-48.*s,131.+5.*s);
 float y=128.+.00059*sq(q.x-352.);
 float offset=(1.47*bell((q.y-y)/6.)-1.11*bell((q.y-y-12.)/6.)+.7*bell((q.y-y-30.)/5.));
 q.y+=offset*sin(.0044*q.x)*exp(-1.91*t)*sin(76.*t+.77);
 c=tex(src,q);
 float3 warm=float3(1.,.727,.398);
 float light=bell((q.x-158.-280.*s)/58.);
 c=glint(c,light*(ramp(.25,.88,c.r)*.47+.26)*ramp(y-25.,y,q.y)*ramp(y+106.,y+30.,q.y),warm);
 c*=1.+.06*sin(4.3*t);
}
if(a==300){
 float2 q=rot((p-float2(352.,151.))*(.87+.059*s),-.068+.115*s)+float2(366.-34.*s,135.);
 float press=ramp(0.,3.,f)*ramp(8.,6.,f)+ramp(9.,11.,f)*ramp(15.,14.,f);
 float mask=ramp(82.,43.,length(q-float2(456.,286.)));
 q.y-=6.9*press*mask;
 c=tex(src,q);
 float sweep=bell((q.x-477.+230.*s)/63.)*ramp(131.,171.,q.y);
 c=glint(c,.55*sweep*ramp(.28,.97,c.r),float3(1.,.68,.48));
 c=glint(c,lens(q,float2(449.+27.*press,279.),float2(16.,28.))*.44*press,float3(1.,.91,.81));
}
