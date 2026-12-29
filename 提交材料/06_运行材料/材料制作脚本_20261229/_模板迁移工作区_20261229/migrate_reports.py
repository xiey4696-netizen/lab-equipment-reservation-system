# -*- coding: utf-8 -*-
"""将六份现有个人实验报告迁移到新版课程设计报告模板。"""
from pathlib import Path
import re, shutil, copy
from docx import Document
from docx.shared import Cm, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.text.run import Run
from docxcompose.composer import Composer

ROOT = Path(r'C:\Users\chuyang\Desktop\学习\实训项目')
WORK = ROOT / '_模板迁移工作区_20261229'
TEMPLATE = WORK / 'template_converted.docx'
SRC_DIR = ROOT / '交付材料' / '05_个人实验报告'
OUT_DIR = ROOT / '模板版个人实验报告'
CLEAN_DIR = WORK / 'clean_sources'
FRONT_DIR = WORK / 'front_matter'
for d in (OUT_DIR, CLEAN_DIR, FRONT_DIR):
    d.mkdir(parents=True, exist_ok=True)

NAMES = ['朱孟溪', '谢昱阳', '郭子豪', '司李昂', '胡伟涛', '胡秉涵']
PROJECT = '实验室设备预约与借用管理系统'
TEACHER = '戴冬'

H1_RE = re.compile(r'^[一二三四五六七八九十]+、\s*\S+')
H2_RE = re.compile(r'^\d+\.\d+(?:\s|　|[、.．])')
H3_RE = re.compile(r'^\d+\.\d+\.\d+')
CAP_RE = re.compile(r'^(?:图|表|代码)\s*\d+\s*[-－—.]\s*\d+')
REF_RE = re.compile(r'^\[\d+\]')


def set_run_font(run, east='宋体', west='Times New Roman', size=12, bold=None, color=None):
    run.font.name = west
    run.font.size = Pt(size)
    if bold is not None:
        run.bold = bold
    if color:
        run.font.color.rgb = RGBColor.from_string(color)
    rpr = run._r.get_or_add_rPr()
    rfonts = rpr.find(qn('w:rFonts'))
    if rfonts is None:
        rfonts = OxmlElement('w:rFonts')
        rpr.insert(0, rfonts)
    rfonts.set(qn('w:ascii'), west)
    rfonts.set(qn('w:hAnsi'), west)
    rfonts.set(qn('w:eastAsia'), east)
    rfonts.set(qn('w:cs'), west)


def clear_paragraph(p):
    for child in list(p._p):
        if child.tag != qn('w:pPr'):
            p._p.remove(child)


def set_para_format(p, align=None, first_chars=0, line_pt=22, before=0, after=0,
                    keep_next=False, keep_lines=False, page_break_before=False):
    pf = p.paragraph_format
    if align is not None:
        p.alignment = align
    pf.space_before = Pt(before)
    pf.space_after = Pt(after)
    pf.line_spacing_rule = WD_LINE_SPACING.EXACTLY
    pf.line_spacing = Pt(line_pt)
    pf.keep_with_next = keep_next
    pf.keep_together = keep_lines
    pf.page_break_before = page_break_before
    ppr = p._p.get_or_add_pPr()
    ind = ppr.find(qn('w:ind'))
    if ind is None:
        ind = OxmlElement('w:ind')
        ppr.append(ind)
    if first_chars:
        ind.set(qn('w:firstLineChars'), str(first_chars * 100))
        ind.set(qn('w:firstLine'), str(int(first_chars * 240)))
    else:
        ind.set(qn('w:firstLineChars'), '0')
        ind.set(qn('w:firstLine'), '0')
        ind.set(qn('w:leftChars'), '0')
        ind.set(qn('w:left'), '0')


def style_all_runs(p, size=12, bold=None, east='宋体', west='Times New Roman', color=None):
    for r in p._p.iter(qn('w:r')):
        run = Run(r, p)
        set_run_font(run, east=east, west=west, size=size, bold=bold, color=color)


def replace_cover_field(doc, prefix, value, size=14):
    for p in doc.paragraphs:
        txt = p.text.replace(' ', '').replace('　', '')
        if txt.startswith(prefix.replace(' ', '')):
            clear_paragraph(p)
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            r = p.add_run(prefix + '　　')
            set_run_font(r, size=size, bold=False)
            r2 = p.add_run(value)
            set_run_font(r2, size=size, bold=False)
            r2.underline = True
            set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=28)
            return True
    return False


