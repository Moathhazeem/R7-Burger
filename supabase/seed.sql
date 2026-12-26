-- R7 Burger Seed Data (Categories, Menu Items, Coupons)
insert into public.categories (slug, name_ar, name_en, sort_order) values
  ('smash', 'سماش برجر', 'Smash Burgers', 1),
  ('chicken', 'دجاج مقرمش', 'Crispy Chicken', 2),
  ('combos', 'وجبات التوفير', 'Value Combos', 3),
  ('sides', 'مقبلات وأجنحة', 'Sides & Wings', 4),
  ('drinks', 'شيك وحلويات', 'Shakes & Sweets', 5)
on conflict (slug) do nothing;

insert into public.coupons (code, title_ar, description_ar, discount_type, value, min_order, max_discount, expires_at) values
  ('R7WELCOME', 'خصم ترحيبي 20%', 'خصم 20% على طلبك الأول بحد أقصى ₪25', 'percent', 20, 40, 25, '2027-03-31T23:59:59Z'),
  ('R7COMBO15', 'وفر ₪15 على الوجبات', 'خصم ثابت ₪15 للطلبات بقيمة ₪75 فأكثر', 'fixed', 15, 75, 15, '2027-02-28T23:59:59Z'),
  ('FREEDEL', 'توصيل مجاني فوري', 'توصيل مجاني لأي طلب بقيمة ₪50 فأكثر', 'free_delivery', 12, 50, 12, '2027-01-31T23:59:59Z'),
  ('NIGHT20', 'عرض السهرة الليلي', 'خصم 15% على طلبات المساء', 'percent', 15, 60, 30, '2027-06-30T23:59:59Z')
on conflict (code) do nothing;
