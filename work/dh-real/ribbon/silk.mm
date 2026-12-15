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
// The geometry and exposure passes share a single command buffer per frame.
int main(int argc, const char** argv) {
 @autoreleasepool {
 if(argc!=2)return 2;
 constexpr int w=1920,h=1080,bytes=w*h*4;
 auto gpu=MTLCreateSystemDefaultDevice();if(!gpu)return 3;NSError* err=nil;
 auto source=[NSString stringWithContentsOfFile:@"silk.metal" encoding:NSUTF8StringEncoding error:&err];
 auto lib=[gpu newLibraryWithSource:source options:nil error:&err];
 if(!lib){NSLog(@"%@",err);return 2;}
 auto queue=[gpu newCommandQueue];auto still=plate(gpu,argv[1]);
 if(!still || still.width!=2716 || still.height!=1520){fprintf(stderr,"Expected the 2716x1520 silk detail.\n");return 2;}
 id<MTLComputePipelineState> ps[4];
 int j=0;
 for(NSString* op in @[@"bend",@"solar",@"expose",@"printFrame"]){
  ps[j]=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:op] error:&err];
  if(!ps[j++]){NSLog(@"%@",err);return 2;}
 }
 auto dst=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 auto cloth=[gpu newBufferWithLength:(w+1)*2*(129+16)*16 options:MTLResourceStorageModePrivate];
 auto lux=[gpu newBufferWithLength:(w+1)*2*(129+16)*4 options:MTLResourceStorageModePrivate];
 auto accum=[gpu newBufferWithLength:w*h*16 options:MTLResourceStorageModePrivate];
 constexpr int samples=12;
 for(int f=0;f<48;++f)@autoreleasepool{
  auto cmd=[queue commandBuffer];auto enc=[cmd computeCommandEncoder];
  [enc setTexture:still atIndex:0];[enc setBuffer:dst offset:0 atIndex:0];
  [enc setBuffer:lux offset:0 atIndex:4];
  [enc setBuffer:cloth offset:0 atIndex:2];[enc setBuffer:accum offset:0 atIndex:3];
  for(int s=0;s<samples;++s){
   int param[]={w,h,f,s,samples};
   [enc setBytes:param length:sizeof(param) atIndex:1];
   for(int k=0;k<3+(s==samples-1);++k){
    [enc setComputePipelineState:ps[k]];
    if(!k)[enc dispatchThreads:MTLSizeMake(w+1,2,1) threadsPerThreadgroup:MTLSizeMake(64,1,1)];
    else if (k==1)[enc dispatchThreads:MTLSizeMake(w+1,258,1) threadsPerThreadgroup:MTLSizeMake(8,16,1)];
    else [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
    if (k<3)[enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
   }
  }
  [enc endEncoding];[cmd commit];[cmd waitUntilCompleted];
  if(cmd.error){NSLog(@"%@",cmd.error);return 3;}
  if(fwrite(dst.contents,1,bytes,stdout)!=bytes)return 5;
 }
 }
 return 0;
}
