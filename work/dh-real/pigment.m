// A granite pestle seen from slightly above the mortar. The leading lip obscures the foot.
if(a==229){
 float2 q=(p-float2(352.,191.))*(.927-.091*s)+float2(346.-6.*s,175.+9.*s);
 float3 scene=tex(src,q);
 float front=326.-.000415*sq(q.x-351.);
 float back=177.+.00031*sq(q.x-329.);
 float amount=ramp(back+27.,back+62.,q.y)*ramp(front+1.,front-4.,q.y);
 float x=q.x-352.;
 float inside=amount*bell(x/227.);
 float shake=exp(-.177*f)*sin(f*1.472-.50);
 float angle=-.582+.11*cos(.54*f);
 float stroke=2.6*shake+9.2*cos(f*1.52);
 float2 root=float2(348.+19.*sin(f*.556)-32.*s,313.+stroke);
 float2 d=rot(q-root,angle);
 float Y=-d.y;
 float rad=57.+15.*bell((Y-21.)/66.)-10.*ramp(88.,286.,Y);
 float X=d.x/rad;
 float m=ramp(1.012,.990,abs(X))*ramp(front+.28,front-1.15,q.y);
 float center=315.+.00068*sq(q.x-353.)-17.*s;
 float grains=ramp(center-8.,center+1.,q.y+6.*noise(q*.12))*inside;
 float3 color=tex(aux,float2(308.+.72*x+5.*s,224.+.63*(q.y-center)));
 scene=mix(scene,color*.67,grains);
 scene*=1.-.59*lens(q,root-float2(57.,-6.),float2(110.,69.))*amount;
 if(m>0.){
   float z=sqrt(max(.00001,1.-X*X));
   float3 N=normalize(float3(X,-.18*bell((Y-51.)/70.),z));
   float2 uvRock=float2(asin(clamp(X,-1.,1.))*88.+4.*sin(t*7.),Y);
   float salt=air(uvRock*.131)+.21*(noise(uvRock*.91)-.5);
   float pit=ramp(.31,.087,salt);
   float coarse=air(uvRock*.028);
   float stain=air(uvRock*.026+12.);
   float3 albedo=mix(float3(.23,.193,.157),float3(.69,.61,.519),.29*coarse+.75*salt);
   albedo*=1.-.42*pit;
   albedo=mix(albedo,float3(.66,.296,.065),ramp(.55,.76,stain)*.25*ramp(141.,44.,Y));
   float3 L=normalize(float3(.906,-.32,.31));
   float lam=clamp(dot(L,N)+.15*(salt-.4),0.,1.);
   float3 stone=albedo*(.27+1.23*lam)*float3(1.18,1.,.84);
   stone*=.54+.46*ramp(-5.,83.,Y);
   stone+=float3(1.,.681,.316)*(.039+.14*salt)*powr(saturate(X),12.);
   stone+=float3(.51,.433,.398)*.061*powr(saturate(-X),5.);
   scene=mix(scene,stone,m);
 }
 float2 spark=q-root+float2(5.,29.);
 float dust=air(float2(spark.x*.021-t*.86,spark.y*.024+3.*t));
 float smoke=lens(spark,float2(23.*s,-57.*s),float2(134.*s+46.,73.*s+13.));
 c=mix(scene,float3(.86,.508,.226),smoke*dust*.67*ramp(front,front-8.,q.y));
}
// Ballistic coarse grains land first; the finest powder hangs in the light.
if(a==243||a==252||a==260||a==269){
 float yl=a==243?161.:a==252?155.:a==260?148.:146.;
 float2 center=float2(352.,yl);
 float2 q=(p-float2(352.,182.-7.*s))*(.792-.041*s)+center+float2(7.*s,2.6*exp(-.32*f)*sin(f*1.7));
 float lvl=yl+.000827*sq(q.x-344.)+.68*sin(.177*q.x);
 float h=lvl-q.y;
 float3 gold=float3(1.,.58,.159);
 float3 tint=a==243?gold:a==252?float3(1.,.19,.071):a==260?float3(.14,.88,.687):float3(.143,.337,1.);
 c=tex(src,q);
 float2 wind=float2(q.x*.014-1.03*t,q.y*.025+3.52*t);
 float fine=air(wind+.054*float2(sin(14.*t+q.y*.04),cos(8.*t+q.x*.04))+a*.31);
 float veil=ramp(-26.,-2.,h)*bell(h/(20.+82.*s))*ramp(.29,.74,fine)*bell((q.x-361.)/247.);
 float burst=ramp(-.3,2.,f)*ramp(13.,5.,f);
 c=mix(c,tint,.31*veil*burst);
 float glare=bell((q.x-501.+105.*s)/123.)*ramp(.06,.43,luma(c));
 c=glint(c,(.31*glare+.112*bell(h/23.))*(1.-.83*s),tint+.19);
 c*=.956+.068*exp(-.38*f);
}
// The azurite spiral keeps spinning inside the porcelain, with the rim in sharp focus.
if(a==279){
 float2 q=(p-float2(352.,178.))*(.787+.062*s)+float2(349.+18.*s,141.+4.*s);
 float2 sl=float2(1.,.655);
 float2 d=(q-float2(285.,331.))/sl;
 float radius=length(d);
 float liquid=ramp(170.,215.,q.y-.0013*sq(q.x-356.));
 float2 flow=rot(d,-1.776*t*bell(radius/198.))*sl+float2(285.,331.);
 float2 drift=liquid*(flow-q)*ramp(394.,378.,flow.y);
 c=tex(src,q+drift);
 c*=1.+liquid*.092*sin(.081*radius+9.*t);
 c=glint(c,.36*bell((q.x-239.-135.*s)/45.)*bell((q.y-124.-.00088*sq(q.x-356.))/7.),float3(1.,.91,.74));
}
if(a==291){
 float z=.744-.044*s;
 float2 q=(p-float2(352.,178.))*z+float2(276.+6.*s,176.+22.*s);
 float lift=ramp(4.,13.,f);
 float2 delta=float2(5.*s+13.*lift,-25.*lift);
 float2 hit=float2(331.,234.);
 float2 srcBrush=rot(q-hit-delta,-.039*s)+hit;
 float2 v0=(q-hit)/float2(1.,.366);
 float r=length(v0);
 float base=brushCover(q,22.);
 float2 from=q;
 float surface=ramp(229.,244.,q.y-.00082*sq(q.x-344.));
 from.x-=delta.x*surface*ramp(113.,24.,abs(q.x-341.))*ramp(320.,253.,q.y);
 from.y-=surface*lift*4.*ramp(85.,20.,abs(q.x-337.));
 from.y+=surface*.99*sin(r*.14-14.3*t)*exp(-.0028*r);
 float3 china=tex(src,from);
 if(base>0.){
   float3 background=mix(tex(src,float2(249.,q.y)),tex(src,float2(490.,q.y)),ramp(247.,491.,q.x));
   float2 left=float2(q.x-85.,q.y+.00039*(sq(q.x-440.)-sq(q.x-355.)));
   float3 behind=tex(src,left);
   behind=mix(behind,background,ramp(179.,171.,q.y));
   float2 width=bristle(q.y);
   float feather=ramp(-18.,-2.,min(q.x-width.x,width.y-q.x));
   china=mix(china,behind,base*feather*ramp(238.,229.,q.y));
 }
 float phase=r-257.*t;
 float wave=sin(phase*.156)*bell(phase/58.)*exp(-2.4*t);
 china*=1.+.285*wave*surface;
 china=glint(china,.254*sq(max(.0,wave))*surface,float3(.79,.89,1.));
 float3 brush=tex(src,srcBrush);
 float alpha=brushCover(srcBrush,-.76);
 c=mix(china,brush,alpha);
 float2 end=hit+delta;
 float drop=length((q-end-float2(0.,1.4))/float2(3.76,5.17));
 if(drop<1.23){
   float3 wet=float3(.016,.059,.194)+float3(.68,.85,1.)*lens(q-end,float2(-1.27,-.67),float2(1.3,.87));
   c=mix(c,wet,ramp(1.21,.77,drop)*ramp(2.,6.,f));
 }
}
