# 데이터베이스 (Supabase)

데이터베이스 구조를 바꾼 기록입니다. `migrations` 폴더의 파일은 **이름 순서(날짜순)대로** 실행합니다.

| 파일 | 내용 |
|---|---|
| 20261209090000_create_charts.sql | 차팅 기록 표 (v6) |
| 20261209140000_nurses_patients.sql | 간호사·환자 표 분리 (v9) |
| 20261209151000_link_auth.sql | 로그인 계정 연결, 역할 (3-2) |
| 20261209152000_permissions.sql | 로그인한 사람만, 역할별 권한 (3-4) |
| seed.sql | 가상 테스트 데이터 |



<br/>

## 새 Supabase 프로젝트에 똑같이 만들기
1. SQL Editor에서 migrations 파일 4개를 순서대로 Run
2. Authentication → Sign In / Providers → Allow new users to sign up 끄기
3. Authentication → Users 에서 계정 만들기 (사번@example.com, Auto Confirm 체크)
4. seed.sql Run



<br/>

## ⚠️ 절대 올리면 안 되는 것
- Secret key (`sb_secret_...`), 데이터베이스 비밀번호, 간호사 계정 비밀번호
- 실제 간호사·환자 정보
