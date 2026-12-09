-- Chess Tutor: per-user learning progress, protected by row level security.
-- Apply with the Supabase SQL editor or `supabase db push`.

CREATE TABLE IF NOT EXISTS public.progress (
    user_id      uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
    lessons_done text[]      NOT NULL DEFAULT '{}',
    puzzles_done text[]      NOT NULL DEFAULT '{}',
    rush_best    integer     NOT NULL DEFAULT 0 CHECK (rush_best >= 0),
    updated_at   timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.progress ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS progress_select_own ON public.progress;
DROP POLICY IF EXISTS progress_insert_own ON public.progress;
DROP POLICY IF EXISTS progress_update_own ON public.progress;
DROP POLICY IF EXISTS progress_delete_own ON public.progress;

CREATE POLICY progress_select_own ON public.progress FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY progress_insert_own ON public.progress FOR INSERT TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY progress_update_own ON public.progress FOR UPDATE TO authenticated
    USING ((SELECT auth.uid()) = user_id) WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY progress_delete_own ON public.progress FOR DELETE TO authenticated
    USING ((SELECT auth.uid()) = user_id);

CREATE OR REPLACE FUNCTION public.touch_updated_at() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS progress_touch ON public.progress;
CREATE TRIGGER progress_touch BEFORE UPDATE ON public.progress
    FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();

-- In-app account deletion (required by App Store rules for apps with sign-up).
-- Deleting the auth user cascades to public.progress.
CREATE OR REPLACE FUNCTION public.delete_my_account() RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = '' AS $$
    DELETE FROM auth.users WHERE id = auth.uid();
$$;

REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;

-- Rollback:
--   DROP FUNCTION IF EXISTS public.delete_my_account();
--   DROP TABLE IF EXISTS public.progress;
--   DROP FUNCTION IF EXISTS public.touch_updated_at();
