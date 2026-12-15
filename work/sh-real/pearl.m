// Turn the upper cap using the normal on the sphere. Its silhouette stays still.
// A moving bank of lights changes which mirrored facets reflect the stage.
if(a==349||a==362){
 bool disco=a==362;
 float k=(float(a-349)+f)/25.;
 float z=disco?.819+.016*s:.873-.054*s;
 float2 q=(p-float2(352.,147.))*z+float2(352.,135.);
 float radius=disco?463.:499.;
 float2 h=q-float2(352.,135.+radius);
 float dist=length(h);
 float depth=sqrt(max(0.,sq(radius)-dot(h,h)));
 float angle=disco?.169-.336*s:.104-.206*s;
 float3 base=tex(src,q);
 float2 flow=float2(h.x*cos(angle)+depth*sin(angle)+352.,q.y);
 float m=ramp(radius-1.,radius-20.,dist);
 c=mix(base,tex(src,flow),m);
 if(!disco){
  float breeze=bell((q.x-245.-221.*s)/93.);
  float fire=lens(q,float2(236.+240.*s,143.),float2(64.,19.));
  c=glint(c,.55*fire+.27*m*breeze,float3(1.,.792,.531));
 }else{
  float u=atan2(h.x,max(.01,depth));
  float phi=acos(clamp(-h.y/radius,-1.,1.));
  float glow=0.;
  for(int i=0;i<3;i++){
    float e=float(i);
    float x0=-1.44+1.16*e+.912*t;
    float y0=.55+.19*cos(e*2.6+4.72*t);
    float l=bell((u-x0)/.236)*bell((phi-y0)/.27);
    glow+=l;
  }
  float light=powr(max(.0,luma(c)),1.29);
  c*=1.+m*(.67*glow-.13+.13*sin(9.37*k+4.*u));
  c=glint(c,m*light*glow*2.98,float3(1.,.807,.597));
  float3 flare=float3(1.,.8,.61);
  // A reflected pinspot, constrained to the path of an actual bright tile in the plate.
  for(int j=0;j<3;j++){
    float2 pt=j==0?float2(193.,231.):j==1?float2(460.,237.):float2(553.,322.);
    float dz=sqrt(max(0.,sq(radius)-sq(pt.x-352.)-sq(pt.y-135.-radius)));
    pt.x=352.+(pt.x-352.)*cos(angle)-dz*sin(angle);
    float env=bell((f-(j==0?1.:j==1?11.:19.))/2.04);
    float beam=lens(q,pt,float2(25.,26.))*.6+lens(q,pt,float2(86.,1.6))*.46+lens(q,pt,float2(1.32,55.))*.54;
    c=glint(c,env*beam,flare);
  }
 }
}
// Night from the upper observation deck. Triangulated glass remains rigid in projection.
if(a==385){
 float z=.834+.112*s;
 float2 q=(p-float2(352.,142.))*z+float2(353.-4.*s,121.+14.*s);
 float top=115.+arc(q.x-350.,394.);
 float cap=ramp(top-3.,top+7.,q.y);
 float tower=ramp(100.,75.,abs(q.x-352.));
 float2 background=q;
 float water=ramp(123.,148.,q.y)*ramp(256.,183.,q.x);
 if(q.x<200.&&q.y<218.){
   float2 d=q-float2(66.,148.);
   float boat=ramp(2.25,1.3,length(d/float2(36.,14.)));
   background+=float2(-13.*s,-3.*sin(t*3.1))*boat;
   background.y+=water*1.11*swell(q*float2(.06,.6),t)*(1.-boat);
 }
 float front=max(tower,cap);
 background=mix(background,q,max(ramp(top-59.,top-15.,q.y),ramp(131.,90.,abs(q.x-352.))));
 float3 pearl=tex(src,q);
 float3 bund=tex(src,background);
 float hot=ramp(.49,.87,pearl.r)*ramp(.11,.48,pearl.r-pearl.g);
 float pulse=bell((q.x-114.-418.*s-.26*q.y)/79.);
 float ignite=ramp(8.,13.,f);
 pearl*=1.-(.21-.22*ignite)*cap;
 pearl=glint(pearl,(.54*pulse+.17*ignite)*hot,float3(1.,.211,.366));
 pearl=glint(pearl,.34*bell((f-12.)/2.9)*ramp(.51,.96,luma(pearl)),float3(1.,.764,.577));
 c=mix(bund,pearl,front);
 c*=.94+.06*ignite;
}
