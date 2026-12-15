// The fender tracks the camera. The rim, tire and spoke nipples turn around the hub.
if(a==139){
 float bounce=.86*sin(t*22.5)+.38*sin(t*36.);
 float2 q=rot((p-float2(352.,140.))*(.845+.073*s),.026*sin(t*2.8+.6))+float2(338.+18.*s,127.+7.*s+bounce);
 float2 v0=q-float2(353.,611.);
 float rr=length(v0),az=atan2(v0.x,-v0.y);
 float2 pavement=q-float2(-178.*t,0.);
 float roadx=abs(fract(pavement.x/1376.)*1376.-688.)+7.;
 float3 ground=bokeh(src,float2(roadx,7.+.424*q.y),1.2);
 float3 fender=tex(src,q);
 float fenderTop=103.4+arc(q.x-352.,562.);
 c=mix(ground,fender,ramp(fenderTop-12.,fenderTop+1.,q.y));
 float hub=length(q-float2(353.,731.))-120.;
 if(hub<431.){
  float3 rubber=0.;float3 chrome=0.;
  float3 through=bokeh(src,float2(roadx,14.+.433*(q.y-240.)),2.85)*.78;
  float3 metal=0.;
  for(int j=0;j<9;j++){
    float ang=az-(t+(j-4)*.00042)*1.35;
    float sector=fract(ang/.273+.5)-.5;
    float x=sector*.273;
    float2 tread=float2(sin(x),-cos(x))*(hub+.4*sin(8.*ang))+float2(353.,611.);
    float3 mat=tex(src,tread);
    rubber+=mat;
    float spoke=rr*sector*.273+1.6+.112*(350.-rr);
    float wide=1.36+2.94*ramp(329.,332.,hub);
    float u=spoke/wide;
    float3 steel=float3(.092,.068,.052)+(.84*bell((u+.23)/.37)+.41*bell((u-.52)/.19))*float3(1.,.857,.67)*(.81+.17*sin(az*8.+3.));
    metal+=mix(through,steel,ramp(1.32,.68,abs(u)));
  }
  rubber/=9.;metal/=9.;
  float3 rotTire=rubber*(.92+.21*sin(az*6.+1.7));
  // Fixed reflections travel over turning rubber as a tram passes.
  float3 tread=mix(rotTire,fender,.33);
  float3 rim=mix(tread,fender,ramp(383.,372.,hub));
  float3 spin=mix(metal,rim,ramp(352.6,356.1,hub));
  c=mix(c,spin,ramp(431.,415.,hub));
 }
 float hot=bell((q.x-305.-183.*sin(5.45*t-.18))/63.);
 c=glint(c,hot*(.62+.37*bell((f-1.)/2.))*ramp(.32,.82,c.r)*ramp(fenderTop-1.,fenderTop+5.,q.y),float3(1.,.86,.68));
 float flash=lens(q,float2(342.,131.),float2(37.,30.))*bell((f-16.)/2.);
 c=glint(c,.67*flash,float3(1.,.9,.72));
}
// A leaf tumbles through the cut from canopy to the rounded balcony.
if(a==171||a==187){
 float k=(f+float(a-171))/25.;
 float2 q=(p-float2(352.,124.))*(a==171?.89-.037*s:.85+.071*s)+float2(352.,a==171?123.-2.*s:123.+8.*s);
 float3 sun=float3(1.,.755,.437);
 if(a==171){
  float2 canopy=q+float2(13.*sin(3.1*t-.79),4.*cos(3.8*t));
  float2 wind=3.3*float2(sin(t*7.+.017*q.x),cos(t*5.5+.041*q.y))*float2(.68,.5);
  canopy+=wind*(.67+noise(canopy*.036+t*float2(1.,.21)));
  float3 leaves=tex(src,canopy);
  float3 town=tex(src,q+float2(-6.+4.*s,-1.+5.*s));
  float m=ramp(.08,.22,leaves.g-leaves.b);
  float top=118.+.00123*sq(q.x-355.);
  c=mix(town,leaves,max(m,ramp(top-22.,top+25.,q.y)));
  c*=.92+.18*air(canopy*.071+float2(2.*k,.3*k));
  c=glint(c,.14*lens(p,float2(485.-53.*s,71.),float2(245.,189.)),sun);
 }else{
  q+=float2(21.*(s-.5),-9.*s);
  float top=97.+arc(q.x-350.,475.);
  float2 bg=(q-float2(352.,100.))*.972+float2(360.-15.*s,99.+2.*s);
  bg.y=mix(bg.y,q.y,ramp(top-86.,top-7.,q.y));
  bg.x=mix(bg.x,q.x,ramp(top-86.,top-7.,q.y));
  float3 green=bokeh(src,bg,1.44);
  float3 facade=tex(src,q);
  float m=ramp(top-28.,top-4.,q.y);
  float patch=air(q*float2(.031,.049)+float2(1.92*k+.25*sin(q.y*.023+4.*k),.4*k));
  c=mix(green,facade,m);
  c*=.84+.27*ramp(.34,.61,patch);
  c=glint(c,.11*bell((q.x-466.+52.*k)/101.)*ramp(.39,.63,patch),sun);
 }
 // Sample an actual sunlit leaf from the canopy plate onto a turning lamina.
 float z=1.+.62*k;
 float2 center=float2(582.-245.*k+46.*sin(6.*k),-51.+268.*k+12.*sin(k*8.));
 float2 xy=rot(p-center,1.79-6.4*k)/z;
 xy.x/=max(.1,abs(cos(k*6.3)));
 xy.y-=.013*xy.x*xy.x*sin(k*6.3);
 float2 leaf=xy+float2(193.,247.);
 if(abs(xy.x)<24.&&abs(xy.y)<24.){
  float3 color=tex(aux,leaf);
  float m=ramp(.50,.73,color.r)*ramp(.27,.47,color.g-color.b)*ramp(21.,15.,length(xy));
  c=mix(c,color*float3(1.,.90,.72)*(.76+.31*abs(cos(k*6.3))),m);
 }
}
