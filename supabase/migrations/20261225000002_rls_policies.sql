-- Enable Row Level Security (RLS) on all tables
alter table public.profiles enable row level security;
alter table public.addresses enable row level security;
alter table public.categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.item_modifiers enable row level security;
alter table public.carts enable row level security;
alter table public.cart_items enable row level security;
alter table public.coupons enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.order_status_history enable row level security;
alter table public.payments enable row level security;
alter table public.driver_locations enable row level security;
alter table public.reviews enable row level security;
alter table public.notifications enable row level security;
alter table public.ai_chat_sessions enable row level security;
alter table public.ai_chat_messages enable row level security;
alter table public.user_item_interactions enable row level security;

create policy "Public read categories" on public.categories for select using (is_active = true);
create policy "Public read menu items" on public.menu_items for select using (available = true);
create policy "Public read modifiers" on public.item_modifiers for select using (true);
create policy "Public read active coupons" on public.coupons for select using (is_active = true and expires_at > now());

create policy "Users manage own profile" on public.profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "Users manage own addresses" on public.addresses
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage own cart" on public.carts
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage own cart items" on public.cart_items
  for all using (exists (select 1 from public.carts c where c.id = cart_id and c.user_id = auth.uid()));
create policy "Users read own orders" on public.orders
  for select using (auth.uid() = user_id or auth.uid() = driver_id);
create policy "Users read own order items" on public.order_items
  for select using (exists (select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or o.driver_id = auth.uid())));
create policy "Users read own order history" on public.order_status_history
  for select using (exists (select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or o.driver_id = auth.uid())));
create policy "Users read own payments" on public.payments
  for select using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()));
create policy "Driver inserts own location" on public.driver_locations
  for insert with check (auth.uid() = driver_id);
create policy "Participants read driver location" on public.driver_locations
  for select using (exists (select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or o.driver_id = auth.uid())));
create policy "Users manage own reviews" on public.reviews
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users read own notifications" on public.notifications
  for select using (auth.uid() = user_id);
create policy "Users update own notifications" on public.notifications
  for update using (auth.uid() = user_id);
create policy "Users manage own AI sessions" on public.ai_chat_sessions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage own AI messages" on public.ai_chat_messages
  for all using (exists (select 1 from public.ai_chat_sessions s where s.id = session_id and s.user_id = auth.uid()));
create policy "Users manage own interactions" on public.user_item_interactions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
