#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO="https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main"
BASE_COMMIT="213093a748fd923fa7e98d558872d7ad7276ee7c"

echo "=== 안키 벡터 와이어팟(wire-pod) 한국어 패치 설치 ==="
read -p "발급받은 Groq API 키(gsk_...)를 입력하세요: " GROQ_KEY < /dev/tty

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

echo "[5/5] 자동 업데이트 지원 실행 스크립트 생성 중..."
cat << EOF > ~/start_vector.sh
#!/data/data/com.termux/files/usr/bin/bash
export GROQ_API_KEY="$GROQ_KEY"
EOF

cat << 'EOF' >> ~/start_vector.sh
REPO="https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main"
BASE_COMMIT="213093a748fd923fa7e98d558872d7ad7276ee7c"
TMP_PATCH="$HOME/.korean_latest.patch"
TMP_TTS="$HOME/.ko_tts_latest.py"

echo "=== 업데이트 확인 중... ==="
if curl -fsSL --connect-timeout 5 "$REPO/ko_tts.py" -o "$TMP_TTS" && [ -s "$TMP_TTS" ]; then
  if ! cmp -s "$TMP_TTS" "$HOME/ko_tts.py"; then
    mv "$TMP_TTS" "$HOME/ko_tts.py"
    echo "=== 한국어 음성 스크립트(ko_tts.py) 업데이트 완료 ==="
  else
    rm -f "$TMP_TTS"
  fi
else
  rm -f "$TMP_TTS"
fi

if curl -fsSL --connect-timeout 5 "$REPO/korean.patch" -o "$TMP_PATCH" && [ -s "$TMP_PATCH" ]; then
  if ! cmp -s "$TMP_PATCH" "$HOME/korean.patch"; then
    echo "=== 새 패치 발견! 자동 업데이트 및 재빌드 시작 (1~2분 소요) ==="
    cd "$HOME/wire-pod"
    git reset --hard "$BASE_COMMIT"
    if git apply "$TMP_PATCH"; then
      cd "$HOME/wire-pod/chipper"
      if go build -o chipper_ko_new ./cmd/experimental/whisper; then
        mv chipper_ko_new chipper_ko
        mv "$TMP_PATCH" "$HOME/korean.patch"
        echo "=== 자동 업데이트 완료! ==="
      else
        echo "=== 빌드 실패: 기존 버전으로 실행합니다 ==="
        rm -f chipper_ko_new "$TMP_PATCH"
      fi
    else
      echo "=== 패치 적용 실패: 기존 버전으로 실행합니다 ==="
      git reset --hard "$BASE_COMMIT"
      git apply "$HOME/korean.patch" 2>/dev/null || true
      rm -f "$TMP_PATCH"
    fi
  else
    echo "=== 이미 최신 버전입니다 ==="
    rm -f "$TMP_PATCH"
  fi
else
  echo "=== 업데이트 확인 건너뜀 (네트워크 지연) ==="
  rm -f "$TMP_PATCH"
fi

termux-wake-lock
for pid in $(pgrep -f "start_vector.sh" 2>/dev/null); do
  if [ "$pid" != "$$" ] && [ "$pid" != "$PPID" ]; then
    kill -9 "$pid" 2>/dev/null || true
  fi
done
pkill -9 chipper_ko 2>/dev/null || true
sleep 1

cd "$HOME/wire-pod/chipper"
while true; do
  ./chipper_ko
  sleep 2
done
EOF
chmod +x ~/start_vector.sh

echo ""
echo "=== 설치 완료! ==="
echo "실행 방법: ~/start_vector.sh (앞으로 실행할 때마다 자동으로 최신 패치를 확인합니다)"
echo "실행 후 브라우저에서 http://폰IP:8080 으로 접속해 Gemini API 키를 설정하세요."
