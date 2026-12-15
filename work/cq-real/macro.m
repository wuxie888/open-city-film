if(a==42){
 // Capstan cam. The rope winds round the bollard, loads up and snaps tight on frame ten.
 float2 hub=float2(352.,801.);
 float advance=.106*ramp(-9.,10.6,f)+.012*s-.010*exp(-max(0.,f-10.)*.27)*sin(max(0.,f-10.)*1.22);
 float snap=ramp(1.,10.,f);float load=23.*(1.-snap)-5.1*exp(-max(0.,f-10.)*.30)*sin(max(0.,f-10.)*1.26);
 float2 q=(p-float2(352.,190.))*(.814-.037*s)+float2(359.-20.*s,181.);
 float2 h=q-hub;
 float2 arcUV=hub+rot(h,.083-advance);
 float bottom=287.+arc(q.x-359.,612.);
 float top=181.+arc(q.x-352.,678.);
 float split=ramp(bottom-8.,bottom+15.,q.y);
 float2 sheave=arcUV+float2(0.,load);
 float2 fg=sheave;
 float3 cable=mix(tex(src,fg),tex(src,q),ramp(bottom-15.,bottom+5.,q.y));
 float2 bgUV=float2(q.x+10.*s, q.y-44.+8.*s);
 bgUV.y+=5.2*sin(.133*q.y+1.87*t)+4.1*noise(q*.094+t);
 float3 bg=tex(src,bgUV);
 float outside=ramp(top+18.-load,top-16.-load,q.y);
 c=mix(cable,bg,outside);
 float light=.11*sin(q.x*.072+q.y*.15+5.9*t)+.085*sin(q.y*.081+4.1*t);
 c+=outside*light*ramp(.62,.93,c.r)*float3(1,.83,.54);
 c*=1.-.12*bell((q.y-bottom-7.)/16.)*snap;
 float beam=bell((q.x-201.-t*210.)/42.);
 c=glint(c,beam*.29*ramp(.34,.85,c.r)*ramp(137.,220.,q.y),float3(1,.78,.56));
 // Beads of river water carried off at contact: ballistic arcs and shutter streaks.
 if(f>9.&&p.y>64.){
   for(int j=0;j<51;j++){
    float k=float(j),u=dice(float2(k,31)),v1=dice(float2(k,5)),r=dice(float2(k,111));
    float dt=(f-9.65-2.2*u)/25.;
    float2 vel=float2((u-.33)*261.,-125.-v1*330.);
    float2 start=float2(95.+433.*r,182.+arc(95.+433.*r-352.,626.));
    float2 d=p-start-vel*dt-float2(0,728.*dt*dt);
    if(dt<0.||abs(d.x)>6.||abs(d.y)>9.)continue;
    vel.y+=1456.*dt;
    float2 axis=normalize(vel);
    float2 z=float2(dot(d,axis),dot(d,axis.yx*float2(-1,1)));
    float rho=.29+1.28*powr(r,4.);
    float a1=lens(z,float2(0.),float2(rho+length(vel)*.0052,rho));
    c=mix(c,float3(.96,.88,.73),a1*.85*ramp(.43,.18,dt)*ramp(0.,.05,dt));
   }
 }
}
if(a==67){
 // Two co-rotating cylinders. Project the strands on the outer race and the rusty hub below.
 float k=.28*s+.72*s*s;
 float2 ctr=float2(351.,1004.);
 float2 q=(p-float2(352.,190.))*.708+float2(390.-22.*s,180.);
 float theta=.069-.110*k;
 float2 z=rot(q-ctr,theta)+ctr;
 float rim=179.7+arc(q.x-351.,816.);
 float2 bg=float2(p.x*.72+38.+9.*s, p.y*.68+34.);
 float3 far=tex(src,bg);
 float3 close=tex(src,z);
 if(q.y<rim+13.){
    float3 bt=tex(src,float2(z.x,min(z.y,179.+arc(z.x-350.,828.)-3.)));
    float alpha=ramp(rim-3.3,rim+2.8,q.y);
    alpha=mix(alpha,ramp(.76,.34,close.g),.50*bell((q.y-rim+1.)/3.));
    close=mix(far,close,alpha);
 }
 c=close;
 c=glint(c,.36*bell((p.x+110.-908.*s)/108.)*bell((q.y-rim-19.)/22.)*ramp(.25,.7,c.r),float3(.85,.95,1.));
}
