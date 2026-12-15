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
  if(a==0||a==31||a==78||a==102||a==125||a==150||a==321||a==345||a==369||a==427){
   float clock=t+(a==0?0.f:a/25.f);
   int count=a==427?1190:a==321?710:a==125?610:a==78?563:279;
   seed=7+a*18;
   for(int i=0;i<count;i++){
    float z=powf(random(),2.45f),x=random()*924.f-110.f,y=random()*690.f-185.f;
    float phi=tau*random(),v=random(),weight=random(),dust=random(),temp=random();
    float light=.63f+.37f*temp;
    float scale=1+z*4.35f;
    float drift=(10.f+8*v+3.f*sinf(phi+2*clock))*scale;
    float fall=(15+21*weight)*scale;
    if(a==78)drift+=176*z;
    float u=x+drift*t+4.f*scale*sinf(1.57f*t+phi);
    float h=y+fall*t+1.57f*scale*cosf(2.7f*t+phi);
    u=fmodf(u+1034.f,924.f)-110.f;h=fmodf(h+875.f,690.f)-185.f;
    float r=(.31f+.5f*dust)*(.84f+2.2f*z);
    float alpha=(.59f+.23f*cosf(phi+t*2.51f))*light;
    float defocus=.11f+powf(z,3)*2.4f;
    if(a<55)alpha*=.56f;
    if(a==427){alpha*=.78f;r*=.9f;}
    float gold=a==427?fade((h-160)/143)*expf(-powf((u-348.f)/107.f,2)):0.f;
    dot(u,h,drift,fall,r,alpha,{.957f+gold*.44f,.969f-gold*.16f,1.09f-gold*.57f},defocus);
   }
  }
  if(a==0||a==321){
   for(int i=0;i<(a==0?2980:1860);i++){
    float z=random(),w0=random(),e=random(),init=random(),b=random(),c=random(),v=random();
    float age=t-(a==0?.21f:0.f)-.36f*init-.29f*e;
    if(age<0)continue;
    float x0=64+506*init;
    float wind=39+95*w0+103*e;
    float vv=58+157*e*e+53*b;
    float h=age*(vv-384*age);
    float x=x0+age*wind+age*age*112;
    float y=200+.000449f*(x0-350)*(x0-350)+12*(b-.4f)-h;
    if(a==321){
      x0=184+345*init;
      x=x0+wind*age*.48f;
      y=129+.00143f*(x0-351)*(x0-351)+12*(b-.48f)-h;
    }
    if(h<-(a==321?178:23))continue;
    float cam=a==0?.83f+.13f*s:.805f+.089f*s;
    float cx=a==0?317.f+47*s:361.+7*s;
    float cy=a==0?195.f:126.f;
    float alpha=fade(age/.039f)*fade((h+(a==321?196:24))/31)*(.49f+.45f*e);
    float top=a==0?190:141;
    dot((x-cx)/cam+352.f,(y-cy)/cam+top,wind+224*age,768*age-vv,.31f+1.36f*v*v,alpha,{.94f+.24f*c,.869f+.28f*c,.89f+.25f*c},powf(z,5)*1.57f);
   }
  }
  if(a==244){
   for(int i=0;i<142;i++){
    float off=gaussian(),az=random()*tau,d=random(),r=random(),b=random();
    float u=t+.19f-d*.72f;
    if(u<0.f)continue;
    float h0=(204+243*r),x=378+off*116+53*u+sinf(az+8*u)*6;
    float y=389-((1.f-expf(-1.3f*u))/.77f)*h0;
    float life=fade((.84f-u)*3.3f)*fade((y-135.f)*.025f);
    float heat=1.f-.46f*clampf(u);
    dot(x,y,36+48*cosf(az+8*u),-h0*expf(-1.3f*u),.42f+1.29f*b*b,life,{1.92f,.62f*heat,.182f*heat},r*.47f);
   }
  }
 }
};
