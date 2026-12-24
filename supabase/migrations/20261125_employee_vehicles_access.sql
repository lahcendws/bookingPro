-- Allow employees to access vehicles and quotes of their assigned business
-- Uses the existing my_business_ids() function which returns business IDs for both owners and employees

-- Employee SELECT policy for vehicles
-- Allow vehicles access if user is owner OR active employee of the business
CREATE POLICY "employee_select_vehicles"
ON "public"."vehicles"
FOR SELECT
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee INSERT policy for vehicles (employees can add vehicles for their business)
CREATE POLICY "employee_insert_vehicles"
ON "public"."vehicles"
FOR INSERT
TO authenticated
WITH CHECK (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee UPDATE policy for vehicles (employees can update vehicles in their business)
CREATE POLICY "employee_update_vehicles"
ON "public"."vehicles"
FOR UPDATE
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
)
WITH CHECK (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee SELECT policy for quotes
CREATE POLICY "employee_select_quotes"
ON "public"."quotes"
FOR SELECT
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee INSERT policy for quotes (employees can create quotes)
CREATE POLICY "employee_insert_quotes"
ON "public"."quotes"
FOR INSERT
TO authenticated
WITH CHECK (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee UPDATE policy for quotes
CREATE POLICY "employee_update_quotes"
ON "public"."quotes"
FOR UPDATE
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
)
WITH CHECK (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee SELECT policy for quote_lines
CREATE POLICY "employee_select_quote_lines"
ON "public"."quote_lines"
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.quotes q
        WHERE q.id = quote_lines.quote_id
          AND q.business_id IN (SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true)
    )
);

-- Employee INSERT policy for quote_lines
CREATE POLICY "employee_insert_quote_lines"
ON "public"."quote_lines"
FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.quotes q
        WHERE q.id = quote_lines.quote_id
          AND q.business_id IN (SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true)
    )
);

-- Employee UPDATE policy for quote_lines
CREATE POLICY "employee_update_quote_lines"
ON "public"."quote_lines"
FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.quotes q
        WHERE q.id = quote_lines.quote_id
          AND q.business_id IN (SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true)
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.quotes q
        WHERE q.id = quote_lines.quote_id
          AND q.business_id IN (SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true)
    )
);

-- Employee SELECT policy for clients (to select client in quote/vehicle form)
CREATE POLICY "employee_select_clients"
ON "public"."clients"
FOR SELECT
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee SELECT policy for services (to select services in quote form)
CREATE POLICY "employee_select_services"
ON "public"."services"
FOR SELECT
TO authenticated
USING (
    business_id IN (
        SELECT id FROM public.businesses WHERE owner_id = auth.uid()
        UNION
        SELECT business_id FROM public.employees WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Employee SELECT policy for vehicle_body_types
CREATE POLICY "employee_select_vehicle_body_types"
ON "public"."vehicle_body_types"
FOR SELECT
TO authenticated
USING (true);  -- Reference data, public to authenticated users
