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
 void shoot(int A,int f,int len){
  float t=f/25.f,s=f/float(len-1);
  if(A==0||A==35){
   bool big=A==0;
   // Saltation. At each impact the few heavier grains settle first.
   for(int i=0;i<(big?6100:2700);i++){
    float r=random(),z=random(),density=random(),init=random(),e=random(),eta=random(),j=random(),a=random(),b=random(),b2=random();
    float x0=-85+760*init;
    float age=t-(big?(.06f+.54f*init+.19f*e+.45f*(j-.48f)):(-.6f+1.35f*j));
    if(age<0)continue;
    float K=big?1.f:.235f;
    float vy=K*(38+160*density*density+165*e*e*e);
    float gravity=K*820.f;
    float vx=K*(82+236*b+66*init),ax=K*212;
    float x=x0+vx*age+ax*age*age*.5f;
    float phase=age,h0=0;
    for(int n=0;n<3&&phase>2*vy/gravity;n++){phase-=2*vy/gravity; vy*=.48f;h0+=1.f;}
    if(phase>2*vy/gravity)continue;
    float height=phase*(vy-gravity*.5f*phase);
    float y=big?182.f+(.000431f*(x-365.f)*(x-365.f)):194.f+.000536f*(x-352.f)*(x-352.f);
    y+=K*((z-.5f)*18+4*sinf(.028f*x))+5.f-height;
    float cam=big?.802f+.142f*s:.841f+.133f*s;
    float pan=big?310+52*s:348+6*s;
    float tilt=big?186.f:195.f-6*s;
    x=(x-pan)/cam+352.f;
    y=(y-tilt)/cam+195.f;
    float radius=K*(.24f+.69f*eta*eta+1.2f*eta*eta*eta*eta*eta);
    float spec=powf(std::max(0.f,cosf(6.28f*a+15.f*age)),9);
    float power=.36f+.55f*r+.89f*spec;
    float op=fade(age/.05f)*std::min(1.f,(height+2.f)/(K*11.f))*(1.f-.22f*h0);
    float defocus=powf(fabsf(z*2-1),4)*2.9f*K;
    if(!big)op*=.38f; if(big)op*=1-.82f*fade((s-.79f)/.21f);
    dot(x,y,(vx+age*ax)/cam,(phase*gravity-vy)/cam,radius,op*(.52f+.47f*b2),{power*1.52f,power*.97f,power*.56f},defocus);
   }
  }
  if(A==229||(A>=243&&A<=269)){
   RGBd palette[]={ {1.17f,.605f,.144f},{1.35f,.222f,.060f},{.105f,1.096f,.881f},{.251f,.429f,1.49f} };
   int idx=A>=269?3:A>=260?2:A>=252?1:0;
   bool grind=A==229;
   seed+=A*123;
   for(int i=0;i<(grind?2400:4200);i++){
    float normal=gaussian(),u=random(),v=random(),z=random(),b=random(),r=random(),e=random(),e2=random(),j=random(),wgt=random();
    float age=t-(grind?.07f:-.014f)-.062f*j;
    if(age<0)continue;
    float off=normal*(grind?41.f:112.f);
    float initial=(grind?343.f:352.f)+off;
    float x0=initial+18*(z-.5f);
    float y0=grind?306.f-25.f*z:184.f+.00082f*off*off+z*12-8*s;
    float vy=(grind?290.f:85.f)+355.f*u*u+98.f*e2;
    float vx=off*.75f+(v-.5f)*(grind?490.f:290.f);
    float d=1/(1.f+.57f*age);
    float height=age*(vy*d-905.f*age);
    float depth=1-(z-.5f)*age*.68f;
    float x=352.f+(x0-352.f+age*vx*d)/depth,y=182.f+(y0-182.f-height)/depth;
    float op=fade(1.2f+height/23.f)*fade(1.f-age*.97f)*fade(age/.023f);
    if(grind)op*=fade((297.f-y)/17.f);
    float size=.21f+.73f*r*r+1.45f*powf(r,11);
    float amp=(.37f+.66f*b+.48f*powf(e,7))*(.83f+.27f*clampf((x-260.f)/132.f));
    RGBd c=palette[idx];
    dot(x,y,vx*d*d,1810*age-vy*d*d,size,op*(.41f+.59f*wgt),{amp*c.r,amp*c.g,amp*c.b},powf(2*std::abs(z-.5f),5)*2.3f);
   }
  }
  if(A==127||A==175||A==202||A==229||A==304||A==333){
   seed+=A;
   for(int i=0;i<400;i++){
    float z=random(),x0=random()*860-80,y0=random()*480-50,r=random(),pulse=random(),az=random()*6.28f;
    float x=x0+(z*42+15)*t+5*sinf(az+2*t),y=y0-(14+6*r)*t+4*cosf(az+2*t);
    float intensity=expf(-powf((x-.43f*y-283.f)/176,2));
    float op=(.26f+.23f*cosf(pulse*6.28f+t*3))*intensity;
    if(A==175)op*=fade((y-177)/39);
    dot(x,y,21,-8,.31f+.98f*r*r,op,{1.3f,.99f,.64f},z*z*2);
   }
  }
 }
};
