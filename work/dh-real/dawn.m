// Dawn. Very shallow focus, a wind-driven granular surface and a low, moving bank of fine dust.
if(a==0||a==35){
 bool macro=a==0;
 float z=macro?.802+.142*s:.841+.133*s;
 float2 q=(p-float2(352.,195.))*z+(macro?float2(310.+52.*s,186.):float2(348.+6.*s,195.-6.*s));
 float crest=macro?182.+.000431*sq(q.x-365.):194.+.000536*sq(q.x-352.);
 float h=crest-q.y;
 c=tex(src,q);
 float k=macro?t:t+1.4;
 float run=macro?1.:.68;
 float2 d=float2(q.x,h);
 float cloud=air(float2(.009,.042)*float2(q.x-193.*k,h-23.*k-8.*sin(q.x*.026-k*3.)));
 float breath=air(float2(.017,.145)*float2(q.x-331.*k,h+7.*sin(k*3.+q.x*.027)));
 float gust=macro?ramp(2.,11.,f)*ramp(35.,24.,f):.66;
 float envelope=bell((h-7.)/(14.+cloud*19.))*ramp(-21.,0.,h)*ramp(.22,.85,cloud+.22*breath);
 float3 amber=float3(1.,.621,.294);
 float flash=bell((q.x-120.-390.*k)/79.)*bell((h+8.)/30.);
 if(macro){
  float blur=1.4*bell((f-0.)/4.)+1.4*ramp(26.,36.,f);
  c=mix(c,bokeh(src,q,max(.56,blur)),ramp(.4,1.6,blur));
  c=glint(c,.45*flash+.13*bell((f-4.)/3.5)*bell(h/12.),amber);
  c=glint(c,1.5*ramp(.73,.995,c.r)*flash*ramp(.48,.77,c.g),float3(1.,.92,.76));
  c=glint(c,.34*envelope*gust,amber);
  c*=.92+.075*s+.024*breath;
 }else{
  float2 sun=float2(487.,207.-34.*s);
  float sky=ramp(-1.,2.,h);
  float halo=lens(q,sun,float2(89.,82.));
  float circle=ramp(15.,11.7,length(q-sun));
  c=glint(c,sky*(circle*4.+1.75*halo),float3(1.,.74,.344));
  c=glint(c,halo*(.1+.24*s)+.19*envelope+.1*bell(h/5.)*breath,amber);
  float rim=bell((h+2.)/4.1)*bell((q.x-487.)/(88.+131.*s));
  c=glint(c,rim*(.11+.47*s),float3(1.,.59,.27));
  c*=1.-.11*ramp(22.,145.,-h)*ramp(458.,188.,q.x);
 }
}
