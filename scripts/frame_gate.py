#!/usr/bin/env python3
"""frame_gate.py CLIP.mp4 [--frames-dir DIR] [--dump]
Automated part of the frame-by-frame gate. Decodes EVERY frame at native fps (not a 1 fps sample) and flags:
  - frozen / duplicated frame runs (>= DUP_RUN identical consecutive frames)
  - black frames and flash frames (single-frame brightness spike or drop = bad seam)
  - first frame and last frame stats, and a loop-point difference (last -> first)
Exit 1 on any hit. It does not judge caption legibility or whether frame 1 shows the action:
use --dump to write every frame as JPEG and look at the seams, the first and the last frame yourself.
Stdlib only; needs ffmpeg/ffprobe on PATH."""
import argparse, subprocess, sys, os, json

ap = argparse.ArgumentParser()
ap.add_argument("clip"); ap.add_argument("--frames-dir"); ap.add_argument("--dump", action="store_true")
ap.add_argument("--dup-run", type=int, default=4, help="identical frames in a row that count as frozen (default 4)")
ap.add_argument("--w", type=int, default=96); ap.add_argument("--h", type=int, default=170)
a = ap.parse_args()

info = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
    "stream=r_frame_rate,nb_frames", "-of", "json", a.clip]))["streams"][0]
num, den = info["r_frame_rate"].split("/"); fps = float(num) / float(den)
W, H = a.w, a.h
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", a.clip, "-vf", f"scale={W}:{H}:flags=area,format=gray",
    "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
fs = W * H; n = len(raw) // fs
fr = [raw[i * fs:(i + 1) * fs] for i in range(n)]
def mean(f): return sum(f) / len(f)
def diff(x, y): return sum(abs(p - q) for p, q in zip(x, y)) / len(x)
means = [mean(f) for f in fr]
d = [diff(fr[i], fr[i + 1]) for i in range(n - 1)]
hits = []
# frozen runs
i = 0
while i < len(d):
    if d[i] < 0.05:
        j = i
        while j < len(d) and d[j] < 0.05: j += 1
        if (j - i + 1) >= a.dup_run: hits.append(f"frozen/duplicate run: frames {i}-{j} ({i/fps:.2f}s-{j/fps:.2f}s), {j-i+1} identical frames")
        i = j
    else: i += 1
# black frames
for k, m in enumerate(means):
    if m < 6: hits.append(f"black frame at {k} ({k/fps:.2f}s), mean luma {m:.1f}")
# flash frames: frame differs strongly from BOTH neighbours while neighbours match each other
for k in range(1, n - 1):
    if d[k - 1] > 25 and d[k] > 25 and diff(fr[k - 1], fr[k + 1]) < 8:
        hits.append(f"flash/odd frame at {k} ({k/fps:.2f}s): differs from both neighbours, neighbours match")
loop = diff(fr[-1], fr[0]) if n > 1 else 0
print(f"frames={n} fps={fps:.3f} duration={n/fps:.2f}s  first-frame mean luma={means[0]:.0f}  last-frame mean luma={means[-1]:.0f}")
print(f"loop point (last->first) mean abs diff = {loop:.1f} (0 identical .. 255). High is fine if the clip ends on its payoff; check by eye.")
if a.dump or a.frames_dir:
    out = a.frames_dir or os.path.splitext(a.clip)[0] + "_frames"; os.makedirs(out, exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", a.clip, "-vf", "scale=540:-2", "-q:v", "4", os.path.join(out, "f%05d.jpg")], check=True)
    print(f"dumped every frame to {out}/ ({n} files). Look at: frame 1, last frame, every seam.")
if hits:
    print("FRAME GATE FAIL:"); [print("  -", h) for h in hits]; sys.exit(1)
print("FRAME GATE PASS (automated checks). Still do the human look at first frame, last frame and captions.")
