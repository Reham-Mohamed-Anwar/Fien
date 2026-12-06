--
-- PostgreSQL database dump
--

\restrict GIf2aFXcWyPZg4boXEEc0SkdvYh1MVkjZHmZDaz1w2ogTBXuTf8X22ZzAcxVCCm

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: enforce_private_chat_limit(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.enforce_private_chat_limit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    participant_count INTEGER;
BEGIN
    -- Lock the conversation to prevent concurrent third participants
    PERFORM 1
    FROM Conversations
    WHERE conversationID = NEW.conversationID
    FOR UPDATE;

    IF TG_OP = 'UPDATE' THEN
        SELECT COUNT(*)
        INTO participant_count
        FROM ConversationParticipants
        WHERE conversationID = NEW.conversationID
          AND conpid <> OLD.conpid;
    ELSE
        SELECT COUNT(*)
        INTO participant_count
        FROM ConversationParticipants
        WHERE conversationID = NEW.conversationID;
    END IF;

    IF participant_count >= 2 THEN
        RAISE EXCEPTION
            'Private chat cannot have more than 2 participants.';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: validate_ai_match_posts(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_ai_match_posts() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    lost_type VARCHAR(10);
    found_type VARCHAR(10);
BEGIN
    SELECT type INTO lost_type
    FROM Posts
    WHERE postID = NEW.lost_postID;

    SELECT type INTO found_type
    FROM Posts
    WHERE postID = NEW.found_postID;

    IF lost_type IS DISTINCT FROM 'LOST' THEN
        RAISE EXCEPTION 'Invalid Lost Post';
    END IF;

    IF found_type IS DISTINCT FROM 'FOUND' THEN
        RAISE EXCEPTION 'Invalid Found Post';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: validate_message_sender(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_message_sender() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM ConversationParticipants
        WHERE conversationID = NEW.conversationID
          AND userID = NEW.senderID
    ) THEN
        RAISE EXCEPTION
            'Message sender must be a participant in this conversation.';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: validate_transaction_owners(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_transaction_owners() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    found_owner BIGINT;
    lost_owner BIGINT;
BEGIN
    SELECT ownerID
    INTO found_owner
    FROM Posts
    WHERE postID = NEW.found_postID
      AND type = 'FOUND';

    IF found_owner IS NULL THEN
        RAISE EXCEPTION 'Invalid Found Post';
    END IF;

    SELECT ownerID
    INTO lost_owner
    FROM Posts
    WHERE postID = NEW.lost_postID
      AND type = 'LOST';

    IF lost_owner IS NULL THEN
        RAISE EXCEPTION 'Invalid Lost Post';
    END IF;

    IF NEW.finderID <> found_owner THEN
        RAISE EXCEPTION 'Finder must be the owner of the Found Post';
    END IF;

    IF NEW.receiverID <> lost_owner THEN
        RAISE EXCEPTION 'Receiver must be the owner of the Lost Post';
    END IF;

    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: adminpermissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.adminpermissions (
    permissionid bigint NOT NULL,
    adminid bigint NOT NULL,
    permission_name character varying(100) NOT NULL
);


--
-- Name: adminpermissions_permissionid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.adminpermissions ALTER COLUMN permissionid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.adminpermissions_permissionid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: admins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admins (
    adminid bigint NOT NULL,
    admin_name character varying(100) NOT NULL,
    email character varying(200) NOT NULL,
    password_hash character varying(200) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: admins_adminid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.admins ALTER COLUMN adminid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.admins_adminid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: aimatches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aimatches (
    matchid bigint NOT NULL,
    lost_postid bigint NOT NULL,
    found_postid bigint NOT NULL,
    match_score numeric(5,2) NOT NULL,
    match_strength character varying(20) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_match_different_posts CHECK ((lost_postid <> found_postid)),
    CONSTRAINT chk_match_score_range CHECK (((match_score >= (0)::numeric) AND (match_score <= (100)::numeric))),
    CONSTRAINT chk_match_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'NOTIFIED'::character varying, 'CONFIRMED'::character varying, 'REJECTED'::character varying])::text[]))),
    CONSTRAINT chk_match_strength CHECK (((match_strength)::text = ANY ((ARRAY['STRONG'::character varying, 'POSSIBLE'::character varying, 'WEAK'::character varying])::text[])))
);


--
-- Name: aimatches_matchid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.aimatches ALTER COLUMN matchid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.aimatches_matchid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    categoryid bigint NOT NULL,
    category_name character varying(100) NOT NULL,
    is_sensitive boolean DEFAULT false NOT NULL
);


