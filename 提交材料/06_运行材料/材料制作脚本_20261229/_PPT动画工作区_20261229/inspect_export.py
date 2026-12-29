# -*- coding: utf-8 -*-
from pathlib import Path
from zipfile import ZipFile
import re, json
p = Path(r'D:\UserData\Desktop\学习\实训项目\_PPT动画工作区_20261229\export\第十组_答辩PPT_动画增强版_20261229.pptx')
with ZipFile(p) as z:
    slides = sorted([n for n in z.namelist() if re.fullmatch(r'ppt/slides/slide\d+\.xml', n)], key=lambda n:int(re.search(r'(\d+)', n).group(1)))
    rows=[]
    for n in slides:
        xml=z.read(n).decode('utf-8', errors='ignore')
        rows.append({'slide':n,'transition':xml.count('<p:transition'),'timing':xml.count('<p:timing'),'animEffect':xml.count('<p:animEffect'),'set':xml.count('<p:set>'),'anim':xml.count('<p:anim ')})
print(json.dumps({'file':str(p),'size':p.stat().st_size,'slides':len(slides),'rows':rows},ensure_ascii=False,indent=2))
