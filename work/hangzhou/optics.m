// Two refractions, a contact shadow and an off-axis reflection on a spherical lens.
float3 globe(Plate source,float3 bg,float2 q,float2 center,float2 R,float3 sun){
 float2 d=(q-center)/R;float r=length(d);
 if(r>1.46)return bg;
 float shadow=lens(d,float2(.11,.48),float2(.71,.66));
 bg*=1.-.32*shadow;
 if(r>1.11)return bg;
 float h=sqrt(max(.0,1.-dot(d,d)));
 float2 p=center+R*d*(.32-1.47*h);
 float3 glass=tex(source,p);
 float3 mirror=tex(source,float2(346.,157.)-d*float2(156.,170.));
 float fres=powr(1.-h,2.);
 glass=mix(glass*float3(.79,.88,.94),mirror,.26+.64*fres);
 float l=2.8*lens(d,float2(-.37,-.62),float2(.205,.099))+.55*bell((r-.898)/.086)*ramp(.15,.77,abs(d.y));
 l+=1.411*lens(d,float2(.25,.61),float2(.51,.19))+.18*lens(d,float2(-.6,-.28),.22);
 return mix(bg,glint(glass,l,sun),ramp(1.056,.966,r));
}
float3 tide(Plate src,float2 p,float t,float horizon,float h){
 float u=ramp(horizon,horizon+82.,p.y),v=ramp(horizon,horizon+11.,p.y);
 float2 d=float2(p.x*.019,p.y*.186);
 float a=swell(d+float2(.28,-.5)*t,t);
 float b=swell(d*.49+float2(0.,1.5*t),.714*t);
 float2 tilt=float2(a*.77+b*2.2,b*5.3+1.05*a)*v*h*(.181+.78*u);
 float3 col=tex(src,p+tilt);
 float refl=.5*bell((a+b-.98)/.103)*ramp(.32,.76,col.r)*v;
 return glint(col,abs(h)*refl,float3(1.,.92,.74));
}
