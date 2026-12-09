-- 가상 테스트 데이터 (실제 간호사·환자 정보는 절대 넣지 마세요)
insert into nurses (emp_no, name, shift, color, role) values
  ('A0001',     '실장',   '데이',   '#b45309', 'admin'),
  ('N2019-031', '김간호', '데이',   '#0f766e', 'nurse'),
  ('N2020-112', '이간호', '나이트', '#7c3aed', 'nurse'),
  ('N2021-087', '박간호', '데이',   '#2563eb', 'nurse'),
  ('N2022-045', '최간호', '나이트', '#db2777', 'nurse')
on conflict (emp_no) do nothing;

insert into patients (patient_no, ward, diagnosis, allergies, caution) values
  ('2024-0001', '7병동 701호', '폐렴',               array['페니실린','아목시실린'], '낙상 고위험'),
  ('2024-0002', '7병동 703호', '당뇨병',             array[]::text[],              '식전 혈당 측정'),
  ('2024-0003', '8병동 805호', '고관절 골절 수술 후', array['아스피린'],             '통증 조절 중')
on conflict (patient_no) do nothing;

insert into charts (created_at, patient_no, nurse, nurse_emp_no, summary) values
  ('2026-12-08 21:10+09', '2024-0001', '이간호', 'N2020-112', E'[처치] 정맥 항생제 투여\n[약물] 세프트리악손 1g IV\n[특이사항] 발열 38.2도, 해열제 투여 후 재측정 예정'),
  ('2026-12-08 07:30+09', '2024-0002', '박간호', 'N2021-087', E'[처치] 식전 혈당 측정\n[측정] 혈당 182mg/dL\n[약물] 인슐린 6단위 SC');

-- 로그인 계정은 Supabase 화면(Authentication → Users)에서 "사번@example.com" 으로 만든 뒤 아래로 연결
update nurses n set user_id = u.id
from auth.users u
where u.email = lower(n.emp_no) || '@example.com';