def fill_cover(doc, name):
    # 题目：替换模板中的红色填写说明
    for p in doc.paragraphs:
        if '二号' in p.text and '黑体' in p.text and '题目' in p.text:
            clear_paragraph(p)
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            r = p.add_run('题　目：' + PROJECT)
            set_run_font(r, east='黑体', west='Times New Roman', size=22, bold=True)
            set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=36, before=12, after=18)
            break
    replace_cover_field(doc, '学生姓名', name, 14)
    replace_cover_field(doc, '学生学号', '________________', 14)
    # 模板已含指导教师戴冬；若被转换丢失则补回
    found_teacher = False
    for p in doc.paragraphs:
        if '指导教师' in p.text:
            found_teacher = True
            if '戴冬' not in p.text:
                clear_paragraph(p)
                r = p.add_run('指导教师　　戴冬')
                set_run_font(r, size=14)
            break
    if not found_teacher:
        pass


def remove_template_instructions(doc):
    body = doc.element.body
    start = None
    for p in doc.paragraphs:
        if p.text.strip() == '课程设计题目':
            start = p._p
            break
    if start is None:
        return
    el = start
    while el is not None:
        nxt = el.getnext()
        if el.tag == qn('w:sectPr'):
            break
        body.remove(el)
        el = nxt


def set_cell_shading(cell, fill):
    tcpr = cell._tc.get_or_add_tcPr()
    shd = tcpr.find(qn('w:shd'))
    if shd is None:
        shd = OxmlElement('w:shd')
        tcpr.append(shd)
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill)


def set_cell_margins(table, top=35, bottom=35, left=70, right=70):
    tblpr = table._tbl.tblPr
    mar = tblpr.find(qn('w:tblCellMar'))
    if mar is None:
        mar = OxmlElement('w:tblCellMar')
        tblpr.append(mar)
    for tag, val in (('top', top), ('left', left), ('bottom', bottom), ('right', right)):
        node = mar.find(qn('w:' + tag))
        if node is None:
            node = OxmlElement('w:' + tag)
            mar.append(node)
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')


def set_table_borders(table, color='7F8C8D', sz='4'):
    tblpr = table._tbl.tblPr
    old = tblpr.find(qn('w:tblBorders'))
    if old is not None:
        tblpr.remove(old)
    borders = OxmlElement('w:tblBorders')
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        e = OxmlElement('w:' + edge)
        e.set(qn('w:val'), 'single')
        e.set(qn('w:sz'), sz)
        e.set(qn('w:space'), '0')
        e.set(qn('w:color'), color)
        borders.append(e)
    tblpr.append(borders)


def set_table_width_pct(table, pct=5000):
    tblpr = table._tbl.tblPr
    width = tblpr.find(qn('w:tblW'))
    if width is None:
        width = OxmlElement('w:tblW')
        tblpr.append(width)
    width.set(qn('w:type'), 'pct')
    width.set(qn('w:w'), str(pct))


def fill_cell(cell, text, bold=False, size=10.5, align=WD_ALIGN_PARAGRAPH.LEFT, shade=None):
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    if shade:
        set_cell_shading(cell, shade)
    cell.text = ''
    lines = str(text).split('\n')
    for i, line in enumerate(lines):
        p = cell.paragraphs[0] if i == 0 else cell.add_paragraph()
        p.alignment = align
        set_para_format(p, align=align, first_chars=0, line_pt=16 if size >= 10 else 14, before=0, after=0)
        r = p.add_run(line)
        set_run_font(r, size=size, bold=bold)


