-- v6: 차팅 기록 표 (처음에는 실습용으로 로그인 없이 읽기/저장 허용)
create table charts (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  patient_no text not null,
  nurse text,
  summary text,
  transcript text
);
alter table charts enable row level security;
create policy "실습용 읽기" on charts for select to anon using (true);
create policy "실습용 저장" on charts for insert to anon with check (true);
grant select, insert on public.charts to anon;
grant usage on sequence public.charts_id_seq to anon;
