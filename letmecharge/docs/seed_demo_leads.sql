-- ====================================================================
-- LetMeCharge - English Demo Data Seed Script
-- ====================================================================
-- This script inserts realistic English demo leads for LetMeCharge.
-- It maps the various stages of the installation funnel:
-- 1. New Lead (with automated address verification check logged)
-- 2. Contacted / Awaiting Video (received request from info@letmecharge.enlightened.services)
-- 3. Video Received (ready for Maria's technical calculation)
-- 4. Proposal Created & Sent (Maria -> intern@ -> lead)
-- 5. Deposit Received / Started
-- 6. Lost / Dropout (afhaken)
-- 7. Address verification problem (incorrect address)
-- ====================================================================

DO $$
DECLARE
    v_tenant_id bigint;
    v_maria_user_id bigint;
    v_sales_user_id bigint;
    
    -- Address IDs
    v_addr_petro integer;
    v_addr_sarah integer;
    v_addr_john integer;
    v_addr_clara integer;
    v_addr_michael integer;
    v_addr_david integer;
    
    -- Organisation (Lead) IDs
    v_org_petro integer;
    v_org_sarah integer;
    v_org_john integer;
    v_org_clara integer;
    v_org_michael integer;
    v_org_david integer;
    
    -- Person IDs
    v_pers_petro integer;
    v_pers_sarah integer;
    v_pers_john integer;
    v_pers_clara integer;
    v_pers_michael integer;
    v_pers_david integer;
BEGIN
    -- 1. Resolve Tenant ID
    SELECT id INTO v_tenant_id FROM public.auth_tenants WHERE tenant_key = 'letmecharge';
    IF v_tenant_id IS NULL THEN
        -- Fallback to default tenant if not configured yet
        SELECT id INTO v_tenant_id FROM public.auth_tenants LIMIT 1;
    END IF;
    
    IF v_tenant_id IS NULL THEN
        RAISE EXCEPTION 'No tenant found in public.auth_tenants. Please initialize the database first.';
    END IF;

    RAISE NOTICE 'Using Tenant ID: %', v_tenant_id;

    -- 2. Ensure we have internal/external users for tracking history
    -- Sales Agent (Melany)
    SELECT id INTO v_sales_user_id FROM public.auth_users WHERE tenant_id = v_tenant_id AND email = 'melany@letmecharge.net' LIMIT 1;
    IF v_sales_user_id IS NULL THEN
        INSERT INTO public.auth_users (tenant_id, email, display_name, password_hash, is_active)
        VALUES (v_tenant_id, 'melany@letmecharge.net', 'Melany (Sales)', '$2b$10$dummyhash...', true)
        RETURNING id INTO v_sales_user_id;
    END IF;

    -- Maria (LugEnergy - Tech/Calculation)
    SELECT id INTO v_maria_user_id FROM public.auth_users WHERE tenant_id = v_tenant_id AND email = 'maria@lugenergy.es' LIMIT 1;
    IF v_maria_user_id IS NULL THEN
        INSERT INTO public.auth_users (tenant_id, email, display_name, password_hash, is_active)
        VALUES (v_tenant_id, 'maria@lugenergy.es', 'Maria (LugEnergy)', '$2b$10$dummyhash...', true)
        RETURNING id INTO v_maria_user_id;
    END IF;

    -- Set session RLS context just in case triggers/policies are active during execution
    PERFORM set_config('app.tenant_id', v_tenant_id::text, false);

    -- 3. INSERT ADDRESSES (Address Ys)
    
    -- Petro (Happy path - Proposal Sent)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'Baker Street', '142', 'NW1 6XE', 'London', 'United Kingdom')
    RETURNING adres_id INTO v_addr_petro;

    -- Sarah (Awaiting Video)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'High Street', '45', 'OX1 4BB', 'Oxford', 'United Kingdom')
    RETURNING adres_id INTO v_addr_sarah;

    -- John (Address Verification failed / typo)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'Incorrect Lane', '999', 'INVALID', 'NoCity', 'United Kingdom')
    RETURNING adres_id INTO v_addr_john;

    -- Clara (Video Received)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'Windsor Road', '12', 'M14 5QQ', 'Manchester', 'United Kingdom')
    RETURNING adres_id INTO v_addr_clara;

    -- Michael (Proposal Created - Sent to intern@ first)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'Queens Road', '88', 'BS8 1QE', 'Bristol', 'United Kingdom')
    RETURNING adres_id INTO v_addr_michael;

    -- David (Lost / Dropout scenario)
    INSERT INTO crm.adres (tenant_id, straat, huisnummer, postcode, plaats, land)
    VALUES (v_tenant_id, 'Park Lane', '33', 'LS3 1AA', 'Leeds', 'United Kingdom')
    RETURNING adres_id INTO v_addr_david;


    -- 4. INSERT LEADS (crm.organisatie)
    
    -- Petro (Proposal Sent)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_petro, 
        'Petro EV Charger Installation', 
        'petro@letmecharge.enlightened.services', 
        '+44 7700 900077', 
        'wil_beginnen', -- Mapped to Proposal Sent
        'Requested: Wallbox Pulsar Plus. Address verified successfully. Video approved.'
    ) RETURNING organisatie_id INTO v_org_petro;

    -- Sarah (Awaiting Video)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_sarah, 
        'Sarah EV Installation', 
        'sarah@letmecharge.enlightened.services', 
        '+44 7700 900088', 
        'wil_meer_info', -- Mapped to Awaiting Video
        'Requested: Easee One. Address verified (auto-corrected postcode OX1 4BA -> OX1 4BB). Email link sent.'
    ) RETURNING organisatie_id INTO v_org_sarah;

    -- John (Verification Issue)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_john, 
        'John EV Installation Request', 
        'john@letmecharge.enlightened.services', 
        '+44 7700 900099', 
        'nog_te_contacteren', -- Mapped to New Lead (Address check failed)
        'Requested: Tesla Wall Connector. ADDRESS VERIFICATION FAILED: Postal API returned no matches for "999 Incorrect Lane". Flagged for manual correction.'
    ) RETURNING organisatie_id INTO v_org_john;

    -- Clara (Video Received)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_clara, 
        'Clara EV Project', 
        'clara@letmecharge.enlightened.services', 
        '+44 7700 900110', 
        'geinteresseerd', -- Mapped to Video Received
        'Requested: Zaptec Go. Address verified. Situation video uploaded showing single-phase 63A meter cabinet.'
    ) RETURNING organisatie_id INTO v_org_clara;

    -- Michael (Proposal Created - Intern Review)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_michael, 
        'Michael Home Charging', 
        'michael@letmecharge.enlightened.services', 
        '+44 7700 900122', 
        'wil_beginnen', -- Mapped to Proposal Created (internal draft stage)
        'Requested: Ohme ePod. Address verified. Maria prepared the offer (£1,250) and sent to intern@letmecharge.enlightened.services. Draft email is ready.'
    ) RETURNING organisatie_id INTO v_org_michael;

    -- David (Lost / Dropout)
    INSERT INTO crm.organisatie (tenant_id, adres_id, naam, email, telefoon, status, opmerking)
    VALUES (
        v_tenant_id, 
        v_addr_david, 
        'David EV Install', 
        'david@letmecharge.enlightened.services', 
        '+44 7700 900133', 
        'niet_geinteresseerd', -- Mapped to Lost
        'Requested: Pod Point Solo. Address verified. Decided to opt-out. Reason: selected local utility provider bundle.'
    ) RETURNING organisatie_id INTO v_org_david;


    -- 5. INSERT PERSONS (crm.persoon)
    
    INSERT INTO crm.persoon (tenant_id, organisatie_id, voornaam, achternaam, email, telefoon, rol)
    VALUES 
        (v_tenant_id, v_org_petro, 'Petro', 'Vasiliev', 'petro@letmecharge.enlightened.services', '+44 7700 900077', 'beslisser'),
        (v_tenant_id, v_org_sarah, 'Sarah', 'Jenkins', 'sarah@letmecharge.enlightened.services', '+44 7700 900088', 'beslisser'),
        (v_tenant_id, v_org_john, 'John', 'Smith', 'john@letmecharge.enlightened.services', '+44 7700 900099', 'beslisser'),
        (v_tenant_id, v_org_clara, 'Clara', 'Oswald', 'clara@letmecharge.enlightened.services', '+44 7700 900110', 'beslisser'),
        (v_tenant_id, v_org_michael, 'Michael', 'Williams', 'michael@letmecharge.enlightened.services', '+44 7700 900122', 'beslisser'),
        (v_tenant_id, v_org_david, 'David', 'Miller', 'david@letmecharge.enlightened.services', '+44 7700 900133', 'beslisser');

    -- Link contactpersoon_id on organizations
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_petro LIMIT 1) WHERE organisatie_id = v_org_petro;
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_sarah LIMIT 1) WHERE organisatie_id = v_org_sarah;
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_john LIMIT 1) WHERE organisatie_id = v_org_john;
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_clara LIMIT 1) WHERE organisatie_id = v_org_clara;
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_michael LIMIT 1) WHERE organisatie_id = v_org_michael;
    UPDATE crm.organisatie SET contactpersoon_id = (SELECT persoon_id FROM crm.persoon WHERE organisatie_id = v_org_david LIMIT 1) WHERE organisatie_id = v_org_david;


    -- 6. INSERT CONTACTMOMENTEN / HISTORY LOGS (crm.contactmoment)

    -- Petro Log: Happy Path to Proposal Sent
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_petro, NOW() - INTERVAL '5 days', 'email', 'System Event: Lead imported via partner email. Address verification (142 Baker St, London) successfully validated with Cadastre API.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_petro, NOW() - INTERVAL '5 days', 'email', 'Outgoing email from info@letmecharge.enlightened.services: "Welcome Petro! Please record a short video showing your meter cabinet and desired charger installation position. Click this link to upload: https://letmecharge.enlightened.services/upload/v-petro142"', v_sales_user_id, 'wil_meer_info'),
        (v_tenant_id, v_org_petro, NOW() - INTERVAL '3 days', 'email', 'System Event: Situation video received from Petro (video_142_baker.mp4, size: 28MB). Declared cable route distance: 15 meters. Notified technician Maria (LugEnergy).', v_sales_user_id, 'geinteresseerd'),
        (v_tenant_id, v_org_petro, NOW() - INTERVAL '2 days', 'email', 'Incoming email from maria@lugenergy.es to intern@letmecharge.enlightened.services: Technical calculation complete for Wallbox Pulsar Plus. Requiring 15m cable routing. PDF offer #LME-8837 attached.', v_maria_user_id, 'wil_beginnen'),
        (v_tenant_id, v_org_petro, NOW() - INTERVAL '1 day', 'email', 'Outgoing email from charger@letmecharge.net to petro@letmecharge.enlightened.services: "Your EV Charger installation offer is ready! Total £1,500. Click here to approve and complete the 50% deposit (£750)."', v_sales_user_id, 'wil_beginnen');

    -- Sarah Log: Awaiting Video
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_sarah, NOW() - INTERVAL '2 days', 'email', 'System Event: Lead imported. Address verification parsed & corrected postcode to OX1 4BB.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_sarah, NOW() - INTERVAL '2 days', 'email', 'Outgoing email from info@letmecharge.enlightened.services: "Welcome Sarah! Please upload a short video of your meter box and parking space: https://letmecharge.enlightened.services/upload/v-sarah45"', v_sales_user_id, 'wil_meer_info');

    -- John Log: Address Verification failed
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_john, NOW() - INTERVAL '1 day', 'email', 'System Event: Lead imported. WARNING: Address verification failed for "999 Incorrect Lane". Geocoding unresolved. Blocked automatic video request.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_john, NOW(), 'telefoon', 'Phone call with John. Melany verified address details. Correct address is: "99 Queen Square, Bristol". Updating database record.', v_sales_user_id, 'contact_gehad');

    -- Clara Log: Video Received, awaiting Maria
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_clara, NOW() - INTERVAL '3 days', 'email', 'System Event: Lead imported. Address verified.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_clara, NOW() - INTERVAL '3 days', 'email', 'Outgoing video request link sent to clara@letmecharge.enlightened.services.', v_sales_user_id, 'wil_meer_info'),
        (v_tenant_id, v_org_clara, NOW() - INTERVAL '6 hours', 'email', 'System Event: Situation video uploaded by Clara (clara_garage_pan.mov). Declared cable route distance: 8 meters. Assigned to Maria (LugEnergy) for quotation.', v_sales_user_id, 'geinteresseerd');

    -- Michael Log: Proposal Created (Internal review)
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_michael, NOW() - INTERVAL '4 days', 'email', 'System Event: Lead imported. Address verified.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_michael, NOW() - INTERVAL '4 days', 'email', 'Video request link sent to michael@letmecharge.enlightened.services.', v_sales_user_id, 'wil_meer_info'),
        (v_tenant_id, v_org_michael, NOW() - INTERVAL '2 days', 'email', 'Situation video uploaded by Michael. Declared cable route distance: 12 meters. Notified Maria.', v_sales_user_id, 'geinteresseerd'),
        (v_tenant_id, v_org_michael, NOW() - INTERVAL '1 hour', 'email', 'Incoming proposal from Maria (LugEnergy) to intern@letmecharge.enlightened.services. Offer amount: £1,250. Saved as draft template.', v_maria_user_id, 'wil_beginnen');

    -- David Log: Lost / Dropout
    INSERT INTO crm.contactmoment (tenant_id, organisatie_id, contact_datum, kanaal, omschrijving, aangemaakt_door, status)
    VALUES 
        (v_tenant_id, v_org_david, NOW() - INTERVAL '10 days', 'email', 'System Event: Lead imported. Address verified.', v_sales_user_id, 'nog_te_contacteren'),
        (v_tenant_id, v_org_david, NOW() - INTERVAL '10 days', 'email', 'Video request link sent to david@letmecharge.enlightened.services.', v_sales_user_id, 'wil_meer_info'),
        (v_tenant_id, v_org_david, NOW() - INTERVAL '8 days', 'email', 'Situation video uploaded by David. Declared cable route distance: 20 meters. Sent to Maria.', v_sales_user_id, 'geinteresseerd'),
        (v_tenant_id, v_org_david, NOW() - INTERVAL '6 days', 'email', 'Maria prepared proposal and sent to intern@. Sales forwarded proposal to David.', v_sales_user_id, 'wil_beginnen'),
        (v_tenant_id, v_org_david, NOW() - INTERVAL '1 day', 'email', 'Incoming email from david@letmecharge.enlightened.services: "Thank you for the proposal. However, I have decided to go with a local competitor who bundled the charger installation with our energy tariff."', v_sales_user_id, 'niet_geinteresseerd');

    RAISE NOTICE 'English Demo Data Seed Complete!';
END $$;
