# -*- coding: utf-8 -*-
"""下载克隆配音、抽取旧视频真实页面帧、生成字幕与标题叠加素材。"""
from pathlib import Path
import re, json, subprocess, urllib.request, sys, math
from PIL import Image, ImageDraw, ImageFont

AGENT = Path(r'C:\Users\chuyang\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38461461342927618\agents\m_0cwrQFNwm2a')
sys.path.insert(0, str(AGENT / 'pydeps'))
import imageio_ffmpeg

ROOT = Path(r'C:\Users\chuyang\Desktop\学习\实训项目')
WORK = ROOT / '_视频重做工作区_20261229'
ASSETS = WORK / 'assets'
AUDIO = ASSETS / 'audio'
FRAMES = ASSETS / 'frames'
OVERLAYS = ASSETS / 'overlays'
SUBS = ASSETS / 'subs'
for d in (AUDIO, FRAMES, OVERLAYS, SUBS):
    d.mkdir(parents=True, exist_ok=True)
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
OLD_VIDEO = ROOT / '交付材料' / '04_答辩' / '第十组_系统演示视频.mp4'
OLD_SRT = ROOT / '交付材料' / '04_答辩' / '第十组_系统演示视频.srt'

URLS = [
'https://aka.doubaocdn.com/s/do7rRJ5NPu',
'https://aka.doubaocdn.com/s/JSXgijdpHD',
'https://aka.doubaocdn.com/s/SQsHuHE6hg',
'https://aka.doubaocdn.com/s/wwGFCNuOYv',
'https://aka.doubaocdn.com/s/g3yVVTNZLb',
'https://aka.doubaocdn.com/s/wulvA4p674',
'https://aka.doubaocdn.com/s/rVfm5GRlxR',
'https://aka.doubaocdn.com/s/PFiuhjWp9Y',
'https://aka.doubaocdn.com/s/O8HmA6ll5N',
'https://aka.doubaocdn.com/s/P9fhqADITU',
'https://aka.doubaocdn.com/s/yRSgW3eTrH',
'https://aka.doubaocdn.com/s/doZ1QIXS8o',
'https://aka.doubaocdn.com/s/AKAbFaS3Pi',
'https://aka.doubaocdn.com/s/T0ceGrIrKk',
'https://aka.doubaocdn.com/s/9wZZt6CYWE',
'https://aka.doubaocdn.com/s/1zZKU7e4zL',
'https://aka.doubaocdn.com/s/MCsHOJF4ZC',
'https://aka.doubaocdn.com/s/E5OWtveksd',
'https://aka.doubaocdn.com/s/HURutgUGc9',
]

TITLES = [
'开场总览 · 公网可访问的完整系统',
'公网登录 · 前后端分离与 JWT 认证',
'自助注册 · 账号校验与密码确认',
'注册成功 · 学生角色与数据落库',
'学生工作台 · 指标卡与图表看板',
'设备台账 · 多条件查询与实时状态',
'我的预约 · 申请记录与审批状态',
'新增预约 · 时段联动与冲突校验',
'维修报修 · 本人故障记录可追溯',
'新增报修 · 设备状态自动联动',
'管理员工作台 · 待办与逾期提醒',
'设备档案 · 分类实验室与导出',
'预约审批 · 筛选、通过与驳回',
'驳回原因 · 审批意见同步学生',
'借出登记 · 已通过预约办理借用',
'归还验收 · 借还预约状态联动',
'维修处理 · 故障到修复闭环',
'权限管理 · RBAC、日志与定时任务',
'总结致谢 · 材料与仓库完整交付',
]

