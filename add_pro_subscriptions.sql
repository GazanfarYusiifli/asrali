-- Bütün istifadəçilər üçün PRO abunəlik yarat (mövcuddursa yenilə)
INSERT INTO subscriptions (user_id, plan, status, trial_start)
VALUES 
  ('365266b7-fadf-4b1f-a4aa-abc883d42c89', 'pro', 'active', null),
  ('7adcea51-fab1-4ab7-9c76-1ce0f7282731', 'pro', 'active', null),
  ('1e779608-d949-47b9-aa40-6f87560c5dd2', 'pro', 'active', null),
  ('d2b2d6dd-7796-4e4d-b780-b6caeda15461', 'pro', 'active', null),
  ('0918c72b-f164-48ac-9630-462d6b9d5229', 'pro', 'active', null),
  ('aa804c28-3e9c-4eb7-b811-071f8f140e0f', 'pro', 'active', null),
  ('ac8c76f4-203d-4f88-a39b-1dce201832d5', 'pro', 'active', null),
  ('093cd61f-462f-4fda-8447-aa91bd68439b', 'pro', 'active', null),
  ('a6a09eb0-9dca-42f8-a81b-a11df424e9bd', 'pro', 'active', null),
  ('43eec3b8-953b-457b-8289-bd83bd2ec3de', 'pro', 'active', null),
  ('cd3aaff2-30c7-40b3-a8a5-e0abde17f27c', 'pro', 'active', null),
  ('9a8e922a-173b-43ce-a1c6-bc8610179cb7', 'pro', 'active', null),
  ('f7ca92c2-74ea-4be4-9e0b-0f33138d66e9', 'pro', 'active', null)
ON CONFLICT (user_id) 
DO UPDATE SET 
  plan = 'pro',
  status = 'active',
  trial_start = null;

-- Yeni qeydiyyatdan keçən istifadəçilər üçün avtomatik PRO vermək üçün trigger
CREATE OR REPLACE FUNCTION auto_pro_subscription()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.subscriptions (user_id, plan, status, trial_start)
  VALUES (NEW.id, 'pro', 'active', null)
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created_pro ON auth.users;
CREATE TRIGGER on_auth_user_created_pro
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION auto_pro_subscription();
