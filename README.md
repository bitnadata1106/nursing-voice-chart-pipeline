# nursing-voice-chart-pipeline
> 로그인·역할별 권한(RLS)·DB 설계까지

<br/>

## 데이터베이스 
```
supabase/
├─ README.md            ← 실행 순서, 주의사항
├─ migrations/
│  ├─ 20261209090000_create_charts.sql     (v6 차팅 표)
│  ├─ 20261209140000_nurses_patients.sql   (v9 데이터 분리)
│  ├─ 20261209151000_link_auth.sql         (3-2 계정 연결)
│  └─ 20261209152000_permissions.sql       (3-4 권한)
└─ seed.sql             ← 가상 테스트 데이터
```
