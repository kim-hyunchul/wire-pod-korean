#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO="https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main"
BASE_COMMIT="213093a748fd923fa7e98d558872d7ad7276ee7c"
ENV_FILE="$HOME/ko_vector.env"

set_env_var() {
  local key="$1"
  local val="$2"
  touch "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  sed -i "/^export ${key}=/d" "$ENV_FILE"
  printf 'export %s="%s"\n' "$key" "$val" >> "$ENV_FILE"
}

echo "=== 안키 벡터 와이어팟(wire-pod) 한국어 패치 설치 ==="
if [ -f "$ENV_FILE" ]; then
  read -p "Groq API 키(gsk_...)를 입력하세요 (기존 키 유지하려면 그대로 엔터): " GROQ_KEY < /dev/tty
  [ -n "$GROQ_KEY" ] && set_env_var "GROQ_API_KEY" "$GROQ_KEY"
else
  read -p "발급받은 Groq API 키(gsk_...)를 입력하세요: " GROQ_KEY < /dev/tty
  set_env_var "GROQ_API_KEY" "$GROQ_KEY"
fi

echo ""
echo "=== [선택 기능] 개인 API 키 설정 (안 쓸 기능은 그대로 엔터) ==="
read -p "1) 업비트 내 수익률 조회를 사용하시겠습니까? (y/N): " USE_UPBIT < /dev/tty
if [[ "$USE_UPBIT" =~ ^[Yy]$ ]]; then
  read -p "   업비트 Access Key: " U_ACC < /dev/tty
  read -p "   업비트 Secret Key: " U_SEC < /dev/tty
  [ -n "$U_ACC" ] && set_env_var "UPBIT_ACCESS_KEY" "$U_ACC"
  [ -n "$U_SEC" ] && set_env_var "UPBIT_SECRET_KEY" "$U_SEC"
fi

read -p "2) 서울 집 앞 버스 도착 조회를 사용하시겠습니까? (y/N): " USE_BUS < /dev/tty
if [[ "$USE_BUS" =~ ^[Yy]$ ]]; then
  read -p "   공공데이터포털 서울 버스 API 키: " B_KEY < /dev/tty
  read -p "   버스 노선 ID (예: 100100118, 여러 개는 쉼표 구분): " B_RID < /dev/tty
  read -p "   정류장 번호와 방면 (예: 22011:강남역 방면,22012:역삼역 방면): " B_STOPS < /dev/tty
  [ -n "$B_KEY" ] && set_env_var "SEOUL_BUS_API_KEY" "$B_KEY"
  [ -n "$B_RID" ] && set_env_var "SEOUL_BUS_ROUTE_IDS" "$B_RID"
  [ -n "$B_STOPS" ] && set_env_var "SEOUL_BUS_STOPS" "$B_STOPS"
fi
set_env_var "OPT_FEATURES_ASKED" "1"

echo ""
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
git clean -fd chipper/pkg/wirepod/preqs/ 2>/dev/null || true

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
echo "선택 기능 키 추가/변경: ~/start_vector.sh --setup"
echo "실행 후 브라우저에서 http://폰IP:8080 으로 접속해 Gemini API 키를 설정하세요."
