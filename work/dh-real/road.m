// Brass bell. Its pivot is the knot, the far side stays with the moving animal.
if(a==127){
 float angle=(-.202*cos(f*.389)+.011*sin(1.57*f))*exp(-.051*f);
 float bob=4.*cos(.43*f-.1)+2.*sin(f*.19);
 float2 pivot=float2(355.,80.);
 float2 q=(p-float2(352.,187.))*(.746-.032*s)+float2(351.+3.*sin(.39*f),168.+bob);
 float2 b=rot(q-pivot,angle)+pivot;
 float crest=165.+arc(b.x-355.,435.);
 float eye=length((b-float2(355.,126.))/float2(109.,88.));
 float region=max(ramp(crest-48.,crest-7.,b.y),ramp(1.45,.94,eye));
 float2 bg=q+float2(26.*(s-.47),4.*sin(f*.27-.31));
 float2 ground=mix(bg,b,region);
 // The envelope also guards the silhouette it occupied at rest.
 ground=mix(ground,b,max(ramp(129.,161.,bg.y),ramp(146.,107.,abs(bg.x-355.))));
 c=tex(src,ground);
 float m=ramp(crest-8.,crest+8.,b.y);
 float3 bronze=float3(1.,.659,.24);
 float2 N=(b-float2(352.,596.))/432.;
 float rotL=angle*.91+.16;
 float hot=bell((N.x-.32+rotL)/.105);
 float fire=bell((f-.3)/1.37)+.75*bell((f-8.)/1.95)+.31*bell((f-13.)/1.5);
 c*=1.-m*(.14+.13*sin(.29*f-1.5));
 c=glint(c,(.61+.29*fire)*hot*m*(.79*c.r+.08),bronze);
 c=glint(c,.99*fire*lens(b,float2(505.,291.),float2(77.,56.)),bronze);
 c=glint(c,fire*ramp(.55,.98,c.r)*.42*region,float3(1.,.82,.51));
}
// Four strings clamped at the bridge. Fundamental plus an upper partial.
// Integrate the moving strings through the virtual shutter.
if(a==148){
 float z=.865-.113*s;
 float2 q=(p-float2(352.,166.))*z+float2(355.+6.*s,161.+33.*s);
 float paths[4]={298.,336.,372.,409.};
 float tops[4]={334.,345.,355.,366.};
 float3 sum=0.;
 float u=ramp(2.,263.,q.y);
 float attack=exp(-2.8*t);
 for(int j=0;j<9;j++){
  float d=0.,T=t+float(j-4)*.00152;
  for(int k=0;k<4;k++){
   float center=mix(tops[k],paths[k],q.y/266.);
   float pluck=(k==0?6.9:k==1?1.86:.8)*attack;
   float phase=89.*T+float(k)*.73;
   float lengthNorm=clamp((266.-q.y)/409.,0.,1.);
   float wave=sin(3.1416*lengthNorm)*cos(phase)+.22*sin(6.2832*lengthNorm)*sin(phase*2.11+.43);
   float move=wave*pluck;
   d+=ramp(13.,4.,abs(q.x-center-move))*move;
  }
  sum+=tex(src,q-float2(d,0.));
 }
 c=sum/9.;
 float hit=bell((q.y-245.+163.*s)/68.);
 float glisten=bell((q.x-253.-213.*s)/48.);
 c=glint(c,hit*.24*glisten+.45*glisten*ramp(.60,.93,c.r),float3(1.,.78,.45));
 c*=1.-.32*lens(p,float2(351.,56.),float2(107.,65.));
}
if(a==175){
 // Perspective back from the near eaves to reveal the cliff at Mogao.
 float glide=1.-powr(1.-s,1.52);
 float2 q=(p-float2(352.,199.))*(.735+.168*glide)+float2(355.-4.*glide,217.-35.*glide);
 float m=ramp(.09,.48,(q.y-132.)/251.);
 float2 upper=float2(352.,180.)+(q-float2(352.,180.))*(1.+.081*(1.-s));
 float2 nearPt=mix(upper,q,m);
 c=tex(src,nearPt);
 float sky=ramp(.13,.42,c.b-c.r);
 float noon=bell((q.x-91.-365.*s)/158.);
 c*=1.+.148*noon*ramp(196.,297.,q.y);
 c=glint(c,.18*noon*(1.-sky)*ramp(.31,.77,c.r),float3(1.,.686,.421));
 c=glint(c,lens(p,float2(671.,30.),float2(278.,234.))*(.17+.16*s),float3(1.,.74,.42));
}
// Return view from inside the grotto. The lintel starts to occlude the ochre cliffs.
if(a==202){
 float u=sin(s*1.57079);
 float2 q=(p-float2(352.,190.))*(.742+.207*u)+float2(348.+8.*s,202.-9.*u);
 float ceiling=198.+.00118*sq(q.x-339.);
 float depth=ramp(ceiling+26.,ceiling+69.,q.y)*ramp(249.,173.,abs(q.x-333.));
 float2 exterior=q+float2(-8.+10.*s,3.4*cos(3.1*s));
 float3 ceilingCol=tex(src,q);
 float3 vista=tex(src,mix(q,exterior,depth));
 float3 warm=float3(1.,.59,.238);
 c=vista;
 float beam=lens(p,float2(674.-s*242.,306.),float2(182.,202.));
 float godray=air(float2((p.x-.49*p.y)*.012-.83*t,p.y*.0013));
 c=glint(c,beam*(.076+.26*godray),warm);
 c*=1.-.23*ramp(150.,280.,q.y)*s;
}
