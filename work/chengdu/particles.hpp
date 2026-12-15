#define CHENGDU 1
#pragma once
#include <algorithm>
#include <cmath>
#include <random>
using namespace std;
struct Mist{
 int w,h;
 unsigned char *pixels;
 float k;
 Mist(int W,int H,void* p):w(W),h(H),pixels((unsigned char*)p),k(w/704.f){}
 // Screen-facing Gaussian caustics. Integrate a short shutter segment at velocity v.
 void glow(float x,float y,float r,float br,float vx=0,float vy=0,float R=1,float G=.93,float B=.78){
  if(x<-30||x>734||y<-30||y>426||br<=.002)return;
  float len=hypotf(vx,vy);
  int steps=min(32,1+int(len/(r+.05f)*.5f));
  r=max(.58f,r*k);int m=ceilf(r*2);
  for(int n=0;n<steps;n++){
   float dt=.48f*((n+.5f)/steps-.5f);
   float X=(x+vx*dt)*k,Y=(y+vy*dt)*k;
   for(int j=max(0,(int)Y-m);j<=min(h-1,(int)Y+m);j++)
    for(int i=max(0,(int)X-m);i<=min(w-1,(int)X+m);i++){
     float q=((i-X)*(i-X)+(j-Y)*(j-Y))/(r*r);
     if(q>4)continue;
     float b=br*255.f/steps*expf(-q);
     auto p=pixels+(j*w+i)*4;
     p[0]=min(255.f,p[0]+b*R+.5f);p[1]=min(255.f,p[1]+b*G+.5f);p[2]=min(255.f,p[2]+b*B+.5f);
     p[3]=min(255.f,p[3]+b*.64f+.5f);
    }
  }
 }
 void shoot(int a,int f,int L){
  memset(pixels,0,w*h*4);
  mt19937 gen(626+a);
  auto r=[&](){return gen()/4294967296.f;};
  float s=f/float(L-1);
  for(int i=0;i<130;++i){
   float x=r()*830-68,y=r()*490-65,z=r(),b=r();
   glow(x+f*.62f+6*sin(y+s*3),y+f*.35f+9*cos(x+s*4),.27f+2.93f*z*z*z,(.035+.14*b*b*b)/(1+z*7));
  }
#ifdef CHENGDU
  if(a==80||a==102||a==47||a==401){
   int count=a==80?980:a==102?86:24;
   for(int i=0;i<count;++i){
    float x=r()*802,y=r()*493,b=r(),d=r(),v=(a==401?7.f:19.f)+d*19.f;
    x=fmodf(x+f*v*.115f,802)-49;
    y=fmodf(y+f*v,493)-48;
    if(a!=80&&y>152&&b<.78)continue;
    glow(x,y,.33f+1.43f*d*d*d*d,(.2f+.86f*b*b)/(1+d*1.7),v*.115,v,.8,.94,1.);
   }
  }
  if(a==80||a==47)for(int j=0;j<4;++j)for(int i=0;i<48;++i){
   float x=a==47?416.f:float(131+116*j),y=a==47?140.f:175.f;
   if(a==47&&j>0)continue;
   float dt=f-(a==47?11:2+3*j)-.7*r();
   float vx=(r()-.5)*15,vy=-r()*8-.4,d=r(),b=r();
   if(dt<0)continue;
   y+=vy*dt+.57*dt*dt;
   if(y>178)continue;
   glow(x+vx*dt,y,.34+d*.98,expf(-dt*.18)*(.41+b),vx,vy+1.14*dt);
  }
  bool fire=a==243;
#else
  bool fire=a==399;
  if(a==0)for(int beat:{0,4,14,23,35,39}){
   for(int i=0;i<440;++i){
    float dt=f-beat+1.7f-4.9f*r();
    float x=r()*460+79,dist=r(),b=r(),h=r(),d=r(),side=r();
    if(dt<0||dt>17)continue;
    float vx=(side-.24)*8,vy=-3-h*h*11;
    float y=166.f+(x-318.f)*(x-318.f)*.00103f+vy*dt+.92f*dt*dt;
    if(y>223)continue;
    glow(x+vx*dt,y,.21f+1.1f*d*d+2.61f*powf(d,16),(.18f+1.7f*b*b)*expf(-.11f*dt)/(1+d*d),vx,vy+dt*1.84,1,.84,.71);
   }
  }
#endif
  if(fire)for(int j:{0,5,10}){
   for(int i=0;i<166;++i){
    float x=r()*566+69,dt=f-j-r()*3.8;
    float vx=(r()-.5)*24,vy=-6-25*r(),d=r(),b=r(),y=310+r()*58;
    if(dt<0)continue;
    float q=(1-expf(-.041*dt))/.041f;
    x+=vx*q+13*sin(dt*.28+x);y+=vy*q+.36*dt*dt;
    float a=b*b*expf(-.073f*dt);
    glow(x,y,.43f+1.52f*d*d,a*3.6,vx,vy+dt*.72,1,.52,.11);
    glow(x,y,2+d*4,.20*a,vx,vy,.99,.29,.03);
   }
  }
#ifndef CHENGDU
  if(a==223)for(int beat:{0,5,12,17})for(int i=0;i<135;++i){
   float dt=f-beat-r()*.68f;
   float vx=(r()-.5)*18,vy=-1-15*r(),x=(beat==0||beat==12?275:441)+58*(r()-.5);
   float z=r(),b=r();
   if(dt<0||dt>11)continue;
   float y=163+dt*vy+.63*dt*dt;
   glow(x+vx*dt,y,.27f+.91f*z*z,(.15f+.66f*b*b)*expf(-dt*.34f),vx,vy+1.26*dt);
  }
#endif
 }
};
