-- Additive classroom features. Existing users, books and uploads are preserved.
begin;
alter table public.library_books
 add column rating_sum integer not null default 0 check(rating_sum>=0),
 add column rating_count integer not null default 0 check(rating_count>=0);
create table public.library_ratings (
 book_id uuid not null references public.library_books(id), uid text not null,
 stars integer not null check(stars between 1 and 5),
 updated_at timestamptz not null default now(), primary key(book_id,uid)
);
alter table public.library_ratings enable row level security;
revoke all on public.library_ratings from public,anon,authenticated;
grant select on public.library_ratings to authenticated;
create policy own_rating on public.library_ratings for select to authenticated using(uid=library_private.active_uid());
create function public.library_rate_book(p_book_id uuid,p_stars integer) returns jsonb
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_old integer; v_book public.library_books;
begin
 if p_stars is null or p_stars not between 1 and 5 then raise exception 'Rating must be 1 to 5' using errcode='22023'; end if;
 perform library_private.rate_limit(v_uid,'rating',30);
 select * into v_book from public.library_books where id=p_book_id and status='published' for update;
 if not found then raise exception 'Book unavailable' using errcode='P0002'; end if;
 select stars into v_old from public.library_ratings where book_id=p_book_id and uid=v_uid;
 insert into public.library_ratings(book_id,uid,stars) values(p_book_id,v_uid,p_stars)
 on conflict(book_id,uid) do update set stars=excluded.stars,updated_at=now();
 update public.library_books set rating_sum=rating_sum-coalesce(v_old,0)+p_stars,
 rating_count=rating_count+(v_old is null)::integer where id=p_book_id returning * into v_book;
 return jsonb_build_object('sum',v_book.rating_sum,'count',v_book.rating_count);
end $$;
create table public.library_reading_plans (
 id uuid primary key default gen_random_uuid(), uid text not null,
 book_id uuid not null references public.library_books(id), target_date date not null,
 completed boolean not null default false, unique(uid,book_id),
 check(target_date between date '2020-01-01' and date '2100-12-31')
);
alter table public.library_reading_plans enable row level security;
revoke all on public.library_reading_plans from public,anon,authenticated;
grant select on public.library_reading_plans to authenticated;
create policy own_reading_plan on public.library_reading_plans for select to authenticated using(uid=library_private.active_uid());
create function public.library_save_reading_plan(p_book_id uuid,p_target_date date,p_completed boolean default false) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_id uuid;
begin
 if p_target_date is null or p_completed is null then raise exception 'Date required' using errcode='22023'; end if;
 if not exists(select 1 from public.library_books where id=p_book_id and status='published') then raise exception 'Book unavailable' using errcode='P0002'; end if;
 insert into public.library_reading_plans(uid,book_id,target_date,completed) values(v_uid,p_book_id,p_target_date,p_completed)
 on conflict(uid,book_id) do update set target_date=excluded.target_date,completed=excluded.completed returning id into v_id;
 return v_id;
end $$;
create table public.library_media (
 id uuid primary key default gen_random_uuid(),title text not null,
 kind text not null check(kind in ('video','audio')),
 source_url text not null check(source_url like 'https://%'),credit text not null
);
alter table public.library_media enable row level security;
revoke all on public.library_media from public,anon,authenticated;
grant select on public.library_media to authenticated;
create policy verified_media on public.library_media for select to authenticated using(library_private.active_uid() is not null);
insert into public.library_media(title,kind,source_url,credit) values
 ('Butterfly — video learning sample','video','https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4','Flutter official video-player sample'),
 ('SoundHelix — audio learning sample','audio','https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3','SoundHelix example song');
create function public.library_reading_summary() returns jsonb
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user();
begin
 return jsonb_build_object(
 'username',(select username from public.library_profiles where uid=v_uid),
 'books',(select count(*) from public.library_books where status='published'),
 'my_uploads',(select count(*) from public.library_books where owner_uid=v_uid and status='published'),
 'comments',(select count(*) from public.library_comments where uid=v_uid),
 'ratings',(select count(*) from public.library_ratings where uid=v_uid),
 'planned',(select count(*) from public.library_reading_plans where uid=v_uid),
 'completed',(select count(*) from public.library_reading_plans where uid=v_uid and completed),
 'categories',(select coalesce(jsonb_agg(to_jsonb(x)),'[]'::jsonb) from (select category,count(*) as count from public.library_books where status='published' group by category order by category) x));
end $$;
-- Checks and consumes AI quota atomically before any external model request.
create function public.library_ai_quota() returns boolean
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user();
begin
 perform library_private.rate_limit(v_uid,'ai_minute',3);
 insert into library_private.rate_limits as r(uid,action,minute,attempts)
 values(v_uid,'ai_day',(extract(epoch from current_date)::bigint/86400),1)
 on conflict(uid,action,minute) do update set attempts=r.attempts+1;
 if (select attempts from library_private.rate_limits where uid=v_uid and action='ai_day' and minute=(extract(epoch from current_date)::bigint/86400))>20 then
 raise exception 'Daily AI request limit reached' using errcode='P0001'; end if;
 return true;
end $$;
revoke all on function public.library_rate_book(uuid,integer), public.library_save_reading_plan(uuid,date,boolean), public.library_reading_summary(),public.library_ai_quota() from public,anon,authenticated;
grant execute on function public.library_rate_book(uuid,integer), public.library_save_reading_plan(uuid,date,boolean), public.library_reading_summary(),public.library_ai_quota() to authenticated;
commit;
