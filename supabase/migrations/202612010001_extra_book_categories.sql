-- Expand categories without changing existing books or storage permissions.
begin;
alter table public.library_books drop constraint if exists library_books_category_check;
alter table public.library_books add constraint library_books_category_check check(category in ('General','Literature','Science','Technology','History','Islamic','Grammar','Health','Education'));
create or replace function public.library_publish_book(p_title text,p_author text,p_category text,p_description text,p_file_path text,p_cover_path text default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid text:=library_private.require_user(); v_id uuid;
begin
 perform library_private.rate_limit(v_uid,'publish',5);
 if not exists(select 1 from public.library_profiles where uid=v_uid) then raise exception 'Choose a username first' using errcode='42501'; end if;
 if length(btrim(p_title)) not between 1 and 200 or length(btrim(p_author)) not between 1 and 120
 or length(p_description)>5000 or p_category not in ('General','Literature','Science','Technology','History','Islamic','Grammar','Health','Education') then raise exception 'Invalid book details' using errcode='22023'; end if;
 if not exists(select 1 from storage.objects where bucket_id='library-files' and name=p_file_path and split_part(name,'/',1)=v_uid) then raise exception 'Upload a book file first' using errcode='42501'; end if;
 if p_cover_path is not null and not exists(select 1 from storage.objects where bucket_id='library-images' and name=p_cover_path and split_part(name,'/',1)=v_uid) then raise exception 'Invalid cover' using errcode='42501'; end if;
 insert into public.library_books(title,author,category,description,owner_uid,file_path,cover_path,status)
 values(btrim(p_title),btrim(p_author),p_category,p_description,v_uid,p_file_path,p_cover_path,'published') returning id into v_id;
 return v_id;
end $$;
commit;
