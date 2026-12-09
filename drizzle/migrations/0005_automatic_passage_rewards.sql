CREATE FUNCTION public.lock_customer_points_write() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM id FROM public.customers WHERE id = NEW.customer_id FOR UPDATE;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.lock_customer_points_write() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER lock_customer_points_write BEFORE INSERT ON public.points_history FOR EACH ROW EXECUTE FUNCTION public.lock_customer_points_write();

CREATE FUNCTION public.auto_redeem_passage_rewards() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _card public.loyalty_cards%ROWTYPE;
  _earned numeric;
  _redeemed bigint;
  _due integer;
BEGIN
  IF NEW.type <> 'passage' OR NEW.points_ajoutes <= 0 THEN RETURN NEW; END IF;
  SELECT lc.* INTO _card FROM public.loyalty_cards lc JOIN public.customers c ON c.merchant_id = lc.merchant_id WHERE c.id = NEW.customer_id ORDER BY lc.created_at, lc.id LIMIT 1;
  IF NOT FOUND OR _card.mode_recompense <> 'passages' OR _card.nb_points_pour_recompense <= 0 THEN RETURN NEW; END IF;
  SELECT coalesce(sum(points_ajoutes), 0) INTO _earned FROM public.points_history WHERE customer_id = NEW.customer_id;
  SELECT count(*) INTO _redeemed FROM public.rewards_redeemed WHERE customer_id = NEW.customer_id;
  _due := greatest(0, floor(_earned / _card.nb_points_pour_recompense) - _redeemed)::integer;
  IF _due > 0 THEN
    INSERT INTO public.rewards_redeemed(customer_id, valeur) SELECT NEW.customer_id, _card.valeur_recompense FROM generate_series(1, _due);
    INSERT INTO public.points_history(customer_id, establishment_id, employee_id, points_ajoutes, montant, type)
      SELECT NEW.customer_id, NEW.establishment_id, NEW.employee_id, 0, 0, 'recompense' FROM generate_series(1, _due);
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.auto_redeem_passage_rewards() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER auto_redeem_passage_rewards AFTER INSERT ON public.points_history FOR EACH ROW EXECUTE FUNCTION public.auto_redeem_passage_rewards();