# -*- coding: utf-8 -*-
from pathlib import Path
from docx import Document
from docx.shared import Pt
import json, zipfile, re

ROOT = Path(r'C:\Users\chuyang\Desktop\学习\实训项目')
WORK = ROOT / '_模板迁移工作区_20261229'
files = {
    'template': ROOT / 'Web应用开发课程设计报告模板 (1) - 副本.doc',
}
# converted template takes precedence
files['template'] = WORK / 'template_converted.docx'
report_dir = ROOT / '交付材料' / '05_个人实验报告'
for p in sorted(report_dir.glob('*.docx')):
    files[p.stem] = p

def dump_doc(path: Path, out: Path):
    doc = Document(str(path))
    lines=[]
    lines.append(f'FILE: {path}')
    lines.append(f'PARAGRAPHS={len(doc.paragraphs)} TABLES={len(doc.tables)} SECTIONS={len(doc.sections)} INLINE_SHAPES={len(doc.inline_shapes)}')
    with zipfile.ZipFile(path) as z:
        media=[n for n in z.namelist() if n.startswith('word/media/')]
        lines.append(f'MEDIA={len(media)}')
        for n in media[:50]: lines.append('  MEDIA '+n)
    for si,s in enumerate(doc.sections):
        lines.append(f'SECTION {si}: page={s.page_width}x{s.page_height} margins T{s.top_margin} B{s.bottom_margin} L{s.left_margin} R{s.right_margin} header={s.header_distance} footer={s.footer_distance}')
        for name,hf in [('header',s.header),('first_header',s.first_page_header),('even_header',s.even_page_header),('footer',s.footer),('first_footer',s.first_page_footer),('even_footer',s.even_page_footer)]:
            texts=[p.text for p in hf.paragraphs if p.text.strip()]
            if texts: lines.append(f'  {name}: '+' | '.join(texts))
    lines.append('\n===== BODY ORDER (paragraphs and tables) =====')
    # iterate body children to preserve order
    from docx.oxml.table import CT_Tbl
    from docx.oxml.text.paragraph import CT_P
    from docx.table import Table
    from docx.text.paragraph import Paragraph
    body=doc.element.body
    pi=ti=0
    for child in body.iterchildren():
        if isinstance(child, CT_P):
            p=Paragraph(child, doc)
            txt=p.text.replace('\n','\\n')
            style=p.style.name if p.style else ''
            try:
                align=str(p.alignment) if p.alignment is not None else ''
            except Exception:
                align='unknown'
            if txt.strip() or style.startswith('Heading') or '标题' in style:
                lines.append(f'P{pi:04d} [{style}] align={align}: {txt}')
            pi+=1
        elif isinstance(child, CT_Tbl):
            t=Table(child, doc)
            lines.append(f'-- TABLE T{ti}: {len(t.rows)}x{len(t.columns)} style={t.style.name if t.style else ""}')
            for ri,row in enumerate(t.rows):
                cells=[]
                seen=set()
                for c in row.cells:
                    if id(c._tc) in seen: continue
                    seen.add(id(c._tc))
                    cells.append(re.sub(r'\s+',' ',c.text.strip()))
                lines.append(f'   R{ri:02d}: ' + ' || '.join(cells))
            ti+=1
    out.write_text('\n'.join(lines), encoding='utf-8')
    # concise json summary
    summary={
        'file':str(path),'paragraphs':len(doc.paragraphs),'tables':len(doc.tables),'sections':len(doc.sections),'inline_shapes':len(doc.inline_shapes),
        'headings':[{'i':i,'style':p.style.name if p.style else '', 'text':p.text.strip()} for i,p in enumerate(doc.paragraphs) if p.text.strip() and (p.style and ('Heading' in p.style.name or '标题' in p.style.name or 'Title' in p.style.name))]
    }
    (out.with_suffix('.json')).write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf-8')

for key,path in files.items():
    if path.exists():
        dump_doc(path, WORK / f'dump_{key}.txt')
        print('DUMPED', key, path)
    else:
        print('MISSING', key, path)