--
-- Name: categories_categoryid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.categories ALTER COLUMN categoryid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_categoryid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: completedtransactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.completedtransactions (
    transactionid bigint NOT NULL,
    lost_postid bigint NOT NULL,
    found_postid bigint NOT NULL,
    finderid bigint NOT NULL,
    receiverid bigint NOT NULL,
    completed_at timestamp without time zone,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    CONSTRAINT chk_completed_transaction_date CHECK ((((status)::text <> 'COMPLETED'::text) OR (completed_at IS NOT NULL))),
    CONSTRAINT chk_different_finder_receiver CHECK ((finderid <> receiverid)),
    CONSTRAINT chk_transaction_different_posts CHECK ((lost_postid <> found_postid)),
    CONSTRAINT chk_transaction_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: completedtransactions_transactionid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.completedtransactions ALTER COLUMN transactionid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.completedtransactions_transactionid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: conversationparticipants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversationparticipants (
    conpid bigint NOT NULL,
    conversationid bigint NOT NULL,
    userid bigint NOT NULL,
    joined_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    hidden_at timestamp without time zone,
    last_seen_at timestamp without time zone,
    visible_from timestamp without time zone,
    deleted_at timestamp without time zone
);


--
-- Name: conversationparticipants_conpid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.conversationparticipants ALTER COLUMN conpid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.conversationparticipants_conpid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    conversationid bigint NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    last_message_at timestamp without time zone
);


--
-- Name: conversations_conversationid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.conversations ALTER COLUMN conversationid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.conversations_conversationid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: email_verifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_verifications (
    emailverificationid bigint CONSTRAINT email_verifications_id_not_null NOT NULL,
    user_id bigint NOT NULL,
    otp_hash character varying(255) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    last_sent_at timestamp without time zone NOT NULL,
    verified boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    verification_token_hash character varying(255),
    verification_token_expires_at timestamp without time zone,
    CONSTRAINT chk_otp_attempts CHECK ((attempts >= 0))
);


--
-- Name: email_verifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.email_verifications ALTER COLUMN emailverificationid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.email_verifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: likes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.likes (
    likeid bigint NOT NULL,
    userid bigint NOT NULL,
    postid bigint NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: likes_likeid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.likes ALTER COLUMN likeid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.likes_likeid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: locations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations (
    locationid bigint NOT NULL,
    governorate character varying(100) NOT NULL,
    city character varying(100) NOT NULL,
    street character varying(255)
);


--
-- Name: locations_locationid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.locations ALTER COLUMN locationid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.locations_locationid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    messageid bigint NOT NULL,
    conversationid bigint NOT NULL,
    senderid bigint NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    edited_at timestamp without time zone,
    deleted_at timestamp without time zone
);


--
-- Name: messages_messageid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.messages ALTER COLUMN messageid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.messages_messageid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: normalusers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.normalusers (
    userid bigint NOT NULL,
    user_name character varying(100) NOT NULL,
    email character varying(200) NOT NULL,
    password_hash character varying(200) NOT NULL,
    phone_num character varying(20),
    date_of_birth date,
    governorate character varying(100),
    profile_image text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    email_verified boolean DEFAULT false NOT NULL,
    account_status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL
);


--
-- Name: normalusers_userid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.normalusers ALTER COLUMN userid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.normalusers_userid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    notificationid bigint NOT NULL,
    userid bigint NOT NULL,
    postid bigint,
    type character varying(30) NOT NULL,
    content text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_notification_type CHECK (((type)::text = ANY ((ARRAY['AI_MATCH'::character varying, 'NEW_MESSAGE'::character varying, 'POST_UPDATE'::character varying, 'GENERAL'::character varying])::text[])))
);


--
-- Name: notifications_notificationid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.notifications ALTER COLUMN notificationid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.notifications_notificationid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.posts (
    postid bigint NOT NULL,
    ownerid bigint NOT NULL,
    type character varying(10) NOT NULL,
    title character varying(150) NOT NULL,
    description text,
    post_date date NOT NULL,
    categoryid bigint NOT NULL,
    locationid bigint NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    image_reference text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_post_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'PUBLISHED'::character varying, 'MATCHED'::character varying, 'COMPLETED'::character varying])::text[]))),
    CONSTRAINT chk_post_type CHECK (((type)::text = ANY ((ARRAY['LOST'::character varying, 'FOUND'::character varying])::text[])))
);


--
-- Name: posts_postid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.posts ALTER COLUMN postid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.posts_postid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reports (
    reportid bigint NOT NULL,
    reporterid bigint NOT NULL,
    reported_postid bigint,
    reason character varying(255) NOT NULL,
    description text,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    reviewed_by_adminid bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    reviewed_at timestamp without time zone,
    reported_userid bigint,
    CONSTRAINT chk_report_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'UNDER_REVIEW'::character varying, 'RESOLVED'::character varying, 'REJECTED'::character varying])::text[]))),
    CONSTRAINT chk_report_target CHECK ((((reported_postid IS NOT NULL) AND (reported_userid IS NULL)) OR ((reported_postid IS NULL) AND (reported_userid IS NOT NULL))))
);


