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
// Render the Shanghai opening in source coordinates and stream RGBA to ffmpeg.
int main(int count,const char** args) {
 @autoreleasepool {
 if(count!=2)return 2;
 constexpr int w=1920,h=1080,bytes=w*h*4,L=60;
 auto gpu=MTLCreateSystemDefaultDevice();if(!gpu)return 3;NSError* err=nil;
 auto source=[NSString stringWithContentsOfFile:@"clock.metal" encoding:NSUTF8StringEncoding error:&err];
 auto lib=[gpu newLibraryWithSource:source options:nil error:&err];
 if(!lib){NSLog(@"%@",err);return 2;}
 auto state=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:@"expose"] error:&err];
 if(!state){NSLog(@"%@",err);return 2;}
 auto queue=[gpu newCommandQueue];auto still=plate(gpu,args[1]);
 if(!still || still.width!=5288 || still.height!=4760){fprintf(stderr,"Expected the 5288x4760 Shanghai artboard.\n");return 2;}
 auto dst=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 for(int f=0;f<L;++f)@autoreleasepool{
  auto cmd=[queue commandBuffer];auto enc=[cmd computeCommandEncoder];
  int param[]={w,h,f};
  [enc setComputePipelineState:state];[enc setTexture:still atIndex:0];[enc setBuffer:dst offset:0 atIndex:0];[enc setBytes:param length:sizeof(param) atIndex:1];
  [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
  [enc endEncoding];[cmd commit];[cmd waitUntilCompleted];
  if(cmd.error){NSLog(@"%@",cmd.error);return 3;}
  if(fwrite(dst.contents,1,bytes,stdout)!=bytes)return 5;
 }
 }
 return 0;
}
