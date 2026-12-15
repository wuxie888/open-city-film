#include <metal_stdlib>
using namespace metal;
struct Frame {int w,h,f;};
typedef texture2d<float,access::sample> Plate;
constant float2 D=float2(5288.,4760.);
constexpr sampler lin(coord::normalized,filter::linear,address::clamp_to_edge);
float3 tex(Plate a,float2 p){return a.sample(lin,p/D).rgb;}
float luma(float3 c){return dot(c,float3(.234,.692,.074));}
float bell(float a){return exp(-a*a);}
float lens(float2 p,float2 ctr,float2 width){float2 d=(p-ctr)/width;return exp(-dot(d,d));}
float ramp(float a,float b,float x){float t=saturate((x-a)/(b-a));return t*t*(3.-2.*t);}
float dice(float2 p){
 float3 a=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33); return fract((a.x+a.y)*a.z);
}
float noise(float2 p){
 float2 i=floor(p), f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(dice(i),dice(i+float2(1,0)),f.x),mix(dice(i+float2(0,1)),dice(i+1),f.x),f.y);
}
float air(float2 p){return .55*noise(p)+.28*noise(p*2.09+4)+.12*noise(p*4.2)+.05*noise(p*8.3);}
float2 rot(float2 p,float a){float x=cos(a),y=sin(a);return float2(x*p.x-y*p.y,y*p.x+x*p.y);}
float3 glint(float3 c,float intensity,float3 hue){
 return c+(1.-c)*(1.-exp(-hue*intensity));
}
// Coordinates are in source pixels on the dial. Recover the radial axis
// from the paired 15 and 30 degree brass tick marks in the artwork.
float2 localPt(float2 p,float a) {
    return rot(p-float2(1306,2360),-a)+float2(0,1338);
}
float angular(float f) {
    // Ratchet catches at the bell and at the next two beats.
    return .01745329252*(-20.3+7.*ramp(-.3,4.4,f)+6.75*ramp(6.,12.,f)+6.55*ramp(20.,28.,f)
        +.21*sin(1.4*(f-5.))*bell((f-5.)/2.6)
        +.19*sin(1.45*(f-12.))*bell((f-12.)/2.6)+6.0*ramp(37.,44.,f)
        +.28*sin(1.35*(f-28.))*bell((f-28.)/3.));
}
float shape(float2 p) {
    float x=abs(p.x),y=p.y;
    // Fluted lancet, pierced central lozenge, moulded collar, tapered staff.
    float edge=.35*min(y,364.-y)+.00029*y*(364.-y);
    edge=max(edge,22.+.046*(y-317.));
    edge=min(edge,.425*y);
    float d=(x-edge)*.952;
    float bore=min((y-68.)*.264,(296.-y)*.264);
    d=max(d,(bore-x)*.971);
    float ring=length(p-float2(0,385));
    d=min(d,ring-62.); d=max(d,38.-ring);
    return min(d,max(x-35.,abs(abs(y-385.)-68.)-5.2));
}
float3 brass(float2 q,float d,float a,float f) {
    float2 v=float2(1.,0.);
    float2 gr=float2(shape(q+v)-shape(q-v),shape(q+v.yx)-shape(q-v.yx))*.5;
    float x=q.x,y=q.y;
    float n=.46*noise(q*float2(.22,.04))+.29*noise(q*.068)+.25*noise(q*.57);
    float erosion=.35*noise(q*float2(.34,.17))+.65*air(q*.05);
    float lim=clamp((-d-1.)*.126,0.,1.);
    float relief=1.4*(1.-lim)+.73*bell((d+7.)/1.8)-.38*bell((d+12.)/2.1)+.09;
    float2 normal=gr*relief;
    normal.x+=.085*tanh(x*.24)+.18*(n-.5);
    normal.y+=.13*(erosion-.5);
    float3 N=normalize(float3(rot(normal,a),1.));
    float3 key=normalize(float3(-.9,-.38,.20));
    float fres=1.-N.z;
    float F=max(0.,dot(N,key));
    float spec=powr(max(0.,dot(N,normalize(float3(-.8,-.24,1.)))),14.);
    float satin=.52*smoothstep(.12,.64,F)+.34*spec+.24*fres;
    float seam=bell((d+11.)/1.6);
    float3 dark=float3(.108,.088,.068)+float3(.048,.067,.080)*(.68+N.y);
    float3 color=dark+float3(.28,.164,.059)*(.19+.95*F+.31*n)+float3(.73,.432,.15)*satin;
    color*=mix(.55,1.17,smoothstep(.26,.56,erosion))*(1.-.52*seam);
    color+=float3(.47,.259,.102)*bell((d+8.3)/1.25)*(.45+.64*n);
    color+=float3(.38,.288,.18)*spec*bell((y-135.-f*5.)/54.);
    color+=float3(.25,.169,.092)*bell((abs(x)-1.)/2.)*smoothstep(432.,490.,y);
    return color;
}
float3 over(float3 c,float2 p,float f) {
    float angle=angular(f);
    float2 q=localPt(p,angle);
    float d=shape(q);
    if(abs(q.x)>238.||q.y< -12.) return c;
    float shadow=shape(localPt(p-float2(61.,32.),angle));
    float shade=.29*ramp(20.,-19.,shadow)+.24*ramp(48.,-50.,shadow);
    c*=1.-float3(.94,.91,.86)*shade;
    float lip=shape(q-rot(float2(6.,7.),-angle));
    c=mix(c,float3(.095,.075,.055),ramp(1.3,-1.3,lip));
    if (d<1.6) c=mix(c,brass(q,d,angle,f),ramp(1.6,-1.6,d));
    return c;
}
float2 camera(float2 uv,float f) {
    float t=f/59.;
    float glide=.13*t+.87*ramp(13.,59.,f);
    float w=1390.+1090.*(.25*t+.75*ramp(5.,63.,f));
    float cy=mix(1569.,.5625*w+264.-.46*w*.5625,glide)-w*.28125;
    return (uv-.5)*float2(w,w*.5625)+float2(1195.+115.*ramp(0.,34.,f),cy);
}
float3 plate(Plate src,float2 pt) {
    // The camera clears the capstone. Continue the same defocused
    // verticals above the native top edge without repeating the arch.
    float2 p=pt+float2(2644.,0.);
    p.y=sqrt(p.y*p.y+16.)*(1.-.61*ramp(0.,-115.,p.y));
    return tex(src,p);
}
kernel void expose(Plate src [[texture(0)]],device uchar4 *dst [[buffer(0)]],constant Frame& v [[buffer(1)]],uint2 id [[thread_position_in_grid]]) {
    float2 uv=(float2(id)+.5)/float2(v.w,v.h);
    float f=v.f,t=f/59.;
    float2 p=camera(uv,f);
    float3 c=0.;
    float2 dp=camera(uv,f+.24)-p;
    float near=abs(localPt(p,angular(f)).x);
    int count=(near<265.&&p.y>992.)?17:5;
    float blur=ramp(1.,.0,t)*ramp(1070.,650.,p.y)*3.+2.8*ramp(30.,51.,f)*ramp(810.,1400.,p.y);
    float jitter=dice(float2(id));
    for(int i=0;i<count;i++){
        float k=2.*((i+.5)/float(count)-.5);
        float2 pt=p+dp*k;
        float2 fuzz=rot(float2(blur*sqrt(abs(k)),0),2.4*i+6.28*jitter);
        float3 bg=plate(src,pt+fuzz);
        c+=over(bg,pt,f+.24*k);
    }
    c/=float(count);
    float lighten=air(p*.0022-float2(t*.27,.05));
    float3 light=float3(1.,.63,.28);
    c=(c-.35)*1.11+.34;
    c+=float3(.012,.026,.041)*ramp(.55,.1,luma(c));
    float beam=lens(uv,float2(-.13,.0),float2(.54,.74));
    float haze=beam*(.18+lighten*.43)+.024*air(p*.006+float2(t,.1));
    float flare=.22*bell((f-42.)/11.)*lens(uv,float2(.19,.25),float2(.48,.53));
    c=glint(c,haze+flare,light);
    c+=light*(.18*bell((luma(c)-.92)/.20)*beam);
    c*=1.-.19*dot(uv-.5,uv-.5);
    c*=1.-.11*bell((uv.y-.01)/.28);
    float grain=dice(float2(id)+float(v.f)*8.2)+dice(float2(id)*.39+f)-1.;
    c+=grain*.022;
    dst[id.y*v.w+id.x]=uchar4(uchar3(saturate(c)*255.+.5),255);
}
