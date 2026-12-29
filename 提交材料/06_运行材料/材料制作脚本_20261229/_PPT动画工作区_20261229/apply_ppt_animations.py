# -*- coding: utf-8 -*-
"""为在线答辩 PPT 注入页面切换和元素入场动画，并逐页写回。"""
from pathlib import Path
import argparse, json, subprocess, sys, shutil
from lxml import etree

WORK = Path(r'D:\UserData\Desktop\学习\实训项目\_PPT动画工作区_20261229')
SRC = WORK / 'source.xml'
PAGES = WORK / 'pages'
PAGES.mkdir(exist_ok=True)
PRES = 'HSO4snOEbloCTPdeOCtcL5gLnae'
NS = 'https://www.larkoffice.com/sml/2.0'
NSMAP = {'s': NS}
ET = etree
TRANSITIONS = {
    1: ('fade', {'style': 'smoothly'}, 850),
    2: ('push', {'direction': 'from-right'}, 650),
    3: ('fade', {'style': 'smoothly'}, 600),
    4: ('cube', {'direction': 'from-right'}, 720),
    5: ('cover', {'direction': 'from-right'}, 620),
    6: ('push', {'direction': 'from-right'}, 620),
    7: ('gallery', {'direction': 'from-left'}, 680),
    8: ('wipe', {'direction': 'from-right'}, 620),
    9: ('fade', {'style': 'smoothly'}, 560),
    10: ('cover', {'direction': 'from-right'}, 620),
    11: ('push', {'direction': 'from-right'}, 620),
    12: ('cube', {'direction': 'from-right'}, 720),
    13: ('gallery', {'direction': 'from-left'}, 680),
    14: ('cover', {'direction': 'from-right'}, 620),
    15: ('wipe', {'direction': 'from-right'}, 620),
    16: ('blinds', {'direction': 'horizontal'}, 680),
    17: ('cube', {'direction': 'from-right'}, 720),
    18: ('fade', {'style': 'smoothly'}, 600),
    19: ('push', {'direction': 'from-right'}, 620),
    20: ('gallery', {'direction': 'from-left'}, 850),
}


def q(tag):
    return f'{{{NS}}}{tag}'


def local(tag):
    return etree.QName(tag).localname


def fnum(el, name, default=0.0):
    try:
        return float(el.get(name, default))
    except Exception:
        return default


def is_static_decor(el):
    tag = local(el.tag)
    if tag not in ('shape', 'img', 'table', 'line', 'polyline'):
        return True
    x, y = fnum(el, 'topLeftX'), fnum(el, 'topLeftY')
    w, h = fnum(el, 'width'), fnum(el, 'height')
    # 全屏背景、侧边装饰条、页脚页码不加入场，保证翻页后页面不空白
    if w >= 900 and h >= 500:
        return True
    if w <= 28 and h >= 300:
        return True
    if y >= 505 and h <= 28:
        return True
    return False


def choose_effect(el):
    tag = local(el.tag)
    y, x = fnum(el, 'topLeftY'), fnum(el, 'topLeftX')
    w, h = fnum(el, 'width'), fnum(el, 'height')
    if tag == 'img':
        return 'entrance-zoom-in', {'direction': 'object-center'}, 650
    if tag == 'table':
        return 'entrance-wipe-in', {'direction': 'from-bottom'}, 680
    if tag in ('line', 'polyline'):
        return 'entrance-wipe-in', {'direction': 'from-left'}, 520
    if y < 112 and h <= 86:
        return 'entrance-fade-in', {}, 520
    if w >= 520 and h >= 120:
        return 'entrance-float-in', {'direction': 'from-bottom'}, 560
    if w <= 260 and h <= 150:
        return 'entrance-zoom-in', {'direction': 'object-center'}, 520
    return 'entrance-float-in', {'direction': 'from-bottom'}, 500


