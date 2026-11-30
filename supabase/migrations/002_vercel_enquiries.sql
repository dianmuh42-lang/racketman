-- Optional Vercel adapter for the existing WhatsApp enquiry archival.
create table public.enquiries(id text primary key, created_at timestamptz not null default now(), data jsonb not null);
alter table public.enquiries enable row level security;
revoke all on public.enquiries from anon,authenticated;
grant all on public.enquiries to service_role;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('enquiry-photos','enquiry-photos',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
