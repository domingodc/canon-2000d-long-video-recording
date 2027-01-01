#!/usr/bin/env python3
"""Picture -> LOGO.BMP for the 2000D screen (8 bpp, camera palette indexes, 0 = transparent).
usage: logo.py picture LOGO.BMP     (max 230 x 54, colors are approximate)"""
import sys, struct
from PIL import Image
PAL={1:(255,255,255),2:(0,0,0),5:(0,255,255),6:(0,200,0),7:(0,130,0),8:(255,0,0),9:(60,170,255),11:(0,0,255),12:(130,0,0),14:(255,0,255),15:(255,255,0),19:(255,140,0)}
for p in range(5,100,5): PAL[38+p*41//100]=(p*255//100,)*3
def convert(im):
    im=im.convert('RGBA'); im.thumbnail((230,54),Image.LANCZOS); w,h=im.size; px=im.load()
    near=lambda c:min(PAL,key=lambda i:sum((a-b)**2 for a,b in zip(PAL[i],c)))
    return w,h,[[0 if px[x,y][3]<110 else near(px[x,y][:3]) for x in range(w)] for y in range(h)]
def save(w,h,rows,out):
    data=b''.join(bytes(r)+b'\0'*(-w%4) for r in reversed(rows))
    pal=b''.join(bytes((*reversed(PAL.get(i,(128,128,128))),0)) for i in range(256))
    open(out,'wb').write(struct.pack('<2sIHHIIiiHHIIiiII',b'BM',1078+len(data),0,0,1078,40,w,h,1,8,0,len(data),2835,2835,256,0)+pal+data)
if __name__=='__main__': save(*convert(Image.open(sys.argv[1])),sys.argv[2])
