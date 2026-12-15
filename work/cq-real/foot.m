 c*=1.0-.095*dot(uv-.5,uv-.5);
 float grit=(dice(float2(id)+float(v.f)*5.2)-.5)*.009;
 c+=grit;
 dst[id.y*v.w+id.x]=uchar4(uchar3(saturate(c)*255.+.5),255);
}
