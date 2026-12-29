# -*- coding: utf-8 -*-
"""把 12 月 29 日最终版报告/PPT/视频同步到 GitHub 提交材料和最终提交 ZIP。"""
from pathlib import Path
import hashlib, zipfile, shutil, os, subprocess, sys

ROOT = Path(r'C:\Users\chuyang\Desktop\学习\实训项目')
GH = ROOT / 'GitHub仓库'
ZIP_PATH = ROOT / '软件工程242班+第十组+实验室设备预约与借用管理系统.zip'
ZIP_ROOT = '软件工程242班+第十组+实验室设备预约与借用管理系统/'

REPORTS = {
    '朱孟溪': '朱孟溪_个人实验报告_模板版.docx',
    '谢昱阳': '谢昱阳_个人实验报告_模板版.docx',
    '郭子豪': '郭子豪_个人实验报告_模板版.docx',
    '司李昂': '司李昂_个人实验报告_模板版.docx',
    '胡伟涛': '胡伟涛_个人实验报告_模板版.docx',
    '胡秉涵': '胡秉涵_个人实验报告_模板版.docx',
}

# 源文件 -> 提交包/GitHub 中的标准相对路径
MAPPING = []
for name, filename in REPORTS.items():
    src = ROOT / '模板版个人实验报告' / filename
    rel = f'交付材料/05_个人实验报告/{name}_个人实验报告.docx'
    MAPPING.append((src, rel))

MAPPING.extend([
    (ROOT / '交付材料/04_答辩/第十组_答辩PPT_动画增强版_20261229.pptx',
     '交付材料/04_答辩/第十组_答辩PPT.pptx'),
    (ROOT / '交付材料/04_答辩/第十组_系统演示视频_克隆配音动画版_20261229.mp4',
     '交付材料/04_答辩/第十组_系统演示视频.mp4'),
    (ROOT / '交付材料/04_答辩/第十组_系统演示视频_克隆配音动画版_20261229.srt',
     '交付材料/04_答辩/第十组_系统演示视频.srt'),
])


def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''):
            h.update(chunk)
    return h.hexdigest()


def sync_github():
    for src, rel in MAPPING:
        if not src.exists():
            raise FileNotFoundError(src)
        # ZIP 内目录叫“交付材料”，GitHub 仓库内目录叫“提交材料”。
        gh_rel = rel.replace('交付材料/', '提交材料/', 1)
        dst = GH / gh_rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        print(f'GH  {gh_rel}  {dst.stat().st_size}')


def rebuild_zip():
    replacements = {}
    for src, rel in MAPPING:
        replacements[ZIP_ROOT + rel] = src.read_bytes()

    tmp = ZIP_PATH.with_name(ZIP_PATH.stem + '_updated.zip')
    if tmp.exists():
        tmp.unlink()
    replaced = set()
    with zipfile.ZipFile(ZIP_PATH, 'r') as zin, zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as zout:
        for info in zin.infolist():
            arc = info.filename
            if arc in replacements:
                data = replacements[arc]
                ni = zipfile.ZipInfo(filename=arc, date_time=info.date_time)
                ni.compress_type = zipfile.ZIP_DEFLATED
                ni.external_attr = info.external_attr
                ni.create_system = info.create_system
                ni.internal_attr = info.internal_attr
                ni.create_version = info.create_version
                ni.extract_version = info.extract_version
                zout.writestr(ni, data)
                replaced.add(arc)
                print(f'ZIP replace {arc} {len(data)}')
            else:
                zout.writestr(info, zin.read(arc))
    leftover = set(replacements) - replaced
    if leftover:
        raise RuntimeError(f'zip entries missing: {leftover}')
    with zipfile.ZipFile(tmp, 'r') as z:
        bad = z.testzip()
        if bad:
            raise RuntimeError(f'bad zip member: {bad}')
    os.replace(tmp, ZIP_PATH)
    print(f'ZIP_DONE {ZIP_PATH} {ZIP_PATH.stat().st_size}')


def regenerate_manifest():
    manifest = GH / '文件清单_SHA256.txt'
    p = subprocess.run(['git', '-C', str(GH), 'ls-files'], capture_output=True, text=True, encoding='utf-8', errors='strict', check=True)
    paths = [line.strip() for line in p.stdout.splitlines() if line.strip() and line.strip() != '文件清单_SHA256.txt']
    lines = ['# GitHub 仓库文件清单（SHA256 / 字节数 / 路径）']
    for rel in paths:
        fp = GH / rel
        if not fp.is_file():
            continue
        digest = sha256(fp)
        size = fp.stat().st_size
        lines.append(f'{digest}  {size:>10}  {rel}')
    manifest.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print(f'MANIFEST {len(paths)} files')


def main():
    sync_github()
    rebuild_zip()
    regenerate_manifest()
    print('ZIP_SHA256', sha256(ZIP_PATH))

if __name__ == '__main__':
    main()
