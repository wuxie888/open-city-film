float3 sun=float3(1.,.909,.713),white=float3(.944,.992,1.03);
// Impact on a convex liquid surface. Two drops, followed by a capillary wave.
if(a==0){
 float z=.975-.251*s;
 float2 q=(p-float2(352.,153.))*z+float2(334.+14.*s,158.);
 float age=t-.8;float dist=length((q-float2(352.,154.))*float2(1.,2.9));
 float m=bell((dist-597.*age)/96.)*ramp(-.02,.05,age);
 float theta=(dist-598.*age)*.127;
 float2 no=float2(cos(theta)*sign(q.x-352.),sin(theta))*m;
 float2 d=q-float2(351.,623.);
 float r=sqrt(max(0.,sq(474.)-dot(d,d)));
 float2 refr=float2((s-.57)*r*.249,0.);
 c=tex(src,q+no*6.+refr*ramp(466.,434.,length(d))*ramp(315.,291.,q.y));
 c=glint(c,.27*m*sq(cos(theta)),white);
 if(f<=20.)c=globe(src,c,q,float2(352.+23.*age,151.+581.*age+172.*sq(age)),float2(10.9,14.),white);
 if(f<=9.)c=globe(src,c,q,float2(198.-.91*(f-9.),176.+23.*(f-9.)),float2(4.6,6.),white);
 if(age>.0)c=globe(src,c,q,float2(352.+56.*age,151.-270.*age+741.*age*age),float2(7.,8.),white);
}
if(a==32){
 float2 q=(p-float2(350.,190.))*(.78+.19*s)+float2(388.-36.*s,194.);
 c=tide(src,q,t,331.,.77);
 float haze=steam(q,.28*t,31.)*ramp(198.,122.,q.y);
 c=glint(c,.208*haze,white);
}
// The canopy turns around its shaft. Project the different radii on tilted ellipses.
if(a==63){
 float2 q=(p-float2(352.,151.))*(.89-.112*s)+float2(345.+13.*s,149.);
 float2 center=float2(352.,135.);
 float2 d=q-center;
 float h=1.19*sqrt(max(0.,sq(1.44*max(0.,d.y+11.)+35.)-.147*sq(d.x)));
 float phi=.598*(s-.49);
 float2 at=center+float2(d.x*cos(phi)+h*sin(phi),d.y);
 float shell=ramp(139.+.00092*sq(d.x),166.+.00092*sq(d.x),q.y);
 float bound=ramp(1.,35.,min(at.x,704.-at.x));
 c=mix(tex(src,q),tex(src,at),shell*bound);
 c=glint(c,.48*bell((q.x-522.+343.*s)/39.)*shell*ramp(.59,.94,c.g),white);
}
if(a==95){
 float2 q=rot((p-float2(352.,171.))*(.831+.066*s),.051*(s-.54))+float2(326.+31.*s,168.+10.*s);
 float2 ledge=q-float2(151.,289.);
 float m=ramp(1.14,.78,length((ledge-float2(0.,11.))/float2(27.,25.)))*ramp(270.,283.,q.y);
 float3 clean=tex(src,float2(q.x+36.,q.y+52.));
 c=mix(tex(src,q),clean,m*ramp(3.,8.,f));
 for(int k=0;k<4;k++){
  float e=f-(k==0?9.:k==1?13.:k==2?16.:19.);
  float2 pt=k==0?float2(151.,294.):k==1?float2(367.,270.):k==2?float2(448.,273.):float2(520.,271.);
  pt.y+=1.41*sq(max(0.,e))+.46*e;
  if(e>-4.&&e<11.)c=globe(src,c,q,pt,float2(k==0?16.:7.,k==0?20.:10.)*ramp(-4.,0.,e),white);
 }
}
// Separate the moving cyclist from the plane of the bank. Reflect in moving water.
if(a==119){
 float2 q=(p-198.)*.834+float2(180.+49.*s,199.);
 float h=ramp(198.,245.,q.y);
 q.x+=sin(q.y*.038+t*4.)*1.6*ramp(236.,127.,q.y);
 float tx=(s-.5)*155.;
 float2 bike=q-float2(tx,.00069*sq(tx));
 float2 b=bike-float2(350.,231.);
 float3 airbg=tex(src,float2(q.x-55.,q.y));
 float mask=ramp(37.,21.,abs(q.x-350.))*ramp(207.,214.,q.y)*ramp(253.,249.,q.y);
 float3 base=tide(src,q,t,295.,.83);
 c=mix(base,airbg,mask);
 float rider=ramp(25.,19.,abs(b.x))*ramp(200.,214.,bike.y)*ramp(253.,250.,bike.y);
 float3 cyc=tex(src,bike);
 rider*=ramp(.614,.322,luma(cyc));
 c=mix(c,cyc,rider);
 c=glint(c,.13*bell((q.x-197.-292.*s)/115.)*ramp(.37,.79,c.g),sun);
}
if(a==150||a==160||a==171){
 float2 q=rot((p-352.*float2(1.,.5))*(.868-.091*s),.048*(s-.42))+float2(328.+38.*s,179.);
 c=tex(src,q);
 float high=a==150?178.:a==160?199.:158.;
 float h=high+.00068*sq(q.x-350.);
 float l=bell((q.x-185.-394.*s)/75.)*ramp(.55,.92,c.g)*ramp(68.,114.,q.y);
 c=glint(c,l*.96,sun);
 if(a==171){
  float dx=21.+196.*s*s;
  float y=162.+.000624*dx*dx;
  c=globe(src,c,q,float2(352.+dx,y),float2(14.,12.),white);
  c=globe(src,c,q,float2(346.+dx*.75,y-6.),float2(4.,4.),white);
 }
}
if(a==192){
 float2 q=(p-float2(352.,161.))*.732+float2(313.+109.*s,168.+23.*s);
 q.y+=sin(q.x*.016+6.*t)*13.;
 c=tide(src,q,t*1.27,0.,1.28);
 float w=air(q*float2(.018,.052)+t*.961);
 c=glint(c,.48*bell((w-.47)/.051)*ramp(.38,.95,c.r),sun);
}
if(a==215){
 float ring=sin(t*39.)*exp(-t*4.2);
 float2 q=rot((p-float2(352.,141.))*(.81+.109*s),-.058*cos(4.56*t))+float2(351.,141.+ring*2.1);
 c=tex(src,q);
 float shaft=bell((q.x-205.-354.*s)/122.)*ramp(.145,.537,c.r);
 c=glint(c,.7*shaft+.27*steam(q,t,11.)*bell((q.x-586.+38.*s)/91.),sun);
}
if(a==236){
 float2 q=(p-float2(352.,193.))*(.953-.161*s)+float2(351.+33.*s,191.);
 float hedge=ramp(.017,.177,tex(src,q).g-tex(src,q).b);
 float off=sin(t*8.+q.x*.036+.92*sin(q.y*.094))*2.48*hedge;
 c=tex(src,q+float2(off,off*.58));
 c=glint(c,.39*steam(q,.44*t,97.)*(1.-hedge)+.44*hedge*bell((q.x-689.+747.*s)/138.)*c.g,sun);
}
if(a==272){
 float2 q=rot((p-float2(352.,143.))*(.851-.176*s),.108*sin(4.*t-.8))+float2(349.+37.*s,167.+57.*s*s);
 float3 base=tex(src,q);
 float mask=ramp(1.36,.79,length((q-float2(361.,171.))/float2(21.,16.)));
 float3 clean=tex(src,float2(q.x-42.,q.y+4.));
 float age=max(.0,f-3.);
 float dx=.322*age*age;
 float y=170.+.00092*sq(dx)+1.96*sq(max(.0,f-18.));
 c=mix(base,clean,mask);
 c=globe(src,c,q,float2(361.+dx,y),float2(19.,14.+.33*max(.0,f-16.)),white);
 c=glint(c,.48*bell((q.x-201.-326.*s)/54.)*ramp(.79,.99,c.g),sun);
}
if(a==303){
 float2 q=(p-float2(352.,162.))*(.878+.099*s)+float2(339.+14.*s,151.+11.*s);
 c=tex(src,q);
 for(int i=0;i<67;i++){
   float n=float(i),k=dice(float2(n,1.2)),x=dice(float2(n,3.7)),m=dice(float2(n,13.));
   float age=t-.22*k-.245*m;
   float2 d=q-float2(153.+373.*x+(x-.46)*154.*age,312.+age*(937.*age-681.-317.*k)+m*27.);
   if(age<0.||abs(d.x)>32.||abs(d.y)>32.)continue;
   float2 b=rot(d,n+age*(11.+17.*m)); b.y-=.005*sq(b.x);
   float r=length(b/float2(14.+11.*k,1.3+2.3*abs(sin(17.*age+n))));
   float3 leaf=tex(src,float2(198.+337.*k+b.x,318.+62.*x+b.y));
   leaf=float3(.61,.663,.121)*(.41+leaf.g*.8+.09*b.y);
   c=mix(c,leaf,ramp(1.42,.74,r)*ramp(324.,292.,q.y)*ramp(0.,.07,age));
 }
 c=glint(c,.231*steam(q,t*1.61,4.)*bell((q.x-393.)/234.),sun);
}
if(a==332){
 float2 q=(p-float2(352.,155.))*(.823-.118*s)+float2(362.-22.*s,169.+54.*s);
 float r=length((q-float2(384.,289.))*float2(.67,1.9));
 float wave=bell((r-147.*t)/36.)*sin((r-147.*t)*.285);
 q.y+=6.*wave*ramp(182.,255.,q.y);
 c=tide(src,q,t,214.,.48);
 c=glint(c,.282*steam(q,t,31.)*bell((q.x-355.)/129.)+.13*max(.0,wave),sun);
}
if(a==357){
 float2 q=rot((p-D*.5)*.791,.113*(s-.5))+float2(391.-64.*s,183.);
 c=tex(src,q);
 c=glint(c,1.32*bell((q.x-201.-404.*s+.42*(q.y-225.))/72.)*ramp(.21,.89,c.r),sun);
}
if(a==369){
 float2 q=(p-float2(352.,161.))*.812+float2(355.,148.);
 float2 o=float2(349.,739.);
 float2 b=q-o;float r=length(b);
 float ang=atan2(b.x,-b.y);
 float3 result=0.;
 for(int j=0;j<7;j++){
  float k=ramp(-1.,11.,f+.052*(float(j)-3.));
  float frac=.177+.823*k;
  float u=(ang+.14*(1.-k))/frac;
  float3 bg=bokeh(src,float2(93.+q.x*.39,61.+61.*sin(.009*q.y-.95)),13.);
  float3 fan=tex(src,o+float2(sin(u),-cos(u))*r);
  float edge=ramp(.604,.597,abs(u))*ramp(615.,602.,r);
  float fold=sin(81.*u);
  fan*=1.+.32*(1.-k)*fold;
  result+=mix(bg,fan,edge);
 }
 c=result/7.;
}
if(a==386){
 float blend=ramp(10.,17.,f);
 float z=.87-.335*ramp(0.,16.,f);
 float2 q=(p-float2(301.,342.))*z+float2(313.,346.+19.*s);
 c=tex(src,q);
 c=glint(c,.41*bell((q.x-143.-516.*s)/77.),sun);
}
if(a==403){
 float k=(1.-exp(-2.97*s))/.9487;
 float z=.727+.258*k;
 float2 q=(p-float2(352.,213.))*z+float2(245.+108.*k,175.+40.*k);
 float shift=48.*s-22.;
 float2 b=q-float2(shift,.68*sin(3.91*t));
 float boat=ramp(252.,260.,b.y)*ramp(285.,278.,b.y)*ramp(166.,177.,b.x)*ramp(270.,261.,b.x);
 float3 still=tide(aux,q,t,252.,.51);
 float m=ramp(255.,260.,q.y)*ramp(288.,279.,q.y)*ramp(161.,174.,q.x)*ramp(276.,264.,q.x);
 float3 patch=tide(aux,q+float2(135.,0.),t,254.,.61);
 c=mix(still,patch,m);
 float3 ship=tide(aux,b,t*.61,279.,.26);
 float opacity=ramp(.58,.31,luma(ship))*boat;
 c=mix(c,ship,opacity);
 float2 reflected=q-float2(shift,0.);
 float wake=bell((q.y-283.-.08*(211.-reflected.x))/4.)*ramp(46.,171.,reflected.x)*ramp(206.,194.,reflected.x);
 c=glint(c,wake*.42*noise(float2(reflected.x*.31+t*3.,q.y*.967)),sun);
 float a1=1.-.29*ramp(320.,396.,p.y)*bell((f-14.)/12.);
 c=mix(tide(src,float2(351.,213.)+(p-float2(352.,220.))*.917,t,155.,1.),c,a1);
 c=glint(c,.148*bell((q.x-92.)/106.)*(1.-s),sun);
}
