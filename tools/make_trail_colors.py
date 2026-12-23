import numpy as np
from PIL import Image
t=np.array(Image.open('../art/hero_t.png').convert('RGBA')).astype(np.int32)
H,W=t.shape[:2]
wh=((t[...,0]==255)&(t[...,1]==255)&(t[...,2]==255)&(t[...,3]>0))|(t[...,3]==235)
def sh(m,dx,dy): # o[y,x]=m[y+dy,x+dx], out of range False
    o=np.zeros_like(m)
    o[max(0,-dy):H-max(0,dy), max(0,-dx):W-max(0,dx)] = m[max(0,dy):H-max(0,-dy), max(0,dx):W-max(0,-dx)]
    return o
def nb(r): return sh(wh,-r,0)&sh(wh,r,0)&sh(wh,0,-r)&sh(wh,0,r)
core=nb(4); mid=nb(2)
L=t[...,0]+t[...,1]+t[...,2]; a235=t[...,3]==235
k=np.where(a235, np.where(L>690, np.where(core,.1,.35), np.where(L>600,.7,1.0)), np.where(core,0.0,np.where(mid,.5,1.0)))
KC={'W':'#7dea8c','A':'#74d8ff','S':'#ff8a3d','D':'#ffe04d','K':'#ff4f7b','J':'#f1e9f5'}
for e,h in KC.items():
    c=[int(h[1:3],16),int(h[3:5],16),int(h[5:7],16)]
    o=t.copy()
    for j in range(3):
        o[...,j]=np.where(wh,np.clip(np.round(255+(c[j]-255)*k),0,255),t[...,j])
    Image.fromarray(o.astype(np.uint8)).save(f'../art/hero_t_{e}.png')
# spot check vs brute force on a crop
y0,x0=np.argwhere(wh)[len(np.argwhere(wh))//2]
def bw(x,y): return 0<=x<W and 0<=y<H and wh[y,x]
for (y,x) in [(y0,x0)]+[tuple(p) for p in np.argwhere(wh)[::5000]]:
    cc=bw(x-4,y)&bw(x+4,y)&bw(x,y-4)&bw(x,y+4); mm=bw(x-2,y)&bw(x+2,y)&bw(x,y-2)&bw(x,y+2)
    assert cc==core[y,x] and mm==mid[y,x]
print('ok',wh.sum(),core.sum(),mid.sum())
