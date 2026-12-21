-- =====================================================================
--  光美 新春開運拉霸：資料庫設定
--  用法：Supabase → 左邊 SQL Editor → New query → 整份貼上 → Run
--  重複執行也沒關係（不會清掉已經抽獎的資料）
-- =====================================================================

create extension if not exists http with schema extensions;

-- ---------- 活動設定（只有一列）----------
create table if not exists public.settings (
  id int primary key default 1 check (id = 1),
  line_channel_id text not null default '',   -- LINE Login 的 Channel ID
  staff_pin text not null default '',         -- 店員核銷密碼
  is_open boolean not null default true       -- false = 活動暫停／結束
);
insert into public.settings (id) values (1) on conflict (id) do nothing;

-- ---------- 獎項 ----------
-- weight 是機率權重；stock 是份數上限（留空 = 不限）；given 是已抽出份數
create table if not exists public.prizes (
  id serial primary key,
  sort int not null,
  lv text not null,
  title text not null,
  note text not null default '',
  sym text,                 -- 轉輪上的字，三格一樣；空白 = 三格不同（普獎）
  icon text,                -- 獎項一覽的金幣字（sym 空白時用）
  weight numeric not null default 0,
  stock int,
  given int not null default 0
);

insert into public.prizes (sort, lv, title, note, sym, icon, weight, stock)
select * from (values
  (1, '頭獎', '外泌體臉部保養', '價值 $3,500・90 分鐘', '光', null, 1,  null::int),
  (2, '二獎', '外泌體養髮',     '價值 $3,500・90 分鐘', '美', null, 4,  null),
  (3, '三獎', '耳燭',           '',                     '福', null, 20, null),
  (4, '四獎', '水晶盤浴',       '價值 $1,400・40 分鐘', '春', null, 30, null),
  (5, '普獎', '光美酒精噴霧',   '',                     null, '囍', 45, 50)
) v
where not exists (select 1 from public.prizes);

-- ---------- 抽獎紀錄：一個 LINE 帳號只能有一筆 ----------
create table if not exists public.draws (
  id bigserial primary key,
  line_user_id text not null unique,
  line_name text not null default '',
  prize_id int not null references public.prizes(id),
  code text not null unique,
  channel text not null default 'online',     -- online = 線上，store = 來店掃碼
  created_at timestamptz not null default now(),
  redeemed_at timestamptz
);

-- 資料表不開放直接讀寫，只能透過下面的函式
alter table public.settings enable row level security;
alter table public.prizes   enable row level security;
alter table public.draws    enable row level security;
revoke all on public.settings, public.prizes, public.draws from anon, authenticated;

-- BEGIN LINE CHECK -----------------------------------------------------
-- 向 LINE 確認：登入是真的、是哪個帳號、有沒有加官方帳號好友
create or replace function public._line_user(p_token text, out user_id text, out name text, out is_friend boolean)
language plpgsql security definer set search_path = public, extensions as $$
declare
  r extensions.http_response;
  j jsonb;
  cid text;
begin
  if p_token is null or p_token !~ '^[A-Za-z0-9._~+/=-]{20,}$' then raise exception 'invalid_token'; end if;
  select line_channel_id into cid from public.settings where id = 1;

  select * into r from extensions.http_get('https://api.line.me/oauth2/v2.1/verify?access_token=' || p_token);
  if r.status <> 200 then raise exception 'invalid_token'; end if;
  j := r.content::jsonb;
  if coalesce(j->>'client_id', '') <> cid then raise exception 'invalid_token'; end if;

  select * into r from extensions.http(('GET', 'https://api.line.me/v2/profile',
    array[extensions.http_header('Authorization', 'Bearer ' || p_token)], null, null)::extensions.http_request);
  if r.status <> 200 then raise exception 'invalid_token'; end if;
  j := r.content::jsonb;
  user_id := j->>'userId';
  name := coalesce(j->>'displayName', '');

  select * into r from extensions.http(('GET', 'https://api.line.me/friendship/v1/status',
    array[extensions.http_header('Authorization', 'Bearer ' || p_token)], null, null)::extensions.http_request);
  is_friend := r.status = 200 and coalesce((r.content::jsonb->>'friendFlag')::boolean, false);
end $$;
-- END LINE CHECK -------------------------------------------------------

create or replace function public._draw_json(p_id bigint) returns jsonb
language sql security definer set search_path = public as $$
  select jsonb_build_object(
    'lv', p.lv, 'title', p.title, 'note', p.note, 'sym', coalesce(p.sym, p.icon, '囍'),
    'three', p.sym is not null, 'code', d.code, 'name', d.line_name,
    'at', d.created_at, 'redeemed_at', d.redeemed_at)
  from public.draws d join public.prizes p on p.id = d.prize_id where d.id = p_id
$$;

-- ---------- 給抽獎頁用 ----------
create or replace function public.prize_list() returns jsonb
language sql security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'lv', lv, 'title', title, 'note', note, 'sym', sym, 'icon', icon,
    'sold_out', stock is not null and given >= stock,
    'left', case when stock is null then null else greatest(stock - given, 0) end
  ) order by sort), '[]'::jsonb)
  from public.prizes
$$;

