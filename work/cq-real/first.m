// One bridge. The river moves behind the pinned steelwork and independently lit flock.
if(a==0){
 float2 q=(p-float2(352,188))*(.977-.065*s)+float2(353.-7.*s,179.-5.3*s);
 c=tex(src,q);
 float z=ramp(218.,388.,q.y);
 if(q.y>211.){
  float2 w=float2((q.x-340.)/(18.+18.*z),-392./(q.y-95.)*27.);
  float h=swell(w,t),h2=swell(w*1.88+3.,t*.84);
  float3 aqua=tex(src,q+z*float2(1.5*h,2.9*h+1.42*h2));
  float3 l=tex(src,q+float2(-1.7,0)),r=tex(src,q+float2(1.7,0));
  float open=ramp(.38,.59,min(min(l.g,r.g),min(aqua.g,c.g)))*ramp(82.,119.,q.x)*ramp(620.,581.,q.x);
  float shine=bell((q.x-351.)/(39.+74.*z))*(h+.46*h2);
  aqua+=float3(.19,.174,.117)*shine*z+float3(.086,.079,.06)*h*z;
  aqua=glint(aqua,1.9*ramp(.43,.85,shine)*z,float3(1,.73,.25));
  c=mix(c,aqua,open);
 }
 // Five separate flight cycles taken from the existing 3D bridge render.

 float2 motion=float2((uv.x+.044)/1.06,(uv.y-.072)*1.17+.072+(.293+.074*s));
 float4 flock=aux.sample(lin,motion);
 float aBird=flock.a;
 c=c*(1.-.85*aBird)+float3(.082,.059,.074)*.85*aBird;
 float beam=bell((q.x-351.)/70.)*bell((q.y-185.)/26.);
 c=glint(c,(.075+.084*ramp(.1,.7,s))*beam,float3(1,.58,.18));
}
