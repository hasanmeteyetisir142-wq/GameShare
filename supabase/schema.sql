-- Generated from the live GameShareBase Supabase public schema on 2026-12-21.
-- Review before applying to a new project. Extensions/roles and Supabase Auth dependencies must exist.
-- This is a current-schema snapshot, not the original ordered migration history.

create extension if not exists "uuid-ossp";

create extension if not exists pg_stat_statements;

create extension if not exists pgcrypto;

create extension if not exists supabase_vault;

create table if not exists public.base_game_views (
  user_id uuid not null,
  game_id uuid not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.base_ledger (
  id bigint generated always as identity not null,
  user_id uuid not null,
  amount bigint not null,
  reason text not null,
  reference_id text,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.base_spins (
  user_id uuid not null,
  spin_date date default (timezone('utc'::text, now()))::date not null,
  reward bigint not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.base_wallets (
  user_id uuid not null,
  balance bigint default 0 not null,
  valid_views bigint default 0 not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.base_wheel_spins (
  user_id uuid not null,
  spin_date date default (timezone('utc'::text, now()))::date not null,
  reward bigint not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.copy_game_view_events (
  original_game_id uuid not null,
  viewer_id uuid not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.copy_view_reward_milestones (
  original_game_id uuid not null,
  milestone integer not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.creator_name_listings (
  id uuid default gen_random_uuid() not null,
  seller_id uuid not null,
  creator_name text not null,
  price bigint not null,
  status text default 'active'::text not null,
  created_at timestamp with time zone default now() not null,
  sold_to uuid,
  sold_at timestamp with time zone
);

create table if not exists public.creator_profiles (
  user_id uuid not null,
  creator_name text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.deletion_requests (
  id uuid default gen_random_uuid() not null,
  game_id uuid not null,
  reason text not null,
  created_at timestamp with time zone default now() not null,
  status text default 'pending'::text not null,
  admin_note text
);

create table if not exists public.game_download_tokens (
  id uuid default gen_random_uuid() not null,
  token uuid default gen_random_uuid() not null,
  game_id uuid not null,
  created_at timestamp with time zone default now() not null,
  expires_at timestamp with time zone default (now() + '24:00:00'::interval) not null,
  used_at timestamp with time zone
);

create table if not exists public.game_review_requests (
  id uuid default gen_random_uuid() not null,
  game_id uuid not null,
  reason text not null,
  details jsonb default '[]'::jsonb not null,
  status text default 'pending'::text not null,
  admin_note text,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.game_views (
  id bigint generated always as identity not null,
  user_id uuid not null,
  game_id uuid not null,
  viewed_on date default (timezone('utc'::text, now()))::date not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.games (
  id uuid default gen_random_uuid() not null,
  title text not null,
  description text default ''::text not null,
  category text default 'Diğer'::text not null,
  author_name text default 'Anonim'::text not null,
  game_code text not null,
  created_at timestamp with time zone default now() not null,
  status text default 'published'::text not null,
  owner_id uuid,
  code_check_status text default 'unchecked'::text not null,
  code_check_summary text,
  code_check_issues jsonb default '[]'::jsonb not null,
  cover_image_url text,
  device_support text default 'both'::text not null,
  source_game_id uuid,
  original_title text,
  original_author_name text
);

create table if not exists public.view_reward_milestones (
  user_id uuid not null,
  milestone integer not null,
  created_at timestamp with time zone default now() not null
);

alter table public.base_game_views add constraint base_game_views_game_id_fkey FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.base_game_views add constraint base_game_views_pkey PRIMARY KEY (user_id, game_id);

alter table public.base_game_views add constraint base_game_views_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.base_ledger add constraint base_ledger_pkey PRIMARY KEY (id);

alter table public.base_ledger add constraint base_ledger_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.base_spins add constraint base_spins_pkey PRIMARY KEY (user_id, spin_date);

alter table public.base_spins add constraint base_spins_reward_check CHECK ((reward > 0));

alter table public.base_spins add constraint base_spins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.base_wallets add constraint base_wallets_balance_check CHECK ((balance >= 0));

alter table public.base_wallets add constraint base_wallets_pkey PRIMARY KEY (user_id);

alter table public.base_wallets add constraint base_wallets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.base_wallets add constraint base_wallets_valid_views_check CHECK ((valid_views >= 0));

alter table public.base_wheel_spins add constraint base_wheel_spins_pkey PRIMARY KEY (user_id, spin_date);

alter table public.base_wheel_spins add constraint base_wheel_spins_reward_check CHECK (((reward >= 10) AND (reward <= 100)));

alter table public.base_wheel_spins add constraint base_wheel_spins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.copy_game_view_events add constraint copy_game_view_events_original_game_id_fkey FOREIGN KEY (original_game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.copy_game_view_events add constraint copy_game_view_events_pkey PRIMARY KEY (original_game_id, viewer_id);

alter table public.copy_game_view_events add constraint copy_game_view_events_viewer_id_fkey FOREIGN KEY (viewer_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.copy_view_reward_milestones add constraint copy_view_reward_milestones_milestone_check CHECK ((milestone > 0));

alter table public.copy_view_reward_milestones add constraint copy_view_reward_milestones_original_game_id_fkey FOREIGN KEY (original_game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.copy_view_reward_milestones add constraint copy_view_reward_milestones_pkey PRIMARY KEY (original_game_id, milestone);

alter table public.creator_name_listings add constraint creator_name_listings_pkey PRIMARY KEY (id);

alter table public.creator_name_listings add constraint creator_name_listings_price_check CHECK (((price > 0) AND (price <= 100000000)));

alter table public.creator_name_listings add constraint creator_name_listings_seller_id_fkey FOREIGN KEY (seller_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.creator_name_listings add constraint creator_name_listings_sold_to_fkey FOREIGN KEY (sold_to) REFERENCES auth.users(id);

alter table public.creator_name_listings add constraint creator_name_listings_status_check CHECK ((status = ANY (ARRAY['active'::text, 'sold'::text, 'cancelled'::text])));

alter table public.creator_profiles add constraint creator_profiles_name_length CHECK (((char_length(btrim(creator_name)) >= 3) AND (char_length(btrim(creator_name)) <= 40)));

alter table public.creator_profiles add constraint creator_profiles_pkey PRIMARY KEY (user_id);

alter table public.creator_profiles add constraint creator_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.deletion_requests add constraint deletion_requests_admin_note_check CHECK (((admin_note IS NULL) OR (char_length(admin_note) <= 500)));

alter table public.deletion_requests add constraint deletion_requests_game_id_fkey FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.deletion_requests add constraint deletion_requests_pkey PRIMARY KEY (id);

alter table public.deletion_requests add constraint deletion_requests_reason_check CHECK (((char_length(reason) >= 5) AND (char_length(reason) <= 1000)));

alter table public.deletion_requests add constraint deletion_requests_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])));

alter table public.game_download_tokens add constraint game_download_tokens_game_id_fkey FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.game_download_tokens add constraint game_download_tokens_pkey PRIMARY KEY (id);

alter table public.game_download_tokens add constraint game_download_tokens_token_key UNIQUE (token);

alter table public.game_review_requests add constraint game_review_requests_game_id_fkey FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.game_review_requests add constraint game_review_requests_pkey PRIMARY KEY (id);

alter table public.game_review_requests add constraint game_review_requests_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])));

alter table public.game_views add constraint game_views_game_id_fkey FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE;

alter table public.game_views add constraint game_views_pkey PRIMARY KEY (id);

alter table public.game_views add constraint game_views_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.game_views add constraint game_views_user_id_game_id_viewed_on_key UNIQUE (user_id, game_id, viewed_on);

alter table public.games add constraint games_author_name_check CHECK ((char_length(author_name) <= 40));

alter table public.games add constraint games_category_check CHECK ((char_length(category) <= 40));

alter table public.games add constraint games_code_check_status_check CHECK ((code_check_status = ANY (ARRAY['unchecked'::text, 'clean'::text, 'warning'::text, 'pending_review'::text, 'unverified'::text])));

alter table public.games add constraint games_description_check CHECK ((char_length(description) <= 500));

alter table public.games add constraint games_device_support_check CHECK ((device_support = ANY (ARRAY['mobile'::text, 'desktop'::text, 'both'::text])));

alter table public.games add constraint games_game_code_check CHECK (((char_length(game_code) >= 1) AND (char_length(game_code) <= 200000)));

alter table public.games add constraint games_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.games add constraint games_pkey PRIMARY KEY (id);

alter table public.games add constraint games_source_game_id_fkey FOREIGN KEY (source_game_id) REFERENCES games(id) ON DELETE SET NULL;

alter table public.games add constraint games_status_check CHECK ((status = ANY (ARRAY['published'::text, 'deleted'::text, 'pending_review'::text, 'rejected'::text])));

alter table public.games add constraint games_title_check CHECK (((char_length(title) >= 1) AND (char_length(title) <= 80)));

alter table public.view_reward_milestones add constraint view_reward_milestones_pkey PRIMARY KEY (user_id, milestone);

alter table public.view_reward_milestones add constraint view_reward_milestones_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE INDEX base_game_views_game_id_idx ON public.base_game_views USING btree (game_id);

CREATE INDEX base_ledger_user_created_idx ON public.base_ledger USING btree (user_id, created_at DESC);

CREATE INDEX creator_name_listings_active_idx ON public.creator_name_listings USING btree (created_at DESC) WHERE (status = 'active'::text);

CREATE INDEX creator_name_listings_seller_id_idx ON public.creator_name_listings USING btree (seller_id);

CREATE INDEX creator_name_listings_sold_to_idx ON public.creator_name_listings USING btree (sold_to);

CREATE INDEX deletion_requests_created_at_idx ON public.deletion_requests USING btree (created_at DESC);

CREATE INDEX deletion_requests_game_id_idx ON public.deletion_requests USING btree (game_id);

CREATE INDEX game_review_requests_status_created_idx ON public.game_review_requests USING btree (status, created_at DESC);

CREATE INDEX game_views_game_id_idx ON public.game_views USING btree (game_id);

CREATE INDEX game_views_user_idx ON public.game_views USING btree (user_id, id);

CREATE INDEX games_category_idx ON public.games USING btree (category);

CREATE INDEX games_created_at_idx ON public.games USING btree (created_at DESC);

CREATE INDEX games_owner_idx ON public.games USING btree (owner_id);

CREATE UNIQUE INDEX creator_name_one_active_listing ON public.creator_name_listings USING btree (lower(creator_name)) WHERE (status = 'active'::text);

CREATE UNIQUE INDEX creator_profiles_name_ci_unique ON public.creator_profiles USING btree (lower(btrim(creator_name)));

alter table public.base_game_views enable row level security;

alter table public.base_ledger enable row level security;

alter table public.base_spins enable row level security;

alter table public.base_wallets enable row level security;

alter table public.base_wheel_spins enable row level security;

alter table public.copy_game_view_events enable row level security;

alter table public.copy_view_reward_milestones enable row level security;

alter table public.creator_name_listings enable row level security;

alter table public.creator_profiles enable row level security;

alter table public.deletion_requests enable row level security;

alter table public.game_download_tokens enable row level security;

alter table public.game_review_requests enable row level security;

alter table public.game_views enable row level security;

alter table public.games enable row level security;

alter table public.view_reward_milestones enable row level security;

create policy "Anyone can submit deletion requests" on public.deletion_requests for insert to anon, authenticated with check (((status = 'pending'::text) AND (EXISTS ( SELECT 1
   FROM games g
  WHERE ((g.id = deletion_requests.game_id) AND (g.status = 'published'::text))))));

create policy "Public can read published games" on public.games for select to anon, authenticated using ((status = 'published'::text));

create policy "Public can view active creator name listings" on public.creator_name_listings for select to anon, authenticated using ((status = 'active'::text));

create policy "Public can view creator names" on public.creator_profiles for select to anon, authenticated using (true);

create policy "Publish reviewed games" on public.games for insert to anon, authenticated with check (((status = ANY (ARRAY['published'::text, 'pending_review'::text])) AND (((owner_id IS NULL) AND (auth.uid() IS NULL)) OR (owner_id = ( SELECT auth.uid() AS uid)))));

create policy "Users can delete own games" on public.games for update to authenticated using ((( SELECT auth.uid() AS uid) = owner_id)) with check ((( SELECT auth.uid() AS uid) = owner_id));

create policy "Users can read own BASE history" on public.base_ledger for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));

create policy "Users can read own BASE wallet" on public.base_wallets for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));

create policy "Users can remove own games" on public.games for delete to authenticated using ((( SELECT auth.uid() AS uid) = owner_id));

CREATE OR REPLACE FUNCTION public.admin_grant_base(p_creator_name text, p_amount bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_user_id uuid; v_balance bigint;
begin
  if p_creator_name is null or length(trim(p_creator_name)) < 3 then
    raise exception 'Geçerli bir yapımcı adı gir.';
  end if;
  if p_amount is null or p_amount <= 0 then
    raise exception 'Miktar sıfırdan büyük olmalı.';
  end if;
  select user_id into v_user_id from public.creator_profiles where lower(creator_name)=lower(trim(p_creator_name)) limit 1;
  if v_user_id is null then raise exception 'Bu yapımcı adına ait hesap bulunamadı.'; end if;
  insert into public.base_wallets(user_id,balance,valid_views,updated_at)
  values(v_user_id,p_amount,0,now())
  on conflict(user_id) do update set balance=public.base_wallets.balance+p_amount,updated_at=now()
  returning balance into v_balance;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
  values(v_user_id,p_amount,'Yönetici tarafından BASE yüklendi', 'admin-grant-'||gen_random_uuid()::text);
  return jsonb_build_object('ok',true,'balance',v_balance,'amount',p_amount,'creator_name',trim(p_creator_name));
end;
$function$


CREATE OR REPLACE FUNCTION public.base_ai_charge(p_reference_id text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_balance bigint;
begin
 if auth.uid() is null then raise exception 'Yapay zekâyı kullanmak için giriş yapmalısın.'; end if;
 if p_reference_id is null or length(p_reference_id)>100 then raise exception 'İşlem kodu geçersiz.'; end if;
 insert into public.base_wallets(user_id) values(auth.uid()) on conflict do nothing;
 update public.base_wallets set balance=balance-50,updated_at=now()
 where user_id=auth.uid() and balance>=50 returning balance into v_balance;
 if not found then raise exception 'Yapay zekâ için 50 BASE gerekiyor.'; end if;
 insert into public.base_ledger(user_id,amount,reason,reference_id)
 values(auth.uid(),-50,'Yapay zekâ sorusu',p_reference_id);
 return v_balance;
end; $function$


CREATE OR REPLACE FUNCTION public.base_ai_refund(p_user_id uuid, p_reference_id text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_amount bigint;
begin
 if p_user_id is null or p_reference_id is null then return false; end if;
 if exists(select 1 from public.base_ledger where user_id=p_user_id and reference_id='refund:'||p_reference_id) then return false; end if;
 select amount into v_amount from public.base_ledger
 where user_id=p_user_id and reference_id=p_reference_id and reason='Yapay zekâ sorusu';
 if v_amount is null then return false; end if;
 update public.base_wallets set balance=balance+50,updated_at=now() where user_id=p_user_id;
 insert into public.base_ledger(user_id,amount,reason,reference_id)
 values(p_user_id,50,'Başarısız yapay zekâ isteği iadesi','refund:'||p_reference_id);
 return true;
end; $function$


CREATE OR REPLACE FUNCTION public.base_get_balance()
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_balance bigint;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  insert into public.base_wallets(user_id) values (auth.uid()) on conflict do nothing;
  select balance into v_balance from public.base_wallets where user_id=auth.uid();
  return v_balance;
end; $function$


CREATE OR REPLACE FUNCTION public.base_publish_bypass_charge(p_reference_id text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_balance bigint;
begin
  if auth.uid() is null then raise exception 'Yine de paylaşmak için hesabına giriş yapmalısın.'; end if;
  if p_reference_id is null or length(p_reference_id) > 100 then raise exception 'İşlem kodu geçersiz.'; end if;
  insert into public.base_wallets(user_id) values(auth.uid()) on conflict do nothing;
  update public.base_wallets
    set balance = balance - 50, updated_at = now()
    where user_id = auth.uid() and balance >= 50
    returning balance into v_balance;
  if not found then raise exception 'Yine de paylaşmak için 50 BASE gerekiyor.'; end if;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
    values(auth.uid(),-50,'Kod kontrolü uyarısını geçerek paylaşım',p_reference_id);
  return v_balance;
end;
$function$


CREATE OR REPLACE FUNCTION public.base_publish_bypass_refund(p_user_id uuid, p_reference_id text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if p_user_id is null or p_reference_id is null then return false; end if;
  if exists(select 1 from public.base_ledger where user_id=p_user_id and reference_id='publish-refund:'||p_reference_id) then return false; end if;
  if not exists(select 1 from public.base_ledger where user_id=p_user_id and reference_id=p_reference_id and reason='Kod kontrolü uyarısını geçerek paylaşım') then return false; end if;
  update public.base_wallets set balance=balance+50,updated_at=now() where user_id=p_user_id;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
    values(p_user_id,50,'Başarısız paylaşım için BASE iadesi','publish-refund:'||p_reference_id);
  return true;
end;
$function$


CREATE OR REPLACE FUNCTION public.base_record_game_view(p_game_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_inserted bigint;
  v_count bigint;
  v_reward bigint := 0;
  v_balance bigint;
  v_game record;
  v_owner_id uuid;
  v_milestone integer;
begin
  if auth.uid() is null then
    raise exception 'BASE kazanmak için giriş yapmalısın.';
  end if;

  select id, status, source_game_id, owner_id
    into v_game
    from public.games
   where id = p_game_id;

  if not found or v_game.status <> 'published' then
    raise exception 'Oyun bulunamadı.';
  end if;

  if v_game.source_game_id is not null then
    -- Kopya oyunun yayıncısı kendi kopyasının görüntülenmelerinden ödül alamaz.
    if v_game.owner_id is not null and v_game.owner_id = auth.uid() then
      return jsonb_build_object('counted', false, 'reward', 0, 'reward_to', null, 'total_views', 0, 'is_copy', true);
    end if;

    insert into public.copy_game_view_events(original_game_id, viewer_id)
    values (v_game.source_game_id, auth.uid())
    on conflict (original_game_id, viewer_id) do nothing
    returning 1 into v_inserted;

    select count(*) into v_count
      from public.copy_game_view_events
     where original_game_id = v_game.source_game_id;

    if v_inserted is not null and mod(v_count, 10) = 0 then
      select g.owner_id into v_owner_id
        from public.games g
       where g.id = v_game.source_game_id;

      if v_owner_id is null then
        select cp.user_id into v_owner_id
          from public.games g
          join public.creator_profiles cp
            on lower(btrim(cp.creator_name)) = lower(btrim(g.author_name))
         where g.id = v_game.source_game_id
         limit 1;
      end if;

      if v_owner_id is not null then
        v_milestone := (v_count / 10)::integer;
        insert into public.copy_view_reward_milestones(original_game_id, milestone)
        values (v_game.source_game_id, v_milestone)
        on conflict do nothing;

        if found then
          insert into public.base_wallets(user_id, balance, valid_views, updated_at)
          values (v_owner_id, 0, 0, now())
          on conflict (user_id) do nothing;

          update public.base_wallets
             set balance = balance + 100, updated_at = now()
           where user_id = v_owner_id
           returning balance into v_balance;

          insert into public.base_ledger(user_id, amount, reason, reference_id)
          values (
            v_owner_id,
            100,
            'Kopya oyunun 10 benzersiz görüntülenmesi — asıl yapımcı ödülü',
            'copyviews:' || v_game.source_game_id::text || ':' || v_milestone::text
          );
          v_reward := 100;
        end if;
      end if;
    end if;

    return jsonb_build_object(
      'counted', v_inserted is not null,
      'reward', v_reward,
      'reward_to', case when v_reward > 0 then 'original_creator' else null end,
      'balance', v_balance,
      'total_views', coalesce(v_count, 0),
      'is_copy', true
    );
  end if;

  insert into public.game_views(user_id, game_id)
  values (auth.uid(), p_game_id)
  on conflict (user_id, game_id, viewed_on) do nothing
  returning id into v_inserted;

  insert into public.base_wallets(user_id)
  values (auth.uid())
  on conflict do nothing;

  if v_inserted is not null then
    update public.base_wallets
       set valid_views = valid_views + 1, updated_at = now()
     where user_id = auth.uid()
     returning valid_views, balance into v_count, v_balance;

    if mod(v_count, 10) = 0 then
      insert into public.view_reward_milestones(user_id, milestone)
      values (auth.uid(), (v_count / 10)::integer)
      on conflict do nothing;

      if found then
        v_reward := 100;
        update public.base_wallets
           set balance = balance + 100, updated_at = now()
         where user_id = auth.uid()
         returning balance into v_balance;

        insert into public.base_ledger(user_id, amount, reason, reference_id)
        values (auth.uid(), 100, '10 geçerli oyun görüntülenmesi', 'views:' || v_count::text);
      end if;
    end if;
  else
    select valid_views, balance into v_count, v_balance
      from public.base_wallets where user_id = auth.uid();
  end if;

  return jsonb_build_object(
    'counted', v_inserted is not null,
    'reward', v_reward,
    'balance', v_balance,
    'total_views', coalesce(v_count, 0),
    'is_copy', false
  );
end;
$function$


CREATE OR REPLACE FUNCTION public.base_spin()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_reward bigint; v_balance bigint; v_inserted uuid;
begin
  if auth.uid() is null then raise exception 'Çarkı kullanmak için giriş yapmalısın.'; end if;
  v_reward := (array[10,20,30,50,100])[1+floor(random()*5)::integer];
  insert into public.base_wallets(user_id) values(auth.uid()) on conflict do nothing;
  insert into public.base_spins(user_id,spin_date,reward)
  values(auth.uid(),(timezone('utc',now()))::date,v_reward)
  on conflict(user_id,spin_date) do nothing returning gen_random_uuid() into v_inserted;
  if v_inserted is null then raise exception 'Bugünkü çark hakkını zaten kullandın.'; end if;
  update public.base_wallets set balance=balance+v_reward,updated_at=now() where user_id=auth.uid() returning balance into v_balance;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
  values(auth.uid(),v_reward,'Günlük şans çarkı', 'spin:'||(timezone('utc',now()))::date::text);
  return jsonb_build_object('reward',v_reward,'balance',v_balance);
end; $function$


CREATE OR REPLACE FUNCTION public.base_transfer(p_creator_name text, p_amount bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_to uuid; v_from_balance bigint; v_to_balance bigint;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  if p_amount is null or p_amount<1 or p_amount>100000 then raise exception 'Tutar 1-100000 BASE arasında olmalı.'; end if;
  select user_id into v_to from public.creator_profiles where lower(btrim(creator_name))=lower(btrim(p_creator_name));
  if v_to is null then raise exception 'Yapımcı adı bulunamadı.'; end if;
  if v_to=auth.uid() then raise exception 'Kendine BASE gönderemezsin.'; end if;
  insert into public.base_wallets(user_id) values(auth.uid()),(v_to) on conflict do nothing;
  perform 1 from public.base_wallets where user_id in (auth.uid(),v_to) order by user_id for update;
  update public.base_wallets set balance=balance-p_amount,updated_at=now()
   where user_id=auth.uid() and balance>=p_amount returning balance into v_from_balance;
  if not found then raise exception 'Yetersiz BASE bakiyesi.'; end if;
  update public.base_wallets set balance=balance+p_amount,updated_at=now()
   where user_id=v_to returning balance into v_to_balance;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
  values(auth.uid(),-p_amount,'BASE gönderimi',v_to::text),(v_to,p_amount,'BASE transferi',auth.uid()::text);
  return jsonb_build_object('sent',p_amount,'balance',v_from_balance);
end; $function$


CREATE OR REPLACE FUNCTION public.create_creator_profile_for_new_auth_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  chosen_name text;
begin
  chosen_name := btrim(coalesce(new.raw_user_meta_data ->> 'creator_name', ''));
  if char_length(chosen_name) < 3 or char_length(chosen_name) > 40 then
    raise exception 'Yapımcı adı 3-40 karakter arasında olmalı.';
  end if;
  insert into public.creator_profiles(user_id, creator_name)
  values (new.id, chosen_name);
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION public.creator_name_buy(p_listing_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_listing public.creator_name_listings%rowtype; v_buyer_name text; v_balance bigint; v_new_seller_name text;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  select * into v_listing from public.creator_name_listings where id=p_listing_id and status='active' for update;
  if not found then raise exception 'İlan artık satışta değil.'; end if;
  if v_listing.seller_id=auth.uid() then raise exception 'Kendi ilanını satın alamazsın.'; end if;
  select creator_name into v_buyer_name from public.creator_profiles where user_id=auth.uid() for update;
  if v_buyer_name is null then raise exception 'Önce bir yapımcı adı oluşturmalısın.'; end if;
  insert into public.base_wallets(user_id) values(auth.uid()),(v_listing.seller_id) on conflict do nothing;
  perform 1 from public.base_wallets where user_id in (auth.uid(),v_listing.seller_id) order by user_id for update;
  update public.base_wallets set balance=balance-v_listing.price,updated_at=now()
   where user_id=auth.uid() and balance>=v_listing.price returning balance into v_balance;
  if not found then raise exception 'Yetersiz BASE bakiyesi.'; end if;
  update public.base_wallets set balance=balance+v_listing.price,updated_at=now() where user_id=v_listing.seller_id;
  v_new_seller_name := 'Oyuncu-'||right(replace(v_listing.seller_id::text,'-',''),8);
  update public.creator_profiles set creator_name=v_new_seller_name where user_id=v_listing.seller_id;
  update public.creator_profiles set creator_name=v_listing.creator_name where user_id=auth.uid();
  update public.creator_name_listings set status='sold',sold_to=auth.uid(),sold_at=now() where id=v_listing.id;
  insert into public.base_ledger(user_id,amount,reason,reference_id)
  values(auth.uid(),-v_listing.price,'Yapımcı adı satın alımı',v_listing.id::text),
        (v_listing.seller_id,v_listing.price,'Yapımcı adı satışı',v_listing.id::text);
  return jsonb_build_object('purchased_name',v_listing.creator_name,'balance',v_balance);
end; $function$


CREATE OR REPLACE FUNCTION public.creator_name_cancel(p_listing_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  update public.creator_name_listings set status='cancelled'
   where id=p_listing_id and seller_id=auth.uid() and status='active';
  return found;
end; $function$


CREATE OR REPLACE FUNCTION public.creator_name_list(p_price bigint)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_name text; v_id uuid;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  if p_price is null or p_price<1 or p_price>1000000 then raise exception 'Fiyat 1-1000000 BASE arasında olmalı.'; end if;
  select creator_name into v_name from public.creator_profiles where user_id=auth.uid() for update;
  if v_name is null then raise exception 'Önce yapımcı adını oluşturmalısın.'; end if;
  if exists(select 1 from public.creator_name_listings where seller_id=auth.uid() and status='active') then raise exception 'Zaten aktif bir ilanı var.'; end if;
  insert into public.creator_name_listings(seller_id,creator_name,price) values(auth.uid(),v_name,p_price) returning id into v_id;
  return v_id;
end; $function$


CREATE OR REPLACE FUNCTION public.creator_name_my_listing()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v public.creator_name_listings%rowtype;
begin
 if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
 select * into v from public.creator_name_listings
 where seller_id=auth.uid() and status='active'
 order by created_at desc limit 1;
 if not found then return null; end if;
 return jsonb_build_object('id',v.id,'creator_name',v.creator_name,'price',v.price);
end; $function$


CREATE OR REPLACE FUNCTION public.enforce_game_creator_name()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  account_name text;
begin
  if auth.uid() is not null then
    select cp.creator_name into account_name
    from public.creator_profiles cp
    where cp.user_id = auth.uid();
    if account_name is null then
      raise exception 'Hesabına ait yapımcı adı bulunamadı. Lütfen tekrar giriş yap.';
    end if;
    new.author_name := account_name;
  else
    new.author_name := btrim(coalesce(new.author_name, 'Anonim'));
    if exists (
      select 1 from public.creator_profiles cp
      where lower(btrim(cp.creator_name)) = lower(btrim(new.author_name))
    ) then
      raise exception 'Bu yapımcı adı kayıtlı bir hesaba ait. Başka bir ad seç.';
    end if;
  end if;
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$


CREATE TRIGGER enforce_game_creator_name_before_insert BEFORE INSERT ON public.games FOR EACH ROW EXECUTE FUNCTION enforce_game_creator_name();