def add_task_book(doc, name):
    doc.add_page_break()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run('课程设计任务书')
    set_run_font(r, east='黑体', size=16, bold=True)
    set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=30, after=10)

    rows = [
        ('设计题目', PROJECT),
        ('学生姓名', f'{name}（学号：________________）'),
        ('专业班级', '软件工程专业 242 班'),
        ('指导教师', TEACHER),
        ('课程名称', 'Web 应用开发课程设计'),
        ('课程代码 / 学分', '08160234 / 2 学分'),
        ('起止日期', '第 17、18 周分散进行'),
        ('设计任务与要求', '1. 围绕实验室设备预约、审批、借出、归还、维修、报废和统计看板，完成需求分析、系统设计、数据库设计、编码实现、测试验证与部署交付。\n'
                          '2. 基于 RuoYi-Vue 3.9.3、Spring Boot、MyBatis、MySQL、Redis、Vue 3、Element Plus 实现前后端分离系统。\n'
                          '3. 实现学生、设备管理员、系统管理员三类角色的菜单、按钮和数据权限隔离；支持访客自助注册、登录并将业务数据真实写入数据库。\n'
                          '4. 完成公网访问、接口自动化测试、前端交互冒烟、生产同构演练、运行截图、项目计划书、任务清单、答辩 PPT、演示视频、个人实验报告和 GitHub 仓库材料。\n'
                          '5. 报告按课程模板排版，图表编号规范，系统数据、测试结果、截图和交付材料保持一致。'),
        ('主要内容与进度安排', '第 1 周：需求调研、选题论证、六人分工、开发环境搭建、数据库与接口设计。\n'
                              '第 1 周后段：完成设备台账、预约申请、预约审批、借用归还、维修报修、设备报废、统计看板等模块开发与前后端联调。\n'
                              '第 2 周前段：开展接口自动化、UI 冒烟、越权与异常流程测试，修复缺陷并恢复标准演示数据。\n'
                              '第 2 周中段：完成 Docker/Nginx/公网部署、注册登录与数据库落库验证，准备演示环境。\n'
                              '第 2 周后段：完成个人实验报告、答辩 PPT、演示视频、提交压缩包、GitHub 仓库和答辩准备。'),
        ('主要参考资料', '[1] RuoYi-Vue 官方文档与源码，https://doc.ruoyi.vip。\n'
                        '[2] Spring Boot、Spring Security、MyBatis、MySQL 8.4、Redis 官方文档。\n'
                        '[3] Vue 3、Vite、Element Plus、ECharts、Axios 官方文档。\n'
                        '[4] 项目组需求分析说明书、系统设计说明书、数据库设计、API 接口文档、测试报告与部署运行说明。'),
        ('指导教师意见', '\n\n\n指导教师签字：________________        日期：______年____月____日'),
    ]
    table = doc.add_table(rows=len(rows), cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table)
    set_table_width_pct(table)
    set_cell_margins(table)
    for i, (k, v) in enumerate(rows):
        c0, c1 = table.rows[i].cells
        c0.width = Cm(3.4)
        c1.width = Cm(12.6)
        fill_cell(c0, k, bold=True, size=10.5, align=WD_ALIGN_PARAGRAPH.CENTER, shade='EAF2F8')
        fill_cell(c1, v, size=10.5)
    # 固定列宽
    for row in table.rows:
        row.cells[0].width = Cm(3.4)
        row.cells[1].width = Cm(12.6)
    doc.add_paragraph()


def add_toc(doc):
    doc.add_page_break()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run('目　　录')
    set_run_font(r, east='黑体', size=16, bold=True)
    set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=30, after=12)

    toc_p = doc.add_paragraph()
    set_para_format(toc_p, first_chars=0, line_pt=22)
    run = toc_p.add_run()
    begin = OxmlElement('w:fldChar'); begin.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText'); instr.set(qn('xml:space'), 'preserve')
    instr.text = r'TOC \o "1-3" \h \z \u'
    sep = OxmlElement('w:fldChar'); sep.set(qn('w:fldCharType'), 'separate')
    placeholder = OxmlElement('w:t'); placeholder.text = '打开文档后请更新目录域；如未自动更新，可全选后按 F9。'
    end = OxmlElement('w:fldChar'); end.set(qn('w:fldCharType'), 'end')
    run._r.append(begin); run._r.append(instr); run._r.append(sep); run._r.append(placeholder); run._r.append(end)
    set_run_font(run, size=10.5)

    settings = doc.settings.element
    upd = settings.find(qn('w:updateFields'))
    if upd is None:
        upd = OxmlElement('w:updateFields')
        upd.set(qn('w:val'), 'true')
        zoom = settings.find(qn('w:zoom'))
        if zoom is not None:
            zoom.addnext(upd)
        else:
            settings.insert(0, upd)


def clean_source(src: Path, dst: Path):
    doc = Document(str(src))
    body = doc.element.body
    first = None
    for p in doc.paragraphs:
        style = p.style.name if p.style else ''
        if style.startswith('Heading 1') or H1_RE.match(p.text.strip()):
            first = p._p
            break
    if first is not None:
        el = body[0]
        while el is not None and el is not first:
            nxt = el.getnext()
            if el.tag != qn('w:sectPr'):
                body.remove(el)
            el = nxt
    # 删除源文档页眉页脚引用，避免旧页眉干扰
    for sectpr in body.iter(qn('w:sectPr')):
        for tag in ('w:headerReference', 'w:footerReference'):
            for node in sectpr.findall(qn(tag)):
                sectpr.remove(node)
    doc.save(str(dst))


