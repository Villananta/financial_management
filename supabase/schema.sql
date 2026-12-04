-- Complete Supabase Backend Schema (Personal Finance Management)

-- 1. Trigger helper untuk updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Tabel Dompet (Wallets)
CREATE TABLE wallets (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL DEFAULT auth.uid(),
  name TEXT NOT NULL,
  type TEXT CHECK (type IN ('cash', 'bank', 'ewallet')) NOT NULL DEFAULT 'cash',
  initial_balance NUMERIC(15, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER set_wallets_updated_at
BEFORE UPDATE ON wallets
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 3. Tabel Kategori (Categories)
CREATE TABLE categories (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL DEFAULT auth.uid(),
  name TEXT NOT NULL,
  type TEXT CHECK (type IN ('income', 'expense')) NOT NULL,
  icon TEXT DEFAULT 'category',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4. Tabel Transaksi (Transactions)
-- Gunakan ON DELETE RESTRICT pada wallet_id & target_wallet_id agar dompet
-- yang masih memiliki riwayat transaksi tidak bisa dihapus (menghindari
-- konflik dengan check_transfer_wallets serta perubahan saldo dompet lawan).
CREATE TABLE transactions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL DEFAULT auth.uid(),
  wallet_id UUID REFERENCES wallets(id) ON DELETE RESTRICT NOT NULL,
  target_wallet_id UUID REFERENCES wallets(id) ON DELETE RESTRICT,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  type TEXT CHECK (type IN ('income', 'expense', 'transfer')) NOT NULL,
  amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
  note TEXT,
  transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  CONSTRAINT check_transfer_wallets CHECK (
    (type = 'transfer' AND target_wallet_id IS NOT NULL AND target_wallet_id <> wallet_id)
    OR
    (type IN ('income', 'expense') AND target_wallet_id IS NULL)
  )
);

CREATE TRIGGER set_transactions_updated_at
BEFORE UPDATE ON transactions
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 5. Indexing
CREATE INDEX idx_transactions_user_date ON transactions (user_id, transaction_date DESC);
CREATE INDEX idx_transactions_wallet ON transactions (wallet_id);
CREATE INDEX idx_transactions_target_wallet ON transactions (target_wallet_id);

-- 6. Row Level Security (RLS)
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User manages own wallets" ON wallets
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "User manages own categories" ON categories
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "User manages own transactions" ON transactions
  FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (SELECT 1 FROM wallets w WHERE w.id = wallet_id AND w.user_id = auth.uid())
    AND (target_wallet_id IS NULL OR EXISTS (SELECT 1 FROM wallets w WHERE w.id = target_wallet_id AND w.user_id = auth.uid()))
    AND (category_id IS NULL OR EXISTS (SELECT 1 FROM categories c WHERE c.id = category_id AND c.user_id = auth.uid()))
  );

-- 7. View Saldo Dompet
CREATE OR REPLACE VIEW wallet_balances
WITH (security_invoker = true) AS
SELECT
  w.id,
  w.user_id,
  w.name,
  w.type,
  w.initial_balance,
  (
    w.initial_balance
    + COALESCE((
        SELECT SUM(t.amount) FROM transactions t
        WHERE t.wallet_id = w.id AND t.type = 'income'
      ), 0)
    + COALESCE((
        SELECT SUM(t.amount) FROM transactions t
        WHERE t.target_wallet_id = w.id AND t.type = 'transfer'
      ), 0)
    - COALESCE((
        SELECT SUM(t.amount) FROM transactions t
        WHERE t.wallet_id = w.id AND t.type = 'expense'
      ), 0)
    - COALESCE((
        SELECT SUM(t.amount) FROM transactions t
        WHERE t.wallet_id = w.id AND t.type = 'transfer'
      ), 0)
  ) AS current_balance
FROM wallets w;

-- 8. RPC Ringkasan Bulanan (menggunakan rentang tanggal agar index terpakai)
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
