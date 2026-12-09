-- Execute via the Lovable Cloud data-write tool. All fixtures roll back.
DO $$
DECLARE
  m uuid := gen_random_uuid(); e uuid := gen_random_uuid(); c uuid := gen_random_uuid();
  code text := replace(gen_random_uuid()::text, '-', ''); r json; n integer;
BEGIN
  BEGIN
    INSERT INTO public.merchants(id,nom_commerce,email,access_status) VALUES(m,'Reward regression fixture','reward-regression@example.invalid','active');
    INSERT INTO public.loyalty_cards(merchant_id,nb_points_pour_recompense,valeur_recompense) VALUES(m,10,'Pizza offerte');
    INSERT INTO public.establishments(id,merchant_id,nom,public_code,scan_limite_24h) VALUES(e,m,'Test',code,false);
    INSERT INTO public.customers(id,merchant_id,establishment_id,prenom,nom,telephone) VALUES(c,m,e,'Test','Reward','0790000011');
    INSERT INTO public.points_history(customer_id,points_ajoutes,type) VALUES(c,9,'passage');
    SELECT count(*) INTO n FROM public.rewards_redeemed WHERE customer_id=c;
    IF n <> 0 THEN RAISE EXCEPTION '9 points must not redeem'; END IF;
    r := public.scan_client_public(code,'','','0790000011',1);
    IF (r->>'total')::numeric <> 0 OR (r->>'rewards_added')::integer <> 1 THEN RAISE EXCEPTION '10th point must redeem and reset: %',r; END IF;
    r := public.scan_client_public(code,'','','0790000011',3);
    IF (r->>'total')::numeric <> 3 OR (r->>'rewards_added')::integer <> 0 THEN RAISE EXCEPTION 'Next cycle must retain 3: %',r; END IF;
    PERFORM public.scan_client_public(code,'','','0790000011',3);
    PERFORM public.scan_client_public(code,'','','0790000011',3);
    r := public.scan_client_public(code,'','','0790000011',2);
    IF (r->>'total')::numeric <> 1 OR (r->>'rewards_added')::integer <> 1 THEN RAISE EXCEPTION '9+2 must redeem and retain 1: %',r; END IF;
    r := public.scan_client_public(code,'','','0790000011',5);
    IF r->>'error' <> 'invalid_points' THEN RAISE EXCEPTION '+5 must fail: %',r; END IF;
    SELECT count(*) INTO n FROM public.rewards_redeemed WHERE customer_id=c;
    IF n <> 2 THEN RAISE EXCEPTION 'Exactly 2 rewards required'; END IF;
    UPDATE public.establishments SET scan_limite_24h=true WHERE id=e;
    r := public.scan_client_public(code,'','','0790000011',3);
    IF NOT (r->>'already')::boolean OR (r->>'total')::numeric <> 1 OR (r->>'rewards_added')::integer <> 0 THEN RAISE EXCEPTION '24h must block all QR variants: %',r; END IF;
    INSERT INTO public.points_history(customer_id,points_ajoutes,type) VALUES(c,-1,'correction');
    SELECT count(*) INTO n FROM public.rewards_redeemed WHERE customer_id=c;
    IF n <> 2 THEN RAISE EXCEPTION 'Correction must not redeem again'; END IF;
    INSERT INTO public.points_history(customer_id,points_ajoutes,type) VALUES(c,20,'passage');
    SELECT count(*) INTO n FROM public.rewards_redeemed WHERE customer_id=c;
    IF n <> 4 THEN RAISE EXCEPTION 'Direct writes must redeem each reached threshold'; END IF;
    UPDATE public.loyalty_cards SET mode_recompense='montant' WHERE merchant_id=m;
    INSERT INTO public.points_history(customer_id,points_ajoutes,montant,type) VALUES(c,1,100,'passage');
    SELECT count(*) INTO n FROM public.rewards_redeemed WHERE customer_id=c;
    IF n <> 4 THEN RAISE EXCEPTION 'Amount programs must remain unchanged'; END IF;
    RAISE EXCEPTION USING ERRCODE='Z0001', MESSAGE='rollback regression fixtures';
  EXCEPTION WHEN SQLSTATE 'Z0001' THEN NULL;
  END;
  RAISE NOTICE 'PASS: tenth point, overflow, repeated cycles, invalid QR, 24h, correction, direct write, amount unchanged; fixtures rolled back';
END $$;
