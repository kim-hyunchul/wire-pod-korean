# Anki Vector wire-pod 한국어 패치 (Termux용)

[kercre123/wire-pod](https://github.com/kercre123/wire-pod) 기반의 비공식 한국어 음성 인식(STT) 및 말하기(TTS) 패치입니다.
안드로이드 스마트폰(Termux) 환경에서 동작합니다.

## 주요 기능
- **한국어 음성 인식:** Groq Whisper (`whisper-large-v3-turbo`)
- **한국어 말하기:** Microsoft Edge TTS (`ko-KR-SunHiNeural` + 벡터 톤 보정 + 소수점 자연 발음)
- **AI 대화:** Google Gemini API 연동 (연속 대화 · 감정 애니메이션 · 카메라 사물 인식)

### 실시간 조회 기능 및 대화 예시
*(대답 말투는 설정한 `LLM Prompt` 성격에 따라 달라집니다.)*

| 기능 | 추가 키 | 질문 예시 | 대답 예시 |
| --- | :---: | --- | --- |
| **암호화폐 전체 시세** *(업비트+CoinGecko)* | 불필요 | *"지금 비트코인 얼마야?"* / *"도지코인 시세 알려줘"* | *"비트코인 업비트 기준 8천 44만 6천 원, 전일 대비 플러스 0.17퍼센트야."* |
| **한국·미국 주식 & 지수** *(Yahoo Finance)* | 불필요 | *"삼성전자 얼마야?"* / *"엔비디아 주가 알려줘"* | *"엔비디아 현재가 138달러고 전일 대비 플러스 2.1퍼센트 올랐어."* |
| **실시간 환율** *(달러·엔·유로·위안·파운드)* | 불필요 | *"지금 달러 환율 얼마야?"* / *"엔화 얼마야?"* | *"지금 미국 1달러 환율은 1천 3백 95원 50전이야."* |
| **오늘 주요 뉴스 브리핑** *(Google 뉴스 RSS)* | 불필요 | *"오늘 주요 뉴스 알려줘"* / *"경제 뉴스 읽어줘"* | *"오늘 주요 뉴스로는 기준금리 동결 소식과 반도체 수출 증가 소식이 있어."* |
| **카메라 사물·표정 인식** *(Gemini Vision)* | 불필요 | *"내 손에 들고 있는 거 뭐야?"* / *"내 표정 어때?"* | *(찰칵 촬영 후)* *"손에 들고 있는 건 검은색 무선 마우스네!"* |
| **업비트 내 수익률 / 잔고** | 선택 | *"내 업비트 수익률 어때?"* / *"내 코인 얼마 벌었어?"* | *"총 평가금액 5백 20만 원이고 총 수익률은 마이너스 3.34퍼센트야."* |
| **서울 집 앞 버스 도착** *(공공데이터포털)* | 선택 | *"집 앞 버스 언제 와?"* / *"강남역 방면 버스 몇 분 뒤에 와?"* | *"강남역 방면 140번 첫차는 4분 32초 후, 다음 차는 15분 뒤에 와."* |

> **선택 기능(업비트 수익률 · 서울 버스) 설정:** 설치 시 또는 언제든 Termux에서 `~/start_vector.sh --setup` 명령어를 입력하면 코드 편집 없이 대화형으로 키를 추가·변경할 수 있습니다. *(5자리 버스 정류장 번호는 네이버 지도/카카오맵에서 정류장을 누르면 확인 가능)*

---

## 1. 사전 준비

> **필요 저장 공간:** 설치 전 폰 내부 저장소에 **최소 3GB 이상(권장 4GB)**의 여유 공간을 확보해 두세요. (설치 완료 후 실제 사용량 약 1.5~2.5GB)


### ① 안드로이드 폰에 Termux 설치
구글 플레이스토어 버전은 구버전이라 오류가 발생합니다. 아래 공식 경로 중 한 곳에서 설치하세요.
- **F-Droid (추천):** https://f-droid.org/packages/com.termux/
- **GitHub 직접 다운로드:** https://github.com/termux/termux-app/releases (`arm64-v8a` APK 파일 설치)

### ② Groq API 키 무료 발급 (한국어 음성 인식용)
1. [Groq 콘솔](https://console.groq.com/keys) 접속 후 구글 계정으로 로그인
2. **`Create API Key`** 클릭 → 이름(예: `vector`) 입력 후 생성
3. 발급된 **`gsk_...`** 로 시작하는 키를 복사해 폰 메모장에 임시 저장

### ③ Google Gemini API 키 무료 발급 (AI 대화용)
1. [Google AI Studio](https://aistudio.google.com/apikey) 접속 후 구글 계정으로 로그인
2. **`API 키 만들기 (Create API key)`** 클릭
3. 발급된 **`AIza...`** 로 시작하는 키를 복사해 폰 메모장에 임시 저장

---

## 2. 원클릭 설치 방법

> **폰에서 복사·붙여넣기 하는 법:** 폰 브라우저로 이 페이지를 연 뒤, 아래 명령어 박스 오른쪽 위의 **복사 아이콘**을 누르고 Termux 검은 화면을 **길게 눌러 `Paste`** 하세요.

```bash
curl -sL https://github.com/kim-hyunchul/wire-pod-korean/releases/latest/download/install_ko.sh | bash
```

1. 명령어를 붙여넣고 엔터를 누릅니다.
2. 설치 도중 **`발급받은 Groq API 키(gsk_...)를 입력하세요:`** 가 나오면 메모장에 저장해 둔 `gsk_...` 키를 길게 눌러 붙여넣고 엔터를 누릅니다.
3. 패키지 설치와 빌드가 끝날 때까지 약 2~5분 기다립니다.

---

## 3. 안드로이드 폰 필수 설정 (서버 끊김 방지)

서버로 쓸 안드로이드 폰과 공유기에서 아래 4가지를 설정해야 화면이 꺼지거나 재부팅돼도 벡터가 계속 안정적으로 반응합니다.

1. **배터리 제한 해제:** 폰 `설정 → 애플리케이션 → Termux → 배터리 → 제한 없음` 선택
2. **절전 방지 켜기:** Termux를 켠 뒤 상단 알림창을 내려 Termux 알림의 **`Acquire wakelock`** 버튼 터치
3. **같은 와이파이 연결:** 서버 폰과 벡터가 반드시 **같은 집 공유기(와이파이)** 에 연결되어 있어야 합니다.
4. **공유기에서 고정 IP 할당 (강력 권장):** 공유기나 폰·벡터가 재부팅될 때 IP가 바뀌면 연결이 끊길 수 있습니다. 공유기 관리자 페이지(예: ipTIME 기준 `http://192.168.0.1` → `네트워크 관리 → DHCP 서버 설정 → 등록된 주소 관리`)에서 **서버 폰**과 **안키 벡터 본체** 두 기기 모두 현재 IP로 고정(수동 할당)해 두세요.

---

## 4. 서버 실행 및 초기 설정

1. Termux에 아래 명령어를 입력해 서버를 실행합니다. *(실행할 때마다 `start_vector.sh`, `ko_tts.py`, `korean.patch`, 위젯·단축어를 자동으로 최신화합니다.)*
   ```bash
   ~/start_vector.sh
   ```
2. PC나 폰 브라우저에서 `http://[폰의 로컬 IP]:8080` 으로 접속합니다.
3. **`Server Settings → Knowledge Graph`** 메뉴로 들어가 아래와 **똑같이** 설정합니다.
   - **Knowledge Graph API Provider:** `Custom` 선택
   - **API Key:** 발급받은 Gemini API 키 (`AIza...`)
   - **API Endpoint:**
     ```text
     https://generativelanguage.googleapis.com/v1beta/openai
     ```
   - **LLM Model Name:** `gemini-3.5-flash-lite` *(무료 한도가 넉넉하고 응답이 빠름)*
   - **LLM Prompt (복사해서 붙여넣기 예제):**
     ```text
     너는 작고 귀여운 책상 로봇 안키 벡터야. 친근한 한국어로 1~2문장 이내로 아주 짧고 자연스럽게 대답해. 특수문자나 이모티콘은 절대 쓰지 마. 사용자가 고마워, 그만, 잘자, 안녕처럼 대화를 끝내는 말을 하지 않는 한, 매 답변의 맨 마지막에 반드시 {{newVoiceRequest||now}} 를 붙여줘.
     ```
4. 아래쪽 **체크박스 3개를 모두 체크**합니다. *(한국어 자동 인식, 액션 표현, 벡터를 다시 부르지 않는 연속 대화 기능 활성화)*
   - ☑ `Enable intent-graph...`
   - ☑ `Allow the LLM to make the robot perform animations and other actions...`
   - ☑ `Enable conversations via "I have a question"...`
5. 맨 아래 **`Apply Settings`** 버튼을 눌러 저장합니다.

---

## 5. 폰에서 서버 켜기 / 끄기 바로가기 만들기

매번 긴 명령어를 치지 않고 간편하게 서버를 켜고 끌 수 있습니다.

### 방법 A: 짧은 단축어 (`on` / `off` / `log`) 등록 (가장 간편)
Termux에 아래 명령어를 한 번만 복사해 붙여넣고 엔터를 누르세요.

```bash
cat << 'EOF' >> ~/.bashrc
alias on='pkill -9 -f "start_vector.sh" 2>/dev/null; pkill -9 chipper_ko 2>/dev/null; sleep 1; nohup ~/start_vector.sh > ~/wirepod.log 2>&1 & echo "벡터 서버 켜짐"'
alias off='pkill -9 -f "start_vector.sh" 2>/dev/null; pkill -9 chipper_ko 2>/dev/null; termux-wake-unlock; echo "벡터 서버 꺼짐"'
alias log='tail -f ~/wirepod.log'
EOF
source ~/.bashrc
```

이후부터는 Termux에서 아래 단어만 치면 됩니다.
- **`on`** : 백그라운드로 벡터 서버 켜기
- **`off`** : 벡터 서버 끄기
- **`log`** : 실시간 음성 인식 및 대화 로그 보기 *(종료: `Ctrl + C`)*

### 방법 B: 폰 바탕화면 원터치 위젯 (`Termux:Widget`)
1. Termux를 받았던 같은 출처(F-Droid 또는 GitHub)에서 **`Termux:Widget`** 앱을 추가 설치합니다.
   - F-Droid: https://f-droid.org/packages/com.termux.widget/
2. 폰 `설정 → 애플리케이션 → Termux → 다른 앱 위에 표시` 권한을 **허용**합니다.
3. Termux에 아래 명령어를 붙여넣어 바로가기 버튼을 생성합니다.
   ```bash
   mkdir -p ~/.shortcuts
   printf '#!/data/data/com.termux/files/usr/bin/bash\ntermux-wake-lock\npkill -9 -f "start_vector.sh" 2>/dev/null\npkill -9 chipper_ko 2>/dev/null\nsleep 1\nnohup ~/start_vector.sh > ~/wirepod.log 2>&1 &\necho "벡터 서버를 켰습니다! (3초 후 창 닫힘)"\nsleep 3\n' > ~/.shortcuts/벡터서버_켜기.sh
   printf '#!/data/data/com.termux/files/usr/bin/bash\npkill -9 -f "start_vector.sh" 2>/dev/null\npkill -9 chipper_ko 2>/dev/null\ntermux-wake-unlock\necho "벡터 서버를 껐습니다! (2초 후 창 닫힘)"\nsleep 2\n' > ~/.shortcuts/벡터서버_끄기.sh
   chmod +x ~/.shortcuts/*.sh
   ```
4. 폰 바탕화면 빈 곳을 길게 눌러 **위젯 → `Termux:Widget`** 을 홈 화면에 꺼내면 터치 한 번으로 서버를 켜고 끌 수 있습니다.

---

## 6. 갑자기 벡터가 대답을 안 할 때
1. **벡터 본체 재부팅:** 벡터 등 버튼을 약 5초간 꾹 눌러 전원을 끈 뒤 다시 켜 주세요. (벡터 내부 SDK 443 포트가 멈추면 음성 인식 후 대답 없이 대기할 수 있습니다.)
2. **Gemini 모델 확인:** 최신 실험/프리뷰 모델(`gemini-4-*`, `gemini-3.8-flash` 등)은 Google 서버 혼잡으로 일시적인 `503` 오류가 날 수 있으므로, 안정적인 `gemini-3.5-flash-lite` 사용을 권장합니다.
3. **로그 확인:** Termux에서 `log` (또는 `tail -n 30 ~/wirepod.log`)를 입력해 오류 메시지를 확인할 수 있습니다.

---

## 출처 및 안내
- 원본 프로젝트: [kercre123/wire-pod](https://github.com/kercre123/wire-pod)
- 본 패치는 비공식 커스텀 패치이므로, 패치 관련 오류는 원본 프로젝트에 문의하지 마세요.
