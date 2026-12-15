float3 skyBlue=float3(.61,.79,1.),honey=float3(1.,.624,.231);
if(a==0){
 float2 q=(p-float2(352,190))*(.83+.13*s)+float2(317.+47.*s,195.);
 float rim=200.+.000449*sq(q.x-350.);
 float3 ice=tex(src,q);
 float w=ramp(rim-4.,rim+4.,q.y);
 float2 b=(p-float2(352,190))*.88+float2(379.-19.*s,194.);
 float3 sky=tex(src,float2(b.x,min(b.y,195.)));
 float riverY=abs(b.y-197.);
 float water=air(float2(b.x*.028,b.y*.319)+float2(.6*t,0.));
 float3 river=tex(src,float2(42.+.081*q.x,201.+riverY*.25));
 sky=mix(sky,river*(.961+.081*water),ramp(192.,211.,b.y));
 c=mix(sky,ice,w);
 float density=air(float2(.012*q.x-5.76*t,.045*q.y+1.86*t));
 float pulse=bell((p.x-22.-517.*s)/216.)*ramp(.15,.37,t);
 float gust=density*bell((q.y-rim+13.+13.*s)/26.)*pulse;
 c=glint(c,.65*gust,float3(1.,.83,.862));
 float edge=bell((q.x-113.-442.*s)/87.)*bell((q.y-rim-3.)/23.);
 c=glint(c,.42*edge,float3(1.,.6,.46));
}
if(a==31){
 float2 q=(p-float2(352,180))*(.91-.198*s)+float2(332.+62.*s,167.);
 c=tex(src,q);
 float rim=181.+.000653*sq(q.x-345.);
 float wedge=bell((q.x-549.+404.*s)/62.)*bell((q.y-rim)/44.);
 c=glint(c,(.66+1.26*noise(q*.15))*wedge*ramp(.58,.92,c.r),float3(1.,.898,.84));
}
if(a==55){
 float ring=f<9.?exp(-f*.29)*cos(2.92*f):exp(-(f-9.)*.31)*cos(2.91*(f-9.));
 float2 q=(p-float2(352,162))*(.93-.186*s)+float2(348.-32.*s,146.+6.*s+ring*1.71);
 float front=ice(q,f);
 float behind=ice(q+float2(1.8,1.32),f);
 float local=air(q*.086);
 float3 icePlate=tex(src,q+float2(1.75,-2.4)*front);
 c=icePlate*(1.-behind*.43);
 c=glint(c,front*(.47+local*.93),float3(.9,.99,1.));
 float flash=bell((q.x-351.+f*23.)/96.)*ramp(.43,.86,c.r);
 c=glint(c,.34*flash*front+.109*abs(ring),skyBlue);
}
if(a==78){
 float tap=1.+4.3*bell((f-16.)/1.2);
 float angle=.037*sin(5.41*t+.46)+.013*sin(t*14.1);
 float bob=tap*1.6*cos(t*17.)+2.*sin(7.*t);
 float2 q=rot(p-float2(352,153.),angle)*.883+float2(343.+23.*s,153.+bob);
 float rim=158.+.0009*sq(q.x-354.);
 float3 sled=tex(src,q);
 float2 b=(p-float2(352,141.))*(.779-.21*s)+float2(312.+111.*s,139.-6.*s+bob);
 float3 river=tex(src,float2(b.x,145.*tanh(b.y*.0093)));
 float3 farIce=tex(src,float2(b.x,125.+23.*sin(b.y*.02-1.5*t)));
 river=mix(river,farIce,ramp(131.,180.,b.y));
 float mask=ramp(rim-16.,rim+4.,q.y);
 mask=max(mask,ramp(.089,-.012,sled.b-sled.r)*ramp(rim-29.,rim-8.,q.y));
 mask=max(mask,ramp(172.,137.,abs(q.x-352.))*ramp(140.,161.,q.y));
 c=mix(river,sled,mask);
 c=glint(c,.2*ramp(.65,.98,c.r)*bell((p.x-95.-371.*s)/140.),float3(1.));
}
if(a==102){
 float2 q=(p-float2(352,183))*.748+float2(259.+181.*s,156.);
 float edge=159.+.000574*sq(q.x-352.);
 float2 bg=(p-float2(352,185))*.838+float2(341.+38.*s,157.);
 float3 bridge=tex(src,float2(bg.x,min(bg.y,150.)));
 float3 ice=tex(src,float2(23.+.073*bg.x,161.+.23*(bg.y-150.)+1.7*noise(bg*.05)));
 bridge=mix(bridge,ice,ramp(148.,167.,bg.y));
 float3 steel=tex(src,q);
 c=mix(bridge,steel,ramp(edge-12.,edge+6.,q.y));
 float glimmer=bell((q.x-576.+311.*s)/63.)*ramp(.38,.75,steel.r)*ramp(edge-6.,edge+3.,q.y);
 c=glint(c,.47*glimmer,skyBlue);
}
if(a==125){
 float2 q=(p-float2(352,134))*(.946-.171*s)+float2(358.-39.*s,142.);
 float dof=1.1+3.6*(1.-s);
 float3 stone=tex(src,q);
 float3 road=bokeh(src,q,dof);
 float rim=147.+.00055*sq(q.x-360.);
 c=mix(road,stone,ramp(rim-19.,rim+7.,q.y));
 float shimmer=ramp(.45,.95,c.r)*bell((q.x-424.+142.*s)/77.);
 c=glint(c,shimmer*.74*bell((q.y-rim-42.)/76.),honey);
}
if(a==150){
 float2 q=(p-float2(352,126))*(.758-.071*s)+float2(346.+8.*s,75.+2.*s);
 // Keep the vertical mortar joints continuous through the unlit upper course.
 float2 masonry=float2(q.x+min(0.,q.y)*.034,abs(q.y));
 float3 window=tex(src,masonry);
 window*=.764+.236*ramp(-29.,65.,q.y);
 float lit=ramp(.024,.29,window.r-window.b)*ramp(145.,199.,q.y);
 float ignition=ramp(-1.,6.,f)+.07*cos(1.35*f)*exp(-.11*f);
 float halo=lens(q,float2(345.,256.),float2(88.,121.));
 c=window*(1.-lit*.75*(1.-ignition));
 c=glint(c,.52*halo*ignition*lit,honey);
}
if(a==177){
 float2 q=(p-float2(352.,139.))*(.845-.141*s)+float2(325.+52.*s,126.);
 float rim=135.+.00061*sq(q.x-352.);
 float3 plate=tex(src,q);
 float3 blur=bokeh(src,q,7.2);
 float field=air(q*.022);
 float root=length((q-float2(277.,363.))*float2(.74,.98));
 float sprout=ramp(104.+351.*s,42.+351.*s,root+68.*(field-.5));
 float bright=bell((root-49.-309.*s)/13.)*ramp(.38,.91,plate.r);
 c=mix(blur*.91,plate,sprout);
 c=glint(c,.76*bright+.35*bell((q.x-194.-261.*s)/50.)*ramp(.46,.97,c.r)*sprout,float3(1.,.86,.695));
}
if(a==198){
 float2 q=rot(p-float2(352,160),.012*cos(4.5*t))*(.91-.063*s)+float2(322.+59.*s,164.+16.*s);
 float weight=0.;
 for(int j=0;j<4;j++){
  float start=j==0?0.:j==1?5.:j==2?10.:14.;
  float x=j==0?258.:j==1?360.:j==2?420.:296.;
  float st=bell((f-start-1.3)/2.26);
  float d=abs(q.x-x-(x-216.)*.00092*(q.y-324.));
  weight+=ramp(18.,13.,d)*st;
 }
 weight*=ramp(322.,373.,q.y);
 c=tex(src,q-float2(0.,8.5*weight))*(1.-.45*weight);
 c=glint(c,.73*bell((q.x-160.-353.*s)/71.)*ramp(.48,.93,c.r),honey);
}
if(a==220){
 float2 q=(p-float2(352,135))*(.889-.124*s)+float2(323.+64.*s,126.+7.*s);
 float stop=bell((f-16.)/1.88);
 float wiggle=0.;
 for(int j=0;j<4;j++){
  float x=326.+17.*j+(q.y-101.)*(float(j)*.086-.125);
  wiggle+=bell((q.x-x)/7.)*ramp(103.,299.,q.y)*1.88*sin(f*2.71+float(j))*(1.-stop);
 }
 c=tex(src,q+float2(wiggle,0));
 float3 sum=0.;
 for(int k=-3;k<=3;k++)sum+=bow(c,q,f+.05*k);
 c=sum/7.;
}
if(a==244){
 float2 q=(p-float2(352.,148.))*(.914-.207*s)+float2(353.+23.*s,149.+43.*s);
 float rim=145.+.00087*sq(q.x-347.);
 float field=air(q*float2(.022,.011)+float2(.68*t,5.1*t));
 float flick=.72+.27*sin(f*1.42)+.23*noise(float2(t*15.,0.));
 float height=ramp(rim+5.,rim+32.,q.y)*ramp(374.,299.,q.y);
 float2 fireUV=float2(36.*(field-.5),42.*(field-.5)+31.*flick)*height;
 float3 wood=tex(src,q+fireUV);
 float glare=height*ramp(.41,.78,wood.r)*flick;
 c=glint(wood,glare*.91,float3(1.,.67,.174));
 c=glint(c,(.1+.15*flick)*bell((q.y-rim)/74.)*ramp(.12,.64,c.r),float3(1.,.34,.04));
}
if(a==263||a==279||a==298){
 float z=a==263?.884-.116*s:a==279?.724+.147*s:.883-.105*s;
 float2 q=(p-float2(352.,139.))*z+float2(a==279?394.-78.*s:314.+58.*s,a==263?154.:128.);
 c=tex(src,q);
 float beam=bell((q.x-116.-420.*s)/67.);
 c=glint(c,.82*beam*ramp(.39,.78,c.g)*ramp(119.,183.,q.y),honey);
 float tendril=steam(q*float2(1.27,.86),1.15*t,a*.737);
 float spread=lens(q,float2(350.,96.),float2(204.,127.));
 if(a!=279)c=glint(c,(a==263?.35:.48)*tendril*spread*ramp(263.,89.,q.y),float3(1.,.862,.684));
}
if(a==321){
 float2 q=(p-float2(352,141))*(.805+.089*s)+float2(361.+7.*s,126.);
 c=tex(src,q);
 float shade=ramp(.08,.32,c.r-c.b)*ramp(163.,229.,q.y);
 c=glint(c,shade*.44*(.62+.38*ramp(0.,7.,f)),honey);
}
if(a==345){
 float2 q=(p-float2(352.,173.))*(.936-.116*s)+float2(354.+13.*sin(5.*t),176.+3.*sin(8.*t));
 float3 cab=tex(src,q);
 float crest=179.+.000763*sq(q.x-345.);
 float edge=ramp(crest-5.,crest+6.,q.y);
 float blank=ramp(137.,159.,q.y);
 float2 b=float2((q.x-352.)*.53+342.+123.*s,196.+(q.y-196.)*.83);
 float2 mirror=float2(q.x+(.5-s)*194.,q.y);
 float3 reflection=tex(src,float2(clamp(mirror.x,11.,698.),mirror.y));
 float m=ramp(299.,338.,q.y)*ramp(13.,29.,abs(q.x-358.))*ramp(329.,281.,abs(mirror.x-352.));
 float lamp=ramp(.41,.85,cab.r);
 c=mix(cab,reflection,m*.71);
 float mask=ramp(165.,190.,q.y)*ramp(350.,250.,abs(q.x-352.))*(1.-edge);
 float3 water=tex(src,float2(28.+15.*sin(.009*b.x+t*1.48),q.y));
 c=mix(c,water,.39*mask*ramp(69.,102.,abs(q.x-350.)));
 c=glint(c,.38*lamp*bell((q.x-316.-91.*s)/72.),honey);
}
if(a==369){
 float2 q=(p-float2(352.,141.))*(.841+.062*s)+float2(333.+49.*s,148.);
 float2 hub=float2(353.,604.);
 float theta=-.142+.259*s;
 float2 pos=rot(q-hub,-theta)+hub;
 float r=length(q-hub);
 float3 sky=tex(src,float2(clamp(pos.x,34.,669.),min(127.,pos.y)));
 float3 metalWheel=tex(src,pos);
 c=mix(sky,metalWheel,ramp(16.,41.,min(pos.x,704.-pos.x)));
 // Suspend each gondola on its own pivot so it remains level through the turn.
 if(r>410.){
  for(int j=-6;j<=6;j++){
   float angle= -.029+.1352*j;
   float2 pivot=hub+rot(float2(0.,-424.),angle);
   float2 d=pos-pivot;
   if(abs(d.x)<24.&&d.y<1.&&d.y> -31.){
    float mask=ramp(23.,14.,abs(d.x))*ramp(1.,-6.,d.y)*ramp(-32.,-24.,d.y);
    c=mix(c,tex(src,pivot+rot(d,theta)),mask);
   }
  }
 }
 float wave=bell((q.x-60.-571.*s)/68.)*ramp(.37,.88,c.b)*ramp(.22,.72,c.g);
 c=glint(c,.72*wave,float3(.49,.86,1.));
}
if(a==396){
 float2 q=(p-float2(352,163))*(.738+.183*s)+float2(347.+5.*s,143.+11.*s);
 float ignition=ramp(-.9,4.,f);
 float weight=lens(q,float2(344.,164.),float2(47.,76.));
 float start=225.;
 float flameHeight=ramp(start,118.,q.y)*weight*ramp(89.,118.,q.y);
 float bend=16.*sin(8.*t-.02*q.y)+7.2*sin(t*15.1)+16.*(1.-ignition);
 float shrink=18.*(1.-ignition)+5.*sin(t*22.);
 float2 r=q-float2(bend,shrink)*flameHeight;
 float3 plate=tex(src,r);
 float gold=ramp(.06,.37,plate.r-plate.b);
 float nearWick=lens(q,float2(346.,212.),float2(144.,165.)); c=plate*float3(1.-.48*nearWick*(1.-ignition),1.-.58*nearWick*(1.-ignition),1.-.74*nearWick*(1.-ignition));
 float y=3.4*sin(15.*t)+5.2*sin(t*7.);
 float core=ignition*lens(q,float2(344.+bend*.41,180.+y),float2(43.,57.));
 c=glint(c,core*.66,honey);
 c+=float3(.089,.037,.008)*gold*(.65*sin(t*8.8)+.35*sin(t*19.31));
}
if(a==427){
 float z=.669+.319*(1.-pow(1.-s,2.07));
 float2 q=(p-float2(352.,343.))*z+float2(341.+11.*s,357.-14.*s);
 float rim=154.+.000675*sq(q.x-350.);
 float3 ice=tex(src,q);
 float2 bank=(p-float2(352,214))*(.874+.122*s)+float2(356.,211.);
 float3 far=tex(src,float2(bank.x,min(bank.y,217.)));
 far=mix(far,ice,ramp(202.,223.,bank.y));
 float drift=.9+.15*sin(t*7.4)+.06*sin(t*19.2);
 float flare=lens(q,float2(343.+5.*sin(t*4.7),347.),float2(114.,104.));
 float3 center=ice*(1.-.37*flare*(1.-s));
 float sparkle=bell((q.x-238.-194.*s)/86.)*ramp(.4,.81,ice.r);
 float3 candle=glint(center,flare*(.67*drift+.26*noise(float2(9.*t,.14)))+.28*sparkle,honey);
 float mask=ramp(rim-7.,rim+4.,q.y);
 c=mix(far,candle,mask);
 float city=ramp(.34,.91,c.r)*ramp(564.,644.,q.x)*ramp(227.,209.,q.y);
 c=glint(c,.42*city*(.53+.47*sin(t*3.+q.x*.1)),honey);
}
