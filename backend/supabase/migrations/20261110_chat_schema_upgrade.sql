do $$
begin
  if to_regclass('public.chat_threads') is null
    or to_regclass('public.chat_messages') is null then
    raise exception 'Chat tables are missing. Run 20261020_item_chat.sql first.';
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'receiver_id'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'owner_id'
  ) then
    alter table public.chat_threads rename column receiver_id to owner_id;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'starter_id'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'participant_id'
  ) then
    alter table public.chat_threads rename column starter_id to participant_id;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'owner_id'
  ) or not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_threads' and column_name = 'participant_id'
  ) then
    raise exception 'Chat thread columns could not be upgraded to owner_id and participant_id.';
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_messages' and column_name = 'message'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_messages' and column_name = 'body'
  ) then
    alter table public.chat_messages rename column message to body;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'chat_messages' and column_name = 'body'
  ) then
    raise exception 'Chat message column could not be upgraded to body.';
  end if;
end
$$;

alter table public.chat_threads
  add column if not exists updated_at timestamptz not null default now();

update public.chat_threads as thread
set updated_at = greatest(
  thread.created_at,
  coalesce(
    (select max(message.created_at)
     from public.chat_messages as message
     where message.thread_id = thread.id),
    thread.created_at
  )
);

create index if not exists chat_threads_owner_updated_idx
  on public.chat_threads (owner_id, updated_at desc);

create index if not exists chat_threads_participant_updated_idx
  on public.chat_threads (participant_id, updated_at desc);

create unique index if not exists chat_threads_one_thread_per_item_participant_idx
  on public.chat_threads (item_id, participant_id);

create index if not exists chat_messages_thread_created_idx
  on public.chat_messages (thread_id, created_at);

alter table public.chat_threads enable row level security;
alter table public.chat_messages enable row level security;

notify pgrst, 'reload schema';
