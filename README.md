# 🩺 Nursing Voice Chart Pipeline
### Mobile Voice Charting with Role-Based Access on Supabase

> 병동 간호사가 처치 중 나눈 대화를 휴대폰으로 받아쓰고, 약물(이름·용량·경로)과 특이사항을 추출해
> 간호사 확인을 거친 차팅 요약을 Supabase에 저장하는 모바일 웹앱입니다.

본 저장소는 병원 인력 DX 교육(바이브코딩 PBL)의 보조강사로서, 수강생(간호사)이 겪을 막힘을 미리 파악하기 위해 **AI와의 대화만으로 v1~v10까지 직접 만들어 본 개인 프로젝트**입니다.
 **요구사항 정의, 데이터 구조·권한 설계, 실기기 테스트와 문제 원인 분석, 배포**를 맡아 정리했습니다.

| ① 로그인 · 본인확인 · 바코드 환자 인식 | ② 음성 녹음 · 알러지 경고 · AI 요약 · 저장 |
|---|---|
| ![데모1](./assets/demo1.gif) | ![데모2](./assets/demo2.gif) |

/Users/admin/nursing-voice-chart-pipeline/assets/demo_full.mp4
<br>

## 1. Project Overview

간호사는 처치 중 환자와 나눈 대화와 투약 내용을 처치가 끝난 뒤 기억에 의존해 다시 입력해야 합니다.

이를 줄이기 위해 처치 중 음성을 실시간으로 받아쓰고, 규칙 기반으로 약물과 특이사항을 추출한 뒤 간호사가 확인·수정하면 차팅 요약이 저장되는 흐름을 만들었습니다.

단일 HTML 시제품에서 출발해 GitHub Pages 배포, Supabase DB 분리, 사번 로그인과 역할별 권한(RLS)까지 **실제 병원 전산팀과 협업할 수 있는 수준의 구조**로 확장했습니다.


| 로그인 | 환자 화면 | AI 요약 차팅 |
|---|---|---|
| ![로그인](./assets/01_login.jpeg) | ![환자 화면](./assets/03_patient.jpeg) | ![AI 요약](./assets/04_ai_summary.jpeg) |

🔗 **Live Demo**: https://bitnadata1106.github.io/nursing-voice-chart-pipeline/
> 위 어플의 모든 데이터는 가상입니다. 데모 계정은 간호사 계정 1개를 제공합니다.

> 정간호 간호사 | ID: N2026-011, PW: demo2626 

### Project Goal

* 처치 중 음성을 실시간 받아쓰기하여 차팅 입력 부담 줄이기
* 약물 이름·용량·경로와 부정 표현(금지·보류)을 구분하는 규칙 기반 추출
* 간호사 확인을 거친 뒤에만 차팅이 확정되는 2단계 검증 흐름
* 기기별 localStorage 저장을 Supabase DB로 분리해 기기 간 공유
* 사번 로그인과 역할(간호사·관리자)별 Row Level Security 권한 설계
* 안드로이드·인앱 브라우저 등 실제 모바일 환경의 음성 입력 제약 해결

<br>

## 2. Architecture

![System Architecture](./assets/architecture.png)

휴대폰 크롬 (Web Speech API · MediaRecorder) → GitHub Pages (HTTPS 정적 배포) → Supabase (Postgres · Auth · RLS)

<br>

## 3. My Role

**My Focus: Data Access & Mobile Reliability**

`사번 로그인 → Supabase Auth → my_role()·my_emp_no() → RLS`

| 영역 | 기여 형태 | 담당 내용 |
|---|---|---|
| 요구사항 정의 | 개인 | 간호 처치 흐름 기준 화면·기능 정의, v1~v10 단계별 개선 방향 결정 |
| 앱 구현 | AI 협업 (프롬프트 설계) | "계획 먼저 → 승인 후 파일 생성" 방식으로 단일 HTML 앱 생성·수정 요청 |
| 데이터 구조 설계 | **개인 핵심 담당** | 간호사·환자·차팅 3개 표 설계, 파일 내 데이터를 DB로 분리, 마이그레이션 이력 관리 |
| 인증·권한 설계 | **개인 핵심 담당** | 사번 로그인, 역할별 RLS 정책 8개, 차팅 수정·삭제 불가 원칙 |
| 모바일 테스트·트러블슈팅 | **개인 핵심 담당** | PC·안드로이드 실기기 테스트, 마이크·녹음 형식·권한 오류 원인 분석 |
| 배포 | 개인 | Netlify → GitHub Pages HTTPS 배포 |

<br>

## 4. Supabase 인증·권한 설계 ⭐
> Primary Owner

