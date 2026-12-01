# Anki Vector wire-pod 한국어 패치 (Termux용)

[kercre123/wire-pod](https://github.com/kercre123/wire-pod) 기반의 비공식 한국어 음성 인식(STT) 및 말하기(TTS) 패치입니다.
안드로이드 스마트폰(Termux) 환경에서 동작합니다.

## 주요 기능
- **한국어 음성 인식:** Groq Whisper (`whisper-large-v3-turbo`)
- **한국어 말하기:** Microsoft Edge TTS (`ko-KR-SunHiNeural` + 벡터 톤 보정)
- **AI 대화:** Google Gemini API 연동 지원

## 사전 준비
1. 안드로이드 폰에 **Termux** 설치 (F-Droid 또는 GitHub 버전 권장)
2. **Groq API 키** 무료 발급 (`gsk_...`)
3. **Google Gemini API 키** 무료 발급 (`AIza...`)

## 원클릭 설치 방법
Termux를 열고 아래 명령어 한 줄을 붙여넣은 뒤 엔터를 누르세요.

```bash
curl -sL [https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main/install_ko.sh](https://raw.githubusercontent.com/kim-hyunchul/wire-pod-korean/main/install_ko.sh) | bash
```

설치 도중 Groq API 키 입력을 요청하면 발급받은 키를 붙여넣고 엔터를 누릅니다.

## 실행 및 초기 설정
1. 서버 실행:
   ```bash
   ~/start_vector.sh
   ```
2. PC나 폰 브라우저에서 `http://[폰의 로컬 IP]:8080` 접속
3. **Server Settings → Knowledge Graph**에서 아래 항목 설정 후 **Save**:
   - **API Key:** 발급받은 Gemini API 키
   - **Model:** `gemini-3.5-flash-lite` (무료 한도가 넉넉해 추천)
   - **Prompt:** 벡터가 한국어로 짧고 귀엽게 대답하도록 원하는 프롬프트 입력

## 출처 및 안내
- 원본 프로젝트: [kercre123/wire-pod](https://github.com/kercre123/wire-pod)
- 본 패치는 비공식 커스텀 패치이므로, 패치 관련 오류는 원본 프로젝트에 문의하지 마세요.
