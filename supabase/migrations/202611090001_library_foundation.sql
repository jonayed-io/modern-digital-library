-- Apply once to the dedicated Modern Digital Library project, after local tests.
-- Existing Firebase files/resources are preserved. No destructive statements.
begin;
create schema library_private;
revoke all on schema library_private from public, anon, authenticated;
grant usage on schema library_private to authenticated;

create table library_private.account_access (
  uid text primary key,
  disabled boolean not null default false,
  revoke_before bigint not null default 0 check (revoke_before >= 0)
);
create table library_private.rate_limits (
  uid text not null, action text not null, minute bigint not null,
  attempts integer not null check (attempts > 0),
  primary key(uid, action, minute)
);
revoke all on all tables in schema library_private from public, anon, authenticated;

create function library_private.verified_uid() returns text
language sql stable security definer set search_path = '' as $$
  select case when
    auth.jwt()->>'iss' = 'https://securetoken.google.com/modern-digital-library'
    and auth.jwt()->>'aud' = 'modern-digital-library'
    and auth.jwt()->>'role' = 'authenticated'
    and auth.jwt()->>'email_verified' = 'true'
    and length(auth.jwt()->>'sub') between 1 and 128
    then auth.jwt()->>'sub' else null end
$$;

create function library_private.active_uid() returns text
language sql stable security definer set search_path = '' as $$
  select a.uid from library_private.account_access a
  where a.uid = library_private.verified_uid() and not a.disabled
    and (auth.jwt()->>'auth_time')::bigint > a.revoke_before
$$;

create function library_private.require_user() returns text
language plpgsql stable security definer set search_path = '' as $$
declare v_uid text := library_private.active_uid();
begin
  if v_uid is null then raise exception 'Active verified session required' using errcode='42501'; end if;
  return v_uid;
end $$;

create function library_private.rate_limit(p_uid text, p_action text, p_limit integer) returns void
language plpgsql security definer set search_path = '' as $$
declare v_attempts integer;
begin
  insert into library_private.rate_limits as r(uid, action, minute, attempts)
    values(p_uid, p_action, floor(extract(epoch from now()) / 60)::bigint, 1)
    on conflict(uid, action, minute) do update set attempts = r.attempts + 1
    returning attempts into v_attempts;
  if v_attempts > p_limit then raise exception 'Request limit exceeded' using errcode='P0001'; end if;
end $$;

create function library_private.username(p_value text) returns text
language plpgsql immutable set search_path = '' as $$
declare v_name text := lower(btrim(p_value));
begin
  if v_name is null or v_name !~ '^[a-z0-9_]{3,24}$'
    or v_name in ('admin','administrator','support','system') then
    raise exception 'Invalid username' using errcode='22023';
  end if;
  return v_name;
end $$;

create table public.library_profiles (
  uid text primary key,
  username text not null unique check(username ~ '^[a-z0-9_]{3,24}$'),
  display_name text not null check(length(display_name) between 1 and 80),
  created_at timestamptz not null default now()
);
create table public.library_books (
  id uuid primary key default gen_random_uuid(),
  title text not null check(length(title) between 1 and 200),
  status text not null default 'draft' check(status in ('draft','published')),
  likes integer not null default 0 check(likes >= 0),
  dislikes integer not null default 0 check(dislikes >= 0)
);
create table public.library_reactions (
  book_id uuid not null references public.library_books(id),
  uid text not null,
  value smallint not null check(value in (-1,1)),
  primary key(book_id, uid)
);
create table public.library_notes (
  id uuid primary key default gen_random_uuid(),
  uid text not null,
  book_id uuid not null references public.library_books(id),
  body text not null check(length(body) between 1 and 20000)
);
alter table public.library_profiles enable row level security;
alter table public.library_books enable row level security;
alter table public.library_reactions enable row level security;
alter table public.library_notes enable row level security;
revoke all on table public.library_profiles, public.library_books, public.library_reactions, public.library_notes from public, anon, authenticated;
grant select on table public.library_profiles, public.library_books, public.library_reactions to authenticated;
grant select, insert, update, delete on public.library_notes to authenticated;
create policy profiles_read on public.library_profiles for select to authenticated
  using (library_private.active_uid() is not null);
create policy published_books on public.library_books for select to authenticated
  using (library_private.active_uid() is not null and status='published');
create policy own_reactions on public.library_reactions for select to authenticated
  using (uid = library_private.active_uid());
