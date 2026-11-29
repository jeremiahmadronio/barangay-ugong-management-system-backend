DO $$
DECLARE
    v_dept_id BIGINT := 3;
    v_officer_id BIGINT := 2;
    v_user_id BIGINT := 3;
    v_case_id BIGINT;
    v_comp_p_id BIGINT;
    v_comp_id BIGINT;
    v_resp_p_id BIGINT;
    v_resp_id BIGINT;
    v_inc_id BIGINT;
    v_narr_id BIGINT;
    v_bpo_id BIGINT;
    v_ref_id BIGINT;

    -- Helper arrays for realistic Filipino data
    v_first_names_f TEXT[] := ARRAY['Maria Elena', 'Gillian', 'Rosalinda', 'Carmela', 'Jennylyn', 'Princess', 'Lourdes', 'Angelica', 'Maritess', 'Kristine', 'Bernadette', 'Rowena', 'Aileen', 'Clarisse', 'Janelle', 'Michelle', 'Fatima', 'Mary Grace', 'Katrina', 'Theresa', 'Arlene', 'Joanna', 'Patricia', 'Hazel', 'Evelyn', 'Jocelyn', 'Lorena', 'Stephanie', 'Sheryl', 'Diana'];
    v_last_names TEXT[] := ARRAY['Santos', 'Reyes', 'Cruz', 'Bautista', 'Ocampo', 'Garcia', 'Mendoza', 'Torres', 'Tomas', 'Andres', 'Castillo', 'Flores', 'Villanueva', 'Ramos', 'Castro', 'Rivera', 'Aquino', 'Navarro', 'Salazar', 'Mercado', 'De Leon', 'Pascual', 'Valenzuela', 'Santiago', 'Cortez', 'Soriano', 'Morales', 'Tolentino', 'Ferrer', 'Domingo'];
    v_first_names_m TEXT[] := ARRAY['Rodelio', 'Eduardo', 'Mark Anthony', 'Danilo', 'Crisanto', 'Renato', 'Jayson', 'Ferdinand', 'Alvin', 'Nestor', 'Arnel', 'Jeffrey', 'Jonathan', 'Ramon', 'Dennis', 'Rommel', 'Alexander', 'Gilbert', 'Gerald', 'Marlon', 'Rogelio', 'Joel', 'Patrick', 'Christian', 'Reynaldo', 'Benjamin', 'Richard', 'Michael', 'Jerome', 'Noel'];
    
    v_streets TEXT[] := ARRAY['Purok 1, Calle Onse', 'Purok 2, San Miguel St.', 'Purok 3, Riverside Compound', 'Purok 4, Ilang-Ilang St.', 'Purok 5, Dalandan Alley', 'Purok 6, Sampaguita St.', 'Purok 7, Mabini Extension', 'Purok 8, Boundary Rd.', 'Sitio Libis, Ugong', 'Sitio Mendez, Ugong', 'De Guia Compound, Ugong', 'Doña Mercedes Subd., Ugong', 'Villa Teresa Subd., Ugong', 'Greenpark Village, Ugong', 'Purok 2-B, Interior Ugong'];

    v_relationships TEXT[] := ARRAY['Husband / Spouse', 'Live-in Partner / Common-law Spouse', 'Former Husband / Ex-Spouse', 'Ex-Partner / Ex-Boyfriend', 'Father of Common Child'];

    v_statuses TEXT[] := ARRAY[
        'PENDING', 'PENDING', 'UNDER_INVESTIGATION', 'UNDER_INVESTIGATION', 
        'BPO_ISSUED', 'BPO_ISSUED', 'BPO_ISSUED', 'BPO_SERVED', 'BPO_SERVED', 
        'ISSUED_REFERRAL', 'ISSUED_REFERRAL', 'ISSUED_REFERRAL', 'ISSUED_REFERRAL',
        'SETTLED', 'SETTLED', 'SETTLED', 'SETTLED', 'SETTLED',
        'DISMISSED', 'WITHDRAWN', 'CLOSED'
    ];

    v_violence_types TEXT[] := ARRAY[
        'Physical Abuse (Repeated physical harm and battery)',
        'Psychological & Emotional Abuse (Threats, intimidation, humiliation)',
        'Economic & Financial Abuse (Deprivation of financial support, controlling income)',
        'Sexual Abuse & Harassment',
        'Combined Physical and Emotional Abuse',
        'Physical and Economic Deprivation'
    ];

    v_danger_sets TEXT[] := ARRAY[
        'Slapping, punching, or physical battery; Threatens with physical harm',
        'Threatens with physical harm; Constant emotional degradation and insults',
        'Deprivation of financial support for children; Destruction of personal belongings',
        'Physical injuries requiring medical check; Intimidation and stalking',
        'Weapon threats (kitchen knife); Destruction of household items; Death threats',
        'Emotional degradation; Controlling movements and phone access'
    ];

    v_agencies TEXT[] := ARRAY[
        'PNP - Women and Children Protection Center (WCPC) / Women''s Desk',
        'City Social Welfare and Development Office (CSWD / DSWD)',
        'Public Attorney''s Office (PAO) - Valenzuela District',
        'Office of the City Prosecutor - Valenzuela City',
        'City Health Office / Medical Facility (Medico-Legal)'
    ];

    v_cur_date TIMESTAMP;
    v_incident_date DATE;
    v_case_num TEXT;
    v_status TEXT;
    v_risk TEXT;
    v_has_bpo BOOLEAN;
    v_bpo_status TEXT;
    v_has_ref BOOLEAN;
    v_ref_status TEXT;
    v_ref_agency TEXT;
    v_comp_first TEXT;
    v_comp_last TEXT;
    v_resp_first TEXT;
    v_resp_last TEXT;
    v_street TEXT;
    v_rel TEXT;
    v_v_type TEXT;
    v_danger TEXT;
    v_days_ago INT;
    v_settled_at TIMESTAMP;
