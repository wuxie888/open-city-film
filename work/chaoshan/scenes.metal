float2 C=float2(352,198);
float e=.72*ramp(0.,1.,s)+.28*s;
if(a==0){
 // Two crossing wave trains steepen at the crest. Wind tears bubbles from the top.
 float2 q=(p-C)*(.95-.169*e)+float2(342.+21.*s,191.+26.*e);
 float crest=178.+.00057*sq(q.x-327.);
 float depth=ramp(crest-61.,crest+16.,q.y);
 float sun=sq((q.x-295.)/73.);
 float heave=13.*sin(3.82*t-.3)+9.*sin(6.81*t-.6);
 float2 ocean=float2(q.x+t*48.,q.y-35.*t);
 float2 k=ocean*float2(.018,.042);
 float u=swell(k,t*.89),v=swell(k*.61+15.,t*.68);
 float ridge=bell((q.y-crest)/87.);
 float dy=(heave+6.*u+7.*sin(.018*q.x+4.1*t))*ridge;
 float2 rayUV=q+depth*float2(11.*v+9.*sin(q.y*.029+t*4.4),dy+6.6*u);
 float3 surf=tex(src,rayUV);
 float3 sea=tex(src,q+float2(0,2.5*u)*ramp(99.,118.,q.y));
 float crestMask=ramp(crest-62.,crest-11.,q.y);
 c=mix(sea,surf,crestMask);
 float curl=air(ocean*.083+float2(t*.43,1.41*t));
 float white=bell((q.y-crest+dy-2.)/15.)*ramp(.37,.84,curl)*(.5+.4*sin(t*6.6-q.x*.032));
 float glitter=powr(saturate(.58+.58*u+.39*v),6.)*exp(-sun)*ramp(96.,113.,q.y);
 c=glint(c,.44*glitter+white*.89,mist);
 c+=ramp(.68,.92,curl)*.17*depth;
 c=halo(c,q-float2(317.,181.-heave),.86*bell((f-23.)/4.));
}
if(a==51){
 // Let the rigid bow and its coil of rope pass in front of the horizon.
 float2 q=rot((p-C)*(.862-.071*e),.043*sin(5.65*t-.53))+float2(348.+11.*s,165.+6.*sin(4.7*t));
 float3 bow=tex(src,q);
 float edge=156.+.000648*sq(q.x-351.);
 float pillar=ramp(44.,38.,abs(q.x-354.))*ramp(66.,74.,q.y);
 float rope=ramp(58.,51.,abs(q.x-354.))*ramp(115.,125.,q.y);
 float mask=max(max(pillar,rope),ramp(edge-47.,edge-19.,q.y));
 float2 beyond=(p-C)*.873+float2(351.-17.*s,179.);
 beyond.y-=18.*ramp(108.,146.,beyond.y);
 float2 water=beyond+float2(1.,2.4)*swell(beyond*float2(.012,.138),t)*ramp(104.,163.,beyond.y);
 c=mix(tex(src,water),bow,mask);
 c=mix(c,bow,ramp(128.,71.,abs(q.x-356.))*ramp(26.,53.,q.y));
 c=ray(c,q,580.-379.*s,113.,.36);
}
if(a==81){
 float2 q=(p-C)*(.824+.117*e)+float2(304.+54.*s,182.+14.*s);
 float edge=201.+.00062*sq(q.x-348.);
 float water=ramp(152.,191.,q.y)*ramp(edge,edge-6.,q.y);
 float2 dr=float2(.92,2.72)*swell(q*float2(.019,.192),2.*t)*water;
 c=tex(src,q+dr);
 for(int i=0;i<5;i++){
   float j=i;
   float2 b=float2(510.-171.*t+38.*j,111.-34.*t+15.*sin(j*2.1)+6.*sin(t*3.4+j));
   float2 d=(q-b)/(.48+.056*j);
   if(length(d)<12.)c*=1.-.59*smallbird(d,24.*t+j*1.99,.21*sin(j+4.*t),.91);
 }
 c=glint(c,.137*water*saturate(dr.y),gold);
}
if(a==110||a==134||a==158||a==181){
 float zoom=a==110?.82+.104*e:a==134?.951-.127*e:a==158?.838-.117*e:.893-.137*e;
 float x=a==110?301.+66.*s:a==134?371.-45.*s:a==158?415.-98.*s:340.+29.*s;
 float2 q=rot((p-C)*zoom,(a==181?.029:.014)*sin(4.1*t-.7))+float2(x,194.+14.*e);
 c=tex(src,q);
 float mask=ramp(a==181?150.:139.,211.,q.y);
 float3 lit=ray(c,q,a==134?464.-217.*s:108.+491.*s,74.,1.04);
 c=mix(c,lit,mask);
 if(a==181){
   c=halo(c,q-float2(349.,174.),1.34*bell((f-5.)/2.34));
   c=halo(c,q-float2(484.,220.),1.59*bell((f-12.)/3.08));
 }
 if(a==134)c=halo(c,q-float2(245.,217.),1.02*bell((f-12.)/3.01));
}
if(a==205){
 float recoil=exp(-.24*f);
 float2 q=(p-C)*(.917-.146*e)+float2(334.+21.*s,199.+4.*cos(2.61*f)*recoil);
 float r=length(q-float2(383.,381.));
 c=tex(src,q);
 c=ray(c,q,481.-261.*s,87.,.71);
 float wave=sin(.047*r-2.81*f)*recoil;
 c=glint(c,.31*wave*ramp(.17,.71,c.r),gold);
 c=halo(c,q-float2(365.,143.),2.42*recoil);
}
if(a==223)c=beat(src,p,f);
if(a==252){
 float r=(f<12.?f:f-12.);
 float recoil=sin(r*2.77)*exp(-.39*r);
 float2 q=rot((p-C)*(.857-.104*e),.061*(e-.5)+.007*recoil)+float2(311.+89.*s-5.*recoil,205.+4.4*recoil);
 c=tex(src,q);
 c=ray(c,q,112.+369.*s,62.,.53);
 c*=1.-.13*recoil;
}
if(a==270){
 float angle=.057*sin(t*5.6-.49);
 float2 q=rot((p-float2(352.,11.))*.861,angle)+float2(352.,33.);
 c=tex(src,q);
 float lantern=ramp(.105,.61,c.r);
 float a=ramp(.0,.56,s);
 c*=1.-.53*lantern*(1.-a);
 c=glint(c,a*(.93+.08*sin(32.*t))*lantern*lens(q,float2(356.,374.),float2(261.,185.)),float3(1.,.41,.08));
}
if(a==287||a==311||a==334){
 float2 q=(p-C)*(a==311?.899-.135*e:.777+.149*e)+float2(a==334?392.-72.*s:321.+47.*s,222.-21.*e);
 float level=a==287?211.:a==311?287.:191.;
 float3 boiled=simmer(src,q,t,level,float(a));
 float lock=a==287?lens(q,float2(386.,285.),float2(223.,85.)):a==311?lens(q,float2(347.,269.),float2(217.,177.)):.43;
 c=mix(boiled,tex(src,q),saturate(lock*1.21));
 c=heat(c,q,t,a==334?181.:232.,a==311?437.:287.,float(a),a==334?.27:.53);
 c=ray(c,q,529.-342.*s,84.,.47);
 if(a==311){
  float r=length((q-float2(344.,304.))*float2(1.,2.16));
  float splash=bell((r-132.-f*8.4)/19.)*ramp(.44,.17,lock);
  c=glint(c,.4*splash,mist);
 }
}
if(a==358){
 float2 q=(p-C)*(.94-.093*e)+float2(340.+44.*s,188.+14.*s);
 c=tex(src,q);
 float haze=air(q*float2(.012,.022)-float2(t,.23*t));
 float sky=ramp(.14,.52,c.r);
 c=mix(c,float3(.976,.801,.65),.44*sky*bell((q.y-141.)/55.)*ramp(.25,.77,haze));
 c=glint(c,.2*(1.-sky)*ramp(.22,.59,c.g)*bell((q.x-198.-334.*s)/154.),gold);
}
if(a==381){
 float2 q=(p-C)*(.84-.085*s)+float2(382.-71.*s,216.);
 c=tex(src,q);
 c=ray(c,q,502.-349.*s,67.,.68);
 for(int i=0;i<11;++i){
  float j=i;float k=f-j*.87;
  float2 ctr=float2(159.+j*37.+11.*sin(j+2.12*t),21.+k*15.+.6*k*k);
  if(ctr.y>227.)continue;
  float2 d=rot(q-ctr,2.*j+k*.24);
  float section=length(float2(d.x*.116,(d.y+1.31*sin(d.x*.72))*.47));
  c=mix(c,float3(.113,.062,.033)+.21*gold*bell((d.y+1.21)/.84),ramp(1.18,.71,section)*ramp(227.,207.,ctr.y));
 }
}
if(a==399){
 float2 q=(p-C)*(.856-.105*e)+float2(349.,214.+22.*s);
 c=firelight(src,q,t,186.,.37+.33*sin(21.*t));
}
if(a==411){
 float2 q=(p-C)*(.911-.111*e)+float2(340.+23.*s,188.);
 c=tex(src,q);
 c=heat(c,q,t,188.,473.,73.,.27);
 c=drop(src,c,q,float2(503.+5.*s,242.+49.*s*s),float2(4.4,5.6));
 c=ray(c,q,159.+311.*s,61.,.53);
}
if(a==429){
 float2 q=(p-C)*(.789+.193*e)+float2(377.-24.*e,225.-26.*e);
 c=tea(src,q,f);
 c=halo(c,q-float2(348.,285.),.72*bell((f-47.)/8.));
}
