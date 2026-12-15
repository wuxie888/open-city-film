// The path of a crack is continuous at the shared tips. Thickness, refractive
// offset and the two specular edges are evaluated separately in the light pass.
float fracture(float2 p,float2 source,float2 axis,float seed,float tip,float width){
 float x=dot(p-source,axis);
 if(x< -2.||x>tip+3.)return 0.;
 float along=max(0.,x);
 float y=dot(p-source,float2(axis.y,-axis.x));
 float jag=0.;
 for(int i=0;i<5;i++){
  float f=pow(2.312,float(i))*.029;
  float u=along*f;
  float d=floor(u);
  jag+=(mix(dice(float2(d,seed)),dice(float2(d+1,seed)),fract(u))-dice(float2(0.,seed)))*.47/f;
 }
 float w=width*(.36+.74*noise(float2(along*.17,seed)))*ramp(tip+3.,tip-16.,x);
 return ramp(w+.65,w*.19,abs(y+jag))*ramp(-1.,1.,x);
}
float ice(float2 p,float f){
 float2 origin=float2(346.,292.);
 float speed=62.*pow(f+1.,.74);
 float border=ramp(129.,138.,p.y-.00042*sq(p.x-353.));
 if(border==0.)return 0.;
 float m=fracture(p,origin,normalize(float2(-1,.33)),1.1,speed,2.);
 m+=fracture(p,origin,normalize(float2(.89,-.4)),2.5,speed*.67,1.43);
 m+=fracture(p,origin,normalize(float2(-.42,-1.)),7.41,speed*.42,1.1);
 m+=fracture(p,origin,normalize(float2(.4,.79)),4.8,speed*.42,1.36);
 m+=fracture(p,origin,normalize(float2(-.6,.64)),2.9,speed*.41,.47);
 float phase=max(0.,f-8.4);
 float2 seed=float2(228.,331.);
 m+=fracture(p,seed,normalize(float2(-.83,-.69)),3.44,phase*44.,.91);
 m+=fracture(p,seed,normalize(float2(-.53,-.91)),37.14,phase*23.,.66);
 m+=fracture(p,float2(454.,248.),normalize(float2(.92,.39)),6.03,phase*25.,.91);
 return saturate(m)*border;
}
float3 bow(float3 bg,float2 p,float time){
 // An arched pernambuco stick and a straight, taut hank of horsehair.
 float t=time/25.;
 float theta=.127-.082*sin(4.3*t);
 float tip= -270.+412.*sin(2.466*t);
 float2 q=rot(p-float2(352,258.+11.*cos(t*4.8)),-theta);
 float x=q.x+350.-tip,y=q.y;
 float head=ramp(-2.,2.,x);
 float u=saturate(x/1020.);
 float stickY=-41.+15.*sin(u*3.14159);
 float line=abs(y-stickY);
 float thick=4.8+2.3*u;
 float mask=ramp(thick+1.17,thick-.89,line)*head;
 float3 wood=float3(.237,.073,.026);
 wood+=float3(.29,.126,.048)*ramp(1.,-4.,y-stickY);
 wood+=float3(.274,.22,.135)*bell((y-stickY+3.)/1.13);
 wood*=.92+.2*noise(float2(x*.052,y*.72));
 float hair=ramp(6.31,4.3,abs(y))*ramp(6.,10.,x);
 float3 fibre=float3(.953,.769,.537)*(.62+.34*noise(float2(x*.009,y*1.56)));
 fibre+=.14*bell((y+4.)/1.45);
 float tipY=saturate((y-stickY)/42.);
 float edge=7.+12.*sq(tipY);
 float block=ramp(-.9,1.,x)*ramp(edge+1.,edge-1.,x)*ramp(stickY-6.,stickY-4.,y)*ramp(5.,3.,y);
 float3 amber=mix(float3(.364,.138,.054),float3(.95,.819,.634),ramp(-2.,.3,y));
 float3 c=mix(bg,fibre,hair);
 c=mix(c,wood,mask);
 return mix(c,amber,block);
}