로그인 없이 누구나 읽고 쓸 수 있던 실습용 DB를, **간호사는 본인 사번으로만 차팅을 저장하고 누구도 기록을 수정·삭제할 수 없도록** 역할 기반 권한 구조로 바꿨습니다.

### 주요 작업
- 앱 파일에 들어 있던 간호사·환자 데이터를 `nurses`, `patients`, `charts` 3개 표로 분리
- 간호사는 사번만 입력하고 앱이 `사번@example.com`으로 변환하는 Supabase Auth 로그인 (자가 가입 OFF)
- `nurse` / `admin` 역할별 RLS 정책 8개와 30분 미사용 자동 로그아웃
- DB 변경 이력을 날짜순 마이그레이션 SQL로 정리해 새 프로젝트에서 그대로 재현 가능하게 구성

<br>

### 4-1. Access Flow

![Access Flow](./assets/access-flow.png)

① 간호사가 사번·비밀번호 입력  
② 앱이 `사번@example.com`으로 변환해 Supabase Auth 로그인  
③ 발급된 토큰으로 DB 요청  
④ `my_role()`, `my_emp_no()` 함수가 로그인한 사람의 역할·사번 확인  
⑤ RLS 정책이 역할에 맞는 행만 읽기·저장 허용  
⑥ 차팅은 본인 사번일 때만 저장, 수정·삭제 권한은 아무에게도 없음

| 표 | nurse | admin |
|---|---|---|
| nurses | 본인 정보만 보기 | 전체 보기·추가·수정 |
| patients | 보기 | 보기·추가·수정 |
| charts | 보기, 본인 사번으로만 저장 | 보기, 본인 사번으로만 저장 |

<br>

### 4-2. Permission Implementation

로그인한 사람의 역할과 사번을 돌려주는 함수를 만들고, 차팅 저장 정책에서 입력된 사번이 로그인한 본인의 사번과 같을 때만 저장되도록 했습니다.

```sql
-- 지금 로그인한 사람의 역할
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from nurses where user_id = auth.uid() and active
$$;

-- 로그인 안 한 사람(anon)은 전면 차단
revoke all on public.charts, public.nurses, public.patients from anon;

-- 차팅은 저장만 가능 (수정·삭제 권한 없음)
grant insert on public.charts to authenticated;

-- 차팅 저장은 "본인 사번으로만"
create policy "차팅: 본인 사번으로만 저장" on charts for insert to authenticated
  with check (my_role() in ('nurse', 'admin') and nurse_emp_no = my_emp_no());
```
전체구현: [`supabase/migrations/20261209152000_permissions.sql`](./supabase/migrations/20261209152000_permissions.sql)

<br>

### 4-3. Troubleshooting

새 표 저장 시 401 / 42501 권한 오류

#### ① Problem
간호사·환자 표를 새로 만들고 RLS 정책까지 추가했는데도, 앱에서 저장하면 `401 Unauthorized`와 `42501 permission denied`가 발생했습니다.

#### ② Investigation
- 브라우저 개발자도구에서 요청 헤더와 응답 코드 확인
- 정상 동작하던 `charts` 표와 새 표의 정책 비교
- Supabase SQL Editor에서 표별 권한(GRANT) 조회

#### ③ Solution
- RLS 정책은 "어떤 행을 허용할지"를 정할 뿐이고, 그 전에 표 자체에 대한 GRANT가 있어야 한다는 점을 확인했습니다.
- 역할별로 필요한 GRANT를 명시하고(`authenticated`에 select·insert), 세부 제한은 RLS 정책에 맡기도록 권한을 두 층으로 정리했습니다.

#### ④ Result
- 새 표 저장 오류를 해결하고, 이후 로그인 도입 시 anon 권한을 전부 회수하는 방식으로 권한 구조를 재정비했습니다.

### 4-4. 한계
- 병원 EMR·인사 시스템과 연동되지 않아, 간호사 계정과 역할을 관리자가 Supabase에서 직접 만들어야 합니다.
- `사번@example.com` 변환 방식이라 병원 통합 로그인(SSO)이나 2단계 인증이 없습니다.
- 차팅 수정·삭제를 막았지만, 누가 언제 조회했는지 남기는 접근 로그(감사 기록)는 없습니다.

<br>

## 5. 모바일 음성 입력 안정화 ⭐
> Primary Owner (실기기 테스트·원인 분석)

PC에서는 잘 되던 녹음·받아쓰기가 안드로이드에서는 0자로 나오는 문제를 실기기에서 재현하고, **받아쓰기를 먼저 시작하고 동시 사용이 불가한 기기는 자동으로 '받아쓰기 우선' 모드로 전환**하도록 바꿨습니다.