def is_heading(p):
    style = p.style.name if p.style else ''
    txt = p.text.strip()
    if style.startswith('Heading 1') or H1_RE.match(txt):
        return 1
    if style.startswith('Heading 2') or H2_RE.match(txt):
        return 2
    if style.startswith('Heading 3') or H3_RE.match(txt):
        return 3
    return 0


def format_body_paragraph(p, first_h1=False):
    txt = p.text.strip()
    has_drawing = bool(p._p.findall('.//' + qn('w:drawing')))
    level = is_heading(p)
    if has_drawing:
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=18,
                        keep_next=True, keep_lines=True)
        style_all_runs(p, size=10.5)
        return
    if level == 1:
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=28,
                        before=6, after=3, keep_next=True, keep_lines=True,
                        page_break_before=first_h1)
        style_all_runs(p, size=14, bold=True, east='宋体')
    elif level == 2:
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=22,
                        before=3, after=2, keep_next=True, keep_lines=True)
        style_all_runs(p, size=12, bold=True, east='宋体')
    elif level == 3:
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=22,
                        before=2, after=1, keep_next=True, keep_lines=True)
        style_all_runs(p, size=12, bold=False, east='宋体')
    elif CAP_RE.match(txt):
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=18,
                        before=1, after=3, keep_lines=True)
        style_all_runs(p, size=10.5, bold=False, east='宋体')
    elif txt.startswith('参考文献'):
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=28,
                        before=6, after=3, keep_next=True)
        style_all_runs(p, size=14, bold=True)
    elif REF_RE.match(txt):
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.JUSTIFY, first_chars=0, line_pt=20, after=1)
        style_all_runs(p, size=10.5)
    elif not txt:
        # 压缩源文档中用于撑空的空段落
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=6)
        style_all_runs(p, size=6)
    else:
        set_para_format(p, align=WD_ALIGN_PARAGRAPH.JUSTIFY, first_chars=2, line_pt=22, after=0)
        style_all_runs(p, size=12)


def format_table(table):
    set_table_borders(table)
    set_table_width_pct(table)
    set_cell_margins(table)
    rows = table.rows
    if not rows:
        return
    first_text = rows[0].cells[0].text.strip() if rows[0].cells else ''
    caption_idx = 0 if len(rows[0].cells) == 1 and CAP_RE.match(first_text.replace(' ', '')) else -1
    header_idx = 1 if caption_idx == 0 and len(rows) > 1 and len(rows[1].cells) > 1 else (0 if caption_idx < 0 else -1)
    all_text = '\n'.join(c.text for r in rows for c in r.cells)
    code_table = len(rows) == 1 and len(rows[0].cells) == 1 and (len(all_text) > 80 or any(x in all_text for x in ['public ', '<select', '<update', 'private ', '@Override']))

    if code_table:
        for row in rows:
            for cell in row.cells:
                set_cell_shading(cell, 'F4F6F7')
                for p in cell.paragraphs:
                    set_para_format(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_chars=0, line_pt=14)
                    style_all_runs(p, size=8.5, east='Consolas', west='Consolas')
        return

    for ri, row in enumerate(rows):
        trpr = row._tr.get_or_add_trPr()
        # 短行不跨页；超长任务书行允许跨页
        row_text = ''.join(c.text for c in row.cells)
        if len(row_text) <= 320:
            if trpr.find(qn('w:cantSplit')) is None:
                trpr.append(OxmlElement('w:cantSplit'))
        if ri == header_idx:
            th = OxmlElement('w:tblHeader'); th.set(qn('w:val'), 'true'); trpr.append(th)
        for ci, cell in enumerate(row.cells):
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            if ri == caption_idx:
                set_cell_shading(cell, 'F2F4F6')
            elif ri == header_idx:
                set_cell_shading(cell, 'DCEAF7')
            for p in cell.paragraphs:
                txt = p.text.strip()
                if ri == caption_idx:
                    align = WD_ALIGN_PARAGRAPH.CENTER
                    size = 10.5
                    bold = True
                    first = 0
                    line = 17
                elif ri == header_idx:
                    align = WD_ALIGN_PARAGRAPH.CENTER
                    size = 9 if len(row.cells) >= 5 else 10.5
                    bold = True
                    first = 0
                    line = 15
                else:
                    align = WD_ALIGN_PARAGRAPH.LEFT
                    size = 9 if len(row.cells) >= 5 else 10.5
                    bold = False
                    first = 0
                    line = 15 if size == 9 else 17
                set_para_format(p, align=align, first_chars=first, line_pt=line, before=0, after=0,
                                keep_next=(ri == caption_idx or ri == header_idx), keep_lines=True)
                style_all_runs(p, size=size, bold=bold)


