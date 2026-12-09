-- v9: 간호사·환자 정보를 파일에서 데이터베이스로 분리
create table nurses (
  emp_no  text primary key,
  name    text not null,
  shift   text,
  color   text default '#0f766e',
  active  boolean default true
);
create table patients (
  patient_no text primary key,
  ward       text,
  diagnosis  text,
  allergies  text[] default '{}',
  caution    text
);
alter table charts add column if not exists nurse_emp_no text;

alter table nurses   enable row level security;
alter table patients enable row level security;
create policy "실습용 간호사 읽기" on nurses   for select to anon using (true);
create policy "실습용 환자 읽기"   on patients for select to anon using (true);
grant select on public.nurses, public.patients to anon;
