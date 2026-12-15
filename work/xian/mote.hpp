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
  float t=f/25.f,s=f/float(len-1);
  if(a==105||a==263){
   int n=a==105?1370:470;
   for(int i=0;i<n;i++){
    float u=random(),v=random(),z=random(),d=random(),c=random(),b=random(),e=random();
    float age=t-(a==105?.04f+.41f*u+.15f*z:.32f+.3f*u);
    if(age<0)continue;
    float x0=a==105?80+470*u:255+145*u;
    float gain=a==105?1.f:2.f;
    float wind=a==105?(40+144*d):(v-.5f)*480.f;
    float speed=gain*(96+219*e*e);
    float h=age*(speed-480*age*gain);
    float x=x0+wind*age+105*age*age;
    float y=(a==105?174+.00049f*(x0-350)*(x0-350):127)-h+13*(b-.5f);
    float op=fade(age*22)*fade((h+24)/32)*(.48f+.41f*d);
    dot(x,y,wind+210*age,960*age*gain-speed,.28f+z*z*(a==105?1.45f:2.25f),op,
     a==105?RGBd{1.f+.17f*c,.66f+.11f*c,.31f}:RGBd{1.59f,.51f+.43f*c,.14f+.32f*c},powf(v,4)*1.55f);
   }
  }
  if(a==0||a==105||a==127||a==148||a==170||a==196||a==351||a==217||a==232){
   for(int i=0;i<168;i++){
    float u=random(),v=random(),z=random(),d=random(),c=random(),b=random(),e=random();
    float x=u*900-147+(45+53*c)*t+8*sinf(e*6.3f+3*t),y=v*485-20-t*(18+46*d);
    float light=(a==0||a==232?.12f:.22f)*(.6f+.4f*sinf(t*6+14*c))*expf(-powf((x+.25f*y-390)/202,2));
    dot(x,y,64,-30,.35f+d*d*1.34f,light,{1.3f,1.04f,.63f},z*z*1.94f);
   }
  }
 }
};