BEGIN
    FOR i IN 1..30 LOOP
        -- Generate random distributed dates in the last 3 months (1 to 88 days ago)
        -- i=1 to 30 sorted chronologically
        v_days_ago := 88 - (i * 2 + (i % 3));
        IF v_days_ago < 1 THEN
            v_days_ago := 1;
        END IF;

        v_cur_date := NOW() - (v_days_ago || ' days')::INTERVAL - ((i * 17) % 720 || ' minutes')::INTERVAL;
        v_incident_date := (v_cur_date - ((i % 5 + 1) || ' days')::INTERVAL)::DATE;

        -- Case Number format: 2026-VAWC-001 up to 2026-VAWC-030
        v_case_num := '2026-VAWC-' || LPAD(i::TEXT, 3, '0');

        -- Determine status
        v_status := v_statuses[((i - 1) % array_length(v_statuses, 1)) + 1];

        -- Determine risk level
        IF i % 4 = 0 THEN
            v_risk := 'HIGH-IMMINENT';
        ELSIF i % 3 = 0 THEN
            v_risk := 'MODERATE';
        ELSE
            v_risk := 'LOW';
        END IF;

        v_comp_first := v_first_names_f[i];
        v_comp_last  := v_last_names[i];
        v_resp_first := v_first_names_m[i];
        v_resp_last  := v_last_names[(31 - i)];
        v_street     := v_streets[((i - 1) % array_length(v_streets, 1)) + 1];
        v_rel        := v_relationships[((i - 1) % array_length(v_relationships, 1)) + 1];
        v_v_type     := v_violence_types[((i - 1) % array_length(v_violence_types, 1)) + 1];
        v_danger     := v_danger_sets[((i - 1) % array_length(v_danger_sets, 1)) + 1];

        -- 1. Create Complainant Person
        INSERT INTO person (
            first_name, last_name, middle_name, gender, civil_status, age, birth_date,
            complete_address, contact_number, is_resident, occupation, created_at, updated_at
        ) VALUES (
            v_comp_first, v_comp_last, 'Manalo', 'Female', 'Married', 22 + (i % 25),
            (v_cur_date - ((22 + (i % 25)) * 365 || ' days')::INTERVAL)::DATE,
            v_street || ', Brgy. Ugong, Valenzuela City', '0917' || LPAD((2345678 + i * 111)::TEXT, 7, '0'),
            TRUE, 'Employed / Housewife', v_cur_date, v_cur_date
        ) RETURNING id INTO v_comp_p_id;

        -- 2. Create Complainant
        INSERT INTO complainants (person_id, is_deleted, created_at, updated_at)
        VALUES (v_comp_p_id, FALSE, v_cur_date, v_cur_date)
        RETURNING id INTO v_comp_id;

        -- 3. Create Respondent Person
        INSERT INTO person (
            first_name, last_name, middle_name, gender, civil_status, age, birth_date,
            complete_address, contact_number, is_resident, occupation, created_at, updated_at
        ) VALUES (
            v_resp_first, v_resp_last, 'del Rosario', 'Male', 'Married', 25 + (i % 28),
            (v_cur_date - ((25 + (i % 28)) * 365 || ' days')::INTERVAL)::DATE,
            v_street || ', Brgy. Ugong, Valenzuela City', '0918' || LPAD((5432109 + i * 222)::TEXT, 7, '0'),
            TRUE, 'Driver / Private Employee / Freelancer', v_cur_date, v_cur_date
        ) RETURNING id INTO v_resp_p_id;

        -- 4. Create Respondent
        INSERT INTO respondents (
            person_id, is_living_with_complainant, relationship_to_complinant, alias,
            is_deleted, created_at, updated_at
        ) VALUES (
            v_resp_p_id, (i % 2 = 0), v_rel, 'Alyas ' || split_part(v_resp_first, ' ', 1),
            FALSE, v_cur_date, v_cur_date
        ) RETURNING id INTO v_resp_id;

        -- 5. Create Incident Details
        INSERT INTO incident_details (
            incident_date, incident_time, incident_location, nature_of_complaint,
            incident_frequency, injuries_damage_description, is_deleted, created_at, updated_at
        ) VALUES (
            v_incident_date, '20:30:00'::TIME, v_street || ', Brgy. Ugong', v_v_type,
            CASE WHEN i % 3 = 0 THEN 'Habitual / Multiple Occurrences' ELSE 'Recent Occurrence' END,
            'Physical bruising, emotional distress, and repeated harassment reported by complainant.',
            FALSE, v_cur_date, v_cur_date
        ) RETURNING id INTO v_inc_id;

        -- 6. Create Narrative Statement
        INSERT INTO narrative_statement (
            file_name, statement_summary, is_deleted, created_at, updated_at
        ) VALUES (
            'Sworn_Statement_' || v_case_num || '.pdf',
            'Complainant executed a sworn affidavit documenting acts of ' || v_v_type || ' committed by respondent on ' || v_incident_date::TEXT || '. Assistance and protection sought under R.A. 9262.',
            FALSE, v_cur_date, v_cur_date
        ) RETURNING id INTO v_narr_id;

        -- Settled at timestamp if SETTLED
        IF v_status = 'SETTLED' THEN
            v_settled_at := v_cur_date + '7 days'::INTERVAL;
        ELSE
            v_settled_at := NULL;
        END IF;

        -- 7. Create Case
        INSERT INTO cases (
            case_number, filing_type, case_status, department_id, case_assign_to, case_filed_by,
            complainant_id, respondent_id, incident_detail_id, narrative_statemet_id,
            is_archived, danger_assessments, risk_level, immediate_requests,
            case_status_remarks, settlement_terms, settlement_venue, settled_at,
            attested_at, created_at, updated_at
        ) VALUES (
            v_case_num, 'FORMAL_COMPLAINT', v_status, v_dept_id, v_officer_id, v_user_id,
            v_comp_id, v_resp_id, v_inc_id, v_narr_id,
            FALSE, v_danger, v_risk,
            'Barangay Protection Order (BPO), Inter-agency Referral to CSWD / PNP',
            CASE 
                WHEN v_status = 'SETTLED' THEN 'Case amicable settlement reached with compromise agreement and non-violence commitment.'
                WHEN v_status = 'ISSUED_REFERRAL' THEN 'Case officially referred to external partner agency for specialized legal/protective intervention.'
                WHEN v_status = 'BPO_SERVED' THEN 'Barangay Protection Order served in person to respondent.'
                WHEN v_status = 'BPO_ISSUED' THEN 'Barangay Protection Order active (15-day validity period).'
                WHEN v_status = 'DISMISSED' THEN 'Complainant submitted formal affidavit of desistance.'
                ELSE 'Pending mediation session and response from respondent.'
            END,
            CASE WHEN v_status = 'SETTLED' THEN 'Respondent pledged strictly to avoid harassment and provide regular family support.' ELSE NULL END,
            CASE WHEN v_status = 'SETTLED' THEN 'Barangay Hall VAWC Desk' ELSE NULL END,
            v_settled_at,
            v_cur_date, v_cur_date, v_cur_date
        ) RETURNING id INTO v_case_id;

        -- 8. Add Children Involved (for some cases)
        IF i % 2 = 1 THEN
            INSERT INTO children_involved (case_id, child_name, age, child_role)
            VALUES 
                (v_case_id, v_comp_first || ' Jr. ' || v_last_names[i], 4 + (i % 12), 'Dependent Child'),
                (v_case_id, 'Baby ' || v_last_names[i], 1 + (i % 3), 'Infant / Minor Child');
        END IF;

        -- 9. Add Initial Timeline Event: CASE_FILED
        INSERT INTO case_timeline (
            case_id, timeline_type, title, description, created_by, event_date
        ) VALUES (
            v_case_id, 'CASE_FILED', 'VAWC Case Filed',
            'VAWC Case #' || v_case_num || ' was officially filed under R.A. 9262 with Risk Level: ' || v_risk || '.',
            v_user_id, v_cur_date
        );

        -- 10. Add BPO if appropriate
        IF v_status IN ('BPO_ISSUED', 'BPO_SERVED', 'SETTLED') OR (i % 3 = 0) THEN
            v_bpo_status := CASE WHEN v_status = 'BPO_SERVED' THEN 'SERVED' ELSE 'ISSUED' END;
            
            INSERT INTO barangay_protection_orders (
                case_id, bpo_control_number, status, activated_at, expired_at,
                date_served, served_by, service_method, created_by, is_deleted, created_at, updated_at
            ) VALUES (
                v_case_id, 'BPO-' || v_case_num, v_bpo_status, v_cur_date, (v_cur_date + '15 days'::INTERVAL)::DATE,
                CASE WHEN v_status = 'BPO_SERVED' THEN v_cur_date + '1 day'::INTERVAL ELSE NULL END,
                CASE WHEN v_status = 'BPO_SERVED' THEN 'Officer Carlos Santos' ELSE NULL END,
                CASE WHEN v_status = 'BPO_SERVED' THEN 'Personal service to respondent' ELSE NULL END,
                v_user_id, FALSE, v_cur_date, v_cur_date
            ) RETURNING id INTO v_bpo_id;

            -- Log timeline for BPO
            INSERT INTO case_timeline (
                case_id, timeline_type, title, description, created_by, event_date
            ) VALUES (
                v_case_id, 'BPO_ISSUED', 'BPO Issued (15-Day Validity)',
                'Barangay Protection Order #BPO-' || v_case_num || ' was officially issued for 15-day protective period.',
                v_user_id, v_cur_date
            );
        END IF;

        -- 11. Add Referral if appropriate
        IF v_status = 'ISSUED_REFERRAL' OR (i % 4 = 0) THEN
            v_ref_agency := v_agencies[((i - 1) % array_length(v_agencies, 1)) + 1];
            v_ref_status := CASE WHEN i % 2 = 0 THEN 'ACCEPTED' ELSE 'PENDING' END;

            INSERT INTO vawc_referrals (
                case_id, referral_control_number, referred_to, referral_date,
                referred_by, grounds, status, is_deleted, created_at, updated_at
            ) VALUES (
                v_case_id, 'REF-' || v_case_num || '-01', v_ref_agency, v_cur_date + '2 days'::INTERVAL,
                'VAWC Desk Officer Carlos Santos',
                'Official endorsement for specialized intervention, temporary shelter, and legal support under R.A. 9262.',
                v_ref_status, FALSE, v_cur_date + '2 days'::INTERVAL, v_cur_date + '2 days'::INTERVAL
            ) RETURNING id INTO v_ref_id;

            -- If accepted, add referral feedback
            IF v_ref_status = 'ACCEPTED' THEN
                INSERT INTO vawc_referral_feedback (
                    vawc_referral_id, case_id, details, resolves_case, declined_by_agency,
                    resolution_type, is_deleted, created_at, updated_at
                ) VALUES (
                    v_ref_id, v_case_id,
                    'Partner agency accepted the endorsement. Social worker assigned for protective counseling.',
                    TRUE, FALSE, 'Endorsed Agency Intake', FALSE, v_cur_date + '4 days'::INTERVAL, v_cur_date + '4 days'::INTERVAL
                );
            END IF;

            -- Log timeline for referral
            INSERT INTO case_timeline (
                case_id, timeline_type, title, description, created_by, event_date
            ) VALUES (
                v_case_id, 'CASE_REFERRED', 'Case Referred to ' || v_ref_agency,
                'Referral letter #REF-' || v_case_num || '-01 issued to ' || v_ref_agency || '.',
                v_user_id, v_cur_date + '2 days'::INTERVAL
            );
        END IF;

        -- 12. Add Case Note
        INSERT INTO case_notes (
            case_id, notes, created_by, created_at
        ) VALUES (
            v_case_id,
            'Initial intake completed by VAWC Desk Officer. Complainant briefed on rights under R.A. 9262 and available protective remedies.',
            v_user_id, v_cur_date + '1 hour'::INTERVAL
        );

    END LOOP;
END $$;
