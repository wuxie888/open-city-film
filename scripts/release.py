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
def type_set(p,folder):
 lines=[head.rstrip()]
 for a,b,cn,en,y,dark,*horiz in p['titles']:
    c='251916' if dark else 'DDF3FF'
    shadow='FFFBF4' if dark else '0F0703'
    last=b==500
    labels=[(en,'Baskerville',63,y,1.10),(cn,'Songti SC',45,y+64,5.2)]
    if last: labels=[(cn,'Songti SC',106,y,19.),(en,'Baskerville',57,y+96,3.)]
    for label,font,size,yy,space in labels:
        env=r'\fad(390,0)' if last else ''
        soft=True
        edge=r'\3a&H47&\bord4.1\blur7' if soft else r'\3a&H69&\bord2.6\blur6'
        if dark: edge=r"\3a&H63&\bord3.6\blur6"
        style=rf'\an5\pos({(horiz[0] if horiz else 960)+round(space/2)},{yy})\fn{font}\fs{size}\fsp{space}\1c&H{c}&\3c&H{shadow}&{edge}\shad0{env}'
        lines.append(f'Dialogue: 0,{tc(a)},{tc(b)},Type,,0,0,0,,{{{style}}}{label}')
 (folder/'titles.ass').write_text('\n'.join(lines)+'\n')

if __name__=='__main__':
    import json,sys,subprocess
    from pathlib import Path
    from render import ROOT,CITIES
    folder=ROOT/'work'/CITIES[sys.argv[1]][1]
    if (folder/'titles.py').exists():
        subprocess.run([sys.executable,'titles.py'],cwd=folder,check=True)
    else:
        type_set(json.loads((folder/'plan.json').read_text()),folder)
