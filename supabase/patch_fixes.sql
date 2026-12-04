-- Jalankan script ini di Supabase SQL Editor jika tabel, RLS, view, dan RPC awal sudah terlanjur dibuat.

-- 1. Ubah FK wallet_id & target_wallet_id menjadi ON DELETE RESTRICT
ALTER TABLE transactions
  DROP CONSTRAINT IF EXISTS transactions_wallet_id_fkey,
  DROP CONSTRAINT IF EXISTS transactions_target_wallet_id_fkey;

ALTER TABLE transactions
  ADD CONSTRAINT transactions_wallet_id_fkey
    FOREIGN KEY (wallet_id) REFERENCES wallets(id) ON DELETE RESTRICT,
  ADD CONSTRAINT transactions_target_wallet_id_fkey
    FOREIGN KEY (target_wallet_id) REFERENCES wallets(id) ON DELETE RESTRICT;

-- 2. Perketat RLS transactions agar wallet_id, target_wallet_id, & category_id wajib milik auth.uid()
DROP POLICY IF EXISTS "User manages own transactions" ON transactions;

CREATE POLICY "User manages own transactions" ON transactions
  FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (SELECT 1 FROM wallets w WHERE w.id = wallet_id AND w.user_id = auth.uid())
    AND (target_wallet_id IS NULL OR EXISTS (SELECT 1 FROM wallets w WHERE w.id = target_wallet_id AND w.user_id = auth.uid()))
    AND (category_id IS NULL OR EXISTS (SELECT 1 FROM categories c WHERE c.id = category_id AND c.user_id = auth.uid()))
  );

-- 3. Optimasi index range & validasi tanggal pada get_monthly_summary
CREATE OR REPLACE FUNCTION get_monthly_summary(p_year INT, p_month INT)
RETURNS TABLE (
  total_income NUMERIC,
  total_expense NUMERIC,
  net_cashflow NUMERIC
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
  v_start DATE := make_date(p_year, p_month, 1);
  v_end   DATE := (v_start + INTERVAL '1 month')::date;
BEGIN
  RETURN QUERY
  SELECT
    COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
    COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense,
    COALESCE(SUM(CASE WHEN type = 'income' THEN amount WHEN type = 'expense' THEN -amount ELSE 0 END), 0) AS net_cashflow
  FROM transactions
  WHERE user_id = auth.uid()
    AND transaction_date >= v_start
    AND transaction_date < v_end;
END;
$$;
