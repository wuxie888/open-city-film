#include <metal_stdlib>
using namespace metal;
struct Frame{int w,h,f,k,seed;};
typedef texture2d<float,access::sample> Tex;
constexpr sampler bil(coord::pixel, address::clamp_to_edge, filter::linear);
float3 tap(Tex im,float x,float y){return im.sample(bil,float2(x,y)).rgb;}
float hash(float2 x){float3 p=fract(float3(x.xyx)*float3(.11369,.13787,.12887));p+=dot(p,p.yzx+19.19);return fract((p.x+p.y)*p.z);}
float noise(float2 x){float2 i=floor(x),r=fract(x);r=r*r*(3.-2.*r);return mix(mix(hash(i),hash(i+float2(1,0)),r.x),mix(hash(i+float2(0,1)),hash(i+1.),r.x),r.y);}
float perlin(float x,float y){float2 p=float2(x,y);return (.51*noise(p)+.26*noise(p*2.1+5.)+.14*noise(p*4.8+13.)+.09*noise(p*10.5)-.5);}
float sq(float x){return x*x;}
float bed(float x){return 649.4+.000049*sq(x-943.)+.003*(x-943.);}
float seat(float x){return 648.9+.000046*sq(x-939.)+.002*(x-939.)+3.0*smoothstep(803.,763.,x);}
float roof(float x){
 float y=500.+.033*max(0.,x-808.)+.000012*sq(x-808.);
 y-=smoothstep(1281.,1285.,x)*smoothstep(1418.,1414.,x)*4.;
 y+=3.*smoothstep(1420.,1452.,x);
 y+=5.*exp(-.055*sq(x-1455.));
 return y;
}
float nose(float y){
 if(y<520.)return 794.2+.033*sq(520.-y);
 if(y<600.)return 794.2-.45*(y-520.)+.00165*sq(y-520.);
 return 762.+.0049*sq(max(0.,635.-y));
}
float3 clean(Tex tex, float x, float y){
 float3 bg=tap(tex,x,y);
 float r=bed(x),h=y-r;
 if(x<640. || x>1876. || y<365. || h>9.)return bg;
 float f=perlin(x*.022,y*.023),j=perlin(x*.13,y*.14),f2=perlin(x*.009,y*.014);
 float bend=53.*f+37.*j+26.*f2;
 float crown=481.+max(0.,750.-x)*2.1+max(0.,x-1590.)*.57+14.*sin(.019*x)+7.*sin(.047*x)+bend;
 float mask=smoothstep(-12.,12.,y-crown)*smoothstep(669.,759.,x+29.*j+34.*f)*smoothstep(1604.,1597.,x);
 mask=max(mask,smoothstep(728.,755.,x)*smoothstep(1618.,1612.,x)*smoothstep(485.,504.,y+max(0.,855.-x)*-.58));

 // Sunlit crowns, reprojected from contiguous patches of the same hillside.
 float3 mid=tap(tex,1115.+.91*(x-879.),310.+.93*(y-489.))*float3(.94,.97,1.);
 float3 far=tap(tex,1275.+.93*(x-1155.),307.+.92*(y-488.));
 float3 west=tap(tex,1400.-.82*(x-1400.),327.+.83*(y-485.));
 float3 green=mix(mid,far,smoothstep(988.,1040.,x+26.*f));
 green=mix(green,west,smoothstep(1260.,1310.,x+37.*f));
 float3 grove=tap(tex,1472.-.85*(x-851.),912.+.84*(y-550.))*.73+float3(.16,.16,.14);
 float3 farGrove=tap(tex,127.+.82*(x-1112.),526.+.84*(y-521.))*float3(.91,.95,.99);
 float3 upperGrove=tap(tex,1431.+.90*(x-1320.),356.+.82*(y-530.))*.92;
 float3 leftGrove=tap(tex,1179.+.88*(x-1548.),283.+.92*(y-550.))*.89;
 float3 layered=mix(grove,farGrove,smoothstep(963.,992.,x+19.*f+6.*j));
 layered=mix(layered,upperGrove,smoothstep(1196.,1246.,x+41.*f));
 layered=mix(layered,leftGrove,smoothstep(1402.,1451.,x+33.*f));
 float level=516.+11.*sin(.034*x)+7.*cos(.026*x)+.89*bend;
 green=mix(green,layered,smoothstep(-10.,10.,y-level));
 // Front row of trees. Keep source foliage at its native scale.
 float3 thicket=tap(tex,115.+.72*(x-1445.),584.+.79*(y-574.))*.77+float3(.027,.028,.022);
 float3 lower=tap(tex,126.+.83*(x-1058.),574.+.91*(y-600.))*.88;
 green=mix(green,thicket,smoothstep(1275.,1314.,x+42.*f)*smoothstep(-13.,12.,y-554.-23.*sin(x*.025)-bend));
 green=mix(green,lower,smoothstep(921.,970.,x+60.*f)*smoothstep(1218.,1180.,x+30.*f)*smoothstep(-9.,13.,y-581.-24.*cos(x*.014)-bend));
 // Pink tree further up the slope.
 float petals=perlin(x*.087+1.,y*.08+26.);
 float bloom=length(float2((x-1229.)*.47,y-636.))+34.*petals+14.*j;
 float3 blossoms=tap(tex,1202.-(x-1229.)*.80,1095.+(y-636.)*.68+2.*j)*.88+float3(.04,.04,.04);
 green=mix(green,blossoms,.86*smoothstep(75.,58.,bloom));
 green*=.99+.09*f+.12*j;
 bg=mix(bg,green,mask);
 // Restore portal pillars and cavity behind moving train.
 float wallX=1602.+.029*(y-500.);
 float wallY=536.-(x-1650.)*.815;
 float3 facing=tap(tex,max(1611.,x-.025*(y-530.)),470.+.42*(y-530.));
 float3 portal=tap(tex,1790.+.35*(x-1650.),506.+.15*(y-530.));
 facing=mix(facing,portal,smoothstep(-1.,2.,y-wallY));
 bg=mix(bg,facing,smoothstep(-1.,2.,x-wallX)*smoothstep(490.,524.,y)*smoothstep(1810.,1710.,x));
 // The running surface reflects the sky.
 float join=smoothstep(713.,756.,x);
 float3 cleanBed=tap(tex,x,r+9.+h*.25);
 float3 rim=cleanBed*float3(.76,.74,.72)+.014+.15*exp(-sq(h+1.)*.5);
 bg=mix(bg,rim,smoothstep(-4.,-2.,h)*join);
 return mix(bg,tap(tex,x,y),smoothstep(5.,9.,h));
}
float3 exposeTrain(Tex tex,float x,float y,float t,float3 bg){
 float w=1860.-31.*t;
 float head=2042.-114.*t-w*(.22+.33*t);
 float z=x-head;
 if(z< -60.||x>1881.||y<450.||y>734.)return bg;
 float r=bed(x);
 float o=smoothstep(1.,-1.,x-(1872.+.052*(y-530.)));
 float contact=smoothstep(-53.,42.,z)*smoothstep(72.,-6.,y-r)*smoothstep(-9.,-2.,y-r);
 bg*=1.-.35*o*contact;
 if(z< -3.||y>r+5.)return bg;
 // Each car has its own chord between bogies.
 float scale=1.-.000137*(head-763.);
 float joint=head+692.*scale;
 float anchor=clamp(z,0.,joint-head);
 float base=bed(head)+(bed(joint)-bed(head))*anchor/(joint-head);
 base-=.000046*anchor*(joint-head-anchor)*.83;
 if(z>joint-head)base=bed(x)+.0035*(x-joint);
 float u=762.+z/scale;
 float v=seat(u)+(y-base)/scale;
 float alpha=smoothstep(-.65,1.,u-nose(v))*smoothstep(-.7,1.,v-roof(u))*smoothstep(2.5,-.5,v-seat(u));
 if(alpha<.0001)return bg;
 float3 train=tap(tex,u,v);
 float sunlight=smoothstep(1847.,1625.,x-.45*(y-565.));
 float shade=1.-.65*(1.-sunlight);
 float3 color=train*mix(float3(.86,.935,1.),float3(1.),sunlight)*shade;
 float windows=smoothstep(98.,120.,u-762.)*smoothstep(530.,544.,v)*smoothstep(590.,573.,v)*smoothstep(.55,.27,train.r);
 float3 reflected=tap(tex,1300.+.49*(x-1160.),335.+.6*(y-538.));
 color+=windows*(reflected-.23)*.23;
 color+=sunlight*.09*exp(-sq((x-1152.)/35.))*smoothstep(500.,555.,v)*smoothstep(635.,570.,v);
 return mix(bg,color,alpha*o);
}
kernel void expose(Tex tex [[texture(0)]],device uchar4 *out [[buffer(0)]],constant Frame &v [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 if(id.x>=v.w||id.y>=v.h)return;
 float t=float(v.f*v.k)/48.;
 float2 uv=(float2(id)+.5)/float2(v.w,v.h);
 float width=1860.-31.*t;
 float x=2042.-114.*t-uv.x*width;
 float y=71.-10.*t+uv.y*width*.5625;
 float3 base=clean(tex,x,y);
 if(y>365.&&y<bed(x)-5.&&x>660.&&x<1610.)base=base*.56+.11*(clean(tex,x-.84,y-.84)+clean(tex,x-.84,y+.84)+clean(tex,x+.84,y-.84)+clean(tex,x+.84,y+.84));
 float3 sum=0.;
 if(y>450.&&y<735.&&x>800.&&x<1881.){
  for(int i=0;i<9;i++){
   float ft=t+(.44/48.)*(float(i)-4.)/9.;
   float xf=x+(ft-t)*(-114.+uv.x*31.);
   float yf=y+(ft-t)*(-10.-uv.y*17.44);
   sum+=exposeTrain(tex,xf,yf,ft,base)/9.;
  }
 }else sum=base;
 out[id.y*v.w+id.x]=uchar4(uchar3(clamp(sum*255.+.5,0.,255.)),255);
}