create or replace function public.my_draw(p_token text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare u record; did bigint;
begin
  select * into u from public._line_user(p_token);
  select id into did from public.draws where line_user_id = u.user_id;
  return jsonb_build_object(
    'is_friend', u.is_friend, 'name', u.name,
    'open', (select is_open from public.settings where id = 1),
    'draw', case when did is null then null else public._draw_json(did) end);
end $$;

create or replace function public.draw(p_token text, p_channel text default 'online') returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  u record; did bigint; total numeric; x numeric; chosen int; p record; c text;
  chars constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
begin
  select * into u from public._line_user(p_token);

  select id into did from public.draws where line_user_id = u.user_id;
  if did is not null then return jsonb_build_object('status', 'already', 'draw', public._draw_json(did)); end if;
  if not u.is_friend then return jsonb_build_object('status', 'not_friend'); end if;
  if not (select is_open from public.settings where id = 1) then return jsonb_build_object('status', 'closed'); end if;

  -- 鎖住獎項，避免很多人同時抽時超過份數
  perform 1 from public.prizes order by id for update;
  select sum(weight) into total from public.prizes where weight > 0 and (stock is null or given < stock);
  if coalesce(total, 0) = 0 then return jsonb_build_object('status', 'sold_out'); end if;

  x := random() * total;
  for p in select * from public.prizes where weight > 0 and (stock is null or given < stock) order by sort loop
    chosen := p.id;
    x := x - p.weight;
    exit when x < 0;
  end loop;

  loop
    c := 'GM-' || (select string_agg(substr(chars, 1 + floor(random() * length(chars))::int, 1), '') from generate_series(1, 6));
    exit when not exists (select 1 from public.draws where code = c);
  end loop;

  begin
    insert into public.draws (line_user_id, line_name, prize_id, code, channel)
    values (u.user_id, u.name, chosen, c, case when p_channel = 'store' then 'store' else 'online' end)
    returning id into did;
    update public.prizes set given = given + 1 where id = chosen;
  exception when unique_violation then
    select id into did from public.draws where line_user_id = u.user_id;
    return jsonb_build_object('status', 'already', 'draw', public._draw_json(did));
  end;
  return jsonb_build_object('status', 'ok', 'draw', public._draw_json(did));
end $$;

-- ---------- 給店員核銷頁用（需要店員密碼）----------
create or replace function public._staff_ok(p_pin text) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  if coalesce(p_pin, '') <> '' and p_pin = (select staff_pin from public.settings where id = 1) then return true; end if;
  perform pg_sleep(1);   -- 密碼錯誤時放慢，避免被一直亂試
  return false;
end $$;

create or replace function public.staff_stats(p_pin text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not public._staff_ok(p_pin) then return jsonb_build_object('status', 'bad_pin'); end if;
  return jsonb_build_object('status', 'ok',
    'open', (select is_open from public.settings where id = 1),
    'total', (select count(*) from public.draws),
    'store', (select count(*) from public.draws where channel = 'store'),
    'prizes', (select coalesce(jsonb_agg(jsonb_build_object(
        'lv', p.lv, 'title', p.title, 'stock', p.stock, 'given', p.given,
        'redeemed', (select count(*) from public.draws d where d.prize_id = p.id and d.redeemed_at is not null)
      ) order by p.sort), '[]'::jsonb) from public.prizes p));
end $$;

create or replace function public.staff_find(p_pin text, p_q text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare q text := trim(coalesce(p_q, ''));
begin
  if not public._staff_ok(p_pin) then return jsonb_build_object('status', 'bad_pin'); end if;
  return jsonb_build_object('status', 'ok', 'rows', (
    select coalesce(jsonb_agg(r order by r->>'at' desc), '[]'::jsonb) from (
      select public._draw_json(d.id) || jsonb_build_object('channel', d.channel) as r
      from public.draws d
      where q = '' or d.code ilike '%' || q || '%' or d.line_name ilike '%' || q || '%'
      order by d.created_at desc limit 30) t));
end $$;

create or replace function public.staff_redeem(p_pin text, p_code text, p_undo boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare d record;
begin
  if not public._staff_ok(p_pin) then return jsonb_build_object('status', 'bad_pin'); end if;
  select * into d from public.draws where code = upper(trim(p_code)) for update;
  if not found then return jsonb_build_object('status', 'not_found'); end if;
  if p_undo then
    update public.draws set redeemed_at = null where id = d.id;
  elsif d.redeemed_at is not null then
    return jsonb_build_object('status', 'already_redeemed', 'draw', public._draw_json(d.id));
  else
    update public.draws set redeemed_at = now() where id = d.id;
  end if;
  return jsonb_build_object('status', 'ok', 'draw', public._draw_json(d.id));
end $$;

-- 只開放這幾個函式給網頁呼叫
revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function public.prize_list(), public.my_draw(text), public.draw(text, text),
  public.staff_stats(text), public.staff_find(text, text), public.staff_redeem(text, text, boolean)
  to anon, authenticated;

-- =====================================================================
--  最後：填入你的設定（把引號裡換成你的資料後執行這一段）
-- =====================================================================
-- update public.settings set line_channel_id = '你的 LINE Login Channel ID', staff_pin = '店員密碼';
