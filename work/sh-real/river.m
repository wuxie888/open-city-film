// Bow is fixed to the eye of the camera. The far shore rides a separate horizon.
if(a==60){
 float h=sin(3.92*t-.88);
 float2 q=(p-float2(352.,205.))*(.912-.072*s)+float2(351.+5.*sin(t*2.7),182.+1.73*h);
 float2 horizon=rot(q-float2(352.,173.),.026*sin(3.54*t-.99))+float2(361.-17.*s,174.+11.6*h);
 float rim=199.+arc(q.x-350.,886.);
 float2 water=horizon;
 float rip=swell(horizon*float2(.031,.67),t);
 float on=ramp(180.,211.,horizon.y);
 water.y+=3.32*rip*on;
 float danger=ramp(112.,92.,abs(water.x-351.))*ramp(113.,137.,water.y);
 float rim2=199.+arc(water.x-350.,886.);
 danger=max(danger,ramp(rim2-27.,rim2-3.,water.y));
 float3 back=tex(src,mix(water,q,danger));
 back+=float3(.066,.055,.039)*rip*on;
 float bow=ramp(rim-2.,rim+.9,q.y);
 float central=max(ramp(39.8,36.,abs(q.x-351.))*ramp(137.,140.,q.y),ramp(79.,76.,abs(q.x-351.))*ramp(157.,161.,q.y)*ramp(177.,173.,q.y));
 float3 ship=tex(src,q);
 float shell=max(bow,central);
 // Keep the separation just above the highest point of the bollard.
 float keep=ramp(110.,136.,q.y)*ramp(117.,87.,abs(q.x-351.));
 shell=max(shell,keep);
 shell=max(shell,ramp(rim-25.,rim-2.,q.y));
 c=mix(back,ship,shell);
 float4 bird=aux.sample(lin,uv);
 c=c*(1.-bird.a*.86)+.70*bird.rgb*float3(1.,.91,.90)+float3(.085,.080,.091)*bird.a;
 float light=lens(horizon,float2(492.,47.),float2(129.,142.));
 c=glint(c,(.084+.033*h)*light,float3(1.,.60,.33));
 c=glint(c,.24*bell((q.x-456.+72.*h)/41.)*ramp(.45,.81,ship.r)*bow,float3(1.,.74,.49));
}
// Porthole. Glass stays with the camera; only the ship outside drifts behind it.
if(a==91){
 float roll=.021*sin(t*2.97+.25);
 float2 q=rot((p-float2(352.,193.))*(.947-.104*s),roll)+float2(352.-3.*sin(2.4*t),194.+3.5*sin(3.4*t-.54)-13.*s);
 float2 ctr=float2(353.,488.);
 float glass=ramp(309.,301.,length(q-ctr));
 float3 base=tex(src,q);
 float dx=28.*s-9.;
 if(glass>.2&&q.y>327.){
   float2 river=q-float2(dx,1.3*sin(t*4.15));
   river.y+=ramp(355.,388.,q.y)*1.37*swell(river*float2(.045,.57),t);
   float boat=ramp(2.4,1.45,length((q-float2(243.,360.))/float2(56.,12.)));
   float3 outside=tex(src,river);
   float protect=ramp(.22,.46,abs(base.g-outside.g));
   base=mix(base,outside,boat*ramp(332.,348.,q.y)*glass*(1.-protect*.36));
 }
 c=base;
 float shift=bell((q.x-345.-75.*sin(t*3.1))/43.);
 c=glint(c,.24*shift*ramp(.23,.71,c.r)*(1.-glass),float3(1.,.78,.46));
 if(glass>.01){
   // Thin drops wet the glass, then run under gravity, picking up tiny stationary droplets.
   for(int j=0;j<17;j++){
    float n=float(j),x=dice(float2(72.,n)),r=dice(float2(269.,n));
    float X=j==0?284.:j==1?433.:j==2?381.:130.+x*458.;
    float start=j==0?20.:j==1?31.:j==2?5.:.4+47.*r;
    float age=max(0.,(f-start)/25.);
    float rail=187.7+arc(X-352.,310.)+(j>2?r*94.:0.);
    float Y=rail+min(240.,(66.+147.*x)*age+280.*age*age);
    float radius=(j<3?4.55:1.62+1.41*x)*(.51+.49*ramp(start-19.,start,f));
    float ax=X+1.12*sin(.133*q.y+n*4.34)+.011*(q.y-rail);
    float2 v0=(q-float2(ax,Y))/float2(radius,radius*(1.03+.34*ramp(0.,.18,age)));
    float trail=bell((q.x-ax)/(radius*.32))*ramp(rail,rail+9.,q.y)*ramp(Y+1.,Y-5.,q.y);
    c=mix(c,c*.94+.021,.73*trail);
    if(length(v0)<1.14){
      float edge=ramp(1.13,.76,length(v0)),curve=sqrt(max(0.,1.-dot(v0,v0)));
      float3 refract=tex(src,q+v0*radius*(3.15*curve-2.04)-float2(0.,41.1*curve));
      float3 fluid=mix(c,refract,.73)*(.69+.34*curve)+float3(.33,.34,.37)*bell((v0.y-.62)/.19);
      fluid+=float3(1.,.93,.85)*lens(v0,float2(-.28,-.42),float2(.42,.19));
      c=mix(c,fluid,glass*edge);
    }
   }
 }
 c*=1.+.018*sin(3.5*t);
}
