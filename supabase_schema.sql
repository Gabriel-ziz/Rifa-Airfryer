-- ============================================================
-- BANCO DE DADOS: RIFA AIR FRYER - 3º ANO E.E. AUGUSTO DE LIMA
-- Schema completo para Supabase (PostgreSQL)
-- ============================================================

-- Extensão UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. TABELA DE CONFIGURAÇÕES GERAIS DA CAMPANHA
CREATE TABLE IF NOT EXISTS public.settings (
    id TEXT PRIMARY KEY DEFAULT 'general',
    pix_key TEXT NOT NULL DEFAULT '',
    pix_name TEXT NOT NULL DEFAULT '',
    pix_type TEXT NOT NULL DEFAULT 'aleatoria', -- 'cpf', 'cnpj', 'telefone', 'email', 'aleatoria'
    pix_instructions TEXT DEFAULT 'Após enviar o Pix, informe seus dados no formulário e baixe seu comprovante.',
    admin_email TEXT NOT NULL DEFAULT 'terceirao.augustodelima@gmail.com',
    reservation_timeout_minutes INTEGER NOT NULL DEFAULT 20,
    ticket_price NUMERIC(10, 2) NOT NULL DEFAULT 5.00,
    sales_paused BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Garantir coluna sales_paused caso a tabela já exista
ALTER TABLE public.settings ADD COLUMN IF NOT EXISTS sales_paused BOOLEAN NOT NULL DEFAULT FALSE;

-- Inserir configuração padrão caso não exista
INSERT INTO public.settings (id, pix_key, pix_name, pix_type, pix_instructions, admin_email, reservation_timeout_minutes, ticket_price)
VALUES (
    'general',
    'EXEMPLO-CHAVE-PIX-CONFIGURAR-NO-PAINEL',
    'Comissão 3º Ano E.E. Augusto de Lima',
    'aleatoria',
    'Atenção: Configure a chave Pix real no painel administrativo antes de receber pagamentos.',
    'terceirao.augustodelima@gmail.com',
    20,
    5.00
) ON CONFLICT (id) DO NOTHING;

-- 2. TABELA DE PARTICIPANTES / TICKETS DE COMPRA
CREATE TABLE IF NOT EXISTS public.participants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code TEXT UNIQUE NOT NULL, -- Ex: 'AL3-A8F2E4'
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    numbers INTEGER[] NOT NULL,
    numbers_count INTEGER NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    payment_status TEXT NOT NULL DEFAULT 'aguardando', -- 'aguardando', 'confirmado', 'cancelado'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    confirmed_at TIMESTAMP WITH TIME ZONE,
    pix_informed_at TIMESTAMP WITH TIME ZONE
);

-- Índices para busca rápida
CREATE INDEX IF NOT EXISTS idx_participants_phone ON public.participants(phone);
CREATE INDEX IF NOT EXISTS idx_participants_code ON public.participants(code);
CREATE INDEX IF NOT EXISTS idx_participants_status ON public.participants(payment_status);

