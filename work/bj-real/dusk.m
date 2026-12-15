// Beijing emerges from blue hour. The light travels down from the high eaves,
// through the bays of the tower and into a few windows in the foreground.
if(a==401){
 float pull=(1.-exp(-2.68*s))/.93145;
 float z=.805+.189*pull;
 float2 q=(p-float2(352.,144.))*z+float2(358.-5.*pull,127.+17.*pull);
 float3 plate=tex(src,q);
 float x=abs(q.x-358.);
 float warm=ramp(.019,.234,plate.r-plate.b);
 float sky=ramp(257.,189.,q.y)*(1.-ramp(154.,129.,x)*ramp(117.,138.,q.y));
 float night=ramp(.0,1.,s);
 float3 balance=mix(float3(.96,.982,1.03),float3(.76,.83,.91),night);
 c=plate*mix(balance,float3(1.,.97,.91),warm*.82);
 c*=1.-.097*night*sky;
 float zone=ramp(162.,142.,x)*ramp(120.,154.,q.y)*ramp(304.,296.,q.y);
 float highest=ramp(-.4,4.,f),middle=ramp(3.,8.,f),base=ramp(7.,12.,f);
 float flush=highest*bell((q.y-162.)/5.)+middle*bell((q.y-184.)/5.)+base*bell((q.y-202.)/6.);
 float bays=ramp(6.+(q.x-212.)*.054,11.+(q.x-212.)*.054,f);
 float stone=ramp(16.,27.,f);
 float wall=ramp(241.,251.,q.y);
 float window=ramp(201.,213.,q.y)*ramp(241.,232.,q.y);
 float gate=zone*warm*max(wall,max(window,flush));
 float on=clamp(mix(bays,stone,wall)+flush*.92,0.,1.);
 c*=1.-.58*gate*(1.-on);
 float lantern=0.;
 for(int k=0;k<6;k++){
   float j=float(k);
   float2 anchor=k==0?float2(92.,354.):k==1?float2(142.,357.):k==2?float2(217.,353.):k==3?float2(246.,359.):k==4?float2(354.,376.):float2(417.,374.);
   float stepLight=ramp(10.+j*2.5,15.+j*2.5,f);
   float pool=lens(q,anchor,float2(k==3?18.:10.,9.));
   c*=1.-.76*warm*ramp(311.,330.,q.y)*pool*(1.-stepLight);
   lantern+=stepLight*pool;
 }
 float bounce=bell((f-25.)/4.)*.061;
 float haze=(.014+.025*stone+bounce*.52)*lens(q,float2(358.,221.),float2(137.,58.));
 float panes=ramp(.18,.39,plate.g);
 float light=(.067+.234*panes)*gate*on+.17*zone*warm*flush+.62*warm*lantern;
 c=glint(c,light+haze+.147*lantern,float3(1.,.50,.132));
}
