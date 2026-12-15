// A flock viewed at a great distance, also seen in the door studs.
// Project each wing through the roll of the body, then blur to match the focus.
float smallbird(float2 p,float phase,float bank,float def){
 float2 q=rot(p,bank);
 float2 body=(q-float2(.0,.37))/float2(3.,1.13);
 float r=bell(length(body));
 float wing=abs(q.x)*.14;
 float vertical=sin(phase);
 float elbow=-3.76*vertical;
 float tip=elbow-3.45*sin(phase-.93);
 float y=mix(.0,elbow,min(1.,wing*1.94))+ramp(.46,1.05,wing)*(tip-elbow);
 float thick=.89+.57*(1.-wing);
 float m=bell((q.y-y)/(thick+def))*ramp(1.1,.56,wing);
 return saturate(m+r);
}
// Interleaved light and dark folds in convecting steam.
float steam(float2 pos,float time,float seed){
 float2 flow=pos*float2(.019,.015)+float2(seed,-seed+1.91*time);
 float2 w=float2(air(flow+time*.14),air(flow*.942+23.7-float2(.18*time,.55*time)));
 float2 drift=1.24*flow+2.42*w;
 float curl=air(drift)+.11*noise(drift*4.21);
 return ramp(.27,.768,curl)*(.64+.44*bell((w.y-.46)/.064));
}
