// Pigment wicks through paper. Three irregular fronts travel in the order of the brush strokes.
// The photographs retain their own geometry. Register only the lotus axis and its crown.
if(a==304){
 float zoom=.774+.149*s;
 float2 q=(p-float2(352.,174.))*zoom+float2(352.,143.+23.*s);
 float2 q2=(q-float2(352.,138.))*float2(1.022,.917)+float2(353.,126.);
 float3 paper=tex(src,q);
 float3 mineral=tex(aux,q2);
 float3 indigo=float3(.111,.259,.36);
 float2 vein=q-float2(352.,144.);
 float y=vein.y,x=vein.x;
 float capillary=(air(q*.065)-.49)*34.+(air(q*.266)-.51)*11.;
 float pinhole=(noise(q*.734)-.46)*3.44;
 float paint=capillary+pinhole+16.*(luma(paper)-.47);
 // Meet at the central bud; the other two fronts follow the branching arc.
 float ctr=length((vein-float2(3.,64.))*float2(.077,.056));
 float l=length((vein-float2(-157.,104.))*float2(.041,.045))+7.85;
 float r=length((vein-float2(162.,73.))*float2(.043,.044))+12.72;
 float shore=abs(x)*.041+abs(y+.00031*x*x)*.042+9.1;
 float minTime=min(min(l,r),min(ctr,shore));
 float edge=f+.9-minTime+.092*paint;
 float wet=ramp(-.73,.39,edge);
 float fringe=ramp(-2.,-.52,edge)-wet;
 float pool=exp(-abs(edge)*1.51);
 float stain=.92+.06*bell((q.x-246.-237.*s)/121.);
 float glaze=powr(saturate(mineral.g-mineral.r+.01),.7);
 float3 color=mineral*stain*(1.04+.07*glaze);
 color*=1.-.22*bell((edge-.38)/1.13);
 float3 stock=mix(paper,paper*.47+indigo*.41,.73*fringe);
 c=mix(stock,color,wet);
 c+=float3(1.,.769,.424)*.077*pool*noise(q*.122);
 c=glint(c,.18*bell((q.x+q.y*.39-65.-641.*s)/57.)*ramp(.41,.83,c.r),float3(.94,.61,.34));
}
if(a==333){
 // A candle glances off the gold first painted into the plaster.
 float2 q=(p-float2(352.,182.))*(.942-.097*s)+float2(367.-27.*s,185.);
 float3 fresco=tex(src,q);
 float edge=184.+.00074*sq(q.x-354.);
 float trim=bell((q.y-edge)/5.03)+bell((q.y-edge-76.)/9.);
 float3 gold=float3(1.,.645,.302);
 float beam=bell((q.x+q.y*.14-213.-237.*s)/134.);
 c=fresco*(.887+.124*beam);
 c=glint(c,.36*(beam+.12)*trim*ramp(.44,.86,c.r),gold);
 c=glint(c,.26*bell((q.y-227.)/53.)*ramp(.48,.82,c.r)*s,gold);
}
