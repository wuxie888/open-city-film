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
int main(int argc, const char** argv) {
 @autoreleasepool {
    if(argc!=7) {fprintf(stderr,"finale shader path start step width length\n");return 2;}
    int w=atoi(argv[5]),h=w*9/16,bytes=w*h*4;
    auto gpu=MTLCreateSystemDefaultDevice();
    if(!gpu) return 2;
    NSError* err=nil;
    auto source=[NSString stringWithContentsOfFile:@(argv[1]) encoding:NSUTF8StringEncoding error:&err];
    if(!source){NSLog(@"%@",err);return 2;}
    auto lib=[gpu newLibraryWithSource:source options:nil error:&err];
    if(!lib){NSLog(@"%@",err);return 2;}
    auto bank=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:@"city"] error:&err]; if(!bank){NSLog(@"%@",err);return 2;}
    auto state=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:@"expose"] error:&err];
    if(!state){ NSLog(@"%@",err);return 2; }
    auto queue=[gpu newCommandQueue];auto still=plate(gpu,argv[2]);
    if(!still) return 2;
    auto desc=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float width:1920 height:1080 mipmapped:YES];
    desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;desc.storageMode=MTLStorageModePrivate;
    auto front=[gpu newTextureWithDescriptor:desc];
    id<MTLBuffer> dst[3];id<MTLCommandBuffer> tickets[3];
    for(int j=0;j<3;j++) dst[j]=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
    for(int f=0;f<atoi(argv[6])+2;f++) @autoreleasepool {
        int i=f%3;
        if(f<atoi(argv[6])) {
            auto cmd=[queue commandBuffer];
            auto enc=[cmd computeCommandEncoder];
            int param[]={w,h,atoi(argv[3])+f*atoi(argv[4]),0,0};
            [enc setComputePipelineState:bank];[enc setTexture:still atIndex:0];[enc setTexture:front atIndex:1];
            [enc setBytes:param length:sizeof(param) atIndex:1];
            [enc dispatchThreads:MTLSizeMake(1920,1080,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
            [enc endEncoding];auto blit=[cmd blitCommandEncoder];[blit generateMipmapsForTexture:front];[blit endEncoding];
            enc=[cmd computeCommandEncoder];[enc setTexture:front atIndex:1];
            [enc setComputePipelineState:state];
            [enc setTexture:still atIndex:0];[enc setBuffer:dst[i] offset:0 atIndex:0];
            [enc setBytes:param length:sizeof(param) atIndex:1];
            [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
            [enc endEncoding];[cmd commit];tickets[i]=cmd;
        }
        if(f>=2){
            int j=(f-2)%3;
            [tickets[j] waitUntilCompleted];
            if(tickets[j].error){NSLog(@"%@",tickets[j].error);return 3;}
            if(fwrite(dst[j].contents,1,bytes,stdout)!=bytes) return 3;
        }
    }
 }
 return 0;
}
