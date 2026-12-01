#!/data/data/com.termux/files/usr/bin/bash

if [ -f "$HOME/ko_vector.env" ]; then
  # shellcheck disable=SC1091
  source "$HOME/ko_vector.env"
fi

REPO="https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main"
BASE_COMMIT="213093a748fd923fa7e98d558872d7ad7276ee7c"
TMP_START="$HOME/.start_vector_latest.sh"
TMP_PATCH="$HOME/.korean_latest.patch"
TMP_TTS="$HOME/.ko_tts_latest.py"

echo "=== 업데이트 확인 중... ==="

# 1. 실행 스크립트(start_vector.sh) 자체 자동 업데이트
if [ "${START_VECTOR_UPDATED:-0}" != "1" ]; then
  if curl -fsSL --connect-timeout 5 "$REPO/start_vector.sh" -o "$TMP_START" && [ -s "$TMP_START" ]; then
    if ! cmp -s "$TMP_START" "$HOME/start_vector.sh"; then
      mv "$TMP_START" "$HOME/start_vector.sh"
      chmod +x "$HOME/start_vector.sh"
      echo "=== 실행 스크립트(start_vector.sh) 업데이트 완료! 재실행합니다 ==="
      export START_VECTOR_UPDATED=1
      exec "$HOME/start_vector.sh" "$@"
    else
      rm -f "$TMP_START"
    fi
  else
    rm -f "$TMP_START"
  fi
fi

# 2. 한국어 음성 스크립트(ko_tts.py) 자동 업데이트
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

# 3. 한국어 패치(korean.patch) 자동 업데이트 및 재빌드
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

# 4. 기존 위젯/단축어 자동 보정 (구버전 중복 실행 버그 방지)
if [ -f "$HOME/.shortcuts/벡터서버_켜기.sh" ] && ! grep -q 'pkill -9 -f "start_vector.sh"' "$HOME/.shortcuts/벡터서버_켜기.sh"; then
  printf '#!/data/data/com.termux/files/usr/bin/bash\ntermux-wake-lock\npkill -9 -f "start_vector.sh" 2>/dev/null\npkill -9 chipper_ko 2>/dev/null\nsleep 1\nnohup ~/start_vector.sh > ~/wirepod.log 2>&1 &\necho "벡터 서버를 켰습니다! (3초 후 창 닫힘)"\nsleep 3\n' > "$HOME/.shortcuts/벡터서버_켜기.sh"
  chmod +x "$HOME/.shortcuts/벡터서버_켜기.sh"
  echo "=== 위젯(벡터서버_켜기.sh) 자동 업데이트 완료 ==="
fi

if [ -f "$HOME/.shortcuts/벡터서버_끄기.sh" ] && ! grep -q 'pkill -9 -f "start_vector.sh"' "$HOME/.shortcuts/벡터서버_끄기.sh"; then
  printf '#!/data/data/com.termux/files/usr/bin/bash\npkill -9 -f "start_vector.sh" 2>/dev/null\npkill -9 chipper_ko 2>/dev/null\ntermux-wake-unlock\necho "벡터 서버를 껐습니다! (2초 후 창 닫힘)"\nsleep 2\n' > "$HOME/.shortcuts/벡터서버_끄기.sh"
  chmod +x "$HOME/.shortcuts/벡터서버_끄기.sh"
  echo "=== 위젯(벡터서버_끄기.sh) 자동 업데이트 완료 ==="
fi

if [ -f "$HOME/.bashrc" ] && grep -q "alias off='pkill -f chipper_ko" "$HOME/.bashrc"; then
  sed -i "s|alias on='nohup ~/start_vector.sh > ~/wirepod.log 2>&1 & echo \"벡터 서버 켜짐\"'|alias on='pkill -9 -f \"start_vector.sh\" 2>/dev/null; pkill -9 chipper_ko 2>/dev/null; sleep 1; nohup ~/start_vector.sh > ~/wirepod.log 2>\\&1 \\& echo \"벡터 서버 켜짐\"'|g" "$HOME/.bashrc"
  sed -i "s|alias off='pkill -f chipper_ko && echo \"벡터 서버 꺼짐\"'|alias off='pkill -9 -f \"start_vector.sh\" 2>/dev/null; pkill -9 chipper_ko 2>/dev/null; termux-wake-unlock; echo \"벡터 서버 꺼짐\"'|g" "$HOME/.bashrc"
  echo "=== 단축어(on/off) 자동 업데이트 완료 ==="
fi

# 중복 실행 정리 및 절전 방지 후 자동 재시작 루프 실행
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
