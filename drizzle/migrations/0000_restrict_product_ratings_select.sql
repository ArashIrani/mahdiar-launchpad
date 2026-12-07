DROP POLICY IF EXISTS "Anyone can view ratings" ON public.product_ratings;

CREATE POLICY "Admins can view all ratings"
ON public.product_ratings FOR SELECT TO authenticated
USING (public.has_role(auth.uid(), 'admin'::app_role));

CREATE POLICY "License holders can view own ratings"
ON public.product_ratings FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.licenses l
  JOIN public.orders o ON o.id = l.order_id
  WHERE l.id = product_ratings.license_id
    AND o.customer_phone = (auth.jwt() ->> 'phone')
));