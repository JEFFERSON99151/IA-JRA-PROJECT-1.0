#!/usr/bin/env python3
"""Generate twelve distinct, seamless cyber motion loops for JRA themes."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math, os, random, subprocess

W, H, FPS, FRAMES = 540, 960, 12, 48
OUT = "assets/videos"
os.makedirs(OUT, exist_ok=True)
FONT_PATH = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONT = ImageFont.truetype(FONT_PATH, 15)
SMALL = ImageFont.truetype(FONT_PATH, 10)

THEMES = [
    ("anonymous", (164, 65, 255), "glitch"),
    ("blood", (255, 35, 65), "redcode"),
    ("purple", (174, 105, 255), "neongrid"),
    ("matrix", (45, 255, 115), "matrix"),
    ("cyberBlue", (40, 190, 255), "hud"),
    ("light", (225, 245, 255), "hologram"),
    ("titanium", (190, 205, 220), "metal"),
    ("crimson", (225, 25, 75), "hex"),
    ("emerald", (0, 220, 155), "circuit"),
    ("amoled", (235, 240, 255), "monochrome"),
    ("arctic", (105, 225, 255), "ice"),
    ("sunset", (255, 145, 70), "sunset"),
]

def mix(a, b, t):
    return tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))

def background(kind, accent, frame):
    t = frame / FRAMES
    top = (4, 7, 13) if kind not in ("hologram", "sunset") else ((224, 237, 247) if kind == "hologram" else (22, 8, 29))
    bottom = (7, 12, 24) if kind != "hologram" else (245, 249, 255)
    im = Image.new("RGB", (W, H))
    px = im.load()
    for y in range(H):
        c = mix(top, bottom, y/H)
        for x in range(W):
            px[x,y] = c
    d = ImageDraw.Draw(im, "RGBA")
    rng = random.Random(9200 + THEMES.index(next(v for v in THEMES if v[2] == kind)))
    glow = tuple(accent) + (22,)
    if kind in ("matrix", "redcode", "monochrome"):
        cols = 32
        chars = "01アイウエオカキクケコサシスセソタチツテトナニヌネノ"
        for col in range(cols):
            x = col * 18 + 4
            speed = 1 + (col % 5) * .33
            head = ((col * 97 + frame * speed * 18) % (H + 260)) - 120
            length = 7 + col % 10
            for j in range(length):
                y = int(head - j * 19)
                if 0 <= y < H:
                    alpha = max(18, 225 - j * 23)
                    color = (220,255,230,alpha) if kind == "matrix" and j == 0 else (*accent,alpha)
                    d.text((x,y), rng.choice(chars), font=FONT, fill=color)
        for y in range(0,H,80):
            d.line((0,y,W,y), fill=(*accent,18), width=1)
    elif kind in ("neongrid", "sunset", "metal"):
        horizon = int(H*.48)
        for i in range(18):
            y0 = horizon + i*i*1.5
            shift = math.sin(t*math.tau)*18
            d.line((0,y0,W,y0), fill=(*accent, max(22,100-i*4)), width=1)
        for i in range(-12,13):
            x = W/2 + i*24
            d.line((W/2,horizon,x+shift,H), fill=(*accent,75), width=1)
        for i in range(5):
            y = int((i*230 + frame*9) % (H+100))-50
            d.line((0,y,W,y), fill=(*accent,38), width=2)
        if kind == "sunset":
            for r in range(40,220,28):
                d.arc((W//2-r,H//2-r,W//2+r,H//2+r),0,360,fill=(*accent,80),width=2)
    elif kind in ("hud", "hologram", "ice"):
        cx, cy = W//2, H//2
        for i in range(7):
            r = 48+i*37
            start = (frame*5+i*31) % 360
            d.arc((cx-r,cy-r,cx+r,cy+r),start,start+235,fill=(*accent,100-i*8),width=2)
        for i in range(24):
            a = math.tau*i/24 + t*math.tau
            r1, r2 = 205, 238
            d.line((cx+math.cos(a)*r1,cy+math.sin(a)*r1,cx+math.cos(a)*r2,cy+math.sin(a)*r2),fill=(*accent,110),width=2)
        for i in range(18):
            x=(i*73+frame*7)%W; y=(i*131-frame*5)%H
            d.ellipse((x-2,y-2,x+2,y+2),fill=(*accent,150))
        for y in range(90,H,110):
            d.line((22,y,115,y),fill=(*accent,65),width=1)
            d.line((W-115,y+26,W-22,y+26),fill=(*accent,65),width=1)
        if kind == "ice":
            for i in range(12):
                x=(i*61+frame*2)%W
                d.polygon([(x,0),(x+18,70),(x-14,145)],outline=(*accent,70))
    elif kind == "hex":
        size=32
        for row in range(-1,H//55+2):
            for col in range(-1,W//64+2):
                x=col*64+(row%2)*32
                y=row*55
                pulse= int(25+35*(.5+.5*math.sin(t*math.tau+col*.4+row*.3)))
                pts=[(x+size*math.cos(math.tau*k/6),y+size*math.sin(math.tau*k/6)) for k in range(6)]
                d.line(pts+[pts[0]],fill=(*accent,pulse),width=2)
        y=int((frame*14)%(H+100))-50
        d.line((0,y,W,y),fill=(*accent,130),width=3)
    elif kind == "circuit":
        for i in range(22):
            x=(i*47)%W; y=(i*89)%H
            length=60+(i%4)*35
            direction=1 if i%2 else -1
            y2=(y+frame*direction*5)%H
            d.line((x,y2,x,y2+length),fill=(*accent,90),width=2)
            d.line((x,y2+length,x+((i%5)-2)*18,y2+length),fill=(*accent,65),width=2)
            d.ellipse((x-3,y2-3,x+3,y2+3),fill=(*accent,170))
    elif kind == "glitch":
        for i in range(22):
            y=(i*47+frame*13)%H
            x=int((math.sin(i*3+t*math.tau)*.5+.5)*W*.7)
            width=40+(i*31)%210
            d.rectangle((x,y,x+width,y+2),fill=(*accent,65))
        for i in range(12):
            y=(i*83+frame*17)%H
            d.text((18,y),rng.choice(["ACCESS NODE","JRA // CORE","SIGNAL TRACE","SYSTEM ONLINE","DATA STREAM"]),font=SMALL,fill=(*accent,80))
    # Fine scan lines and subtle vignette-like frame guides.
    for y in range(0,H,4):
        d.line((0,y,W,y),fill=(0,0,0,18),width=1)
    d.rectangle((10,10,W-11,H-11),outline=(*accent,30),width=1)
    return im

for name, accent, kind in THEMES:
    raw = os.path.join(OUT, name + ".mp4")
    temp = os.path.join(OUT, "_frames_" + name)
    os.makedirs(temp, exist_ok=True)
    for frame in range(FRAMES):
        img = background(kind, accent, frame)
        img.save(os.path.join(temp, f"{frame:03d}.jpg"), quality=84, optimize=True)
    subprocess.run([
        "ffmpeg","-hide_banner","-loglevel","error","-y",
        "-framerate",str(FPS),"-i",os.path.join(temp,"%03d.jpg"),
        "-c:v","libx264","-preset","veryfast","-crf","27",
        "-pix_fmt","yuv420p","-movflags","+faststart","-an",raw
    ],check=True)
    for f in os.listdir(temp):
        os.remove(os.path.join(temp,f))
    os.rmdir(temp)
    print(f"Generated {raw} ({os.path.getsize(raw)} bytes)")