NARRATIONS = [
'大家好，这是第十组《实验室设备预约与借用管理系统》课程设计演示。系统已经部署在公网服务器，使用浏览器即可访问，不需要安装客户端。',
'首先打开公网地址，进入系统登录页。系统采用前后端分离架构，登录认证由 Spring Security、JWT 和 Redis 共同支撑。公网环境开放自助注册，方便老师和同学现场体验。',
'点击“立即注册”，填写账号、密码并确认密码。当前公网环境关闭图形验证码，注册接口会校验账号长度、密码规则和两次密码是否一致。',
'注册成功后，系统默认分配学生角色并自动登录，进入学生工作台。新账号和登录日志会真实写入服务器 MySQL 数据库，而不是只保存在浏览器中。',
'学生端看板展示设备总数、在库、已预约、借出、维修中和报废数量，同时显示我的待审批、已通过待借出、借用中和逾期记录，以及预约趋势和设备状态图表。',
'在设备台账中，可以按设备名称、资产编号、设备分类、实验室和状态进行查询。列表展示资产编号、所属实验室、规格型号、保管人和实时状态，是预约、借用和维修的数据基础。',
'在预约申请页面，学生可以查看本人的预约单号、设备、使用日期、时段、事由、审批状态、审批人和驳回原因。待审批或已通过的预约可以按规则取消。',
'点击“新增预约”，选择在库设备、使用日期、开始和结束时段，并填写使用事由。系统会校验设备状态、时间顺序以及同一设备在同一日期的时段冲突，提交后生成预约单号。',
'设备出现故障时，学生可以在维修报修页面查看本人报修记录，包括报修单号、故障描述、维修状态、维修人和维修结果，形成可追溯的维修台账。',
'点击“新增报修”，选择故障设备并详细描述故障现象。提交后设备进入维修中状态，暂时不能被预约，维修完成后自动恢复为在库。',
'切换到设备管理员账号后，看板会增加最新待审批预约和逾期未还提醒。管理员可以从待办卡片直接进入审批、借用归还或逾期处理页面。',
'管理员可以维护设备台账、实验室信息和设备分类，也可以按条件查询和导出设备数据。设备状态在在库、已预约、借出、维修中和报废之间流转。',
'在预约审批页面，管理员可以按预约单号、申请人、设备名称和状态筛选，对待审批申请执行通过或驳回。列表同时展示审批人和审批时间，便于审计追溯。',
'驳回预约时必须填写驳回原因，例如设备已安排集中实训或时段冲突。驳回原因会同步展示给学生，学生可以调整时间后重新提交。',
'预约审批通过后，在借用归还页面办理借出登记。系统只允许选择已通过的预约单，并记录借用人、借出时间和应归还时间；逾期未还记录由定时任务自动扫描标记。',
'借出登记时选择预约单并填写应归还时间。归还时填写外观和配件验收情况，系统会同步更新借用单、预约单和设备状态，保证账实一致。',
'管理员在维修报修页面处理报修单，填写维修人和维修过程、结果。维修完成后，报修单状态更新为已完成，设备恢复在库，形成故障到修复的闭环。',
'系统还复用了若依框架的用户、角色、菜单、字典、日志和定时任务管理能力。学生、设备管理员和系统管理员拥有不同菜单与接口权限，保障数据安全。',
'以上就是第十组实验室设备预约与借用管理系统的完整演示。公网地址、演示账号、源代码和部署说明已随提交材料提供，感谢老师观看。',
]

FONT_BOLD = r'C:\Windows\Fonts\msyhbd.ttc'
FONT_REG = r'C:\Windows\Fonts\msyh.ttc'


def font(size, bold=False):
    return ImageFont.truetype(FONT_BOLD if bold else FONT_REG, size)


def run(cmd):
    p = subprocess.run(cmd, capture_output=True, text=True, encoding='utf-8', errors='ignore')
    if p.returncode != 0:
        print('FAILED', cmd[:6])
        print((p.stderr or '')[-3000:])
        raise RuntimeError('ffmpeg failed')
    return p


def duration(path):
    p = subprocess.run([FFMPEG, '-hide_banner', '-i', str(path)], capture_output=True, text=True, encoding='utf-8', errors='ignore')
    m = re.search(r'Duration:\s*(\d+):(\d+):(\d+\.\d+)', p.stderr or '')
    if not m:
        raise RuntimeError(f'no duration {path}')
    h, mi, s = map(float, m.groups())
    return h * 3600 + mi * 60 + s


def parse_srt_time(s):
    h, m, rest = s.split(':')
    sec, ms = rest.split(',')
    return int(h) * 3600 + int(m) * 60 + int(sec) + int(ms) / 1000


def parse_srt(path):
    text = path.read_text(encoding='utf-8-sig')
    blocks = re.split(r'\n\s*\n', text.strip())
    out = []
    for b in blocks:
        lines = [x.strip() for x in b.splitlines() if x.strip()]
        if len(lines) >= 3 and '-->' in lines[1]:
            a, z = lines[1].split('-->')
            out.append((parse_srt_time(a.strip()), parse_srt_time(z.strip())))
    return out


def download(url, path):
    if path.exists() and path.stat().st_size > 1000:
        return
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(req, timeout=180) as r:
        data = r.read()
    if len(data) < 1000:
        raise RuntimeError(f'download too small {url} {len(data)}')
    path.write_bytes(data)


def make_overlay(idx, title, out):
    W, H = 1920, 1080
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # 顶部渐变
    grad = Image.new('RGBA', (W, 150), (0, 0, 0, 0))
    gp = grad.load()
    for y in range(150):
        alpha = int(190 * (1 - y / 150) ** 1.4)
        for x in range(W):
            gp[x, y] = (4, 24, 38, alpha)
    im.alpha_composite(grad)
    d = ImageDraw.Draw(im)
    d.rectangle((64, 34, 76, 92), fill=(45, 212, 191, 255))
    d.text((94, 31), f'{idx:02d}  {title}', font=font(34, True), fill=(244, 252, 252, 255))
    d.text((96, 82), '河南工学院 · 软件工程 242 班 · 第十组｜实验室设备预约与借用管理系统', font=font(19), fill=(190, 214, 224, 235))
    # 右上胶囊
    label = '真实系统演示'
    f = font(20, True)
    bb = d.textbbox((0, 0), label, font=f)
    tw, th = bb[2] - bb[0], bb[3] - bb[1]
    x2, y1, y2 = 1848, 38, 84
    x1 = x2 - tw - 42
    d.rounded_rectangle((x1, y1, x2, y2), radius=22, fill=(13, 148, 136, 210), outline=(94, 234, 212, 180), width=2)
    d.text((x1 + 21, y1 + 8), label, font=f, fill=(236, 253, 245, 255))
    im.save(out)


