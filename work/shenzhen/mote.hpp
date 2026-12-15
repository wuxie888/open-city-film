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
  if(a==0||a==35||a==57||a==78||a==98||a==361){
    bool ship=a==361;
    int N=a==0?2603:a==98?418:1083;
    seed=a+880;
    for(int i=0;i<N;i++){
      float b=random(),e=random(),k=random(),m=random(),r=random(),u=random(),d=random(),j=random();
      float age=t-e*(a==0?1.6f:.94f)+.239f;
      float x0=872*b-84,dx=(d-.48f)*123,vy=106+242*k;
      float yy=166+.00063f*(x0-352)*(x0-352);
      if(a==35){age=t-.44f-e*.18f;vy=72+543*k;dx=(b-.5f)*964;x0=351+(r-.5f)*432;yy=126+188*(r-.5f)*(r-.5f)+57*(j-.43f);}
      if(a==57)yy+=32;
      if(a==0)yy+=56-94*s;
      if(a==78){yy+=186;vy*=.54f;}
      if(a==98){age=t-.25f-.19f*e;vy=-30;yy+=r*161.;}
      if(ship){x0=(b<.5f?0:704)+(b<.5f?1:-1)*(153*e+32);yy=134+(1-e)*185;vy=71*k;dx=(b<.5f?-1:1)*(47+121*r);}
      if(age<0||age>.672f)continue;
      float y=yy+age*(680*age-vy),x=x0+age*dx;
      float aa=fade(age*25)*fade((.65f-age)*5.4f);if(a==35)aa*=.64f;
      if(a!=35&&a!=98)aa*=fade((yy+38-y)/54.f);
      dot(x,y,dx,1360*age-vy,.36f+1.42f*u*u,aa*(.6f+j*.33f),{.92f,.983f,1.07f},m*m*m*1.72f);
    }
  }
  if(a==296){
   for(int i=0;i<143;i++){
    float b=random(),v=random(),e=random(),m=random(),j=random();
    float age=t-(i<84?.015f:.44f)-e*.073f;
    if(age<0)continue;
    float vx=(b-.47f)*822.,vy=-352*v;
    dot(413+vx*age,174+age*(453*age+vy),vx*4,4*(vy+906*age),.46f+j*.74f,fade((.36f-age)*5.),{1.71f,.68f+.5f*m,.38f},.2f*m);
   }
  }
 }
};
