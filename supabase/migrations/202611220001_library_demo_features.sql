-- Additive migration: existing accounts/books remain intact.
begin;
alter table public.library_books
  add column author text not null default 'Unknown',
  add column category text not null default 'General' check(category in ('General','Literature','Science','Technology','History')),
  add column description text not null default '' check(length(description)<=5000),
  add column owner_uid text,
  add column cover_path text,
  add column file_path text,
  add column created_at timestamptz not null default now();
create index library_books_page on public.library_books(status,created_at desc,id);
create table public.library_comments (
 id uuid primary key default gen_random_uuid(),
 book_id uuid not null references public.library_books(id),
 uid text not null references public.library_profiles(uid),
 parent_id uuid references public.library_comments(id),
 body text not null check(length(btrim(body)) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index library_comments_book on public.library_comments(book_id,created_at,id);
alter table public.library_comments enable row level security;
revoke all on public.library_comments from public,anon,authenticated;
grant select on public.library_comments to authenticated;
create policy comments_read on public.library_comments for select to authenticated using
 (library_private.active_uid() is not null and exists(select 1 from public.library_books b where b.id=book_id and b.status='published'));

create function public.library_add_comment(p_book_id uuid,p_body text,p_parent_id uuid default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_id uuid;
begin
 perform library_private.rate_limit(v_uid,'comment',20);
 if not exists(select 1 from public.library_books where id=p_book_id and status='published') then
 raise exception 'Book unavailable' using errcode='P0002'; end if;
 if p_parent_id is not null and not exists(select 1 from public.library_comments where id=p_parent_id and book_id=p_book_id and parent_id is null) then
 raise exception 'Invalid reply target' using errcode='22023'; end if;
 insert into public.library_comments(book_id,uid,parent_id,body) values(p_book_id,v_uid,p_parent_id,btrim(p_body)) returning id into v_id;
 return v_id;
end $$;

-- Called by the REST API and Flutter. Limit and ordering are enforced server-side.
create function public.library_list_books(p_page integer default 0,p_category text default null,p_search text default '') returns jsonb
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_result jsonb; v_total bigint;
begin
 if p_page is null or p_page<0 or p_page>10000 or length(coalesce(p_search,''))>200 then raise exception 'Invalid page/search' using errcode='22023'; end if;
 select count(*) into v_total from public.library_books b where status='published'
 and (p_category is null or category=p_category) and (coalesce(p_search,'')='' or title ilike '%'||p_search||'%' or author ilike '%'||p_search||'%');
 select coalesce(jsonb_agg(to_jsonb(t) order by t.created_at desc,t.id),'[]'::jsonb) into v_result from (
 select * from public.library_books where status='published' and (p_category is null or category=p_category)
 and (coalesce(p_search,'')='' or title ilike '%'||p_search||'%' or author ilike '%'||p_search||'%')
 order by created_at desc,id limit 6 offset (p_page*6)) t;
 return jsonb_build_object('items',v_result,'total',v_total,'page',p_page,'page_size',6);
end $$;

create function public.library_publish_book(p_title text,p_author text,p_category text,p_description text,p_file_path text,p_cover_path text default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_id uuid;
begin
 perform library_private.rate_limit(v_uid,'publish',5);
 if not exists(select 1 from public.library_profiles where uid=v_uid) then raise exception 'Choose a username first' using errcode='42501'; end if;
 if length(btrim(p_title)) not between 1 and 200 or length(btrim(p_author)) not between 1 and 120
 or length(p_description)>5000 or p_category not in ('General','Literature','Science','Technology','History') then raise exception 'Invalid book details' using errcode='22023'; end if;
 if not exists(select 1 from storage.objects where bucket_id='library-files' and name=p_file_path and split_part(name,'/',1)=v_uid) then raise exception 'Upload a book file first' using errcode='42501'; end if;
 if p_cover_path is not null and not exists(select 1 from storage.objects where bucket_id='library-images' and name=p_cover_path and split_part(name,'/',1)=v_uid) then raise exception 'Invalid cover' using errcode='42501'; end if;
 insert into public.library_books(title,author,category,description,owner_uid,file_path,cover_path,status)
 values(btrim(p_title),btrim(p_author),p_category,p_description,v_uid,p_file_path,p_cover_path,'published') returning id into v_id;
 return v_id;
end $$;
revoke all on function public.library_add_comment(uuid,text,uuid), public.library_list_books(integer,text,text), public.library_publish_book(text,text,text,text,text,text) from public,anon,authenticated;
grant execute on function public.library_add_comment(uuid,text,uuid), public.library_list_books(integer,text,text), public.library_publish_book(text,text,text,text,text,text) to authenticated;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values
 ('library-files','library-files',false,10485760,array['application/pdf','application/epub+zip']),
 ('library-images','library-images',false,5242880,array['image/jpeg','image/png','image/webp']);
create policy library_upload_own on storage.objects for insert to authenticated with check
 (bucket_id in ('library-files','library-images') and split_part(name,'/',1)=library_private.active_uid());
create policy library_read_files on storage.objects for select to authenticated using
 (library_private.active_uid() is not null and (split_part(name,'/',1)=library_private.active_uid() or
 exists(select 1 from public.library_books b where b.status='published' and
 ((bucket_id='library-files' and b.file_path=name) or (bucket_id='library-images' and b.cover_path=name)))));
-- Immutable uploads: clients cannot overwrite or delete a published file.
alter publication supabase_realtime add table public.library_books,public.library_comments;
commit;
