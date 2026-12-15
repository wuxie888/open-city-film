// Swing the outer guard of the fan through the drum snap. Each pleat is hinged.
// Tilt of the paper facets normal to the image plane follows the shortening of
// their projected width. Sample across a 142-degree shutter during the throw.
if(a==325){
 float2 hub=float2(352.,750.);
 float2 q=(p-float2(352.,148.))*(.79+.061*s)+float2(346.+19.*s,141.+8.*s);
 float2 d=q-hub;
 float rad=length(d),theta=atan2(d.x,-d.y);
 float3 curtain=tex(src,float2(q.x+9.*s,54.+.181*q.y));
 curtain*=.78+.22*bell((p.x-183.-215.*s)/238.);
 float3 acc=0.;
 for(int k=0;k<9;k++){
  float u=f+(float(k)-4.)*.049;
  float open=ramp(-1.,15.,u);
  float recoil=.029*sin(max(0.,u-13.)*.61)*exp(-.26*max(0.,u-13.));
  float aperture=.119+.881*open+recoil;
  float lean=-.206*(1.-open)+recoil*.82-.033*s;
  float beta=(theta-lean)/aperture;
  float guard=(.591-abs(beta))*rad*aperture;
  float3 col=curtain;
  if(guard>-.99 && rad<624.){
   float az=clamp(beta,-.591,.591);
   float phi=(az-.014)*75.35;
   float fold=abs(fract(phi*.159154943+.5)-.5)*2.;
   float tilt=sqrt(max(0.,1.-sq(.932*aperture)));
   float amp=tilt-.362;
   float disp=(fold-.5)*amp*7.;
   float2 at=hub+float2(sin(az),-cos(az))*(rad+disp);
   float3 paper=tex(src,at);
   float height=610.-(rad+disp);
   float edge=ramp(-6.,6.,height);
   float3 silk=paper;
   if(height<6.)edge=ramp(.292,.403,paper.g);
   float side=clamp(5.*sin(phi),-1.,1.);
   silk*=1.+amp*(.37*side-.39-.23*fold);
   float shaft=bell((az+.59-1.27*open)/.177);
   silk=glint(silk,.47*shaft*ramp(.25,.72,paper.r),float3(1.,.75,.394));
   float rib=ramp(10.,7.8,guard)*ramp(-.12,1.,height);
   float3 bamboo=float3(.582,.277,.109)*(.77+.23*noise(float2(guard*1.66,.019*rad)));
   bamboo+=float3(.51,.402,.261)*(.63*bell((guard-1.7)/.85)+.57*bell((guard-7.)/.4));
   silk=mix(silk,bamboo,rib);
   col=mix(curtain,silk,edge*ramp(-.78,.63,guard));
  }
  acc+=col;
 }
 c=acc/9.;
}
// Woven silk catches side light. A gilded thread continues into cloisonne wire.
if(a==352){
 float2 q=rot((p-float2(352.,151.))*(.807+.062*s),.114*(s-.5))+float2(308.+82.*s,153.-7.*s);
 float3 satin=tex(src,q);
 float gliss=bell((q.x-166.-416.*s+(q.y-212.)*.34)/112.);
 float gold=ramp(.22,.58,satin.r)*ramp(.02,.27,satin.r-satin.b);
 c=satin*(.891+.081*s+.099*gliss);
 c=glint(c,gold*gliss*.86,float3(1.,.815,.504));
}
if(a==363){
 float z=.851-.067*s;
 float2 q=(p-float2(352.,169.))*z+float2(347.+3.*s,158.);
 float2 center=float2(349.,612.);
 float2 d=q-center;
 float r=479.,h=sqrt(max(0.,r*r-dot(d,d)));
 float phi=.398*(s-.49);
 float spinX=d.x*cos(phi)+h*sin(phi);
 float3 gold=tex(src,float2(spinX+center.x,q.y));
 float3 bg=tex(src,q);
 float mask=ramp(465.,451.,length(d));
 c=mix(bg,gold,mask);
 float hot=bell((q.x-544.+266.*s)/61.)*ramp(.29,.68,c.r);
 c=glint(c,hot*.83*mask,float3(1.,.753,.39));
}
// Warm up the paper from left to right; the lantern continues to pendulate.
if(a==379){
 float angle=.062*sin(3.46*t-1.68);
 float2 q=rot((p-float2(352.,-74.))*(.84+.064*s),angle)+float2(352.,-64.+5.*s);
 float3 still=tex(src,q);
 float red=ramp(.035,.141,still.r-still.b)*ramp(111.,139.,q.y);
 float crest=142.+.001078*sq(q.x-351.);
 float cap=ramp(92.,76.,abs(q.x-352.))*ramp(107.,114.,q.y);
 float m=max(ramp(crest-7.,crest+2.,q.y),cap);
 float mask=max(m,red*ramp(crest-26.,crest-3.,q.y));
 float by=137.+.001015*sq(p.x-352.)-39.*bell((p.x-352.)/98.);
 float bgY=p.y*.83+4.;
 float3 behind=tex(src,float2(352.+(p.x-352.)*.984+3.*s,bgY-1.74*max(0.,bgY-by+7.)));
 c=mix(behind,still,mask);
 float light=0.;
 for(int k=0;k<4;k++){
  float elapsed=f-floor(float(k)*5.5+.5);
  float rise=ramp(-1.8,1.,elapsed);
  float spill=bell((q.x-119.-154.*float(k))/116.);
  light+=spill*rise*(.69+.49*bell(elapsed/2.));
 }
 float shade=ramp(crest-2.,crest+70.,q.y);
 float glow=light*red*shade;
 c*=1.-.38*red*shade*(1.-min(light,1.));
 c=glint(c,glow*ramp(.24,.93,still.r)*.84,float3(1.,.34,.058));
 c=glint(c,.054*light*bell((q.y-291.)/107.),float3(1.,.47,.126));
}