def make_effect(target, idx, y, x):
    etype, attrs, duration = choose_effect(target)
    eff = etree.Element(q('effect'))
    eff.set('targetRef', target.get('refId'))
    eff.set('type', etype)
    eff.set('durationMs', str(duration))
    if idx == 0:
        eff.set('timing', 'on-click')
        eff.set('delayMs', '0')
    else:
        eff.set('timing', 'same-time-as-previous')
        delay = int(min(110 + y / 540 * 760 + x / 959 * 100, 1250))
        eff.set('delayMs', str(delay))
    for k, v in attrs.items():
        eff.set(k, v)
    return eff


def inject_slide(slide, index):
    data = slide.find(q('data'))
    if data is None:
        return 0
    # 清除旧动画，避免重复
    old = slide.find(q('animation'))
    if old is not None:
        slide.remove(old)

    candidates = []
    counter = 0
    for child in list(data):
        if local(child.tag) not in ('shape', 'img', 'table', 'line', 'polyline', 'group', 'icon', 'chart'):
            continue
        counter += 1
        ref = f'anim{index}_{counter}'
        child.set('refId', ref)
        if not is_static_decor(child):
            candidates.append(child)

    # 从上到下、从左到右形成讲解顺序
    candidates.sort(key=lambda e: (round(fnum(e, 'topLeftY') / 18), fnum(e, 'topLeftX')))

    anim = etree.SubElement(slide, q('animation'))
    trans_type, trans_attrs, duration = TRANSITIONS.get(index, ('fade', {'style': 'smoothly'}, 600))
    trans = etree.SubElement(anim, q('transition'))
    trans.set('type', trans_type)
    trans.set('durationMs', str(duration))
    for k, v in trans_attrs.items():
        trans.set(k, v)

    if candidates:
        timeline = etree.SubElement(anim, q('timeline'))
        for i, el in enumerate(candidates):
            timeline.append(make_effect(el, i, fnum(el, 'topLeftY'), fnum(el, 'topLeftX')))
    return len(candidates)


def serialize_slide(slide):
    return etree.tostring(slide, encoding='unicode', pretty_print=False)


def run_update(slide_id, page_path):
    cmd = (
        'lark-cli slides +update-slide '
        f'--presentation "{PRES}" --slide-id "{slide_id}" '
        f'--file "{page_path.as_posix()}" --json'
    )
    proc = subprocess.run(cmd, cwd=str(WORK), shell=True, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding='utf-8', errors='replace')
    out = proc.stdout or ''
    try:
        data = json.loads(out[out.find('{'):])
    except Exception:
        data = {'ok': False, 'raw': out}
    return proc.returncode, data, out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', type=int, default=0)
    ap.add_argument('--apply', action='store_true')
    args = ap.parse_args()

    tree = etree.parse(str(SRC))
    root = tree.getroot()
    slides = root.findall(q('slide'))
    results = []
    for idx, slide in enumerate(slides, 1):
        sid = slide.get('id')
        if args.only and idx != args.only:
            continue
        count = inject_slide(slide, idx)
        page_file = PAGES / f'slide_{idx:02d}_{sid}.xml'
        page_file.write_text(serialize_slide(slide), encoding='utf-8')
        item = {'index': idx, 'slide_id': sid, 'effects': count, 'file': str(page_file.name)}
        if args.apply:
            code, data, raw = run_update(sid, page_file.relative_to(WORK))
            item.update({'returncode': code, 'ok': data.get('ok'), 'data': data if data.get('ok') is False else {'ok': True, 'revision_id': data.get('data', {}).get('revision_id') if isinstance(data.get('data'), dict) else None}})
            print(f"[{idx:02d}/20] {sid} effects={count} rc={code} ok={data.get('ok')}")
            if not data.get('ok'):
                print(raw[:4000])
                (WORK / 'update_results.json').write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding='utf-8')
                sys.exit(2)
        else:
            print(f"prepared {idx:02d} {sid} effects={count}")
        results.append(item)
    (WORK / ('apply_results.json' if args.apply else 'prepare_results.json')).write_text(
        json.dumps(results, ensure_ascii=False, indent=2), encoding='utf-8')

if __name__ == '__main__':
    main()
