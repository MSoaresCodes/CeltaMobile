create table public.app_feedback (
  installation_id uuid primary key,
  score integer not null check (score between 1 and 5),
  comment text check (char_length(comment) <= 1000),
  submitted_at timestamptz not null default now()
);

alter table public.app_feedback enable row level security;
revoke all on public.app_feedback from public, anon, authenticated;

create function public.has_app_feedback(p_installation_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.app_feedback where installation_id = p_installation_id);
$$;

create function public.submit_app_feedback(p_installation_id uuid, p_score integer, p_comment text)
returns void language sql security definer set search_path = ''
as $$
  insert into public.app_feedback (installation_id, score, comment)
  values (p_installation_id, p_score, nullif(btrim(p_comment), ''))
  on conflict (installation_id) do nothing;
$$;

revoke execute on function public.has_app_feedback(uuid), public.submit_app_feedback(uuid,integer,text) from public;
grant execute on function public.has_app_feedback(uuid), public.submit_app_feedback(uuid,integer,text) to anon, authenticated;
