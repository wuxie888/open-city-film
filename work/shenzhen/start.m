kernel void expose(Plate src [[texture(0)]],Plate aux [[texture(1)]],device uchar4 *dst [[buffer(0)]],constant Frame& v [[buffer(1)]],device const uchar4 *dust [[buffer(2)]],uint2 id [[thread_position_in_grid]]){
 float2 uv=(float2(id)+.5)/float2(v.w,v.h),p=uv*D;
 float f=v.f,s=f/max(1.,float(v.L-1)),t=f/25.;
 int a=v.A; float3 c=tex(src,p);
