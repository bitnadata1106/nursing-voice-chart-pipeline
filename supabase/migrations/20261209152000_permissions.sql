-- =========================================================
-- 3-4. 권한 잠그기 : 로그인한 간호사만, 역할에 맞게
-- Supabase → SQL Editor 에 전체 붙여넣고 Run
-- ⚠️ 실행하면 v9 이하 앱(로그인 없는 앱)은 더 이상 작동하지 않습니다.
-- =========================================================

-- 1) "지금 로그인한 사람"의 역할과 사번을 알려주는 도우미 함수
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from nurses where user_id = auth.uid() and active
$$;

create or replace function public.my_emp_no() returns text
language sql stable security definer set search_path = public as $$
  select emp_no from nurses where user_id = auth.uid() and active
$$;

-- 2) 실습용으로 열어둔 권한 모두 닫기 (로그인 안 한 사람 = anon)
drop policy if exists "실습용 읽기"        on charts;
drop policy if exists "실습용 저장"        on charts;
drop policy if exists "실습용 간호사 읽기" on nurses;
drop policy if exists "실습용 환자 읽기"   on patients;
revoke all on public.charts, public.nurses, public.patients from anon;
revoke usage on sequence public.charts_id_seq from anon;
revoke execute on function public.my_role(), public.my_emp_no() from anon, public;
grant  execute on function public.my_role(), public.my_emp_no() to authenticated;

-- 3) 로그인한 사람(authenticated)에게 기본 권한 부여 (세부 제한은 아래 정책에서)
grant select on public.nurses, public.patients, public.charts to authenticated;
grant insert, update on public.nurses, public.patients to authenticated;
grant insert on public.charts to authenticated;           -- 차팅은 저장만 (수정·삭제 권한 없음)
grant usage on sequence public.charts_id_seq to authenticated;

-- 4) 간호사 표: 본인 정보만 보기, 관리자는 전체 보기·추가·수정
create policy "간호사: 본인 또는 관리자 보기" on nurses for select to authenticated
  using (user_id = auth.uid() or my_role() = 'admin');
create policy "간호사: 관리자만 추가" on nurses for insert to authenticated
  with check (my_role() = 'admin');
create policy "간호사: 관리자만 수정" on nurses for update to authenticated
  using (my_role() = 'admin') with check (my_role() = 'admin');

-- 5) 환자 표: 간호사·관리자 보기, 관리자만 추가·수정
create policy "환자: 간호사와 관리자 보기" on patients for select to authenticated
  using (my_role() in ('nurse', 'admin'));
create policy "환자: 관리자만 추가" on patients for insert to authenticated
  with check (my_role() = 'admin');
create policy "환자: 관리자만 수정" on patients for update to authenticated
  using (my_role() = 'admin') with check (my_role() = 'admin');

-- 6) 차팅 기록: 간호사·관리자 보기, 저장은 "본인 사번으로만"
create policy "차팅: 간호사와 관리자 보기" on charts for select to authenticated
  using (my_role() in ('nurse', 'admin'));
create policy "차팅: 본인 사번으로만 저장" on charts for insert to authenticated
  with check (my_role() in ('nurse', 'admin') and nurse_emp_no = my_emp_no());

