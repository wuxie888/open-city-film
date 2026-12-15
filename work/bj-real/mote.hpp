// Optical particle layer, rendered in camera space, x/y are measured on the virtual gate.
// Samples accumulate in pre-multiplied sRGB. A fixed seed keeps the paths stable.
#include <cmath>
#include <algorithm>
struct RGBd {float r,g,b;};
struct Mist {
 unsigned seed=81;
 float random(){seed=1664525*seed+1013904223;return float(seed>>8)/16777216.f;}
 float gaussian(){return (random()+random()+random()-1.5f)*1.8f;}
 int w,h;float k;unsigned char *buf;
 Mist(int width,int height,void* dest):w(width),h(height),k(w/704.f),buf((unsigned char*)dest){memset(buf,0,4*w*h);}
 static float clampf(float x){return std::max(0.f,std::min(x,1.f));}
 static float fade(float x){float a=clampf(x);return a*a*(3-2*a);}
 void dot(float x,float y,float dx,float dy,float r,float alpha,RGBd col,float focus=0.f){
  if(alpha<.006f||x<-20||x>724||y<-20||y>416)return;
  x=x*k-.5f; y=y*k-.5f;
  float v=std::max(.00001f,hypotf(dx,dy)),bx=dx/v,by=dy/v;
  float diam=std::max(.54f,r*k),blur=diam+fabsf(focus*k),dn=v*(k*.0047f);
  float rx=blur+dn,ry=blur;
  int x0=std::max(0,int(x-rx*1.7f)),x1=std::min(w-1,int(x+rx*1.7f));
  int y0=std::max(0,int(y-rx*1.7f)),y1=std::min(h-1,int(y+rx*1.7f));
  float alpha0=clampf(1.2*alpha*diam*diam/(rx*ry)),g=std::min(1.f,blur*.15f);
  for(int yp=y0;yp<=y1;yp++)for(int xp=x0;xp<=x1;xp++){
   float u=((xp-x)*bx+(yp-y)*by)/rx, b=((xp-x)*by-(yp-y)*bx)/ry;
   float d2=u*u+b*b;
   if(d2>2.65f)continue;
   float alpha=alpha0*(.69f*expf(-1.68f*d2)+.31f*fade((1.43f-d2)*2.4f));
   if(alpha<.002f)continue;
   float n=1-alpha;
   float l=alpha*255.f*(1.f+g*.26f*(yp-y)/ry);
   auto p=buf+4*(yp*w+xp);
   p[0]=std::min(255.f,p[0]*n+l*col.r+.5f);p[1]=std::min(255.f,p[1]*n+l*col.g+.5f);p[2]=std::min(255.f,p[2]*n+l*col.b+.5f);p[3]=std::min(255.f,p[3]*n+255.f*alpha+.5f);
  }
 }
 void shoot(int a,int f,int len){
  const float t=f/25.f,s=f/float(len-1),tau=6.2831853f;
  if(a==43||a==77||a==99||a==187||a==379||a==401){
   // A continuous light flurry, three distinct depth layers. Two lanterns warm the near flakes.
   bool far=a==401;
   float clock=t+(a==379?0.f:a==401?.88f:a/25.f);
   int count=far?1870:a==379?490:a==43?566:a==77?235:145;
   seed=5432;
   for(int i=0;i<count;i++){
    float z=powf(random(),2.7f),x=random()*924.f-110.f,y=random()*690.f-185.f;
    float phi=tau*random(),v=random(),weight=random(),dust=random(),temp=random();
    float light=.57f+.41f*temp;
    float scale=1+z*4.35f;
    float drift=(9.8f+8*v+3.f*sinf(phi+2*clock))*scale;
    float fall=(15+21*weight)*scale;
    float u=x+drift*clock+4.f*scale*sinf(1.57f*clock+phi);
    float h=y+fall*clock+1.57f*scale*cosf(2.7f*clock+phi);
    u=fmodf(u+1034.f,924.f)-110.f;h=fmodf(h+875.f,690.f)-185.f;
    float r=(.31f+.5f*dust)*(.84f+2.2f*z);
    float alpha=(.59f+.23f*cosf(phi+clock*2.51f))*light;
    float defocus=.11f+powf(z,3)*2.4f;
    if(a==43)alpha*=.89f;
    if(a==99 || a==187)alpha*=.61f;
    if(far){alpha*=.67f; r*=.94f;}
    dot(u,h,drift,fall,r,alpha,{.957f,.969f,1.09f},defocus);
   }
  }
  if(a==77){
   // Powder shears off the ridge; velocity is correlated with position in the gust.
   for(int i=0;i<2090;i++){
    float z=random(),w0=random(),e=random(),init=random(),b=random(),c=random(),v=random();
    float age=t-.03f-.35f*init-.202f*e;
    if(age<0)continue;
    float x0=65+502*init;
    float wind=39+95*w0+103*e;
    float vv=(58+157*e*e+53*b);
    float h=age*(vv-384*age);
    float x=x0+age*wind+age*age*112;
    float y=150+.001005f*(x0-350)*(x0-350)+12*(b-.4f)-h;
    if(h<-28)continue;
    float cam=.905f-.105f*s;
    float alpha=fade(age/.039f)*fade((h+24)/31)*(.49f+.45f*e);
    dot((x-345.f-8*s)/cam+352.f,(y-167.f+9*s)/cam+181.f,wind+224*age,768*age-vv,.31f+1.36f*v*v,alpha,{.94f+.24f*c,.869f+.28f*c,.89f+.25f*c},powf(z,5)*1.57f);
   }
  }
  if(a==248){
   for(int i=0;i<181;i++){
    float off=gaussian(),az=random()*tau,d=random(),r=random(),b=random();
    float u=t+.28f-d*.89f;
    if(u<0.f)continue;
    float h0=(185+195*r),x=347+off*108+36*u+sinf(az+8*u)*6;
    float y=365-((1.f-expf(-1.3f*u))/.77f)*h0;
    float life=fade((.84f-u)*3.3f)*fade((y-130.f)*.025f);
    float heat=1.f-.46f*clampf(u);
    dot(x,y,36+48*cosf(az+8*u),-h0*expf(-u*1.3f),.42f+1.19f*b*b,life,{1.92f,.62f*heat,.182f*heat},r*.47f);
   }
  }
  if(a==209||a==264||a==275||a==292||a==325||a==352||a==363){
   int count=a==325?251:91;
   for(int i=0;i<count;i++){
    float z=random(),x0=random()*828-54,y0=random()*505-52,r=random(),pulse=random(),az=random()*6.28f;
    float x=x0+(z*48+11)*t+7*sinf(az+1.8f*t),y=y0-(14+31*r)*t+6*cosf(az+2*t);
    float strength=expf(-powf((x+.36f*y-518.f)/188,2));
    float op=(.21f+.14f*cosf(pulse*6.28f+t*3))*strength;
    dot(x,y,25,-31,.33f+1.11f*r*r,op,{1.4f,.991f,.611f},z*z*1.72f);
   }
  }
 }
};
