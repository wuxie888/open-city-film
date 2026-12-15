from pathlib import Path
import json
def tc(f): return f'0:00:{f//25:02}.{(f%25)*4:02}'
head="""[Script Info]
ScriptType: v4.00+
PlayResX: 1920
PlayResY: 1080
ScaledBorderAndShadow: yes
YCbCr Matrix: TV.709
WrapStyle: 2

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Type,Baskerville,56,&H00FFFFFF,&HFFFFFFFF,&H76000000,&H96000000,0,0,0,0,100,100,0,0,1,0,0,5,0,0,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
T=[(0,42,'朝天门大桥','Chaotianmen Bridge'),(42,67,'江边系缆','Mooring Rope'),(67,87,'钢缆','Steel Cable'),(87,136,'李子坝','Liziba Station'),(136,158,'小黄车','Yellow Cab'),(158,224,'长江索道','Yangtze Cableway'),(224,257,'老茶馆','Teahouse'),(257,309,'江湖味','Flavours of Chongqing'),(309,345,'锣响灯明','Lights at Dusk'),(345,382,'一盏灯','A Single Lantern'),(382,431,'洪崖洞','Hongya Cave'),(441,500,'一呼过江','Chongqing')]
lines=[head.rstrip()]
for a,b,cn,en in T:
    dark=a in [0,42,67,136,158]
    c='281E18' if dark else 'DDF5FF'
    shadow='FFEFE5' if dark else '120D06'
    last=a==441
    y={0:279,87:223,158:220,224:226,257:238,345:241}.get(a,251)
    # The original order from the ten-city series is maintained until the last title.
    labels=[(en,'Baskerville',65,y,1.12),(cn,'Songti SC',45,y+66,5.)]
    if last:labels=[(cn,'Songti SC',101,209,19.),(en,'Baskerville',54,297,3.)]
    for label,font,size,yy,space in labels:
        env=r'\fad(380,0)' if last else r'\fad(110,220)' if a==382 else ''
        edge=r'\3a&H3A&\bord3.6\blur6' if a in [87,224,257] else r'\3a&H5A&\bord2.3\blur5'
        style=rf'\an5\pos({960+round(space/2)},{yy})\fn{font}\fs{size}\fsp{space}\1c&H{c}&\3c&H{shadow}&{edge}\shad0{env}'
        lines.append(f'Dialogue: 0,{tc(a)},{tc(b)},Type,,0,0,0,,{{{style}}}{label}')
Path('titles.ass').write_text('\n'.join(lines)+'\n')
Path('timeline.json').write_text(json.dumps(dict(fps=25,frames=500,cuts=[0,42,67,87,136,158,224,257,268,277,284,290,309,318,345,358,382],titles=T),indent=2,ensure_ascii=False))
