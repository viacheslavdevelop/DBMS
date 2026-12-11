-- =============================================================================
-- 12. Проверка ограничений ссылочной и семантической целостности (рис. 3)
-- РГР по СУБД, вариант 17. База данных oil_depot_db (PostgreSQL)
-- =============================================================================
-- Примечание: запросы 1–3 намеренно нарушают ограничения целостности и должны
-- завершаться ошибкой (ERROR), не изменяя эталонные 127 записей.
-- Запускать без ON_ERROR_STOP=1 в psql или по одному запросу в pgAdmin Query Tool:
--     psql -d oil_depot_db -f 12_integrity_checks.sql
-- =============================================================================

-- Сводка ограничений из системного каталога pg_constraint
SELECT conrelid::regclass::text AS table_name,
       COUNT(*) FILTER (WHERE contype = 'p') AS pk,
       COUNT(*) FILTER (WHERE contype = 'f') AS fk,
       COUNT(*) FILTER (WHERE contype = 'u') AS uq,
       COUNT(*) FILTER (WHERE contype = 'c') AS chk
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
  AND contype IN ('p', 'f', 'u', 'c')
GROUP BY conrelid
ORDER BY table_name;

-- 1. Нарушение ссылочной целостности (FOREIGN KEY fuel_id=999)
INSERT INTO storage_tanks (
    tank_code, fuel_id, tank_type, max_capacity_m3,
    min_reserve_tons, current_stock_tons, status, last_calibration_date
)
VALUES ('РВС-99', 999, 'РВС', 1000.000, 100.000, 0.000, 'Активен', '2025-10-01');

-- 2. Нарушение бизнес-правила триггером (операция с резервуаром в статусе 'Ремонт')
INSERT INTO stock_operations (
    operation_type, tank_id, counterparty_id, employee_id,
    volume_m3, measured_density, measured_temp_c, mass_tons, unit_price, document_number
)
VALUES ('Приход', 14, 1, 7, 100.000, 0.9450, 10.00, 94.500, 34200.00, 'ТЕСТ-001');

-- 3. Нарушение семантической целостности (CHECK для ИНН)
INSERT INTO counterparties (company_name, inn, cp_type, region, contact_phone)
VALUES ('Тест Ойл', '12345', 'Поставщик', 'Омская область', '+7 000');
