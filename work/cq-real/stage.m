// Bamboo chair and palm-leaf fan: a moving foreground occluder attached to a pivot below the frame.
if(a==224){
 float2 seat=(p-float2(352,185))*(.96-.051*s)+float2(344.+17.*s,181.);
 float3 room=tex(aux,seat);
 float beam=bell((p.x-164.-72.*t)/116.)*.28;
 float phase=air(p*.012+float2(t*.17,t*.28));
 room=glint(room,beam*(.68+phase),float3(1,.63,.32));
 c=room;
 for(int j=0;j<34;j++){
  float k=float(j),u=dice(float2(k,5.8)),r=dice(float2(k,2.1));
  float2 center=float2(20.+r*640.+14.*sin(t+17*u),416.*u-t*(8.+17.*r));
  float dust=lens(p,center,float2(.47+2.3*sq(r)));
  c+=float3(.75,.53,.27)*dust*(beam+.04)*(.57+.43*cos(5.*t+u*6.));
 }
 float3 acc=0.;
 for(int j=-2;j<=2;j++){
  float fi=f+float(j)*.115;
  float enter=ramp(3.,10.,fi);
  float lower=ramp(10.,17.,fi);
  float up=ramp(16.,22.,fi);
  float curve=enter-.322*lower+.352*up-.051*ramp(23.,31.,fi);
  float wobble=.195*(1.-enter)-.046*enter+.157*lower-.118*up-.067*ramp(22.,36.,fi);
  float2 focus=float2(352.+20.*(1.-s),788.);
  float2 z=p-focus;
  float tilt=.87-.72*curve;
  z.y/=cos(tilt);
  z=rot(z,-wobble);
  float2 leaf=z*.768+float2(352.,637.-192.*(1.-curve));
  float rim=175.+arc(leaf.x-353.,565.);
  float alpha=ramp(rim-1.9,rim+1.4,leaf.y);
  float3 mat=tex(src,leaf);
  float cord=ramp(.052,.21,mat.r-mat.g)*ramp(.2,.05,mat.g);
  alpha=max(alpha,cord*bell((leaf.y-rim)/7.));
  float sheen=bell((leaf.x-152.-220.*s+201.*(1.-curve))/141.);
  mat*=.79+.14*curve+.113*sheen;
  mat=glint(mat,.154*sheen*curve,float3(.91,.49,.22));
  acc+=mix(c,mat,alpha)*.20;
 }
 c=acc;
}
// Short, accelerating changes of flavour keep the hot edge of the arc close to the same screen position.
if(a>=257&&a<=290){
 float h= a==257 ? 172. : a==268 ? 166. : a==277 ? 177. : a==284 ? 179. : 182.;
 float u=(float(a)+f-257.)/51.;
 float depth=a==257?.932:a==268?.884:a==277?.916:a==284?.912:.903;
 float2 q=(p-float2(352.,191.))*(depth-.050*s)+float2(352.+(s-.5)*27.,h-2.5*s);
 float2 far=q;
 float2 vq=q*float2(.012,.009)+float2(-.19*t,1.92*t);
 float mist=air(vq+float2(4.*air(vq),.87));
 float cook=ramp(180.,126.,q.y)*(a==290?1.:a==277?ramp(261.,376.,q.x):0.);
 far.x+=cook*(17.*(mist-.5)+4.*sin(q.y*.04-t*4.));
 far.y+=cook*(50.*t-4.);
 float3 bg=tex(src,far); if(a==284)bg*=1.-.38*ramp(218.,114.,q.y);
 c=bg;
 if(a>=277){
  float steam=air(vq*.53+float2(mist*1.9,1.02*t));
  float density=ramp(.48,.86,steam*.6+.4*mist);
  float plume=(.74+.3*cos(p.x*.039+3.*u+mist*4.))*lens(p,float2(371.,162.),float2(234.,133.));
  c=glint(c,.51*density*plume,float3(1.,.88,.69));
 }
 float band=bell((q.x-289.-371.*u)/130.);
 c=glint(c,.254*band*ramp(.42,.86,c.r)*ramp(125.,174.,p.y),float3(1,.74,.46));
 if(a==290){
   float impact=bell((f-.55)/1.5)+.88*bell((f-11.45)/1.4);
   // Convection fields behind the copper dividers.
   float2 q1=q*float2(.062,.111);
   float2 current=float2(swell(q1,t*2.),swell(q1.yx+7.,t*2.6));
   float mask=ramp(230.,268.,q.y)*ramp(.08,.44,abs(c.r-c.g));
   float3 boil=tex(src,q+current*float2(3.4,4.6));
   c=mix(c,boil,mask);
   c+=mask*(current.x*.15+impact*.126)*float3(1.,.50,.15);
   float shine=ramp(.9,.98,boil.r)*ramp(.48,.84,boil.g);
   c=glint(c,shine*mask*.9,float3(1,.88,.67));
   for(int j=0;j<43;j++){
    float k=float(j);
    float r0=dice(float2(k,3)),r1=dice(float2(k,9)),r2=dice(float2(k,11));
    float dt=(f-(j<22?0.:11.)-r0*1.8)/25.;
    if(dt<0.||dt>.385)continue;
    float2 vel=float2((r1-.5)*394.,-268.-488.*r2);
    float2 sp=float2((j<22?212.:494.)+145.*(r0-.5),277.+32.*r2);
    float2 delta=p-sp-dt*vel-float2(0,2090.*dt*dt);
    if(abs(delta.x)>12.||abs(delta.y)>12.)continue;
    vel.y+=4180.*dt;float2 n=normalize(vel);
    float2 o=float2(dot(n,delta),dot(n.yx*float2(-1,1),delta));
    float R=1.+3.6*sq(r0);
    float2 z=o/float2(R+length(vel)*.0035,R);
    float bead=ramp(1.13,.65,length(z));
    float gold=bell((z.x+.16)/.46)*bell((z.y+.39)/.29);
    c=mix(c,float3(.78,.19,.035)+gold*float3(.53,.8,.56),bead*ramp(.37,.205,dt));
   }
 }
}
if(a==309){
 float dt=max(f-3.,0.);
 float hit=sin(dt*2.82)*exp(-dt*.42);
 float2 q=(p-float2(352.,191.))*(.966-.017*s)+float2(356.-5.*s,179.+2.*hit);
 c=tex(src,q);
 float light=bell((f-3.26)/1.63);
 c=glint(c,.35*light*bell((p.x-510.)/154.)*ramp(128.,226.,p.y),float3(1,.61,.20));
 // The red felt beater with its own shutter exposure, extracted from the previous 3D performance.
 float d=abs(f-3.);
 float2 center=float2(536.+22.82*powr(d,1.72),329.+18.78*powr(d,1.72));

 float4 mallet=aux.sample(lin,uv);
 c*=1.-.46*lens(p,center+float2(-8.,12.),float2(66,53));
 c=c*(1.-mallet.a)+mallet.rgb;
}