### 주요 작업
- Web Speech API(ko-KR) 실시간 받아쓰기와 MediaRecorder 원본 녹음 병행
- 말소리는 들어오는데 받아쓰기 결과가 없으면 동시 사용 불가 기기로 판단해 모드 자동 전환
- 오류 사유를 간호사 눈높이 문장으로 화면에 표시
- 삼성 기본 플레이어에서 열리도록 m4a 우선 저장, 안 되면 wav 변환

<br>

### 5-1. Troubleshooting

안드로이드에서 받아쓰기 결과 0자

#### ① Problem
안드로이드 크롬에서 녹음은 되는데 받아쓰기 결과가 한 글자도 나오지 않았습니다.

#### ② Investigation
- PC 크롬, 안드로이드 크롬, 카카오톡 인앱 브라우저에서 각각 테스트
- 녹음만 / 받아쓰기만 / 동시 실행으로 나눠 비교
- 받아쓰기 오류 코드(`audio-capture`, `no-speech`) 확인

#### ③ Solution
- 안드로이드는 녹음과 음성인식이 마이크를 동시에 쓰지 못한다는 점을 확인하고, 받아쓰기를 먼저 켠 뒤 녹음을 붙이는 순서로 변경했습니다.
- 4초 이상 말소리가 감지되는데 받아쓰기 결과가 없으면 녹음을 끄고 받아쓰기 우선 모드로 전환하며, 이 설정을 기기에 기억하도록 했습니다.

```javascript
// 녹음 마이크에 말소리가 들어오는데 받아쓰기 결과가 없으면 → 마이크를 같이 못 쓰는 기기로 판단
if (recMode === "both" && voiceSeconds >= 4 && srResultCount === 0)
  switchToSrOnly("말소리는 들어오는데 받아쓰기 결과가 없습니다. 이 기기는 녹음과 받아쓰기를 동시에 할 수 없는 것 같습니다.");
```
전체구현: [`index.html`](./index.html)

#### ④ Result
- 안드로이드에서도 받아쓰기가 정상 동작하고, 원본 녹음이 남지 않는 경우 화면에 그 사실을 명확히 표시합니다.

### 5-2. 기타 모바일 이슈

| 문제 | 원인 | 해결 |
|---|---|---|
| 휴대폰에서 마이크 권한 없음 | 로컬 `file://`은 보안 컨텍스트가 아님 | HTTPS 배포 (Netlify → GitHub Pages) |
| 카카오톡 링크로 열면 녹음 불가 | 인앱 브라우저의 마이크 제한 | 크롬에 주소를 직접 입력하도록 안내 |
| 녹음 파일 "지원하지 않는 형식" | webm을 삼성 플레이어가 재생 못 함 | m4a 녹음 또는 wav 변환 저장 |
| 다른 기기에서 기록이 안 보임 | localStorage는 기기별 저장 | Supabase로 이전 |

### 5-3. 한계
- 안드로이드의 받아쓰기 우선 모드에서는 원본 녹음 파일이 남지 않아, 받아쓰기 결과를 원본과 대조할 수 없습니다.
- 모드 전환 판단(말소리 4초 기준)이 고정값이라 시끄러운 병동에서는 전환이 늦거나 잘못될 수 있습니다.
- Web Speech API는 Google 서버로 음성을 보내므로, 병원 보안 승인 없이 실제 환자 대화에 쓸 수 없습니다.

<br>

## 6. 규칙 기반 약물 추출
> AI 협업 구현 · 개인 테스트

LLM 호출 없이 약물 사전(47개, 분류어 포함)과 규칙으로 약물 이름·용량·경로를 추출하고, 간호사가 확인한 뒤에만 차팅 요약이 만들어지도록 했습니다.

### 주요 작업
* 한글 숫자 → 숫자 변환 ("일정" → "1정"), 단위 정규화
* 음성인식 오타 교정 사전 ("진동제" → "진통제")
* 부정어 감지 ("아스피린 복용 절대 금지"를 투여로 기록하지 않음)
* 투여량 0 = 투여 안 함, 알레르기 약물은 사유 입력 필수인 이중 확인

| 문제 | 원인 | 해결 |
|---|---|---|
| "아스피린 일정 복용"에서 약물 미인식 | 사전에 없는 약물 + "1정"이 "일정"으로 받아써짐 | 사전 확장, 한글 숫자 변환 |
| "복용 절대 금지"가 투여로 기록 | 부정 표현 미처리 | 부정어 감지 + 간호사 투여 확인 체크 |
| 0mL 입력해도 알레르기 경고 | 체크 여부만으로 투여 판단 | 0 = 투여 안 함, 알레르기 약물 사유 필수 |

