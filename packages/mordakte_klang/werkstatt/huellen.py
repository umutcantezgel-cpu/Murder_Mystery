"""Schreibt lib/klang/huellen.dart: die Umrisse der Geräusche, für Rätsel zum Hören."""
import subprocess, sys, re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np
repo = Path(__file__).resolve().parents[3]
namen=(repo/'packages/mordakte_klang/lib/src/namen.dart').read_text()
sz=re.search(r"szenenNamen = \{(.*?)\};",namen,re.S)[1]; szene=re.findall(r"'(\w+)'",sz)
g=dict(re.findall(r"'(\w+)': (\d+),",re.search(r"geraeuschNamen = \{(.*?)\n\};",namen,re.S)[1]))
ga=[(f'{n}{i}' if int(k)>1 else n) for n,k in g.items() if not n.startswith(('taste_','morse','erfolg','pech')) for i in range(1,int(k)+1)]
fern=re.findall(r"'(\w+)': (\d+),",re.search(r"fernNamen = \{(.*?)\n\};",namen,re.S)[1]); fe=[f'fern_{n}{i}' for n,k in fern for i in range(1,int(k)+1)]
def umriss(n):
    f=next(f for o in ('musik','stimme/schauplatz','') if (f:=repo/'assets/klang'/o/f'{n}.ogg').exists())
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-nostdin','-threads','1','-i',str(f),'-ac','1','-ar','16000','-f','f32le','-'],capture_output=True,check=True).stdout,'f4')
    ms=round(len(x)/16); m=len(x)//64*64
    h=np.sqrt((x[:m].reshape(64,-1)**2).mean(1)); h=(h/h.max())**0.6
    return f"  '{n}': ({ms}, '{''.join(str(int(round(v*9))) for v in h)}'),"
with ThreadPoolExecutor(4) as werkbank:
    zeilen=list(werkbank.map(umriss,sorted(ga)+sorted(fe)+sorted(szene)))
(repo/'lib/klang/huellen.dart').write_text("""/// Dauer (ms) und Umriss jedes Geräuschs in 64 Stufen von 0 bis 9: Wer nichts
/// hört, sieht, was zusammengehört. Aus den Dateien gemessen mit
/// `python packages/mordakte_klang/werkstatt/huellen.py`.
const Map<String, (int ms, String umriss)> huellen = {
"""+'\n'.join(zeilen)+'\n};\n')
print(len(zeilen))
