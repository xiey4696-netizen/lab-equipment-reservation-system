# -*- coding: utf-8 -*-
"""用真实截图/旧视频帧、克隆配音、Ken Burns、字幕和 xfade 转场合成为新演示视频。"""
from pathlib import Path
import json, re, sys, subprocess, math, shutil

AGENT = Path(r'C:\Users\chuyang\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38461461342927618\agents\m_0cwrQFNwm2a')
sys.path.insert(0, str(AGENT / 'pydeps'))
import imageio_ffmpeg

ROOT = Path(r'C:\Users\chuyang\Desktop\学习\实训项目')
WORK = ROOT / '_视频重做工作区_20261229'
ASSETS = WORK / 'assets'
CLIPS = WORK / 'clips'
CLIPS.mkdir(exist_ok=True)
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
SCENES = json.loads((WORK / 'scenes.json').read_text(encoding='utf-8'))
OUT_DIR = ROOT / '交付材料' / '04_答辩'
OUT_VIDEO = OUT_DIR / '第十组_系统演示视频_克隆配音动画版_20261229.mp4'
OUT_SRT = OUT_DIR / '第十组_系统演示视频_克隆配音动画版_20261229.srt'
T = 0.60
FPS = 30
TRANSITIONS = [
    'fade', 'slideleft', 'wiperight', 'circleopen', 'smoothleft', 'coverleft',
    'dissolve', 'zoomin', 'slideright', 'wipeup', 'circleclose', 'smoothright',
    'coverright', 'fadeblack', 'slideup', 'wiperight', 'horzopen', 'fade'
]


def run(cmd, cwd=None):
    p = subprocess.run(cmd, capture_output=True, text=True, encoding='utf-8', errors='ignore', cwd=cwd)
    if p.returncode != 0:
        print('CMD_FAILED')
        print(' '.join(str(x) for x in cmd[:12]))
        print((p.stderr or '')[-6000:])
        raise RuntimeError('ffmpeg failed')
    return p


def ass_to_sec(t):
    h, m, s = t.split(':')
    return int(h) * 3600 + int(m) * 60 + float(s)


