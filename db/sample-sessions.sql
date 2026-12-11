-- Sessões e pagamentos de exemplo.
-- Roda depois de db/seed-users.sh: os INSERT dependem dos usuários iniciais.

INSERT INTO parking_sessions (plate, spot_id, pricing_plan_id, operator_id, entry_time, status)
SELECT
    'ABC-1234',
    s.id,
    p.id,
    u.id,
    NOW() - INTERVAL '2 hours',
    'active'
FROM parking_spots s, pricing_plans p, users u
WHERE s.spot_number = 'A01' AND p.name = 'Carro - Padrão' AND u.email = 'joao@parkingsystem.com'
ON CONFLICT DO NOTHING;

INSERT INTO parking_sessions (plate, spot_id, pricing_plan_id, operator_id, entry_time, status)
SELECT
    'XYZ-5678',
    s.id,
    p.id,
    u.id,
    NOW() - INTERVAL '45 minutes',
    'active'
FROM parking_spots s, pricing_plans p, users u
WHERE s.spot_number = 'A06' AND p.name = 'Moto - Padrão' AND u.email = 'joao@parkingsystem.com'
ON CONFLICT DO NOTHING;

-- Só marca ocupada a vaga que recebeu sessão ativa.
UPDATE parking_spots SET status = 'occupied'
WHERE spot_number IN ('A01', 'A06')
  AND EXISTS (
    SELECT 1
    FROM parking_sessions ps
    JOIN parking_spots s ON s.id = ps.spot_id
    WHERE s.spot_number = parking_spots.spot_number
      AND ps.status = 'active'
  );

INSERT INTO parking_sessions (plate, spot_id, pricing_plan_id, operator_id, entry_time, exit_time, duration_minutes, calculated_price, final_price, status)
SELECT
    'DEF-9012', s.id, p.id, u.id,
    NOW() - INTERVAL '1 day',
    NOW() - INTERVAL '23 hours',
    60, 8.00, 8.00, 'completed'
FROM parking_spots s, pricing_plans p, users u
WHERE s.spot_number = 'A07' AND p.name = 'Carro - Padrão' AND u.email = 'admin@parkingsystem.com'
ON CONFLICT DO NOTHING;

INSERT INTO payments (session_id, payment_method, amount, status, payment_time)
SELECT ps.id, 'credit_card', 8.00, 'approved', NOW() - INTERVAL '23 hours'
FROM parking_sessions ps WHERE ps.plate = 'DEF-9012' AND ps.status = 'completed'
LIMIT 1
ON CONFLICT DO NOTHING;
