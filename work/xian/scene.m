// Distances in the projected plane of the puppet theatre.
float oval(float2 p,float a,float b){return (length(p/float2(a,b))-1.)*min(a,b);}
float rod(float2 p,float2 a,float2 b,float r,float r1){
 float u=saturate(dot(p-a,b-a)/dot(b-a,b-a));
 return distance(p,mix(a,b,u))-mix(r,r1,u);
}
float skin(float d){return ramp(.58,-.58,d);}
float3 puppet(float3 bg,float2 v,float phase){
 float2 p=rot(v,.085*sin(phase-.22));
 float hide=min(oval(p,34.,14.),oval(p-float2(-23,0),16.,16.));
 hide=min(hide,oval(p-float2(21,-2),14.,16.));
 float2 poll=float2(34.5,-34.+3.4*sin(phase));
 float2 nose=poll+float2(14.+4.*cos(phase),12.);
 hide=min(hide,rod(p,float2(18,-4),poll,13.,6.6));
 hide=min(hide,rod(p,poll,nose,7.8,4.3));
 hide=min(hide,rod(p,poll+float2(-2,-4),poll-float2(3,14),2.3,.1));
 hide=min(hide,rod(p,poll+float2(2,-3),poll+float2(5,-12),2.2,.1));
 float mane=rod(p,poll-float2(5,1),float2(9,-12),4.,6.)+1.46*cos(.96*p.y+p.x*.58);
 float u=saturate((-p.x-31.)/41.);
 float hairY=-7.+24.*u+8.*sin(5.*u+phase-.6);
 float tail=max(max(p.x+31.,-p.x-71.),abs(p.y-hairY)-(3.7+4.*sin(4.3*u))-.9*sin(1.7*p.y+.35*p.x));
 float legs=200.,links=90.;
 for(int l=0;l<4;l++){
  float hind=l>=2?1.:0.,nearLeg=l%2;
  float phi=phase+nearLeg*1.5+3.05*hind;
  float2 hip=float2(mix(20.,-22.,hind),4.);
  float2 knee=hip+rot(float2(0,17),-.76*sin(phi)-.18+.37*hind);
  float2 ankle=knee+rot(float2(0,14.),-.94*sin(phi-.99)+.13+.28*hind);
  float2 toe=ankle+rot(float2(1,5.),-.79*sin(phi-1.33));
  legs=min(legs,rod(p,hip,knee,mix(5.,7.,hind),2.5));
  legs=min(legs,rod(p,knee,ankle,2.1,1.25));
  legs=min(legs,rod(p,ankle,toe,1.3,2.6));
  links=min(links,length(p-knee));
 }
 float saddle=max(oval(p-float2(-3,-10),15.,15.),p.y-2.);
 float eye=length(p-poll-float2(3,-1));
 float rein=abs(length((p-float2(21,-24))*float2(.67,1.))-18.)-.65;
 float brid=abs(length(p-poll)-13.)-.89;
 float outline=min(min(min(hide,saddle),min(mane,tail)),legs);
 float3 ink=float3(.152,.043,.03);
 float3 leather=float3(.57,.105,.043);
 float3 gold=float3(.954,.66,.208);
 float3 color=mix(ink,leather,skin(hide+1.6));
 color=mix(color,ink,skin(saddle));
 color=mix(color,float3(.12,.33,.25),skin(saddle+1.7));
 float lace=abs(length(p-float2(-2.,-9.))-7.-1.95*sin(8.*atan2(p.y+9.,p.x+2.)));
 float filigree=max(skin(lace-.7),max(skin(links-1.1),skin(eye-1.73)));
 filigree=max(filigree,max(skin(brid)*skin(hide+1.),skin(abs(saddle+2.)-.58)));
 color=mix(color,gold,filigree);
 color=mix(color,ink,skin(eye-.65));
 float studs=length(float2(fract(p.x/5.)-.5,(p.y-8.+.004*p.x*p.x)/5.));
 color=mix(color,gold,skin(hide+2.)*ramp(.27,.12,studs));
 float2 arm=float2(9.,8.);
 float stick=rod(p,arm,arm+float2(-23,160),.87,.45);
 bg*=1.-.52*skin(stick);
 float cutout=min(outline,max(rein,p.y+6.));
 return mix(bg,bg*color*1.14,.94*skin(cutout));
}
// Swallows move in perspective on elliptical paths. Each wing bends at the wrist.
float bird(float2 p,float t){
 float d=oval(rot(p,-.085),5.4,1.43);
 d=min(d,rod(p,float2(-3,0),float2(-10,-2.),.94,.07));
 d=min(d,rod(p,float2(-3,0),float2(-10,1.),.94,.07));
 d=min(d,rod(p,float2(4,-.2),float2(7.,-.4),.99,.04));
 for(int k=0;k<2;k++){
  float a=k==0?1.:-1.;
  float2 wrist=float2(3.9+a*1.36,-6.9*sin(t)+a*1.5);
  float2 end=wrist+float2(-6.+a*1.86,-6.6*sin(t-.99)+a*1.59);
  d=min(d,min(rod(p,float2(0,0),wrist,1.86,1.45),rod(p,wrist,end,1.55,.07)));
 }
 return ramp(.92,-.76,d);
}
float3 flock(float3 c,float2 p,float t,int n,float x0,float y0,float speed,float size,float alpha){
 for(int i=0;i<n;i++){
  float z=dice(float2(i,5.1)),h=dice(float2(i,7.2));
  float phase=i*8.7+t*(25.+z*6.);
  float2 b=float2(x0+speed*t-31.*i+9.*z,y0+16.*sin(h*4.+t*1.8)+42.*z-11.*t+2.7*sin(phase));
  float2 d=(p-b)/(size*(.6+.69*h));
  if(abs(d.x)<16.&&abs(d.y)<22.){
   float m=0.;
   for(int j=-2;j<=2;j++) m+=bird(rot(d+float2(.29*j,0),.17*cos(h*5.+1.55*t)),phase+.069*j);
   c=mix(c,float3(.032,.025,.042),m*.2*alpha);
  }
 }
 return c;
}
