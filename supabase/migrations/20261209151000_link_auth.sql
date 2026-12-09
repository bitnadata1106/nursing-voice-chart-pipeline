-- 3-2: 로그인 계정(auth.users)과 간호사 표 연결 + 역할
alter table nurses
  add column if not exists user_id uuid unique references auth.users(id) on delete set null,
  add column if not exists role text not null default 'nurse' check (role in ('nurse','admin'));