### 6-1. 한계
- 사전에 없는 약물이나 표현은 추출하지 못해 간호사가 직접 추가해야 합니다.
- 병원 약품 마스터 DB와 연결되지 않아 사전을 사람이 수동으로 관리해야 합니다.
- 추출 정확도를 수치로 검증하지 않았습니다 (가상 대화로만 테스트).

<br>

## 7. Tech Stack

### Frontend

![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=flat\&logo=html5\&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat\&logo=javascript\&logoColor=black)
![Web Speech API](https://img.shields.io/badge/Web_Speech_API-4285F4?style=flat\&logo=googlechrome\&logoColor=white)

### Backend & Deploy

![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=flat\&logo=supabase\&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat\&logo=postgresql\&logoColor=white)
![GitHub Pages](https://img.shields.io/badge/GitHub_Pages-222222?style=flat\&logo=githubpages\&logoColor=white)

### AI Collaboration

![Claude](https://img.shields.io/badge/Claude-D97757?style=flat\&logo=anthropic\&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat\&logo=github\&logoColor=white)

<br>

## 8. Repository Structure

```text
nursing-voice-chart-pipeline
│
├── assets
│   ├── architecture.png
│   ├── access-flow.png
│   ├── demo1.gif
│   ├── demo2.gif
│   ├── demo_full.mp4
│   ├── 01_login.jpeg
│   ├── 02_identify_nurse.jpeg
│   ├── 03_patient.jpeg
│   ├── 04_ai_summary.jpeg
│   └── patients_barcode_demo.png
│
├── supabase
│   ├── migrations
│   │   ├── 20261209090000_create_charts.sql
│   │   ├── 20261209140000_nurses_patients.sql
│   │   ├── 20261209151000_link_auth.sql
│   │   └── 20261209152000_permissions.sql
│   ├── seed.sql
│   └── README.md
│
├── .gitignore
├── index.html
└── README.md
```

<br>

## 9. Key Results

본 프로젝트에서는 AI와의 대화만으로 만든 단일 HTML 시제품을 **배포·DB 분리·로그인·역할별 권한까지 갖춘 모바일 웹앱**으로 확장했습니다.

* 처치 중 음성 → 받아쓰기 → 약물 추출 → 간호사 확인 → 차팅 저장의 **End-to-End 흐름 구현**
* 파일 내 데이터를 **Supabase 3개 표로 분리**하고 마이그레이션 SQL로 재현 가능하게 정리
* **사번 로그인 + 역할별 RLS 정책 8개**로 차팅 위조·수정·삭제를 DB 단에서 차단
* 안드로이드 마이크 동시 사용 불가 문제를 **자동 모드 전환**으로 해결
* v1~v10 반복 과정에서 확인한 막힘 지점을 **수강생 코칭 가이드**로 활용

<br>

## 10. Next Steps

현재 구현은 가상 데이터로 흐름을 검증한 MVP 수준으로, 실제 병원에서 쓰려면 다음 개선이 필요합니다.

* **Server-side STT**: 녹음 후 Supabase Edge Function에서 STT API로 변환해 안드로이드 동시 사용 문제, 원본 녹음 미보존, 4초 고정 전환 기준을 함께 해소 (유료·외부 전송이라 병원 보안 승인 필요)
* **LLM 기반 추출 + 정확도 평가**: 사전 밖 표현을 놓치는 규칙 기반 추출을 보완하고, 가상 대화 세트로 추출 정확도를 수치로 측정
* **EMR·인사·약품 마스터 연동**: 계정·역할 수동 생성과 약물 사전 수동 관리를 병원 시스템 연동으로 대체
* **Security & Compliance**: 병원 통합 로그인(SSO)·2단계 인증, 조회 접근 로그(감사 기록), 개인정보 보호 규정 검토
* **Operations**: Supabase 무료 플랜 7일 미사용 일시정지 대응, 유료 플랜 또는 병원 내부 호스팅

이를 통해 현재의 **음성 차팅 MVP를 병원 전산팀과 협업 가능한 운영 구조로 확장**할 수 있습니다.

<br>

**Key Takeaway:** 코드를 직접 쓰지 않아도 **데이터 구조·권한·실기기 문제 원인을 정의하는 역할**이 결과물의 운영 가능성을 결정한다는 것을 확인했습니다.

---

*병원 인력 DX 교육 · 바이브코딩 PBL 보조강사 예습 프로젝트 · 2026.12*
