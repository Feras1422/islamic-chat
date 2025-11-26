-- ============================================================
-- AUTOMATIC DELIVERED ANSWERS TRIGGER
-- ============================================================
-- This trigger automatically creates delivered_answers entries
-- and updates pending_questions status when a scholar submits an answer
-- ============================================================

-- 1️⃣ Function to automatically create delivered answer and update status
CREATE OR REPLACE FUNCTION public.handle_scholar_answer()
RETURNS TRIGGER AS $$
DECLARE
  v_user_email TEXT;
  v_question TEXT;
BEGIN
  -- Get the question details from pending_questions
  SELECT user_email, question
  INTO v_user_email, v_question
  FROM public.pending_questions
  WHERE id = NEW.pending_id;
  
  -- Only proceed if we found the question
  IF v_user_email IS NOT NULL AND v_question IS NOT NULL THEN
    -- Insert into delivered_answers (only if doesn't already exist for this pending_id)
    INSERT INTO public.delivered_answers (
      user_email,
      pending_id,
      question,
      answer,
      scholar_email,
      created_at
    )
    SELECT
      v_user_email,
      NEW.pending_id,
      v_question,
      NEW.answer,
      NEW.scholar_email,
      NOW()
    WHERE NOT EXISTS (
      SELECT 1 FROM public.delivered_answers 
      WHERE pending_id = NEW.pending_id 
        AND scholar_email = NEW.scholar_email
    ); -- Prevent duplicates for same pending_id and scholar
    
    -- Update pending_questions status to 'answered'
    UPDATE public.pending_questions
    SET status = 'answered'
    WHERE id = NEW.pending_id
      AND status != 'answered'; -- Only update if not already answered
    
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2️⃣ Trigger: Run automatically when a scholar submits an answer
DROP TRIGGER IF EXISTS trg_handle_scholar_answer ON public.scholar_answers;

CREATE TRIGGER trg_handle_scholar_answer
  AFTER INSERT ON public.scholar_answers
  FOR EACH ROW
  WHEN (NEW.answer IS NOT NULL AND NEW.answer != '')
  EXECUTE FUNCTION public.handle_scholar_answer();

-- 3️⃣ Grant necessary permissions (if using RLS)
-- Make sure the service role or authenticated users can execute the function
GRANT EXECUTE ON FUNCTION public.handle_scholar_answer() TO authenticated;
GRANT EXECUTE ON FUNCTION public.handle_scholar_answer() TO service_role;

-- ============================================================
-- VERIFICATION QUERIES (optional - run these to test)
-- ============================================================
-- Check if trigger exists:
-- SELECT trigger_name, event_manipulation, event_object_table 
-- FROM information_schema.triggers 
-- WHERE trigger_name = 'trg_handle_scholar_answer';
--
-- Test by inserting a scholar answer:
-- INSERT INTO scholar_answers (pending_id, scholar_email, answer)
-- VALUES (1, 'scholar@example.com', 'Test answer');
--
-- Verify delivered_answers was created:
-- SELECT * FROM delivered_answers WHERE pending_id = 1;
--
-- Verify pending_questions status was updated:
-- SELECT * FROM pending_questions WHERE id = 1;

