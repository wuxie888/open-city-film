#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
#include <cstdio>
#include <vector>

static id<MTLTexture> plate(id<MTLDevice> dev, const char* file) {
    NSURL* url=[NSURL fileURLWithPath:@(file)];
    auto src=CGImageSourceCreateWithURL((__bridge CFURLRef)url,NULL);
    if(!src) return nil;
    auto image=CGImageSourceCreateImageAtIndex(src,0,NULL);
    CFRelease(src);
    if(!image) return nil;
    int w=CGImageGetWidth(image),h=CGImageGetHeight(image);
    auto cs=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    std::vector<uint8_t> rgba(w*h*4);
    auto ctx=CGBitmapContextCreate(rgba.data(),w,h,8,w*4,cs,kCGImageAlphaPremultipliedLast|kCGBitmapByteOrder32Big);
    CGContextDrawImage(ctx,CGRectMake(0,0,w,h),image);
    CGContextRelease(ctx);CGColorSpaceRelease(cs);CGImageRelease(image);
    auto desc=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:w height:h mipmapped:NO];
    auto tex=[dev newTextureWithDescriptor:desc];
    [tex replaceRegion:MTLRegionMake2D(0,0,w,h) mipmapLevel:0 withBytes:rgba.data() bytesPerRow:4*w];
    return tex;
}
#include <cmath>
#include <algorithm>
#include <random>
constexpr int w=1920,h=1080,bytes=w*h*4;
static void dust(float *buffer, int f) {
 std::fill(buffer,buffer+w*h,0.f);
 std::mt19937 gen(485);
 auto r=[&](){return gen()/4294967296.f;};
 auto speck=[&](float x,float y,float rad,float lum,float vx,float vy) {
    int range=std::ceil(rad*2);
    for (int j=0;j<5;j++) {
     float t=(j-2)*.043;
     float u=x+vx*t,v=y+vy*t;
     for(int a=std::max(0,int(v)-range);a<=std::min(h-1,int(v)+range);a++)
      for(int b=std::max(0,int(u)-range);b<=std::min(w-1,int(u)+range);b++){
        float k=((a-v)*(a-v)+(b-u)*(b-u))/(rad*rad);
        if(k<4) buffer[a*w+b]+=lum*.2f*expf(-k);
      }
    }
 };
 for (int n=0;n<210;n++){
   float a=r()*3000,b=r()*1200,s=r(),d=r(),l=r();
   speck(fmod(a+f*(1.+s),2100)-90.,fmod(b+f*(.5+d*.4),1200)-60,.75+7.*s*s*s,.0017+l*l*l*.046/(1+s*9.),1,1);
 }
 bool opera=f>=308;
 for(int beat:{10,21,32,308,314,319}) {
   if(opera!=(beat>=308))continue;
   float dt=f-beat;
   float x=beat==10?1010:beat==21?960:beat==32?990:beat==308?837:beat==314?1090:865;
   float E=opera?.76f:beat==32?.55f:1.f;
   float zoom=opera?1.145f+(f-308)*.002f:1.045f+f*.00175f;
   for (int i=0;i<(opera?170:390);i++) {
    float speed=r(), vert=r(), wide=r(),scatter=r(), lift=r(),brightness=r(),focus=r(),size=r(),drift=r();
    float t=dt+.14f-.8f*lift;
    if(t<0||t>21)continue;
    float s=(1.-expf(-.105*t))/.105;
    float vx=(speed-.46)*85*E+(drift-.5f)*8.f;
    float X=x+(scatter-.5)*92+(wide-.5)*220+vx*s;
    float Y=(opera?405:558)-E*((vert*vert*40.+6.)*s-.42*t*t);
    float alpha=std::min(1.f,((opera?405:558)-Y)*.09f)*expf(-.15*t);
    float rad=.67+size*1.17+7.f*powf(focus,5);
    float intensity=(.018f+.57f*powf(brightness,6))*alpha/(rad*rad)*2;
    speck((X-960)*zoom+960-(opera?(f-316)*2.5:(f-20)*1.45),
          (Y-540)*zoom+540+(opera?59:39),rad,std::max(0.f,intensity),vx*expf(-.105*t),-E*((vert*vert*40+6.)*expf(-.105*t)-.84*t));
   }
 }
}
int main(int argc,const char** argv) {
 @autoreleasepool {
 if(argc!=3)return 2;
 int a=atoi(argv[1]),b=atoi(argv[2]);
 auto gpu=MTLCreateSystemDefaultDevice();if(!gpu)return 3;NSError* err=nil;
 auto source=[NSString stringWithContentsOfFile:@"drums.metal" encoding:NSUTF8StringEncoding error:&err];
 auto lib=[gpu newLibraryWithSource:source options:nil error:&err];
 if(!lib){NSLog(@"%@",err);return 2;}
 auto queue=[gpu newCommandQueue];auto still=plate(gpu,a<308?"tower.png":"opera.png");
 if(!still)return 2;
 auto ps=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:@"drum"] error:&err];
 if(!ps){NSLog(@"%@",err);return 2;}
 auto dst=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 auto dustMap=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 for(int f=a;f<=b;f++)@autoreleasepool{
  dust((float*)dustMap.contents,f);
  auto cmd=[queue commandBuffer];auto enc=[cmd computeCommandEncoder];
  [enc setTexture:still atIndex:0];[enc setBuffer:dst offset:0 atIndex:0];
  [enc setBytes:&f length:sizeof(f) atIndex:1];[enc setBuffer:dustMap offset:0 atIndex:2];
  [enc setComputePipelineState:ps];
  [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
  [enc endEncoding];[cmd commit];[cmd waitUntilCompleted];
  if(cmd.error){NSLog(@"%@",cmd.error);return 3;}
  if(fwrite(dst.contents,1,bytes,stdout)!=bytes)return 5;
 }
 }
 return 0;
}