def srt_time(t):
    ms = int(round(max(0, t) * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f'{h:02d}:{m:02d}:{s:02d},{ms:03d}'


def build_clip(scene):
    i = scene['index']
    dur = float(scene['clip_duration'])
    frames = max(1, int(math.ceil(dur * FPS)))
    out = CLIPS / f'clip_{i:02d}.mp4'
    if out.exists() and out.stat().st_size > 10000:
        return out
    inputs = ['-loop', '1', '-framerate', str(FPS), '-i', scene['frame'], '-i', scene['audio']]
    bottom = OVERLAY_BOTTOM
    inputs += ['-i', str(bottom)]
    has_top = bool(scene.get('overlay'))
    if has_top:
        inputs += ['-i', scene['overlay']]

    mode = (i - 1) % 3
    if mode == 0:
        z = "min(1.0+0.00055*on,1.085)"
        x = "iw/2-(iw/zoom/2)"
        y = "ih/2-(ih/zoom/2)"
    elif mode == 1:
        z = "1.09"
        x = f"(iw-iw/zoom)*(on/{max(1, frames - 1)})"
        y = "ih/2-(ih/zoom/2)"
    else:
        z = "max(1.09-0.00042*on,1.0)"
        x = "iw/2-(iw/zoom/2)"
        y = "ih/2-(ih/zoom/2)"

    fc = [
        f"[0:v]scale=2400:1350:flags=lanczos,"
        f"zoompan=z='{z}':x='{x}':y='{y}':d={frames}:s=1920x1080:fps={FPS},"
        f"setsar=1,format=yuv420p[zoom]",
        "[zoom][2:v]overlay=0:H-230:format=auto[vb]"
    ]
    ass_rel = f"assets/subs/scene_{i:02d}.ass"
    if has_top:
        fc.append("[vb][3:v]overlay=0:0:format=auto[vb2]")
        fc.append(f"[vb2]ass={ass_rel}[v]")
    else:
        fc.append(f"[vb]ass={ass_rel}[v]")
    fc.append(
        f"[1:a]aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,"
        f"apad=pad_dur=0.80,atrim=0:{dur:.3f},asetpts=PTS-STARTPTS[a]"
    )
    cmd = [FFMPEG, '-y', '-hide_banner', '-loglevel', 'error'] + inputs + [
        '-filter_complex', ';'.join(fc),
        '-map', '[v]', '-map', '[a]',
        '-t', f'{dur:.3f}', '-r', str(FPS),
        '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-pix_fmt', 'yuv420p',
        '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-ac', '2',
        '-movflags', '+faststart', str(out)
    ]
    run(cmd, cwd=WORK)
    print(f'clip {i:02d} {dur:.2f}s -> {out.name}')
    return out


def build_final(clips):
    durations = [float(s['clip_duration']) for s in SCENES]
    total = sum(durations) - T * (len(clips) - 1)
    inputs = []
    for c in clips:
        inputs += ['-i', str(c)]

    fc = []
    vlabel = '0:v'
    alabel = '0:a'
    for i in range(1, len(clips)):
        offset = sum(durations[:i]) - i * T
        trans = TRANSITIONS[(i - 1) % len(TRANSITIONS)]
        nv = f'vx{i:02d}'
        na = f'ax{i:02d}'
        fc.append(f'[{vlabel}][{i}:v]xfade=transition={trans}:duration={T:.2f}:offset={offset:.3f}[{nv}]')
        fc.append(f'[{alabel}][{i}:a]acrossfade=d={T:.2f}:c1=tri:c2=tri[{na}]')
        vlabel, alabel = nv, na

    fc.append(
        f"[{vlabel}]drawbox=x=0:y=1073:w=1920:h=7:color=white@0.18:t=fill,"
        f"drawbox=x=0:y=1073:w='1920*t/{total:.3f}':h=7:color=0x2DD4BF@0.95:t=fill,"
        f"format=yuv420p[vout]"
    )
    cmd = [FFMPEG, '-y', '-hide_banner', '-loglevel', 'error'] + inputs + [
        '-filter_complex', ';'.join(fc),
        '-map', '[vout]', '-map', f'[{alabel}]',
        '-t', f'{total:.3f}', '-r', str(FPS),
        '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-pix_fmt', 'yuv420p',
        '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-ac', '2',
        '-movflags', '+faststart', str(OUT_VIDEO)
    ]
    run(cmd)
    print(f'FINAL {OUT_VIDEO} {total:.2f}s {OUT_VIDEO.stat().st_size} bytes')
    return total


def write_global_srt(total):
    # 场景在 xfade 时间轴上的起点
    starts = []
    cursor = 0.0
    for i, d in enumerate([float(s['clip_duration']) for s in SCENES]):
        starts.append(cursor)
        cursor += d - (T if i < len(SCENES) - 1 else 0)

    cues = []
    idx = 1
    for scene, start in zip(SCENES, starts):
        ass_text = Path(scene['ass']).read_text(encoding='utf-8-sig')
        for line in ass_text.splitlines():
            if not line.startswith('Dialogue:'):
                continue
            parts = line.split(',', 9)
            if len(parts) < 10:
                continue
            st = ass_to_sec(parts[1]) + start
            en = ass_to_sec(parts[2]) + start
            text = parts[9].split('}', 1)[-1].replace('\\N', '\n').strip()
            if text:
                cues.append(f'{idx}\n{srt_time(st)} --> {srt_time(en)}\n{text}\n')
                idx += 1
    OUT_SRT.write_text('\n'.join(cues), encoding='utf-8')
    print(f'SRT {OUT_SRT} cues={idx-1}')


def main():
    global OVERLAY_BOTTOM
    OVERLAY_BOTTOM = ASSETS / 'overlays' / 'bottom_gradient.png'
    clips = [build_clip(s) for s in SCENES]
    total = build_final(clips)
    write_global_srt(total)

if __name__ == '__main__':
    main()
