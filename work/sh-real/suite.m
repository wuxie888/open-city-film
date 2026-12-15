// Red silk catches the moving light from a dance floor. A separate window plane lags behind.
if(a==316||a==333){
 bool knot=a==333;
 float k=t+(knot?.68:0.);
 float zoom=knot?.87-.058*s:.91-.085*s;
 float2 origin=knot?float2(353.,142.):float2(336.+26.*s,184.);
 float tilt=knot?.021-.039*s:-.038+.069*s;
 float2 q=rot((p-float2(352.,151.))*zoom,tilt)+origin;
 float lip=knot?(163.+.00083*sq(q.x-352.)-29.*bell((q.x-352.)/60.)):(181.+.00082*sq(q.x-352.));
 float m=ramp(lip-42.,lip-2.,q.y);
 float2 window=float2(352.,184.)+(q-float2(352.,184.))*.98+float2(knot?-3.+5.*s:4.-7.*s,0.);
 float2 cloth=q;
 if(!knot){
   float drape=ramp(175.,375.,q.y);
   float rise=sin(5.*k-q.x*.018)*drape;
   cloth+=float2(1.84*rise,3.42*rise);
 }
 float3 silk=tex(src,cloth);
 float3 room=tex(src,mix(window,q,ramp(lip-153.,lip-7.,q.y)));
 float3 warmth=float3(1.,.694,.345);
 float u=q.x+q.y*.42;
 float r=bell((u-215.-310.*k)/83.);
 float sheen=r*ramp(.21,.94,silk.r+.32*silk.g)*m;
 float reflect=bell((u-245.-310.*k)/22.)*ramp(.58,.88,silk.g)*m;
 silk*=.91+.13*sin(u*.015-4.*k)+.13*r;
 silk=glint(silk,.43*sheen+.6*reflect,warmth);
 c=mix(room,silk,m);
 if(knot){
  float3 hue=float3(1.,.36,.57);
  c=glint(c,(.15+.13*sin(k*5.))*lens(q,float2(610.,64.),float2(231.,167.)),hue);
 }
}
