import sys
import re
import subprocess

OUT_MP3 = "/data/data/com.termux/files/home/vector_tts.mp3"
OUT_PCM = "/data/data/com.termux/files/home/vector_tts.pcm"

text = " ".join(sys.argv[1:]).strip()
text = re.sub(r"[*_#`~]", "", text)
if not text:
    sys.exit(0)

subprocess.run(
    ["edge-tts", "--voice", "ko-KR-SunHiNeural", "--text", text, "--write-media", OUT_MP3],
    check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
)
subprocess.run(
    [
        "ffmpeg", "-y", "-i", OUT_MP3,
        "-af", "asetrate=24000*1.22,atempo=0.88,aresample=16000",
        "-f", "s16le", "-ac", "1", "-ar", "16000",
        OUT_PCM
    ],
    check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
)
