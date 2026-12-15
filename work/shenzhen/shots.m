float3 sun=float3(1.,.785,.446),ice=float3(.379,.82,1.),violet=float3(1.,.218,.582);
// Tide breaking towards the camera, using a local profile for each foam crest.
if(a==0){
 float2 q=(p-float2(352.,183.))*(.744+.051*s)+float2(341.+14.*s,139.+83.*s);
 float h=air(q*.017+float2(t*1.72,.47*t));
 float2 v=float2(swell(q*.027,t),swell(q*.039+25.,t*.7));
 q+=v*float2(6.,4.)+float2(0.,(h-.5)*29.);
 c=tide(src,q,t*.88,2.,.924);
 float light=bell((q.x-623.+397.*s)/127.)*ramp(.46,.86,c.g);
 c=glint(c,.427*light+.43*ramp(.64,.83,luma(c))*h, sun);
}
// Soap-film interference followed by an outward-running rupture.
if(a==35){
 float2 q=(p-float2(352.,121.))*(.932-.18*s)+float2(346.,121.+16.*s);
 float2 d=q-float2(338.,464.);
 float h=length(d);
 float3 film=tex(src,q);
 float tint=sin(1.2*t-2.1+q.x*.016+h*.096);
 film=glint(film,.49*bell((h-354.)/17.),mix(violet,ice,.5+.5*tint));
 float r=length((q-float2(364.,119.))*float2(1.,1.23));
 float m=ramp(-22.,34.,r-(f-11.)*65.);
 float2 mt=float2(83.+.736*q.x+27.*sin(q.y*.022),13.+88.*saturate(q.y/246.)-14.*cos(.028*q.x));
 float3 clear=bokeh(src,mt,12.)*(.848+.158*air(q*.015));
 float3 foam=tex(src,float2(77.+q.x*.744,273.+(q.y-269.)*.467));
 clear=mix(clear,foam,ramp(194.,267.,q.y));
 c=mix(clear,film,m);
 c=glint(c,.51*bell((r-(f-11.)*65.)/15.),ice);
}
if(a==57){
 float2 q=(p-float2(352.,161.))*(.866-.091*s)+float2(339.+39.*s,157.);
 float3 rock=tex(src,q);
 float h=140.+.00094*sq(q.x-355.);
 float2 w=q+float2(5.*swell(q*.023,t),7.*swell(q*.024-19.,t));
 c=mix(tide(src,w,t*1.4,84.,.72),rock,ramp(h-33.,h+7.,q.y));
 c=glint(c,1.11*bell((q.x-129.-239.*s)/92.)*ramp(.44,.92,c.r),sun);
}
if(a==78){
 float rot0=.144*sin(4.*t-1.6);
 float2 q=rot((p-D*.5)*.796,rot0)+float2(351.,170.+18.*cos(5.*t));
 float3 buoy=tex(src,q);
 float lip=112.+arc(q.x-352.,371.);
 float3 port=tex(src,float2(319.+.83*(p.x-352.)+15.*s,.61*p.y));
 c=mix(port,buoy,ramp(lip-51.,lip-22.,q.y));
 c=glint(c,.56*bell((q.x-526.+237.*s)/65.)*ramp(.64,.98,c.r),sun);
}
if(a==98){
 float2 q=rot((p-float2(352.,184.))*.716,.131*(s-.37))+float2(350.,144.+74.*s);
 c=tex(src,q);
 c=glint(c,.91*bell((q.x-116.-411.*s)/39.)*ramp(.44,.74,c.g),ice);
}
if(a==114||a==130){
 float2 q=(p-float2(352.,161.))*(.835-.096*s)+float2(316.+78.*s,157.+12.*s);
 c=tex(src,q);
 if(a==114){
  float flash=bell((q.x-149.-392.*s+.45*(q.y-167.))/78.)*ramp(.61,.88,c.b);
  c=glint(c,1.62*flash,ice);
 }else {
  float steamfield=steam(q,t*1.31,19.)*bell((q.x-361.)/182.)*ramp(322.,195.,q.y);
  c=glint(c,.481*steamfield+.47*bell((q.x-235.-246.*s)/66.)*ramp(.715,.994,c.r),sun);
 }
}
if(a==155){
 float2 q=(p-float2(352.,112.))*(.938-.204*s)+float2(359.-9.*s,126.+51.*s);
 c=tex(src,q);
 float foliage=air(q*.014+float2(t*1.85,t*.81));
 c*=.799+.224*ramp(.27,.64,foliage);
 c=glint(c,.21*bell((q.x-602.+327.*s)/106.)*ramp(.22,.68,c.r),sun);
}
if(a==177||a==193||a==209){
 float z=.851-.093*s;
 float2 q=rot((p-float2(352.,135.))*z,.126*(s-.5))+float2(322.+53.*s,147.+9.*s);
 c=tex(src,q);
 float band=bell((q.x-121.-476.*s+.5*(q.y-182.))/69.);
 c=glint(c,band*.99*ramp(.28,.82,c.g)*ramp(85.,167.,q.y),a==177?violet:sun);
 if(a==177||a==209){
   float2 at=float2(403.+66.*s*s,158.+98.*s*s);
   c=globe(src,c,q,at,float2(8.6,10.3),sun);
 }
}
// Match a street in a glass bead to the skyline still to come.
if(a==234){
 float2 q=(p-float2(352.,135.))*(.93-.207*s)+float2(351.,127.+18.*s);
 float2 d=q-float2(350.,500.);
 float r=length(d),rho=sqrt(max(.0,383.*383.-dot(d,d)));
 float mask=ramp(377.,354.,r);
 float w=.43*s-.223;
 float3 street=tex(src,float2(350.+d.x*cos(w)+rho*sin(w),q.y));
 float3 sky=tex(aux,float2(347.+1.74*d.x+107.*s,132.+1.08*(q.y-212.)));
 c=mix(tex(src,q),street,mask);
 c=mix(c,sky,mask*.398*bell((f-12.)/6.));
 c=glint(c,1.19*mask*bell((q.x-492.+310.*s)/54.)*c.g,ice);
}
if(a==261){
 float2 q=(p-float2(352.,144.))*(.928-.145*s)+float2(344.+19.*s,135.+18.*s);
 float rad=length(q-float2(355.,673.));
 c=tex(src,q);
 float chase=sin(rad*.512-t*19.+q.x*.01);
 float glow=bell((q.x-118.-372.*s+.39*(q.y-151.))/67.)*ramp(.11,.63,c.r);
 c=glint(c,(1.31+.71*chase)*glow,sun);
 c=glint(c,.68*bell((q.x-38.-324.*s)/38.)*ramp(.25,.69,c.b),ice);
}
if(a==296){
 float2 q=(p-float2(352.,148.))*(.915-.193*s)+float2(339.+34.*s,138.);
 c=tex(src,q);
 float2 h=p-float2(413.,174.);
 float act=.71*bell(f/2.4)+bell((f-11.)/1.88);
 c=glint(c,act*(2.17*bell(length(h)/38.)+1.48*lens(h,0.,float2(186.,1.96))+.31*bell(length(h)/111.)),ice);
 float crack=ramp(.22,.66,c.g)*bell((p.x-111.-467.*s)/58.);
 c=glint(c,crack*.94,sun);
}
if(a==315){
 float2 q=(p-float2(352.,131.))*(.886-.156*s)+float2(356.,132.+13.*s);
 c=tex(src,q);
 float d=q.x+.48*q.y-930.*s;
 float mask=ramp(.12,.49,c.r+c.g)*ramp(119.,142.,q.y);
 c=glint(c,mask*(.69*bell(d/68.)+.211*bell((d-261.)/120.)),mix(ice,violet,ramp(-88.,49.,d)));
}
// Mechanical iris. Seven sliding vanes behind the front element.
if(a==329){
 float2 q=(p-float2(352.,142.))*(.883-.193*s)+float2(349.,145.+21.*s);
 c=tex(src,q);
 float2 x=(q-float2(352.,331.))*float2(1.,1.84);
 float r=length(x);
 float phi=atan2(x.y,x.x);
 float k=bell((f-5.)/1.82);
 float blade=fract((phi+.66*k)*1.11408);
 float flap=cos((blade-.5)*.8976)*r-158.+146.*k;
 float alpha=ramp(-.9,1.,flap)*ramp(171.,121.,r);
 c=mix(c,c*.29+float3(.018,.036,.09)*(.62+.59*blade),alpha);
 c=glint(c,.68*bell((q.x-513.+363.*s)/66.)*c.b,ice);
}
// Three successive optical pulses travelling along curved strands.
if(a==340){
 float2 q=(p-float2(352.,151.))*(.81+.047*s)+float2(323.+51.*s,152.);
 c=tex(src,q);
 float d=q.y-148.-.000913*sq(q.x-358.);
 float flux=0.;
 for(int j=0;j<3;j++){
  float dt=f-8.*float(j);
  float lane=abs(d-24.-17.*float(j));
  float delta=q.x+92.-dt*105.+lane*.752;
  float tail=bell(delta/(delta>.0?26.:131.));
  flux+=tail*(1.27*bell(lane/43.)+2.31*bell(lane/4.));
 }
 c=glint(c,flux*(.14+1.92*ramp(.263,.713,c.b)),float3(.69,1.,1.));
}
if(a==361){
 float2 q=(p-float2(352.,162.))*(.83+.134*s)+float2(353.,147.+12.*s);
 float bow=131.+.00159*sq(q.x-356.);
 float3 hull=tex(src,q);
 float keep=max(ramp(bow-8.,bow+3.,q.y),ramp(21.,12.,abs(q.x-354.))*ramp(98.,108.,q.y));
 float2 w=q+float2(2.*sin(t*4.),-33.*s*ramp(bow+1.,bow-39.,q.y)*ramp(5.,76.,q.y));
 w.y+=3.*swell(q*.019,t);
 c=mix(tide(src,w,t,4.,1.312),hull,keep);
 c=glint(c,.61*bell((q.x-127.-139.*s)/94.)*ramp(.23,.63,c.g),sun);
}
if(a==383){
 float2 q=(p-float2(352.,178.))*(.796+.103*s)+float2(383.-56.*s,171.);
 c=tex(src,q);
 float y=q.y-173.-.00045*sq(q.x-352.);
 for(int i=0;i<16;i++){
  float k=float(i),j=dice(float2(k,3.));
  float pos=fract(.374*k+t*(.76+.85*j)*(i<8?1.:-1.))*1260.-270.;
  float amp=lens(float2(q.x-pos,y),float2(0.,13.+k*5.43),float2(136.,1.69+2.*j));
  c=glint(c,amp*(i<8?.895:1.44),i<8?float3(1.,.692,.391):float3(1.,.035,.061));
 }
}
if(a==402){
 float2 q=(p-float2(352.,137.))*(.819+.049*s)+float2(354.,131.);
 float2 hub=float2(352.,731.);
 float phi=.142*(s-.5);
 float2 w=rot(q-hub,-phi)+hub;
 c=tex(src,w);
 for(int i=-2;i<=2;i++){
   float n=float(i);float2 pivot=hub+float2(sin(.257*n),-cos(.257*n))*557.;
   float m=ramp(46.,34.,abs(w.x-pivot.x))*ramp(8.,-2.,w.y-pivot.y)*ramp(87.,62.,pivot.y-w.y);
   c=mix(c,tex(src,pivot+rot(w-pivot,phi)),m);
   float k=f-4.*(n+2.);
   float light=bell(k/2.36)*lens(w,pivot-float2(0.,25.),float2(46.,39.));
   c=glint(c,light*1.11,sun);
 }
 c=glint(c,1.22*bell((p.x-74.-577.*s)/54.)*ramp(.43,.982,c.g),ice);
}
if(a==427){
 float pull=(1.-exp(-3.*s))/.951;
 float2 q=(p-float2(352.,172.))*(.838+.154*pull)+float2(371.-18.2*pull,152.+19.*pull);
 float3 skyline=tex(src,q);
 float crest=184.+.000678*sq(q.x-353.);
 float d=q.y-crest;
 float2 w=q;w.y+=(1.-ramp(349.,395.,w.y))*13.*cos(t*3.47+.008*q.x)+8.*swell(q*.011,t*.69);
 w.x+=18.*sin(.017*q.y+t*2.31)*ramp(.0,33.,min(q.x,704.-q.x));
 w=clamp(w,float2(.0),D); float3 sea=tide(src,w,t*.74,131.,1.07);
 float shoulder=ramp(crest-21.,crest+17.,q.y);
 c=mix(skyline,sea,shoulder);
 float city=ramp(213.,192.,q.y)*ramp(114.,151.,q.y)*ramp(.608,.94,c.g)*(.51+.46*sin(.073*q.x+t*6.));
 c=glint(c,.52*city,ice);
 c*=1.-.16*s*ramp(196.,85.,q.y);
}
