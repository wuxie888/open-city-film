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
 (0,43,'更鼓','Watch Drum',104),
 (43,77,'城砖覆雪','Snow on the Wall',177),
 (77,99,'宫瓦','Imperial Tiles',135),
 (99,132,'铜门钉','Brass Door Stud',148),
 (132,187,'鸽哨','Pigeon Whistles',143),
 (187,209,'胡同车铃','Bicycle Bell',119),
 (209,248,'胡同小吃','Street Snacks',144),
 (248,275,'吊炉烤鸭','Peking Duck',143),
 (275,292,'铜锅涮肉','Copper Hot Pot',101),
 (292,308,'盖碗茶','Gaiwan Tea',123),
 (308,352,'京戏','Peking Opera',104),
 (352,379,'京作','Beijing Crafts',132),
 (379,401,'红灯笼','Red Lantern',125),
 (401,435,'鼓楼','Drum Tower',132),
 (439,500,'鼓楼听京','Beijing',161)
]
lines=[head.rstrip()]
for a,b,cn,en,y in T:
    dark=a in [43,132]
    c='251916' if dark else 'DDF3FF'
    shadow='FFFBF4' if dark else '0F0703'
    last=a==439
    labels=[(en,'Baskerville',63,y,1.10),(cn,'Songti SC',45,y+64,5.2)]
    if last: labels=[(cn,'Songti SC',106,152,19.),(en,'Baskerville',57,248,3.)]
    for label,font,size,yy,space in labels:
        env=r'\fad(390,0)' if last else ''
        soft=a in [0,187,209,275,292,308]
        edge=r'\3a&H47&\bord4.1\blur7' if soft else r'\3a&H69&\bord2.6\blur6'
        if dark: edge=r"\3a&H86&\bord2.9\blur6"
        style=rf'\an5\pos({960+round(space/2)},{yy})\fn{font}\fs{size}\fsp{space}\1c&H{c}&\3c&H{shadow}&{edge}\shad0{env}'
        lines.append(f'Dialogue: 0,{tc(a)},{tc(b)},Type,,0,0,0,,{{{style}}}{label}')
Path('titles.ass').write_text('\n'.join(lines)+'\n')
Path('timeline.json').write_text(json.dumps(dict(fps=25,frames=500,cuts=[0,43,77,99,132,187,209,231,248,264,275,292,308,325,352,363,379,401],titles=T,notes={'10/21/32':'更鼓落槌','122':'门钉金光','132/143':'双鸽离檐','308/314/319':'戏鼓三击','325':'梅花扇打开','379/385/390/396':'灯笼四次透光','401':'鼓楼全景','425':'远鼓','435':'钟声','439':'片名渐显'}),indent=2,ensure_ascii=False))
