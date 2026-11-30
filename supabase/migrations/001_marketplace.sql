begin;
create table public.admin_profiles (id uuid primary key references auth.users(id) on delete cascade, display_name text, created_at timestamptz not null default now());
create function public.is_racketman_admin() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.admin_profiles where id=auth.uid()) $$;
revoke all on function public.is_racketman_admin() from public;
grant execute on function public.is_racketman_admin() to anon, authenticated;
create table public.brands (id uuid primary key default gen_random_uuid(), name text not null unique check(length(trim(name))>0));
create table public.products (
 id uuid primary key default gen_random_uuid(), name text not null check(length(trim(name))>0), brand_id uuid references public.brands(id), model text, year integer check(year between 1950 and 2100), color text,
 slug text not null unique check(slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'), description text,
 condition text check(condition in ('Brand New','Like New','Used','Repaired','Refurbished')),
 playing_style text check(playing_style in ('Control','Hybrid','Attack')), foam text check(foam in ('Soft','Medium','Hard')), shape text check(shape in ('Round','Teardrop','Diamond')),
 weight text, balance text, frame_material text, face_material text,
 price numeric(14,0) check(price>0), original_price numeric(14,0) check(original_price>0), stock integer check(stock>=0), sku text unique,
 availability text check(availability in ('Available','Reserved','Sold Out')),
 status text not null default 'draft' check(status in ('draft','published')), featured boolean not null default false, seo_title text, meta_description text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint published_complete check(status='draft' or (brand_id is not null and price is not null and stock is not null and condition is not null and availability is not null and length(trim(coalesce(description,'')))>0))
);
create table public.product_images (id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id) on delete cascade, path text not null unique, alt text not null default '', position integer not null default 0);
create table public.inventory_logs (id uuid primary key default gen_random_uuid(), product_id uuid references public.products(id) on delete set null, product_name text not null, reason text not null default 'adjustment', old_stock integer, new_stock integer, old_availability text, new_availability text, actor uuid references auth.users(id) on delete set null, created_at timestamptz not null default now());
create function public.normalize_product() returns trigger language plpgsql set search_path='' as $$ begin
 new.updated_at=clock_timestamp();
 if new.stock=0 then new.availability='Sold Out'; end if;
 if new.availability='Sold Out' then new.stock=0; end if;
 if new.status='published' and not exists(select 1 from public.product_images where product_id=new.id) then raise exception 'Add a product photo before publishing'; end if;
 return new; end $$;
create trigger normalize_product before insert or update on public.products for each row execute function public.normalize_product();
create function public.log_inventory() returns trigger language plpgsql security definer set search_path='' as $$ begin
 if TG_OP='INSERT' then
 insert into public.inventory_logs(product_id,product_name,new_stock,new_availability,actor) values(new.id,new.name,new.stock,new.availability,auth.uid());
 elsif old.stock is distinct from new.stock or old.availability is distinct from new.availability then
 insert into public.inventory_logs(product_id,product_name,old_stock,new_stock,old_availability,new_availability,actor,reason) values(new.id,new.name,old.stock,new.stock,old.availability,new.availability,auth.uid(),coalesce(nullif(current_setting('racketman.inventory_reason',true),''),'adjustment'));
 end if; return new; end $$;
create trigger log_inventory after insert or update on public.products for each row execute function public.log_inventory();
create function public.protect_last_image() returns trigger language plpgsql set search_path='' as $$ begin
 if exists(select 1 from public.products where id=old.product_id and status='published') and (select count(*) from public.product_images where product_id=old.product_id)<=1 then raise exception 'Unpublish the product before removing its last photo'; end if; return old; end $$;
