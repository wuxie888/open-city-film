#include <cstring>
#include "particles.hpp"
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
// CLI main plate, aux plate/sequence, width, first, length, optional subsample
int main(int count,const char** args) {
 @autoreleasepool {
 if(count<6)return 2;
 int w=atoi(args[3]),h=w*9/16,bytes=w*h*4,A=atoi(args[4]),L=atoi(args[5]),step=count>6?atoi(args[6]):1;
 auto gpu=MTLCreateSystemDefaultDevice();if(!gpu)return 3;NSError* err=nil;
 auto source=[NSString stringWithContentsOfFile:@"light.metal" encoding:NSUTF8StringEncoding error:&err];
 auto lib=[gpu newLibraryWithSource:source options:nil error:&err];
 if(!lib){NSLog(@"%@",err);return 2;}
 auto state=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:@"expose"] error:&err];
 if(!state){NSLog(@"%@",err);return 2;}
 auto queue=[gpu newCommandQueue];auto still=plate(gpu,args[1]);
 if(!still)return 2;
 bool seq=strchr(args[2],'%')!=nullptr;
 auto fixed=seq?nil:plate(gpu,args[2]);
 auto dst=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 auto dust=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 for(int f=0;f<L;f+=step)@autoreleasepool{
  auto aux=fixed;
  if(seq){char path[1024];snprintf(path,1024,args[2],A+f);aux=plate(gpu,path);}
  if(!aux)return 4;
  auto cmd=[queue commandBuffer];auto enc=[cmd computeCommandEncoder];
  int param[]={w,h,f,A,L};
 Mist field(w,h,dust.contents);field.shoot(A,f,L);[enc setBuffer:dust offset:0 atIndex:2];
  [enc setComputePipelineState:state];[enc setTexture:still atIndex:0];[enc setTexture:aux atIndex:1];[enc setBuffer:dst offset:0 atIndex:0];[enc setBytes:param length:sizeof(param) atIndex:1];
  [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
  [enc endEncoding];[cmd commit];[cmd waitUntilCompleted];
  if(cmd.error){NSLog(@"%@",cmd.error);return 3;}
  if(fwrite(dst.contents,1,bytes,stdout)!=bytes)return 5;
 }
 }
 return 0;
}
