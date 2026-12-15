float2 C=float2(352.,198.);
float e=ramp(0.,1.,s)*.68+.32*s;
if(a==0){
 // A low bank of cloud under the pavilion, two layers of drift, five swifts breaking cover.
 float2 q=(p-C)*(.97-.174*e)+float2(358.+55.*e,201.-15.*e);
 float3 land=tex(src,q);
 float depth=ramp(.193,.58,land.b);
 float2 bg=q+float2(12.*e,-8.*e);
 c=mix(land,tex(src,bg),depth*.48);
 float2 w=q*float2(.008,.017);
 float veil=air(w-float2(t*.74,t*.11)+steam(q*.57,.44*t,7.)*.39);
 float g=bell((q.y-159.+11.*sin(q.x*.023)+s*26.)/64.);
 float m=g*ramp(.34,.78,veil)*(.19+.52*depth);
 c=mix(c,float3(.767,.811,.847),m);
 float low=air(q*.013+t*float2(.46,.29));
 c=mix(c,float3(.69,.79,.83),.34*bell((q.y-338.+48.*s)/39.)*ramp(.48,.81,low));
 for(int j=0;j<6;++j){
  float n=j;
  float2 b=float2(95.+n*35.+t*161.+19.*sin(n*4.7),189.-49.*t-16.*sin(n*6.94)+8.*sin(t*4.+n));
  float2 d=(q-b)/(.46+.13*sin(n*3.6));
  if(length(d)<12.)c*=1.-.66*smallbird(d,34.*t+n*2.54,.26*sin(t*4.+n),.63);
 }
}
if(a==47){
 // Capillary wave travels both ways around the lotus bead after impact.
 float2 q=(p-C)*(.88-.16*e)+float2(332.+26.*s,201.-12.*e);
 float dt=f-11.;
 float2 h=(q-float2(356.,231.))/float2(151.,117.);
 float wet=ramp(1.14,.96,length(h))*ramp(261.,238.,q.y);
 float r=length((q-float2(416.,123.))*float2(.87,1.));
 float wave=dt<0.?0.:exp(-dt*.099)*sin(r*.149-dt*1.94)*bell((r-dt*9.2)/43.);
 float2 rayUV=q+wet*float2(wave*4.,wave*13.+1.37*sin(t*5.+h.x));
 c=tex(src,rayUV);
 c=glint(c,max(.0,wave)*wet*.44,mist);
 if(dt<.81)c=drop(src,c,q,float2(416.,124.+dt*20.+.51*dt*dt),float2(11.5,13.8)*ramp(.85,-.31,dt));
 c=halo(c,q-float2(209.,233.),1.47*bell((f-22.)/4.2));
 c=halo(c,q-float2(452.,141.),.69*bell((f-12.)/1.51));
}
if(a==80){
 float2 q=(p-C)*(.83+.089*s)+float2(311.+63.*s,198.);
 float edge=173.+.00047*sq(q.x-353.);
 c=tex(src,q);
 c=ray(c,q,127.+386.*s,84.,.68);
 c=drop(src,c,q,float2(492.+7.*s,188.+118.*s*s),float2(5.,6.1));
 c=drop(src,c,q,float2(273.-5.*s,218.+147.*s*s),float2(6.1,7.3));
 c=glint(c,.17*steam(q,.77*t,58.)*ramp(edge,61.,q.y),mist);
}
if(a==102||a==134){
 bool ear=a==134;
 float2 q=(p-C)*(ear?.857-.125*e:.959-.151*e)+float2(ear?317.+66.*s:364.+44.*e,194.+7.*e);
 c=tex(src,q);
 float rim=ramp(.094,.42,c.r);
 float2 wedge=float2(.013*q.x-1.18*t,q.y*.006+.13*t);
 float dapple=air(wedge);
 c*=.79+.31*ramp(.39,.64,dapple);
 c=glint(c,rim*bell((q.x-(ear?230.+311.*s:230.+199.*s))/132.)*(ear?.42:.144),gold);
 if(!ear){
  c=drop(src,c,q,float2(176.+4.*t,106.+.86*sq(max(f-5.,0.))),float2(2.,3.4));
  c=glint(c,.17*lens(q,float2(89.+211.*s,88.),float2(118.,71.)),gold);
 }else{
  c=halo(c,q-float2(451.,151.),.78*bell((f-16.)/5.));
 }
}
if(a==161||a==183||a==199){
 bool mask=a==199;
 float2 q=rot((p-C)*(mask?.92-.18*e:a==161?.766+.084*e:.83-.101*e),mask?.048*(1.-e):.015*(s-.5));
 q+=mask?float2(351.,193.+21.*e):a==161?float2(285.+138.*s,196.+19.*e):float2(385.+18.*s,203.+21.*e);
 c=tex(src,q);
 float x=mask?520.-332.*s:123.+484.*s;
 c*=mask?.64+.33*ramp(.02,.5,e):.98;
 c=ray(c,q,x,mask?167.:83.,mask?.53:.73);
 if(a==183)c=drop(src,c,q,float2(115.,113.+1.46*sq(f)),float2(2.3,4.6));
 if(mask)c=halo(c,q-float2(475.-34.*s,208.),.7*bell((f-11.)/4.));
}
if(a==221){
 float dt=f<11.?f:f-11.;
 float impact=exp(-.27*dt);
 float2 q=(p-C)*(.821+.106*e)+float2(361.-13.*s,208.+impact*4.7*cos(2.9*dt));
 float r=length(q-float2(439.,397.));
 float pulse=impact*sin(2.6*dt-r*.059);
 c=tex(src,q);
 c=ray(c,q,485.-167.*e,69.,.57);
 c=glint(c,(.163+.23*pulse)*ramp(.19,.76,c.r),gold);
 c=halo(c,q-float2(355.,154.),impact*2.);
}
if(a==243){
 float2 q=(p-C)*(.89-.095*e)+float2(346.+17.*s,214.+12.*s);
 float boom=bell(fmod(f,5.)/1.51);
 c=firelight(src,q,t,182.,boom);
 c=heat(c,q,t,293.,345.,7.,.28);
}
if(a==259){
 float2 q=(p-C)*(.92-.149*e)+float2(335.+28.*s,209.+9.*e);
 c=ray(tex(src,q),q,480.-185.*s,88.,.44);
 for(int j=0;j<4;j++){
  float i=j,u=f-5.-i*2.4;
  float x=219.+i*94.+u*6.2;
  float y=165.+.0007*sq(x-361.)+(u<0.?25.*u:.81*u*u-8.*u);
  c=pepper(c,q,float2(x,y),11.+3.*sin(i*4.4),i);
 }
}
if(a==276||a==297){
 float2 q=(p-C)*(.798+.131*e)+float2(327.+44.*s,227.-24.*s);
 c=a==276?simmer(src,q,t,241.+.00051*sq(q.x-357.),222.):tex(src,q);
 c=heat(c,q,t,243.,348.,38.,.6);
 c=ray(c,q,432.-191.*s,59.,.62);
}
if(a==319){
 float2 q=(p-C)*(.916-.173*e)+float2(335.+31.*s,197.+46.*e);
 float dt=max(0.,f-11.);
 q.y+=1.56*sin(3.*dt)*exp(-dt*.33);
 c=tex(src,q);
 float3 sum=0.;
 for(int j=0;j<15;j++){
   float angle=j*2.39996;
   float2 spot=float2(cos(angle),sin(angle))*.59*sqrt((j+.5)/15.);
   sum+=tile(src,c,q+spot,f+.31*((j+.5)/15.-.5));
 }
 c=sum/15.;
 c=ray(c,q,310.+80.*s,76.,.34);
}
if(a==351||a==379){
 float2 q=(p-C)*(.891-.099*e)+float2(a==351?345.+62.*s:381.-68.*s,191.-9.*s);
 c=tex(src,q);
 if(a==351){
  c=heat(c,q,t,126.,648.,14.,.93);
  c=heat(c,q,t,196.,222.,53.,.32);
  c=ray(c,q,215.+331.*s,67.,.61);
 }else{
  c=heat(c,q,t,214.,469.,16.,.37);
  c=drop(src,c,q,float2(417.+17.*s,240.+82.*s*s),float2(4.6,6.6));
  c=ray(c,q,422.-116.*s,97.,.26);
 }
}
if(a==401){
 // Begin close behind the empty chair, pull back until the cup is revealed.
 float2 q=(p-C)*(.677+.312*e)+float2(331.+21.*e,216.-18.*e);
 float y=154.+.000603*sq(q.x-346.);
 float3 base=tex(src,q);
 float seat=ramp(y-1.,y+2.,q.y)*ramp(y+53.,y+42.,q.y);
 float shade=air(float2(.014*q.x-.29*t,.006*q.y+.11*t));
 c=base*(.834+.217*ramp(.38,.59,shade));
 c=glint(c,(.19*seat+.053)*bell((q.x-534.+281.*e)/101.),gold);
 c=heat(c,q,t,113.,649.,22.,.31);
 float pool=bell((q.y-328.)/115.)*ramp(.12,.01,abs(c.r-c.g));
 c=glint(c,.15*pool*ramp(.49,.72,air(q*float2(.034,.17)+float2(t,t))),gold);
 c=leaf(c,q,t-.58,float2(97.,-27.),26.,1.7);
 c=leaf(c,q,t-1.41,float2(490.,-18.),15.,2.91);
 c=leaf(c,q,t-2.52,float2(10.,-24.),19.,4.4);
 c=halo(c,q-float2(475.,169.),.68*bell((f-49.)/8.));
}