create trigger protect_last_image before delete on public.product_images for each row execute function public.protect_last_image();
alter table public.admin_profiles enable row level security;
alter table public.brands enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.inventory_logs enable row level security;
create policy own_profile on public.admin_profiles for select to authenticated using(id=auth.uid());
create policy public_brands on public.brands for select to anon,authenticated using(true);
create policy admin_brands on public.brands for all to authenticated using(public.is_racketman_admin()) with check(public.is_racketman_admin());
create policy public_products on public.products for select to anon,authenticated using(status='published');
create policy admin_products on public.products for all to authenticated using(public.is_racketman_admin()) with check(public.is_racketman_admin());
create policy public_images on public.product_images for select to anon,authenticated using(exists(select 1 from public.products p where p.id=product_id and p.status='published'));
create policy admin_images on public.product_images for all to authenticated using(public.is_racketman_admin()) with check(public.is_racketman_admin());
create policy admin_inventory on public.inventory_logs for select to authenticated using(public.is_racketman_admin());
revoke all on public.admin_profiles,public.inventory_logs from anon,authenticated;
grant select on public.admin_profiles,public.inventory_logs to authenticated;
grant select on public.products,public.product_images,public.brands to anon;
grant select,insert,update,delete on public.products,public.product_images,public.brands to authenticated;
-- Private storage: only published product images are readable anonymously.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('racket-products','racket-products',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
create policy published_product_media on storage.objects for select to anon,authenticated using(bucket_id='racket-products' and exists(select 1 from public.product_images i join public.products p on p.id=i.product_id where i.path=storage.objects.name and p.status='published'));
create policy admin_product_media on storage.objects for all to authenticated using(bucket_id='racket-products' and public.is_racketman_admin()) with check(bucket_id='racket-products' and public.is_racketman_admin());
create index products_listing on public.products(status,created_at desc);
create index product_images_product on public.product_images(product_id,position);
create index inventory_recent on public.inventory_logs(created_at desc);
insert into public.brands(name) values('Bullpadell'),('NOX'),('TACTICAL');
insert into public.products(name,slug,brand_id,year,color) select v.name,v.slug,b.id,v.year,v.color from (values
 ('Bullpadell Neuro 02 Cloud 2026','bullpadell-neuro-02-cloud-2026','Bullpadell',2026,null),
 ('NOX AT10 12K 2026 (White)','nox-at10-12k-2026-white','NOX',2026,'White'),
 ('NOX AT10 18K 2026 (Black)','nox-at10-18k-2026-black','NOX',2026,'Black'),
 ('NOX EA10 VENTUS EXTREME (Blue)','nox-ea10-ventus-extreme-blue','NOX',null,'Blue'),
 ('NOX X-ONE Next Black','nox-x-one-next-black','NOX',null,'Black'),
 ('TACTICAL EL JEFFE Special Edition 2026','tactical-el-jeffe-special-edition-2026','TACTICAL',2026,null),
 ('NOX AT10 12K Alum Xtrem 2026','nox-at10-12k-alum-xtrem-2026','NOX',2026,null)
) v(name,slug,brand,year,color) join public.brands b on b.name=v.brand;
commit;
-- Atomic stock operations with optimistic concurrency protect against duplicate sales.
create function public.change_inventory(product uuid, action text, expected_updated timestamptz) returns void language plpgsql security invoker set search_path='' as $$
declare p public.products; begin
 if not public.is_racketman_admin() then raise exception 'Administrator access required'; end if;
 select * into p from public.products where id=product for update;
 if not found or p.updated_at<>expected_updated then raise exception 'Inventory changed. Refresh and try again.'; end if;
 if coalesce(p.stock,0)<1 then raise exception 'Set a positive stock quantity first'; end if;
 perform set_config('racketman.inventory_reason',action,true);
 if action='sale' then update public.products set stock=stock-1,availability=case when stock=1 then 'Sold Out' else 'Available' end where id=product;
 elsif action='reserve' then update public.products set availability='Reserved' where id=product;
 elsif action='release' then update public.products set availability='Available' where id=product;
 else raise exception 'Unknown inventory action'; end if;
end $$;
revoke all on function public.change_inventory(uuid,text,timestamptz) from public;
grant execute on function public.change_inventory(uuid,text,timestamptz) to authenticated;

create function public.sold_racket_count() returns bigint language sql stable security invoker set search_path='' as $$ select coalesce(sum(old_stock-new_stock),0)::bigint from public.inventory_logs where reason='sale' and public.is_racketman_admin() $$;
revoke all on function public.sold_racket_count() from public;
grant execute on function public.sold_racket_count() to authenticated;