-- 3. TABELA DOS NÚMEROS DA RIFA (001 a 1200)
CREATE TABLE IF NOT EXISTS public.raffle_numbers (
    number INTEGER PRIMARY KEY, -- 1 a 1200
    formatted TEXT NOT NULL,    -- '001', '042', '1200'
    status TEXT NOT NULL DEFAULT 'disponivel', -- 'disponivel', 'reservado', 'pago'
    participant_id UUID REFERENCES public.participants(id) ON DELETE SET NULL,
    reserved_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX IF NOT EXISTS idx_raffle_numbers_status ON public.raffle_numbers(status);
CREATE INDEX IF NOT EXISTS idx_raffle_numbers_participant ON public.raffle_numbers(participant_id);

-- Povoar automaticamente a tabela com os números de 1 até 1200
INSERT INTO public.raffle_numbers (number, formatted, status)
SELECT 
    i AS number,
    LPAD(i::TEXT, 3, '0') AS formatted,
    'disponivel' AS status
FROM generate_series(1, 1200) AS i
ON CONFLICT (number) DO NOTHING;

-- 4. TABELA DE HISTÓRICO DE SORTEIOS
CREATE TABLE IF NOT EXISTS public.draws (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    winning_number INTEGER NOT NULL,
    winning_formatted TEXT NOT NULL,
    winner_name TEXT NOT NULL,
    winner_phone TEXT NOT NULL,
    participant_id UUID REFERENCES public.participants(id),
    drawn_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    total_eligible_numbers INTEGER NOT NULL,
    notes TEXT
);

-- 5. POLÍTICAS DE SEGURANÇA (RLS - Row Level Security)
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.raffle_numbers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.draws ENABLE ROW LEVEL SECURITY;

-- Remover políticas antigas caso o script seja reexecutado
DROP POLICY IF EXISTS "Leitura pública de configurações" ON public.settings;
DROP POLICY IF EXISTS "Leitura pública da grade de números" ON public.raffle_numbers;
DROP POLICY IF EXISTS "Leitura pública dos sorteios" ON public.draws;
DROP POLICY IF EXISTS "Criação pública de participante" ON public.participants;
DROP POLICY IF EXISTS "Consulta de bilhete por código ou telefone" ON public.participants;
DROP POLICY IF EXISTS "Atualização pública de números para reserva" ON public.raffle_numbers;
DROP POLICY IF EXISTS "Admin controle total settings" ON public.settings;
DROP POLICY IF EXISTS "Admin controle total participants" ON public.participants;
DROP POLICY IF EXISTS "Admin controle total raffle_numbers" ON public.raffle_numbers;
DROP POLICY IF EXISTS "Admin controle total draws" ON public.draws;
DROP POLICY IF EXISTS "Acesso completo settings" ON public.settings;
DROP POLICY IF EXISTS "Acesso completo participants" ON public.participants;
DROP POLICY IF EXISTS "Acesso completo raffle_numbers" ON public.raffle_numbers;
DROP POLICY IF EXISTS "Acesso completo draws" ON public.draws;

-- Políticas compatíveis com o site estático (landing page + painel admin)
CREATE POLICY "Acesso completo settings" ON public.settings
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Acesso completo participants" ON public.participants
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Acesso completo raffle_numbers" ON public.raffle_numbers
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Acesso completo draws" ON public.draws
    FOR ALL USING (true) WITH CHECK (true);

-- 6. FUNÇÃO RPC PARA EXPIRAR RESERVAS AUTOMATICAMENTE
CREATE OR REPLACE FUNCTION public.clean_expired_reservations()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    timeout_mins INTEGER;
    expired_count INTEGER;
BEGIN
    SELECT reservation_timeout_minutes INTO timeout_mins FROM public.settings WHERE id = 'general';
    IF timeout_mins IS NULL THEN
        timeout_mins := 20;
    END IF;

    -- Atualiza participantes com pagamento pendente expirado
    UPDATE public.participants p
    SET payment_status = 'cancelado'
    WHERE p.payment_status = 'aguardando'
      AND p.created_at < (NOW() - (timeout_mins || ' minutes')::INTERVAL);

    -- Libera os números que estavam apenas reservados e expiraram
    WITH released AS (
        UPDATE public.raffle_numbers rn
        SET status = 'disponivel',
            participant_id = NULL,
            reserved_at = NULL
        WHERE rn.status = 'reservado'
          AND rn.reserved_at < (NOW() - (timeout_mins || ' minutes')::INTERVAL)
        RETURNING rn.number
    )
    SELECT COUNT(*) INTO expired_count FROM released;

    RETURN expired_count;
END;
$$;

-- 7. GARANTIR PERMISSÕES DE API E RECARREGAR CACHE DO POSTGREST
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.settings TO anon, authenticated;
GRANT ALL ON TABLE public.participants TO anon, authenticated;
GRANT ALL ON TABLE public.raffle_numbers TO anon, authenticated;
GRANT ALL ON TABLE public.draws TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.clean_expired_reservations() TO anon, authenticated;

NOTIFY pgrst, 'reload schema';
