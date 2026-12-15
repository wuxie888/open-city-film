// Steam separates into cooler plumes behind the lid and a front curl above the buns.
if(a==209){
 float2 q=(p-float2(352.,172.))*(.825+.113*s)+float2(356.-18.*s,163.+12.*s);
 float lip=146.+arc(q.x-334.,410.);
 float3 lid=tex(src,q);
 float heat=ramp(lip+1.,lip-12.,q.y);
 float plume0=steam(q+float2(t*41.,0.),1.28*t,17.)*bell((q.x-286.+46.*sin(q.y*.028+t*3.))/196.);
 float plume1=steam(q,2.19*t,38.)*bell((q.x-477.)/114.);
 float plume2=steam(q*1.23,1.54*t,7.)*ramp(207.,323.,q.y)*bell((q.x-365.)/249.);
 float scald=heat*(plume0*.49+plume1*.35)*ramp(-56.,163.,q.y);
 float3 mist=float3(1.,.884,.724);
 c=glint(lid,scald+plume2*.27,mist);
 c=glint(c,.51*bell((q.x-595.+163.*s)/64.)*ramp(.36,.87,c.r)*bell((q.y-lip)/15.),mist);
}
// Warm candy shell. A small bead of sugar runs along the specular ridge.
if(a==231){
 float z=.932-.147*s;
 float2 q=rot((p-float2(352.,175.))*z,.093*(s-.5))+float2(351.+18.*s,184.-12.*s);
 float2 R=q-float2(345.,531.);
 float cap=ramp(397.,375.,length(R));
 float3 fruit=tex(src,q);
 float sun=559.-255.*s;
 float streak=bell((q.x-sun+(q.y-191.)*.49)/43.)*ramp(.14,.62,fruit.g)*cap;
 c=glint(fruit,.93*streak,float3(1.,.788,.479));
 float2 point=float2(469.+25.*s,192.+58.*s*s);
 float2 d=rot(q-point,.32)/float2(6.4,8.5+1.7*s);
 float r=length(d);
 if(r<1.52){
  float3 blob=tex(src,point+float2(6.,13.)-d*11.)*float3(1.,.88,.79);
  float light=lens(d,float2(.37,-.61),float2(.34,.21))+.55*bell((r-.89)/.117)*ramp(-.48,.64,d.x);
  light+=.44*lens(d,float2(-.32,.61),float2(.52,.25));
  c*=1.-.44*lens(d,float2(-.18,.27),1.);
  c=mix(c,glint(blob,light*3.28,float3(1.,.82,.43)),ramp(1.04,.88,r));
 }
 float flash=lens(q,float2(sun,177.+arc(sun-353.,352.)),float2(28.,3.));
 c=glint(c,.54*flash*cap*bell((f-7.)/2.9),float3(1.,.73,.31));
}
// Open brick oven. Low-turbulence hot gas distorts the coals behind the fire.
if(a==248){
 float2 q=(p-float2(352.,174.))*(.949-.117*s)+float2(347.+8.*s,168.+27.*s);
 float h=371.-q.y, y=248.+.001026*sq(q.x-336.);
 float mask=ramp(y-1.,y+8.,q.y);
 float glow=.74+.17*sin(22.9*t+1.3)+.09*sin(37.*t);
 float2 gas=q*float2(.029,.014)+float2(t*.926,t*3.7);
 float fume=air(gas);
 float2 d=float2(5.1*swell(gas,t),13.*(fume-.48));
 float3 brick=tex(src,q);
 float3 fire=tex(src,q+d*mask*bell((h-66.)/53.));
 float strength=bell((q.x-333.)/180.)*ramp(-8.,37.,h);
 float height=114.*strength*(.58+.33*sin(.048*q.x+t*17.+3.*fume)+.25*sin(23.*t-.076*q.x));
 float tongue=ramp(.71,.38,(h-height)*.011+air(gas*.611+fume*1.7)) * strength;
 c=mix(brick,fire,mask);
 float amount=.92*mask*tongue+.46*glow*lens(q,float2(363.,344.),float2(152.,76.));
 c*=.91+.12*glow;
 c=glint(c,amount*2.41,float3(1.,.36,.053));
 c=glint(c,.129*steam(q,1.4*t,11.)*bell((q.x-264.)/188.)*ramp(y,63.,q.y),float3(1.,.78,.63));
}
// A quarter turn on the hook sends the firelight across the crackling skin.
if(a==264){
 float2 q=rot((p-float2(352.,168.))*(.807+.045*s),.074*(s-.5))+float2(309.+83.*s,163.);
 float3 duck=tex(src,q);
 float crest=141.+.000558*sq(q.x-349.);
 float skin=ramp(crest+5.,crest+20.,q.y);
 float burn=bell((q.x-142.-394.*s+.5*(q.y-248.))/94.);
 c=duck*(.88+.081*sin(22.*t+q.x*.004));
 c=glint(c,(burn+.116)*skin*ramp(.159,.58,duck.g)*1.96,float3(1.,.583,.201));
 c=glint(c,.127*steam(q,.99*t,46.)*ramp(crest+42.,crest-92.,q.y),float3(1.,.76,.58));
}
// Light sweeps the peened copper kettle, steam tracks with the chimney.
if(a==275){
 float2 q=(p-float2(352.,118.))*(.878+.107*s)+float2(354.,108.+10.*s);
 float3 pot=tex(src,q);
 float rho=length((q-float2(360.,90.))/float2(76.,9.));
 float clear=ramp(94.,79.,q.y)+.85*ramp(1.,.79,rho);
 float lobe=bell((q.x-358.+46.*sin(t*3.+q.y*.019))/89.);
 float fog=steam(q,1.57*t,14.)*min(1.,clear)*lobe;
 float edge=ramp(204.,172.,q.y)*ramp(142.,205.,abs(q.x-361.));
 float glimmer=bell((q.x-572.+326.*s)/77.)*ramp(.26,.91,pot.r);
 c=glint(pot,glimmer*.99*ramp(129.,196.,q.y),float3(1.,.68,.28));
 c=glint(c,.55*fog+.34*edge*steam(q,1.21*t,29.),float3(1.,.899,.793));
}
// Three concentric waves refract and reflect the blue and white porcelain.
if(a==292){
 float2 q=(p-float2(352.,166.))*(.854-.101*s)+float2(358.-13.*s,178.+34.*s);
 float edge=299.+.00057*sq(q.x-343.);
 float free=ramp(edge+2.,edge+9.,q.y);
 float2 delta=(q-float2(406.,341.))*float2(.68,2.34);
 float r=length(delta);
 float phase=r-137.*t+3.71*swell(q*.019,t);
 float amp=bell((phase-1.)/39.)*ramp(0.,15.,r);
 float normal=(sin(phase*.251)+.43*sin(phase*.709))*amp;
 float3 tea=tex(src,q+float2(1.9*normal,-12.4*normal)*free);
 float3 rim=tex(src,float2(q.x,159.+normal*84.+.92*(q.y-edge)));
 float crest=171.+.000624*sq(q.x-345.);
 float wisp=.217*steam(q,1.46*t,112.)*ramp(crest+45.,crest-14.,q.y)*bell((q.x-346.)/152.);
 c=mix(tea,rim,free*(.095+.099*normal)*amp);
 c=glint(c,wisp+free*.111*amp*ramp(.27,.96,normal),float3(1.,.895,.608));
}
