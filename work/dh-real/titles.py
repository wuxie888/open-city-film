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
 (0,35,'一粒沙','A Grain of Sand',185),
 (35,60,'鸣沙山','Mingsha Dunes',192),
 (60,127,'丝路驼队','Silk Road Caravan',169),
 (127,148,'驼铃','Camel Bell',156),
 (148,175,'琵琶','Pipa',156),
 (175,202,'莫高窟','Mogao Caves',133),
 (202,229,'莫高窟','Mogao Caves',133),
 (229,279,'矿物颜料','Mineral Pigments',161),
 (279,304,'石青入水','Azurite',154),
 (304,333,'莲花藻井','Lotus Ceiling',145),
 (333,396,'飞天衣带','Flying Ribbons',160),
 (396,438,'沙海星河','Stars over the Dunes',174),
 (443,500,'沙中一色','Dunhuang',203)
]
lines=[head.rstrip()]
for a,b,cn,en,y in T:
    dark=a in [35,60,175,279]
    c='251916' if dark else 'DDF3FF'
    shadow='FFFBF4' if dark else '0F0703'
    last=a==443
    labels=[(en,'Baskerville',63,y,1.10),(cn,'Songti SC',45,y+64,5.2)]
    if last: labels=[(cn,'Songti SC',109,202,19.),(en,'Baskerville',58,298,3.)]
    for label,font,size,yy,space in labels:
        env=r'\fad(390,0)' if last else ''
        soft=a in [127,148,304]
        edge=r'\3a&H47&\bord4.1\blur7' if soft else r'\3a&H69&\bord2.6\blur6'
        if dark: edge=r"\3a&H86&\bord2.9\blur6"
        style=rf'\an5\pos({960+round(space/2)},{yy})\fn{font}\fs{size}\fsp{space}\1c&H{c}&\3c&H{shadow}&{edge}\shad0{env}'
        lines.append(f'Dialogue: 0,{tc(a)},{tc(b)},Type,,0,0,0,,{{{style}}}{label}')
Path('titles.ass').write_text('\n'.join(lines)+'\n')
Path('timeline.json').write_text(json.dumps(dict(fps=25,frames=500,cuts=[0,35,60,127,148,175,202,229,243,252,260,269,279,291,304,333,348,396,414,438],titles=T,notes={'304':'线稿与彩色藻井合成','414':'晚霞转入星河，连续过渡'}),indent=2,ensure_ascii=False))
