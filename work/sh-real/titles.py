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
# Adjacent macro scenes share a caption to make the changing silhouettes easy to follow.
T=[
 (0,60,'外滩钟楼','Bund Clock Tower',153),
 (60,91,'浦江轮渡','Huangpu Ferry',220),
 (91,139,'雨中舷窗','Rain on the Porthole',109),
 (139,171,'弄堂单车','Bicycle in the Lanes',129),
 (171,218,'武康路','Wukang Road',118),
 (218,256,'咖啡馆','Coffeehouse',159),
 (256,284,'黑胶唱片','Vinyl Record',151),
 (284,316,'爵士乐','Jazz Club',157),
 (316,349,'旗袍','Qipao',168),
 (349,385,'珠光镜影','Pearls & Mirrors',163),
 (385,413,'东方明珠','Oriental Pearl',144),
 (434,500,'浦江圆舞曲','Shanghai',228)
]
lines=[head.rstrip()]
for a,b,cn,en,y in T:
    dark=a in [60,139]
    c='271911' if dark else 'E3F5FF'
    shadow='FFFBF4' if dark else '0F0703'
    last=a==434
    labels=[(en,'Baskerville',62,y,1.15),(cn,'Songti SC',44,y+63,5.1)]
    if last: labels=[(cn,'Songti SC',106,217,18.),(en,'Baskerville',56,310,3.)]
    for label,font,size,yy,space in labels:
        env=r'\fad(360,0)' if last else ''
        soft=a in [0,91,171,385]
        edge=r'\3a&H2D&\bord5.2\blur8' if soft else r'\3a&H52&\bord2.9\blur5'
        if dark: edge=r"\3a&H86&\bord2.9\blur6"
        style=rf'\an5\pos({960+round(space/2)},{yy})\fn{font}\fs{size}\fsp{space}\1c&H{c}&\3c&H{shadow}&{edge}\shad0{env}'
        lines.append(f'Dialogue: 0,{tc(a)},{tc(b)},Type,,0,0,0,,{{{style}}}{label}')
Path('titles.ass').write_text('\n'.join(lines)+'\n')
Path('timeline.json').write_text(json.dumps(dict(fps=25,frames=500,cuts=[0,60,91,139,171,187,218,256,284,300,316,333,349,362,385,413],titles=T),indent=2,ensure_ascii=False))
