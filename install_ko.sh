#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO="https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main"
BASE_COMMIT="213093a748fd923fa7e98d558872d7ad7276ee7c"

echo "=== 안키 벡터 와이어팟(wire-pod) 한국어 패치 설치 ==="
if [ -f "$HOME/ko_vector.env" ]; then
  read -p "Groq API 키(gsk_...)를 입력하세요 (기존 키 유지하려면 그대로 엔터): " GROQ_KEY < /dev/tty
  if [ -n "$GROQ_KEY" ]; then
    printf 'export GROQ_API_KEY="%s"\n' "$GROQ_KEY" > ~/ko_vector.env
    chmod 600 ~/ko_vector.env
  fi
else
  read -p "발급받은 Groq API 키(gsk_...)를 입력하세요: " GROQ_KEY < /dev/tty
  printf 'export GROQ_API_KEY="%s"\n' "$GROQ_KEY" > ~/ko_vector.env
  chmod 600 ~/ko_vector.env
fi

echo "[1/5] 필수 패키지 설치 중 (git, golang, python, ffmpeg)..."
pkg update -y && pkg install -y git golang curl python ffmpeg

echo "[2/5] 한국어 음성(edge-tts) 설치 중..."
pip install --upgrade edge-tts

echo "[3/5] 공식 wire-pod 다운로드 및 한국어 패치 적용 중..."
mkdir -p ~/wirepod_data
if [ ! -d "$HOME/wire-pod" ]; then
  git clone https://github.com/kercre123/wire-pod.git ~/wire-pod
fi

cd ~/wire-pod
git fetch --all
git reset --hard "$BASE_COMMIT"

curl -fsSL "$REPO/korean.patch" -o ~/korean.patch
git apply ~/korean.patch
curl -fsSL "$REPO/ko_tts.py" -o ~/ko_tts.py

echo "[4/5] 한국어 지원 wire-pod 빌드 중 (1~3분 소요)..."
cd ~/wire-pod/chipper
go build -o chipper_ko ./cmd/experimental/whisper

echo "[5/5] 자동 업데이트 지원 실행 스크립트 다운로드 중..."
curl -fsSL "$REPO/start_vector.sh" -o ~/start_vector.sh
chmod +x ~/start_vector.sh

echo ""
echo "=== 설치 완료! ==="
echo "실행 방법: ~/start_vector.sh (앞으로 실행할 때마다 패치·음성·실행 스크립트를 자동 업데이트합니다)"
echo "실행 후 브라우저에서 http://폰IP:8080 으로 접속해 Gemini API 키를 설정하세요."