create policy own_notes_read on public.library_notes for select to authenticated
  using (uid = library_private.active_uid());
create policy own_notes_insert on public.library_notes for insert to authenticated
  with check (uid = library_private.active_uid() and exists(select 1 from public.library_books b where b.id=book_id));
create policy own_notes_update on public.library_notes for update to authenticated
  using (uid = library_private.active_uid())
  with check (uid = library_private.active_uid() and exists(select 1 from public.library_books b where b.id=book_id));
create policy own_notes_delete on public.library_notes for delete to authenticated
  using (uid = library_private.active_uid());

create function public.library_initialize_account() returns boolean
language plpgsql security definer set search_path = '' as $$
declare v_uid text := library_private.verified_uid();
begin
  if v_uid is null then raise exception 'Verified Firebase identity required' using errcode='42501'; end if;
  insert into library_private.account_access(uid) values(v_uid) on conflict do nothing;
  perform library_private.require_user();
  return true;
end $$;

create function public.library_username_available(p_username text) returns boolean
language plpgsql security definer set search_path = '' as $$
declare v_uid text := library_private.require_user();
declare v_name text := library_private.username(p_username);
begin
  perform library_private.rate_limit(v_uid,'username_check',60);
  return not exists(select 1 from public.library_profiles where username=v_name);
end $$;

create function public.library_claim_username(p_username text) returns text
language plpgsql security definer set search_path = '' as $$
declare v_uid text := library_private.require_user();
declare v_name text := library_private.username(p_username);
declare v_existing text;
begin
  perform library_private.rate_limit(v_uid,'username_claim',10);
  -- Serialize claims from the same user; unique constraints handle name races.
  perform pg_advisory_xact_lock(hashtextextended(v_uid,0));
  select username into v_existing from public.library_profiles where uid=v_uid;
  if v_existing is not null then
    if v_existing <> v_name then raise exception 'Username changes not enabled' using errcode='22023'; end if;
    return v_existing;
  end if;
  insert into public.library_profiles(uid,username,display_name) values(v_uid,v_name,v_name);
  return v_name;
end $$;

create function public.library_set_book_reaction(p_book_id uuid, p_value integer) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v_uid text := library_private.require_user();
declare v_previous integer := 0;
declare v_book public.library_books;
begin
  if p_value is null or p_value not in (-1,0,1) then raise exception 'Invalid reaction' using errcode='22023'; end if;
  perform library_private.rate_limit(v_uid,'reaction',30);
  select * into v_book from public.library_books where id=p_book_id and status='published' for update;
  if not found then raise exception 'Book unavailable' using errcode='P0002'; end if;
  select value into v_previous from public.library_reactions where book_id=p_book_id and uid=v_uid;
  v_previous := coalesce(v_previous,0);
  if p_value=0 then delete from public.library_reactions where book_id=p_book_id and uid=v_uid;
  else insert into public.library_reactions(book_id,uid,value) values(p_book_id,v_uid,p_value)
    on conflict(book_id,uid) do update set value=excluded.value;
  end if;
  update public.library_books set
    likes=likes-(v_previous=1)::integer+(p_value=1)::integer,
    dislikes=dislikes-(v_previous=-1)::integer+(p_value=-1)::integer
    where id=p_book_id returning * into v_book;
  return jsonb_build_object('value',p_value,'likes',v_book.likes,'dislikes',v_book.dislikes);
end $$;

create function public.library_logout_all() returns bigint
language plpgsql security definer set search_path = '' as $$
declare v_uid text := library_private.require_user();
declare v_cutoff bigint := floor(extract(epoch from clock_timestamp()))::bigint;
begin
  update library_private.account_access set revoke_before=greatest(revoke_before,v_cutoff) where uid=v_uid;
  return v_cutoff;
end $$;

-- Functions default to PUBLIC execute; explicitly revoke that default.
revoke all on all functions in schema library_private from public, anon, authenticated;
grant execute on function library_private.active_uid() to authenticated;
revoke all on function public.library_initialize_account(), public.library_username_available(text), public.library_claim_username(text), public.library_set_book_reaction(uuid,integer), public.library_logout_all() from public, anon, authenticated;
grant execute on function public.library_initialize_account(), public.library_username_available(text), public.library_claim_username(text), public.library_set_book_reaction(uuid,integer), public.library_logout_all() to authenticated;
commit;
