// Rounded, two-colour resin tile. Orthographic projection with a steep foreshortened edge.
float tileField(float3 p){
 float3 d=abs(p)-float3(36.,23.,14.);
 return length(max(d,.0))+min(max(d.x,max(d.y,d.z)),.0)-4.;
}
float3 tile(Plate src,float3 c,float2 q,float f){
 float elapsed=f-11.;
 float h=elapsed<0.?sq(elapsed)*1.64:elapsed<4.9?12*sin(elapsed*.641):elapsed<7.?3.*sin((elapsed-4.9)*1.496):0.;
 float x=333.+43.*ramp(5.,14.,f)+max(-elapsed,0.)*max(-elapsed,0.)*.94;
 float theta=-.38+.28*ramp(5.,17.,f)+min(elapsed,0.)*.164;
 float y=212.+7.*ramp(5.,13.,f)-h;
 float2 d=q-float2(x,y);
 float2 ground=rot((q-float2(x-4.,236.))*float2(1.,1.8),-theta);
 float shadow=length(max(abs(ground)-float2(38.,23.),0.));
 c*=1.-.69*bell(shadow/(7.+.21*h))*exp(-.034*h);
 if(abs(d.x)>68.||abs(d.y)>66.)return c;
 float elevation=.54+.5*sin(.012*h);
 float3 X=float3(cos(theta),sin(theta)*sin(elevation),-sin(theta)*cos(elevation));
 float3 Y=float3(-sin(theta),cos(theta)*sin(elevation),-cos(theta)*cos(elevation));
 float3 Z=-cross(X,Y);
 float3x3 local=float3x3(X,Y,Z);
 float3 ro=float3(d,-80)*local;
 float3 rd=float3(0,0,1)*local;
 float3 point=ro;
 bool hit=false;
 for(int i=0;i<23;++i){
  float sd=tileField(point);
  if(sd<.01){hit=true;break;}
  point+=rd*sd;
  if(point.z<-102.||dot(point-ro,rd)>148.)break;
 }
 if(!hit)return c;
 float3 n=normalize(point-clamp(point,-float3(36,23,14),float3(36,23,14)));
 float3 N=local*n;
 float3 ref=reflect(float3(0,0,1),N);
 float edge=ramp(8.,9.7,point.z);
 float3 base=mix(float3(.94,.872,.679),float3(.52,.59,.445),edge);
 float light=.38+.4*saturate(-N.y)+.21*saturate(N.x)+.12*ramp(-19.,18.,point.z);
 float3 color=base*light;
 float2 sheenUV=float2(486.,254.)+point.xy*float2(.83,.45);
 float3 jade=tex(src,sheenUV);
 color=mix(color,jade,saturate(-N.y)*edge*.84);
 color*=.76+.24*ramp(-17.,11.,point.z);
 color+=.027*(noise(point.xy*.07)-.5);
 
 float2 spec=ref.xy*float2(210.,-150.)+float2(288,262)+point.xy*.61;
 float3 shine=tex(src,spec);
 color+=powr(saturate(shine),float3(3.2))*(.27+.42*powr(1.-abs(N.z),3.));
 color+=.44*powr(saturate(dot(N,normalize(float3(.53,-.64,-.44)))),24.)*mist;
 color+=.058*powr(1.-abs(N.z),3.);
 return color*(.86+.14*ramp(-18.,-4.,point.z));
}
// A fan leaf rocks about its petiole. Two rotations project the local ribs.
float3 leaf(float3 c,float2 p,float dt,float2 root,float radius,float seed){
 if(dt<=0.)return c;
 float wind=1.3*dt+seed;
 float2 center=root+float2(dt*48.+46.*sin(wind),dt*122.-11.*sin(wind*2.81));
 float2 q=rot((p-center)/radius,wind*2.19+sin(wind*2.71));
 float tilt=wind*3.04+.73*sin(wind*4.);
 float facing=cos(tilt)*.76+.16;
 q.x/=copysign(max(abs(facing),.13),facing);
 float d=length(q);
 if(d>1.4)return c;
 float phi=atan2(q.x,q.y);
 float r=.958-.223*bell(phi/.061)+.035*sin(15.*phi)+.018*sin(53.*phi)+.039*cos(6.*phi);
 float vein=.5+.5*sin(68.*phi+.41*sin(159.*phi)+.22*sin(68.*d));
 float edge=ramp(r+.045,r-.04,d)*ramp(1.277,1.172,abs(phi));
 float stem=ramp(.037,.014,abs(q.x))*ramp(-.84,-.7,q.y)*ramp(.2,0.,q.y);
 float3 color=mix(float3(.42,.43,.025),float3(.986,.819,.14),.24+.5*d+.15*vein);
 color*=.78+.21*facing+.09*sin(8.*phi)+.06*noise(q*38.);
 return mix(c,color,max(edge,stem)*.97);
}
float3 pepper(float3 c,float2 p,float2 center,float size,float seed){
 float2 q=(p-center)/size;
 float r=length(q);
 if(r>1.2)return c;
 float z=sqrt(saturate(1.-r*r));
 float3 n=float3(q,z);
 float a=noise(n.xy*9.+seed);
 float pores=noise(n.xy*21.+seed);
 float shine=powr(saturate(dot(n,normalize(float3(.31,-.62,.71)))),10.);
 float3 v=float3(.31,.376,.043)*(.37+.61*a+.23*pores+.28*z-.39*q.y);
 v+=shine*mist*(.35+.74*pores);
 return mix(c,v,ramp(1.04,.89,r+.12*(a-.4)));
}