--
-- Name: reports_reportid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.reports ALTER COLUMN reportid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.reports_reportid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: adminpermissions adminpermissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.adminpermissions
    ADD CONSTRAINT adminpermissions_pkey PRIMARY KEY (permissionid);


--
-- Name: admins admins_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_email_key UNIQUE (email);


--
-- Name: admins admins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (adminid);


--
-- Name: aimatches aimatches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aimatches
    ADD CONSTRAINT aimatches_pkey PRIMARY KEY (matchid);


--
-- Name: categories categories_category_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_category_name_key UNIQUE (category_name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (categoryid);


--
-- Name: completedtransactions completedtransactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.completedtransactions
    ADD CONSTRAINT completedtransactions_pkey PRIMARY KEY (transactionid);


--
-- Name: conversationparticipants conversationparticipants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversationparticipants
    ADD CONSTRAINT conversationparticipants_pkey PRIMARY KEY (conpid);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (conversationid);


--
-- Name: email_verifications email_verifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_verifications
    ADD CONSTRAINT email_verifications_pkey PRIMARY KEY (emailverificationid);


--
-- Name: email_verifications email_verifications_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_verifications
    ADD CONSTRAINT email_verifications_user_id_key UNIQUE (user_id);


--
-- Name: likes likes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.likes
    ADD CONSTRAINT likes_pkey PRIMARY KEY (likeid);


--
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (locationid);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (messageid);


--
-- Name: normalusers normalusers_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.normalusers
    ADD CONSTRAINT normalusers_email_key UNIQUE (email);


--
-- Name: normalusers normalusers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.normalusers
    ADD CONSTRAINT normalusers_pkey PRIMARY KEY (userid);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (notificationid);


--
-- Name: posts posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_pkey PRIMARY KEY (postid);


--
-- Name: reports reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_pkey PRIMARY KEY (reportid);


--
-- Name: adminpermissions uq_admin_permission; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.adminpermissions
    ADD CONSTRAINT uq_admin_permission UNIQUE (adminid, permission_name);


--
-- Name: conversationparticipants uq_conversation_user; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversationparticipants
    ADD CONSTRAINT uq_conversation_user UNIQUE (conversationid, userid);


--
-- Name: aimatches uq_lost_found_match; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aimatches
    ADD CONSTRAINT uq_lost_found_match UNIQUE (lost_postid, found_postid);


--
-- Name: likes uq_user_post_like; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.likes
    ADD CONSTRAINT uq_user_post_like UNIQUE (userid, postid);


--
-- Name: idx_aimatches_found_post; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aimatches_found_post ON public.aimatches USING btree (found_postid);


--
-- Name: idx_likes_post; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_likes_post ON public.likes USING btree (postid);


--
-- Name: idx_messages_conversation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messages_conversation ON public.messages USING btree (conversationid);


--
-- Name: idx_messages_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messages_sender ON public.messages USING btree (senderid);


--
-- Name: idx_notifications_post; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_post ON public.notifications USING btree (postid);


--
-- Name: idx_notifications_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user ON public.notifications USING btree (userid);


--
-- Name: idx_participants_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_participants_user ON public.conversationparticipants USING btree (userid);


--
-- Name: idx_posts_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_posts_category ON public.posts USING btree (categoryid);


--
-- Name: idx_posts_location; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_posts_location ON public.posts USING btree (locationid);


--
-- Name: idx_posts_owner; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_posts_owner ON public.posts USING btree (ownerid);


--
-- Name: idx_reports_admin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reports_admin ON public.reports USING btree (reviewed_by_adminid);


--
-- Name: idx_reports_post; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reports_post ON public.reports USING btree (reported_postid);


--
-- Name: idx_reports_reporter; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reports_reporter ON public.reports USING btree (reporterid);


--
-- Name: uq_active_found_transaction; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_active_found_transaction ON public.completedtransactions USING btree (found_postid) WHERE ((status)::text = 'PENDING'::text);


--
-- Name: uq_active_lost_transaction; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_active_lost_transaction ON public.completedtransactions USING btree (lost_postid) WHERE ((status)::text = 'PENDING'::text);


--
-- Name: conversationparticipants trg_private_chat_limit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_private_chat_limit BEFORE INSERT OR UPDATE OF conversationid ON public.conversationparticipants FOR EACH ROW EXECUTE FUNCTION public.enforce_private_chat_limit();


--
-- Name: aimatches trg_validate_ai_match_posts; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validate_ai_match_posts BEFORE INSERT OR UPDATE ON public.aimatches FOR EACH ROW EXECUTE FUNCTION public.validate_ai_match_posts();


--
-- Name: messages trg_validate_message_sender; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validate_message_sender BEFORE INSERT OR UPDATE OF conversationid, senderid ON public.messages FOR EACH ROW EXECUTE FUNCTION public.validate_message_sender();


--
-- Name: completedtransactions trg_validate_transaction_owners; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validate_transaction_owners BEFORE INSERT OR UPDATE ON public.completedtransactions FOR EACH ROW EXECUTE FUNCTION public.validate_transaction_owners();


--
-- Name: adminpermissions fk_admin_permissions; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.adminpermissions
    ADD CONSTRAINT fk_admin_permissions FOREIGN KEY (adminid) REFERENCES public.admins(adminid) ON DELETE CASCADE;


--
-- Name: email_verifications fk_email_verification_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_verifications
    ADD CONSTRAINT fk_email_verification_user FOREIGN KEY (user_id) REFERENCES public.normalusers(userid) ON DELETE CASCADE;


--
-- Name: likes fk_like_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.likes
    ADD CONSTRAINT fk_like_post FOREIGN KEY (postid) REFERENCES public.posts(postid) ON DELETE CASCADE;


--
-- Name: likes fk_like_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.likes
    ADD CONSTRAINT fk_like_user FOREIGN KEY (userid) REFERENCES public.normalusers(userid) ON DELETE CASCADE;


--
-- Name: aimatches fk_match_found_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aimatches
    ADD CONSTRAINT fk_match_found_post FOREIGN KEY (found_postid) REFERENCES public.posts(postid);


--
-- Name: aimatches fk_match_lost_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aimatches
    ADD CONSTRAINT fk_match_lost_post FOREIGN KEY (lost_postid) REFERENCES public.posts(postid);


--
-- Name: messages fk_message_conversation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fk_message_conversation FOREIGN KEY (conversationid) REFERENCES public.conversations(conversationid) ON DELETE CASCADE;


--
-- Name: messages fk_message_sender; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fk_message_sender FOREIGN KEY (senderid) REFERENCES public.normalusers(userid) ON DELETE CASCADE;


--
-- Name: notifications fk_notification_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notification_post FOREIGN KEY (postid) REFERENCES public.posts(postid) ON DELETE SET NULL;


--
-- Name: notifications fk_notification_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notification_user FOREIGN KEY (userid) REFERENCES public.normalusers(userid) ON DELETE CASCADE;


--
-- Name: conversationparticipants fk_participant_conversation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversationparticipants
    ADD CONSTRAINT fk_participant_conversation FOREIGN KEY (conversationid) REFERENCES public.conversations(conversationid) ON DELETE CASCADE;


--
-- Name: conversationparticipants fk_participant_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversationparticipants
    ADD CONSTRAINT fk_participant_user FOREIGN KEY (userid) REFERENCES public.normalusers(userid) ON DELETE CASCADE;


--
-- Name: posts fk_post_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT fk_post_category FOREIGN KEY (categoryid) REFERENCES public.categories(categoryid);


--
-- Name: posts fk_post_location; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT fk_post_location FOREIGN KEY (locationid) REFERENCES public.locations(locationid);


--
-- Name: posts fk_post_owner; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT fk_post_owner FOREIGN KEY (ownerid) REFERENCES public.normalusers(userid);


--
-- Name: reports fk_report_admin; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT fk_report_admin FOREIGN KEY (reviewed_by_adminid) REFERENCES public.admins(adminid);


--
-- Name: reports fk_report_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT fk_report_post FOREIGN KEY (reported_postid) REFERENCES public.posts(postid);


--
-- Name: reports fk_report_reporter; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT fk_report_reporter FOREIGN KEY (reporterid) REFERENCES public.normalusers(userid);


--
-- Name: reports fk_report_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT fk_report_user FOREIGN KEY (reported_userid) REFERENCES public.normalusers(userid);


--
-- Name: completedtransactions fk_transaction_finder; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.completedtransactions
    ADD CONSTRAINT fk_transaction_finder FOREIGN KEY (finderid) REFERENCES public.normalusers(userid);


--
-- Name: completedtransactions fk_transaction_found_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.completedtransactions
    ADD CONSTRAINT fk_transaction_found_post FOREIGN KEY (found_postid) REFERENCES public.posts(postid);


--
-- Name: completedtransactions fk_transaction_lost_post; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.completedtransactions
    ADD CONSTRAINT fk_transaction_lost_post FOREIGN KEY (lost_postid) REFERENCES public.posts(postid);


--
-- Name: completedtransactions fk_transaction_receiver; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.completedtransactions
    ADD CONSTRAINT fk_transaction_receiver FOREIGN KEY (receiverid) REFERENCES public.normalusers(userid);


--
-- PostgreSQL database dump complete
--

\unrestrict GIf2aFXcWyPZg4boXEEc0SkdvYh1MVkjZHmZDaz1w2ogTBXuTf8X22ZzAcxVCCm