def scale_images(doc):
    max_w = Cm(15.6)
    max_h = Cm(19.2)
    for shape in doc.inline_shapes:
        try:
            w, h = shape.width, shape.height
            ratio = w / h
            if w > max_w or h > max_h:
                if w / max_w >= h / max_h:
                    shape.width = max_w
                    shape.height = int(max_w / ratio)
                else:
                    shape.height = max_h
                    shape.width = int(max_h * ratio)
        except Exception:
            pass


def add_page_number_footer(section, first=False):
    section.footer.is_linked_to_previous = False
    footer = section.footer
    for p in list(footer.paragraphs[1:]):
        p._p.getparent().remove(p._p)
    p = footer.paragraphs[0]
    p.text = ''
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_para_format(p, align=WD_ALIGN_PARAGRAPH.CENTER, first_chars=0, line_pt=16)
    run = p.add_run()
    b = OxmlElement('w:fldChar'); b.set(qn('w:fldCharType'), 'begin')
    i = OxmlElement('w:instrText'); i.set(qn('xml:space'), 'preserve'); i.text = 'PAGE'
    s = OxmlElement('w:fldChar'); s.set(qn('w:fldCharType'), 'separate')
    t = OxmlElement('w:t'); t.text = '1'
    e = OxmlElement('w:fldChar'); e.set(qn('w:fldCharType'), 'end')
    run._r.append(b); run._r.append(i); run._r.append(s); run._r.append(t); run._r.append(e)
    set_run_font(run, size=9)
    if first:
        section.first_page_footer.is_linked_to_previous = False
        fp = section.first_page_footer.paragraphs[0]
        fp.text = ''


def setup_sections_and_footers(doc):
    for idx, sec in enumerate(doc.sections):
        sec.page_width = Cm(21)
        sec.page_height = Cm(29.7)
        sec.top_margin = Cm(2.5)
        sec.bottom_margin = Cm(2.5)
        sec.left_margin = Cm(2.5)
        sec.right_margin = Cm(2.5)
        sec.gutter = Cm(0.5)
        sec.header_distance = Cm(1.5)
        sec.footer_distance = Cm(1.6)
        sec.different_first_page_header_footer = (idx == 0)
        add_page_number_footer(sec, first=(idx == 0))
        if idx != 0:
            sec.different_first_page_header_footer = False


def format_merged(doc):
    scale_images(doc)
    first_h1 = True
    for p in doc.paragraphs:
        if is_heading(p) == 1:
            format_body_paragraph(p, first_h1=first_h1)
            first_h1 = False
        else:
            format_body_paragraph(p, first_h1=False)
    for table in doc.tables:
        format_table(table)
    setup_sections_and_footers(doc)
    # Normal 样式兜底
    normal = doc.styles['Normal']
    normal.font.name = 'Times New Roman'
    normal.font.size = Pt(12)
    rpr = normal.element.get_or_add_rPr()
    rfonts = rpr.find(qn('w:rFonts'))
    if rfonts is None:
        rfonts = OxmlElement('w:rFonts'); rpr.insert(0, rfonts)
    rfonts.set(qn('w:eastAsia'), '宋体')


def build_one(name):
    src = SRC_DIR / f'{name}_个人实验报告.docx'
    clean = CLEAN_DIR / f'{name}_body.docx'
    front = FRONT_DIR / f'{name}_front.docx'
    out = OUT_DIR / f'{name}_个人实验报告_模板版.docx'
    clean_source(src, clean)

    doc = Document(str(TEMPLATE))
    fill_cover(doc, name)
    remove_template_instructions(doc)
    add_task_book(doc, name)
    add_toc(doc)
    doc.save(str(front))

    master = Document(str(front))
    composer = Composer(master)
    composer.append(Document(str(clean)))
    composer.save(str(out))

    final = Document(str(out))
    format_merged(final)
    final.save(str(out))
    print(f'OK {name}: {out} ({out.stat().st_size} bytes)')


def main():
    for name in NAMES:
        build_one(name)

if __name__ == '__main__':
    main()
