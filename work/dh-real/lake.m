// Two dunes with almost the same curvature. Last light dies from right to left,
// maintaining a common horizon while the sky turns.
if(a==396||a==414){
 float k=float(a-396)+f;
 float2 q=(p-float2(352.,193.))*(.937+.00114*k)+float2(352.,195.+.061*k);
 float seam=195.+.000526*sq(q.x-352.);
 float sky=ramp(seam+1.,seam-3.,q.y);
 float2 celestial=float2(352.,161.)+rot((q-float2(352.,195.))*.743,-.057+.00258*k);
 float3 dusk=tex(src,q);
 float3 night=mix(tex(aux,q),tex(aux,celestial),ramp(8.,29.,seam-q.y));
 night*=1.02+.25*bell((k-25.)/7.8)*sky;
 float peak=k-15.+(q.x-332.)*.011;
 float wind=air(q*float2(.018,.087)-float2(.36*k,.02*k));
 float glow=bell((q.x-576.+26.*k)/107.)*bell((q.y-seam)/8.8)*ramp(.5,.97,dusk.r);
 float rim=bell((q.y-seam+1.)/3.1);
 float3 sun=float3(1.,.384,.147);
 dusk=glint(dusk,.81*glow+.19*wind*rim,sun);
 float blue=ramp(3.,20.,k);
 dusk*=1.-.43*blue;
 float3 cobalt=float3(.078,.141,.325);
 float bank=ramp(-8.,6.2,peak+2.*wind);
 float stars=ramp(11.,20.,k);
 float3 heavens=mix(dusk,mix(cobalt,night,stars),bank);
 c=mix(mix(dusk,night,ramp(-6.,4.,peak)),heavens,sky);
 float twinkle=sin(q.x*1.19+q.y*.729+6.4*k/25.);
 c+=stars*sky*twinkle*ramp(.48,.91,c.r)*float3(.203,.237,.291);
 c=glint(c,.11*rim*bell((k-19.)/3.8),float3(.246,.462,.804));
}
// Night at the spring. Waves at grazing incidence disturb only the pond.
// The wet sand, vegetation, pavilions and their edges stay fixed in world space.
if(a==438){
 float u=1.-powr(1.-s,2.09);
 float2 q=(p-float2(352.,167.))*(.864+.126*u)+float2(354.-2.*s,148.+18.*u);
 float x=q.x,y=q.y;
 float3 scene=tex(src,q);
 float lip=143.+.000412*sq(x-331.);
 float sky=ramp(.128,.27,scene.b-scene.r)*ramp(172.,141.,y);
 float ridge=ramp(lip-7.,lip+5.,y)*ramp(253.,214.,y);
 float3 dusk=float3(.039,.13,.279);
 float3 ember=float3(1.,.596,.182);
 float3 lit=scene;
 float bank=ramp(173.,218.,y)*ramp(316.,249.,y);
 float lamp=ramp(.35,.78,scene.r)*ramp(.08,.34,scene.r-scene.b)*bank;
 float settle=ramp(2.,16.,f+2.*sin(.16*q.x));
 lit*=1.-lamp*(.55-.56*settle);
 float glare=0.;
 float2 beacons[5]={float2(377.,239.),float2(304.,255.),float2(246.,258.),float2(453.,244.),float2(170.,258.)};
 for(int j=0;j<5;j++){
   float2 center=beacons[j];
   float flick=.69+.31*noise(float2(j*3.1,t*2.1));
   glare+=flick*lens(q,center,float2(29.,15.));
 }
 lit=glint(lit,glare*settle*.24,ember);
 float layer=1.-.23*bell((f+.1)/8.);
 c=lit*layer;
 c=mix(c,c*float3(.92,.92,.915),sky);
 c=glint(c,ridge*.034*bell((y-lip)/12.),ember);
 if(y>242.&&x>37.&&x<658.){
   float high=299.-.000158*sq(x-115.)+16.*bell((x-33.)/42.);
   float low=349.-.000291*sq(x-153.)-25.*bell((x-33.)/42.);
   // Distances to the interior shoreline traced at 704 × 396.
   float2 shore[14]={float2(37.,320.),float2(82.,304.),float2(142.,298.),float2(232.,294.),float2(303.,290.),float2(378.,283.),float2(481.,276.),float2(544.,268.),float2(573.,261.),float2(577.,251.),float2(603.,252.),float2(635.,257.),float2(647.,262.),float2(657.,271.)};
   float2 sand[12]={float2(36.,324.),float2(59.,334.),float2(130.,346.),float2(219.,348.),float2(323.,342.),float2(405.,329.),float2(497.,315.),float2(570.,303.),float2(621.,292.),float2(640.,285.),float2(653.,280.),float2(657.,272.)};
   high=shore[0].y; low=sand[0].y;
   for(int j=1;j<14;j++){
     high=mix(high,shore[j].y,saturate((x-shore[j-1].x)/(shore[j].x-shore[j-1].x)));
     if(j<12)low=mix(low,sand[j].y,saturate((x-sand[j-1].x)/(sand[j].x-sand[j-1].x)));
   }
   float water=ramp(high,high+5.,y)*ramp(low,low-3.,y);
   if(water>.001){
    float2 coord=q*float2(.052,.533);
    float2 slope=0.;
    for(int j=0;j<9;j++){
     float a1=float(j);
     float2 dir=normalize(float2(.81*cos(1.87*a1),sin(.86*a1+.78)));
     float freq=1.61+.36*a1;
     float phase=dot(dir,coord)*freq+t*sqrt(freq*9.81)*1.55+.84*a1;
     slope+=dir*.17*(cos(phase)+.29*sin(phase*1.9));
    }
    float ripple=swell(coord,t*.88);
    float wake=ramp(high+1.,high+31.,y)*bell((x-332.)/248.);
    float2 h=slope*float2(1.14,2.83)+float2(.66,1.36)*ripple;
    float2 hit=q+water*h*(.806+1.49*wake);
    float3 pool=tex(src,hit);
    float glimmer=ramp(.17,.68,pool.r);
    pool*=1.+.17*slope.y+.075*ripple+glimmer*(.52*slope.x+.31*slope.y-.58+.6*settle);
    pool+=float3(.044,.11,.188)*(.032+.063*ripple);
    c=mix(c,pool*layer,water);
   }
 }
}
