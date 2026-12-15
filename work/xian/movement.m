float3 amber=float3(1.,.65,.29);
if(a==0){
 float2 q=(p-352.*float2(1.,.44))*(.74+.224*s)+float2(340.+14.*s,179.-26.*s);
 float edge=158.+.00068*sq(q.x-350.);
 float3 stone=tex(src,q);
 float3 sky=tex(src,float2(q.x,min(q.y,141.)));
 sky=flock(sky,p,t,9,33.,106.,753.,1.07,.87);
 float arch=ramp(edge-14.,edge+8.,q.y)*ramp(.77,.42,luma(stone));
 float pen=bell((q.x-63.-402.*s)/162.)*bell((q.y-edge-7.)/67.);
 c=mix(sky,glint(stone,pen*.29*ramp(.21,.57,stone.r),amber),max(arch,ramp(edge+8.,edge+19.,q.y)));
 c*=.95+.05*s;
}
if(a==31){
 float2 q=(p-float2(352,171))*(.768+.029*s)+float2(368.-31.*s,152.+3.05*sin(t*15.)+1.4*sin(t*38.));
 float2 h=q-float2(382.,790.);
 float dist=length(h),rim=533.;
 float3 base=tex(src,q);
 float2 obg=float2(352.+.59*(q.x-351.)+112.-238.*s, 126.*tanh(q.y*.0074));
 float3 bg=tex(src,obg);
 float3 behind=tex(src,float2(obg.x,122.))*.66;
 float shaft=abs(q.x-(570.-.307*(q.y-199.)));
 float3 wheel=behind;
 // Reproject the spokes at their actual radial velocities, keep fender and stay fixed.
 for(int j=-3;j<=3;j++){
  float angle=atan2(h.x,-h.y)-1.61*t+j*.003;
  float arc=abs(fract(angle*5.72+.5)-.5)/5.72*dist;
  float wire=ramp(2.25,.10,arc);
  float nipple=ramp(5.,3.2,arc)*ramp(490.,506.,dist);
  float3 steel=mix(float3(.036,.03,.025),float3(.88,.76,.56),ramp(.03,1.2,arc));
  wheel+=(mix(behind,steel,max(wire,nipple))-behind)/7.;
 }
 c=mix(bg,base,ramp(646.,641.,dist));
 c=mix(c,wheel,ramp(510.,505.,dist)*ramp(6.,13.,shaft));
 float beam=bell((q.x-192.-313.*s)/49.)*ramp(.41,.86,c.r);
 c=glint(c,beam*.84,amber);
}
if(a==52){
 float2 q=(p-float2(352,167))*(.753+.114*s)+float2(279.+112.*s,156.);
 c=tex(src,q);
 c=flock(c,p,t,8,95.,91.,291.,.51,.59);
 c=glint(c,.19*bell((q.x-410.)/126.)*bell((q.y-191.)/66.)*(1.-s),amber);
}
if(a==78){
 float2 q=(p-float2(352,188))*(.968-.155*s)+float2(342.-42.*s,176.);
 c=tex(src,q);
 float floor=195.+.00052*sq(q.x-315.);
 float mist=air(q*float2(.007,.024)+float2(t*1.57,t*.6));
 c=glint(c,bell((q.y-floor-31.)/45.)*mist*.54*bell((q.x-236.+122.*s)/221.),float3(1.,.74,.55));
 c=glint(c,.205*bell((q.x-20.-118.*s)/121.)*bell((q.y-floor)/113.),amber);
}
if(a==105){
 float2 q=(p-float2(352,174))*(.917-.196*s)+float2(335.+35.*s,176.+5.*s);
 float dust=steam(q*float2(.72,1.35)-float2(t*117.,0.),t*.49,3.1);
 c=tex(src,q);
 c=glint(c,dust*.38*bell((p.y-163.+41.*s)/43.)*bell((p.x-137.-443.*s)/186.),float3(1.,.58,.22));
}
if(a==127||a==148){
 float2 q=(p-float2(352,a==127?221.:167.))*(a==127?.876-.135*s:.717+.172*s)
   +(a==127?float2(351.,129.+40.*s):float2(266.+117.*s,145.));
 if(q.y<0.)q.y=abs(q.y)*.42;
 float3 clay=tex(src,q);
 float beam=bell((q.x+.38*q.y-155.-493.*s)/137.);
 float shade=.8+.26*beam;
 float high=ramp(.34,.82,clay.r);
 c=glint(clay*shade,beam*.38*high,amber);
}
if(a==170){
 float2 q=(p-float2(352.,142.))*(.854-.1*s)+float2(348.,126.);
 float2 h=q-float2(351.,961.);
 float radius=length(h);
 float ang=atan2(h.x,-h.y);
 // Texture the bronze ring on a rotating cylindrical wheel, repeat the original spokes.
 float3 sum=0.;
 for(int j=-2;j<=2;j++){
  float phi=ang-(.56*s-.118*s*s+.00165*j);
  float local=(fract(phi*4.39+.5)-.5)/4.39;
  float seam=1.-ramp(.093,.114,abs(local));
  float2 pos=rot(float2(0.,-radius),local)+float2(351.,961.);
  float3 spoke=tex(src,pos);
  float2 r=rot(float2(0.,-radius),.349*sin(2.9*phi))+float2(351.,961.);
  float3 bronze=tex(src,r);
  sum+=mix(spoke,bronze,ramp(716.,780.,radius));
 }
 c=sum/5.;
 float shine=bell((q.x-85.-408.*s)/69.)*ramp(.25,.76,c.r);
 c=glint(c,.86*shine,amber);
}
if(a==196){
 float2 q=(p-float2(352,132))*(.794+.146*s)+float2(356.,117.+7.*s);
 float phase=q.x*.023+.010*q.y-7.47*t;
 float roll=sin(phase)*10.6+4.7*sin(phase*1.64-.7);
 q+=float2(roll*.47,roll);
 c=tex(src,q);
 float cos0=cos(phase-.22);
 c=c*(.95+.116*cos0);
 c=glint(c,.81*ramp(.35,.74,c.g)*pow(saturate(cos0),3.),amber);
}
if(a==217){
 float2 q=(p-float2(352,133))*(.937-.22*s)+float2(333.+39.*s,121.+7.*s);
 float x=q.x;
 for(int j=0;j<4;j++){
  float h=j==0?0.:j==1?5.:j==2?8.:12.;
  float centre=286.+44.*j+(q.y-119.)*(-.132+.09*j);
  float st=ramp(118.,397.,q.y);
  float ring=f>=h?sin((f-h)*2.22+1.1)*exp(-.26*(f-h)):0.;
  x-=bell((x-centre)/11.)*ring*9.6*st;
 }
 c=tex(src,float2(x,q.y));
 c=glint(c,ramp(.69,.98,c.r)*bell((q.x-247.-242.*s)/26.)*1.13,amber);
}
if(a==232){
 // Extend the blank parchment upward so the silhouette can cross the crest.
 float2 q=(p-float2(352.,237.))*.91+float2(327.+47.*s,134.);
 float2 paper=float2(q.x,abs(q.y));
 c=tex(src,paper);
 float phase=6.283185*(f-1.)/5.75;
 float x=-49.+805.*s;
 float floor=123.+.00089*sq(x-352.);
 float2 h=rot(q-float2(x,floor-39.-4.2*abs(sin(phase*.5))),-.00142*(x-352.));
 if(abs(h.x)<88.&&h.y> -76.&&h.y<140.)c=puppet(c,h/1.035,phase);
 c*=.975+.037*noise(float2(t*4.6,3.));
}
if(a==263){
 float2 q=(p-float2(352,151))*(.93-.104*s)+float2(345.,131.+16.*s);
 float splash=ramp(5.,9.,f);
 float v=air(q*float2(.062,.046)+float2(.42,3.)*t);
 float h=ramp(74.,155.,q.y);
 float2 wobble=float2(sin(v*12.7),cos(v*17.6))*(1.36+splash*2.1)*h;
 c=tex(src,q+wobble);
 float hot=bell((q.x-369.)/147.)*ramp(87.,166.,q.y);
 float boil=air(q*.21+float2(.72,4.22)*t);
 c=glint(c,hot*splash*(.22+.45*boil+.8*ramp(.65,.88,boil)),float3(1.,.81,.44));
 // Narrow amber oil jet turns the background upside down at its edges.
 float x0=269.+.27*q.y+87.*s+1.2*sin(q.y*.116-39.*t);
 float width=16.3+1.4*sin(.092*q.y-32.*t)+4.*noise(float2(q.y*.137-t*62.,4.3));
 float u=(q.x-x0)/width;
 float end=min(151.+11.*sin(t*29.),-23.+f*18.+.56*f*f);
 float stream=ramp(1.03,.92,abs(u))*ramp(end+4.,end-8.,q.y)*ramp(19.,14.,f);
 float3 oil=tex(src,float2(x0-u*92.,172.+q.y*.33))*.58+float3(.355,.158,.037);
 oil+=float3(.95,.79,.52)*(bell((u-.62)/.19)+.49*bell((u+.77)/.115));
 oil*=.84+.19*noise(float2(u*6.,q.y*.055-t*28.));
 c=mix(c,oil,stream);
 float fog=steam(q,t*1.65,6.);
 c=glint(c,.45*fog*ramp(185.,91.,q.y)*bell((q.x-360.)/137.)*splash,float3(1.,.78,.61));
}
if(a==281||a==295||a==310){
 float2 q=(p-float2(352,a==310?182.:135.))*(a==281?.85-.092*s:.766+.116*s)
   +float2(a==281?314.+72.*s:392.-62.*s,a==281?91.:a==295?129.:155.);
 if(q.y<0.)q.y=-q.y*.38;
 float3 base=tex(src,q);
 if(a==310){
   float2 centre=float2(348.,683.);
   float2 k=(q-centre)*float2(1.,1.24);
   float2 r=rot(k,-.43*s+.193);
   float2 src0=r/float2(1.,1.24)+centre;
   float mask=ramp(647.,619.,length(k))*ramp(.17,.34,base.r)*ramp(1.,36.,min(src0.x,704.-src0.x))*ramp(394.,368.,src0.y);
   base=mix(base,tex(src,src0),mask);
 }
 float tea=steam(q*float2(1.,.83),t*1.56,2.);
 float steamMask=bell((q.x-341.)/239.)*ramp(221.,67.,q.y);
 c=glint(base,.57*bell((q.x-149.-435.*s)/84.)*ramp(.55,.97,base.g),amber);
 if(a!=281)c=glint(c,.37*tea*steamMask,float3(1.,.86,.69));
}
if(a==324){
 float phi=.121*sin(t*5.-.81);
 float2 q=rot((p-float2(352,9))*(.747+.082*s),phi)+float2(353.,66.);
 float ring=f>=18.?sin((f-18.)*2.67)*exp(-.29*(f-18.)):0.;
 float3 metalBell=tex(src,q+float2(1.57*ring,0.));
 float3 sky=tex(src,p*.8+float2(72,11));
 float edge=148.+.00081*sq(q.x-342.);
 float m=max(ramp(edge-5.,edge+15.,q.y),max(ramp(185.,147.,abs(q.x-348.)),ramp(-.16,-.025,metalBell.r-metalBell.b)));
 c=mix(sky,metalBell,m);
 c=glint(c,ramp(.24,.7,c.r)*bell((q.x-386.-1044.*phi)/87.)*(.5+.73*bell((f-18.)/2.4)),amber);
}
if(a==351){
 float2 q=rot((p-float2(352,-8))*(.838+.105*s),.071*sin(t*4.1-.66))+float2(349.+11.*s,8.);
 c=tex(src,q);
 float shade=ramp(.065,.31,c.r-c.b)*ramp(114.,159.,q.y);
 float wick=(.26+.74*ramp(-1.,9.,f))*(.942+.058*cos(f*1.26));
 float pool=lens(q,float2(352.+25.*sin(t*7.),312.-49.*s),float2(209.,163.));
 c*=1.-shade*(1.-wick)*.71;
 c=glint(c,wick*pool*shade*.57,float3(1.,.57,.175));
}
if(a==381){
 float2 q=(p-float2(352.,301.))*(.853+.143*s)+float2(355.,304.);
 float3 raw=tex(src,q);
 float rise=175.*pow(1.-s,1.27);
 float2 u=q-float2(0.,rise);
 float3 sky=tex(src,float2(u.x,abs(min(u.y,132.))));
 float3 disc=tex(src,u);
 float3 background=mix(sky,disc,ramp(103.,138.,u.y));
 float wall=ramp(.59,.21,raw.r)*ramp(255.,261.,q.y);
 float windows=ramp(77.,75.,abs(q.x-357.))*ramp(309.,313.,q.y);
 float occl=max(max(wall,windows),ramp(341.,343.,q.y));
 float3 town=raw;
 float panes=windows*ramp(.38,.86,raw.r);
 town*=1.-panes*(.46-.42*ramp(7.,14.,f));
 float shimmer=.29*ramp(8.,19.,f)*lens(q,float2(356.,317.),float2(39.,14.));
 town=glint(town,shimmer,amber);
 background=flock(background,p,t,8,-405.,232.,255.,.68,.866);
 c=mix(background,town,occl);
}
