"""Packs the heat fields into ModuleScripts: 48 levels, zstd, base64, pieces below the script length limit."""
import numpy as np, zstandard, base64, pathlib, shutil
L=lambda n:np.load(n+".npy"); out=pathlib.Path("../../src/NightfallPyre/Textures"); out.mkdir(parents=True,exist_ok=True)
# A running game allows 1024 pixels a side, although edit mode allows 2048.
S={n:L(n) for n in ("burst","burstb","tongue","shapes","smoke","front","flow")}
for name,h in S.items():
    q=np.round(np.clip(h,0,1)*47).astype(np.uint8); q[h<.03]=0
    z=base64.b64encode(zstandard.ZstdCompressor(level=22,write_content_size=True).compress(q.tobytes())).decode(); d=out/name
    if d.exists(): shutil.rmtree(d)
    d.mkdir(); parts=[z[i:i+190000] for i in range(0,len(z),190000)]
    for i,p in enumerate(parts): (d/f"Piece{i+1}.luau").write_text(f'return "{p}"\n')
    (d/"init.luau").write_text(f"--!strict\n-- Heat values of one flame texture, made by textures/src/pack.py. Do not edit by hand.\nreturn {{ width = {h.shape[1]}, height = {h.shape[0]}, pieces = {len(parts)} }}\n"); print(name,h.shape,len(z),len(parts))
