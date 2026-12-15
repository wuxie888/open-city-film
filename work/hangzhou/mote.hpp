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
  float t=f/25.f,s=f/float(len-1),g=a/25.f+t;
  if(a<=95){
    for(int i=0;i<1100;i++){
      float x=random(),y=random(),b=random(),z=random(),w=random(),speed=210+z*640;
      float yy=fmodf(y*520+t*speed,520.f)-41;
      float xx=fmodf(x*850-104*z*t+887,850.f)-77;
      float op=(.064+.22*b)*(a==95?1:a==0?.57:.78);
      dot(xx,yy,-110*z,speed,.32+.72*powf(w,4),op,{.961f,.997f,1.06f},powf(w,7)*2.11);
    }
    if(a==0||a==63||a==95){
     for(int i=0;i<195;i++){
       float d=random(),e=random(),b=random(),wt=random(),r=random(),age=t-.058*wt-(a==0?.8:a==63?.44:.36);
       if(age<0)continue;
       float v=460*e+36,dx=(d-.5)*625;
       float x=352+age*dx+(b-.5)*42,y=(a==0?158:a==63?153:148)+age*(865*age-v);
       dot(x,y,dx,-v+1730*age,.42+1.6*r*r,fade((185-y)/37)*(.3+.57*b),{1.03f,1.03f,1.07f},wt*wt*.91f);
     }
    }
  }
  if(a==303||a==215||a==357||a==369||a==403||a==236){
   for(int i=0;i<(a==403?57:178);i++){
    float x0=random()*865-87,y0=random()*524-70,j=random(),k=random(),az=6.28*random();
    float x=x0+t*(j*34+23)+7*sinf(t*3+az),y=y0-t*(k*57+8)+3*cosf(t*4+az);
    float bright=.14+.15*cosf(az+t*2.);
    dot(x,y,35,-36,.33+1.09*j*j,bright,{1.25f,1.09f,.72f},powf(k,4)*1.72f);
   }
  }
 }
};