def make_bottom_gradient(out):
    W, H = 1920, 230
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    px = im.load()
    for y in range(H):
        alpha = int(178 * (y / H) ** 1.5)
        for x in range(W):
            px[x, y] = (3, 15, 24, alpha)
    im.save(out)


def split_cues(text, max_len=23):
    parts = re.split(r'(?<=[。！？；])', text)
    chunks = []
    for part in parts:
        part = part.strip()
        if not part:
            continue
        if len(part) <= max_len:
            chunks.append(part)
        else:
            buf = ''
            for piece in re.split(r'(?<=[，、：])', part):
                if len(buf) + len(piece) <= max_len:
                    buf += piece
                else:
                    if buf:
                        chunks.append(buf)
                    if len(piece) <= max_len:
                        buf = piece
                    else:
                        for i in range(0, len(piece), max_len):
                            chunks.append(piece[i:i + max_len])
                        buf = ''
            if buf:
                chunks.append(buf)
    return chunks


def ass_time(t):
    if t < 0:
        t = 0
    h = int(t // 3600)
    m = int((t % 3600) // 60)
    s = t % 60
    return f'{h}:{m:02d}:{s:05.2f}'


def make_ass(idx, text, audio_dur, out):
    cues = split_cues(text)
    weights = [max(8, len(c)) for c in cues]
    total_w = sum(weights)
    # 预留开头 0.12 秒，结尾 0.25 秒
    usable = max(1.0, audio_dur - 0.37)
    cur = 0.12
    lines = [
        '[Script Info]', 'ScriptType: v4.00+', 'PlayResX: 1920', 'PlayResY: 1080', 'WrapStyle: 2', 'ScaledBorderAndShadow: yes', '',
        '[V4+ Styles]',
        'Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding',
        'Style: Default,Microsoft YaHei,42,&H00FFFFFF,&H000000FF,&H00181008,&H96000000,-1,0,0,0,100,100,0,0,1,3.2,1.2,2,190,190,58,1',
        '', '[Events]',
        'Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text'
    ]
    for c, w in zip(cues, weights):
        d = usable * w / total_w
        start = cur
        end = min(audio_dur + 0.18, cur + d + 0.10)
        cur += d
        safe = c.replace('\n', ' ').replace('{', '(').replace('}', ')')
        lines.append(f'Dialogue: 0,{ass_time(start)},{ass_time(end)},Default,,0,0,0,,{{\\fad(220,180)}}{safe}')
    out.write_text('\n'.join(lines), encoding='utf-8-sig')


def main():
    old_times = parse_srt(OLD_SRT)
    if len(old_times) != 19:
        print('WARN old srt scenes', len(old_times))
    bottom = OVERLAYS / 'bottom_gradient.png'
    make_bottom_gradient(bottom)
    scenes = []
    for i, (url, title, narration) in enumerate(zip(URLS, TITLES, NARRATIONS), 1):
        audio = AUDIO / f'scene_{i:02d}.wav'
        download(url, audio)
        adur = duration(audio)
        frame = FRAMES / f'scene_{i:02d}.png'
        if not frame.exists():
            if i <= len(old_times):
                st, en = old_times[i - 1]
                ts = st + (en - st) * 0.42
            else:
                ts = 0
            run([FFMPEG, '-y', '-hide_banner', '-loglevel', 'error', '-ss', f'{ts:.3f}', '-i', str(OLD_VIDEO), '-frames:v', '1', '-q:v', '2', str(frame)])
        overlay = None
        if i not in (1, 19):
            overlay = OVERLAYS / f'top_{i:02d}.png'
            make_overlay(i, title, overlay)
        ass = SUBS / f'scene_{i:02d}.ass'
        make_ass(i, narration, adur, ass)
        scenes.append({
            'index': i, 'title': title, 'narration': narration,
            'audio': str(audio), 'audio_duration': adur,
            'frame': str(frame), 'overlay': str(overlay) if overlay else None,
            'ass': str(ass), 'clip_duration': adur + 0.72
        })
        print(f'{i:02d} audio={adur:.2f}s frame={frame.exists()}')
    (WORK / 'scenes.json').write_text(json.dumps(scenes, ensure_ascii=False, indent=2), encoding='utf-8')
    print('PREPARE_DONE', len(scenes))

if __name__ == '__main__':
    main()
