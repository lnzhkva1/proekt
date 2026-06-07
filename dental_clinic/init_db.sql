-- ============================================================
-- 0. Выбираем базу данных (замените на вашу)
-- ============================================================
USE `ваш_логин$имя_базы`;

-- ============================================================
-- 1. Создаём таблицы (IF NOT EXISTS)
-- ============================================================
CREATE TABLE IF NOT EXISTS departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    head_id INT NULL
);

CREATE TABLE IF NOT EXISTS doctors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    room VARCHAR(20),
    department_id INT NOT NULL,
    user_id INT NULL,
    photo VARCHAR(200) NULL,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(200) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    role VARCHAR(20) DEFAULT 'patient',
    doctor_id INT NULL,
    department_id INT NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE SET NULL,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL
);

ALTER TABLE departments ADD CONSTRAINT IF NOT EXISTS fk_departments_head
    FOREIGN KEY (head_id) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE doctors ADD CONSTRAINT IF NOT EXISTS fk_doctors_user
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    day_of_week INT NOT NULL,
    start_time VARCHAR(5) NOT NULL,
    end_time VARCHAR(5) NOT NULL,
    break_start VARCHAR(5) NULL,
    break_end VARCHAR(5) NULL,
    slot_duration INT DEFAULT 30,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS time_slots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    date DATE NOT NULL,
    start_time VARCHAR(5) NOT NULL,
    end_time VARCHAR(5) NOT NULL,
    is_booked BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE,
    UNIQUE KEY unique_slot (doctor_id, date, start_time)
);

CREATE TABLE IF NOT EXISTS appointments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    slot_id INT NOT NULL,
    service VARCHAR(200),
    status VARCHAR(20) DEFAULT 'scheduled',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    actual_wait_time INT NULL,
    FOREIGN KEY (patient_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (slot_id) REFERENCES time_slots(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    doctor_id INT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_approved BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS medical_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    record_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    diagnosis TEXT,
    treatment_plan TEXT,
    prescription TEXT,
    notes TEXT,
    follow_up_date DATE NULL,
    FOREIGN KEY (patient_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- ============================================================
-- 2. Вставка отделений
-- ============================================================
INSERT IGNORE INTO departments (name) VALUES
('Терапия'), ('Хирургия'), ('Ортопедия'), ('Ортодонтия'), ('Детская стоматология');

-- ============================================================
-- 3. Вставка врачей
-- ============================================================
INSERT IGNORE INTO doctors (name, specialty, room, department_id, photo) VALUES
('Петров Иван Петрович', 'Стоматолог-терапевт', '101', 1, 'doctor1.jpg'),
('Смирнова Елена Сергеевна', 'Стоматолог-терапевт', '102', 1, 'doctor2.jpg'),
('Орлов Дмитрий Алексеевич', 'Стоматолог-терапевт', '103', 1, 'doctor3.jpg'),
('Кузнецов Алексей Владимирович', 'Стоматолог-хирург', '201', 2, 'doctor4.jpg'),
('Федорова Мария Игоревна', 'Стоматолог-хирург', '202', 2, 'doctor5.jpg'),
('Васильев Сергей Дмитриевич', 'Стоматолог-ортопед', '301', 3, 'doctor6.jpg'),
('Николаева Ольга Павловна', 'Стоматолог-ортопед', '302', 3, 'doctor7.jpg'),
('Ковалева Анна Андреевна', 'Стоматолог-ортодонт', '401', 4, 'doctor8.jpg'),
('Морозов Павел Евгеньевич', 'Стоматолог-ортодонт', '402', 4, 'doctor9.jpg'),
('Лебедева Татьяна Николаевна', 'Детский стоматолог', '501', 5, 'doctor10.jpg'),
('Григорьева Екатерина Дмитриевна', 'Детский стоматолог', '502', 5, 'doctor11.jpg'),
('Соколов Максим Сергеевич', 'Детский стоматолог', '503', 5, 'doctor12.jpg');

-- ============================================================
-- 4. Вставка пользователей
-- ============================================================
INSERT IGNORE INTO users (email, password, full_name, phone, role, doctor_id, department_id) VALUES
('admin@clinic.ru', 'scrypt:32768:8:1$N9MpeaEirnMAaxED$bd8d77a902b657dbf0c69c1bebba74f5ade31c4d9738ed0256ceebfd3489da3d9049a1fbdf870d4dacaf22f01e4e1b6a848281c0465532b90cac768453dcab58', 'Соколов Алексей Владимирович', '+79990001122', 'admin', NULL, NULL),
('head@clinic.ru', 'scrypt:32768:8:1$uKI8hLqdPnnMf4Yy$7ed87fbb78b81c44b105100c1f1cb5e0a41c074407dfa3991cd71d25c63cbf5e29b047b32b072b8590a270cc5bd61c03e621670ab3a25d014b49831a2e1390c1', 'Иванов Иван Иванович', '+79031234568', 'head', NULL, 1),
('doctor@clinic.ru', 'scrypt:32768:8:1$gKrLkWphlqrjSwSC$74f33eaf4612a330e01579a69131cf44417e98683f1ab4733a55773f95a6507c2396d1f99274f5b58b52ef2591ef5ad2ed5bffce06aa600a32ba06d3778def1a', 'Петров Иван Петрович', '+79031234567', 'doctor', 1, NULL),
('patient@clinic.ru', 'scrypt:32768:8:1$Rsm4E6Ga2vSw9EX1$247d1e605111a1f4d92aeea3f531dc9e9d05fb1b59b3b833c7507db211c3e74d2dee9b040dea4b7d35d31d6bcfb12d822bae4490127053de95cfce7ccf3f3ba9', 'Петрова Анна Сергеевна', '+79161112233', 'patient', NULL, NULL),
('patient2@example.com', 'scrypt:32768:8:1$dummy$dummy', 'Иванов Петр Сидорович', '+79001112233', 'patient', NULL, NULL),
('patient3@example.com', 'scrypt:32768:8:1$dummy$dummy', 'Сидорова Мария Ивановна', '+79002223344', 'patient', NULL, NULL),
('patient4@example.com', 'scrypt:32768:8:1$dummy$dummy', 'Кузнецов Андрей Владимирович', '+79003334455', 'patient', NULL, NULL);

-- ============================================================
-- 5. Назначаем заведующего и привязываем врача
-- ============================================================
UPDATE departments SET head_id = (SELECT id FROM users WHERE email = 'head@clinic.ru') WHERE id = 1;
UPDATE doctors SET user_id = (SELECT id FROM users WHERE email = 'doctor@clinic.ru') WHERE id = 1;

-- ============================================================
-- 6. Вставка расписаний
-- ============================================================
INSERT IGNORE INTO schedules (doctor_id, day_of_week, start_time, end_time, break_start, break_end, slot_duration) VALUES
(1, 0, '09:00', '15:00', '13:00', '14:00', 30),
(1, 2, '09:00', '15:00', '13:00', '14:00', 30),
(1, 4, '09:00', '15:00', '13:00', '14:00', 30),
(2, 1, '10:00', '16:00', '13:00', '14:00', 30),
(2, 3, '10:00', '16:00', '13:00', '14:00', 30),
(4, 0, '09:00', '13:00', NULL, NULL, 60),
(4, 2, '09:00', '13:00', NULL, NULL, 60),
(4, 4, '09:00', '13:00', NULL, NULL, 60),
(6, 1, '10:00', '17:00', '13:00', '14:00', 45),
(6, 3, '10:00', '17:00', '13:00', '14:00', 45),
(8, 0, '12:00', '18:00', '15:00', '16:00', 30),
(8, 2, '12:00', '18:00', '15:00', '16:00', 30),
(10, 1, '09:00', '14:00', NULL, NULL, 40),
(10, 3, '09:00', '14:00', NULL, NULL, 40),
(10, 5, '10:00', '14:00', NULL, NULL, 40);

-- ============================================================
-- 7. Процедура массовой генерации слотов на 30 дней
-- ============================================================
DROP PROCEDURE IF EXISTS generate_mass_slots;
DELIMITER $$
CREATE PROCEDURE generate_mass_slots()
BEGIN
    DECLARE v_doctor_id INT;
    DECLARE v_date DATE;
    DECLARE v_day_of_week INT;
    DECLARE v_start TIME;
    DECLARE v_end TIME;
    DECLARE v_break_start TIME;
    DECLARE v_break_end TIME;
    DECLARE v_duration INT;
    DECLARE v_current TIME;
    DECLARE done INT DEFAULT FALSE;
    DECLARE cur CURSOR FOR
        SELECT d.id, s.day_of_week, s.start_time, s.end_time, s.break_start, s.break_end, s.slot_duration
        FROM doctors d
        JOIN schedules s ON d.id = s.doctor_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_doctor_id, v_day_of_week, v_start, v_end, v_break_start, v_break_end, v_duration;
        IF done THEN LEAVE read_loop; END IF;

        SET v_date = CURDATE();
        WHILE v_date <= CURDATE() + INTERVAL 30 DAY DO
            IF DAYOFWEEK(v_date)-1 = v_day_of_week THEN
                SET v_current = v_start;
                WHILE v_current + INTERVAL v_duration MINUTE <= v_end DO
                    IF v_break_start IS NOT NULL AND v_current >= v_break_start AND v_current < v_break_end THEN
                        SET v_current = v_break_end;
                        ITERATE read_loop;
                    END IF;
                    INSERT IGNORE INTO time_slots (doctor_id, date, start_time, end_time, is_booked)
                    VALUES (v_doctor_id, v_date, v_current, v_current + INTERVAL v_duration MINUTE, FALSE);
                    SET v_current = v_current + INTERVAL v_duration MINUTE;
                END WHILE;
            END IF;
            SET v_date = v_date + INTERVAL 1 DAY;
        END WHILE;
    END LOOP;
    CLOSE cur;
END$$
DELIMITER ;

CALL generate_mass_slots();
DROP PROCEDURE IF EXISTS generate_mass_slots;

-- ============================================================
-- 8. Массовая вставка записей (appointments) – 500 штук
-- ============================================================
INSERT IGNORE INTO appointments (patient_id, slot_id, service, status, actual_wait_time, created_at)
SELECT
    patient_id,
    slot_id,
    service,
    status,
    actual_wait_time,
    created_at
FROM (
    SELECT
        (SELECT id FROM users WHERE role = 'patient' ORDER BY RAND() LIMIT 1) AS patient_id,
        ts.id AS slot_id,
        ELT(FLOOR(1 + RAND() * 5), 'Консультация', 'Лечение кариеса', 'Гигиена', 'Диагностика', 'Пломбирование') AS service,
        ELT(FLOOR(1 + RAND() * 3), 'scheduled', 'completed', 'cancelled') AS status,
        CASE WHEN RAND() > 0.7 THEN FLOOR(RAND() * 30) ELSE NULL END AS actual_wait_time,
        DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND() * 30) DAY) AS created_at
    FROM time_slots ts
    WHERE ts.is_booked = FALSE
      AND ts.date >= CURDATE()
      AND ts.date <= CURDATE() + INTERVAL 30 DAY
    ORDER BY RAND()
    LIMIT 500
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM appointments WHERE slot_id = tmp.slot_id)
LIMIT 500;

-- ============================================================
-- 9. Обновляем флаг is_booked для занятых слотов
-- ============================================================
UPDATE time_slots ts
JOIN appointments a ON ts.id = a.slot_id
SET ts.is_booked = TRUE
WHERE a.status IN ('scheduled', 'completed');

-- ============================================================
-- 10. Добавляем отзывы для врачей (24 шт.)
-- ============================================================
INSERT IGNORE INTO reviews (user_id, doctor_id, rating, comment, is_approved)
SELECT
    u.id,
    d.id,
    FLOOR(1 + RAND()*5),
    CASE FLOOR(1 + RAND()*3)
        WHEN 1 THEN 'Отличный врач, всё понравилось!'
        WHEN 2 THEN 'Профессионал, рекомендую.'
        ELSE 'Внимательный и аккуратный специалист.'
    END,
    TRUE
FROM users u
CROSS JOIN doctors d
WHERE u.role = 'patient'
  AND d.id IN (1,2,3,4,5,6,7,8,9,10,11,12)
LIMIT 24;

-- ============================================================
-- 11. Добавляем медицинские записи для разных пациентов
-- ============================================================
SET @p1 = (SELECT id FROM users WHERE email = 'patient@clinic.ru');
SET @p2 = (SELECT id FROM users WHERE email = 'patient2@example.com');
SET @p3 = (SELECT id FROM users WHERE email = 'patient3@example.com');
SET @p4 = (SELECT id FROM users WHERE email = 'patient4@example.com');

INSERT IGNORE INTO medical_records (patient_id, doctor_id, diagnosis, treatment_plan, prescription, notes, follow_up_date) VALUES
(@p1, 1, 'Средний кариес зуба 3.6', 'Препарирование, пломбирование световым композитом', 'После лечения – гигиена полости рта', 'Пациент жалуется на боль при надкусывании', CURDATE() + INTERVAL 30 DAY),
(@p1, 1, 'Хронический пульпит зуба 2.4', 'Эндодонтическое лечение, коронка', 'Ибупрофен 400 мг при боли', 'Рекомендована ортопантомограмма', CURDATE() + INTERVAL 45 DAY),
(@p1, 2, 'Гингивит', 'Профессиональная чистка, обучение гигиене', 'Хлоргексидин 0.05% полоскания 7 дней', 'Кровоточивость дёсен', CURDATE() + INTERVAL 14 DAY),
(@p1, 4, 'Ретенированный зуб 3.8', 'Плановое удаление под местной анестезией', 'Амоксициллин 500 мг 3р/день 5 дней', 'Послеоперационный отёк в норме', CURDATE() + INTERVAL 10 DAY),
(@p2, 1, 'Глубокая фиссурная кариес 1.6', 'Герметизация фиссур', NULL, 'Профилактика', CURDATE() + INTERVAL 30 DAY),
(@p2, 3, 'Отсутствие зуба 4.5', 'Имплантация с отсроченной нагрузкой', 'Рекомендован КТ', 'Необходима консультация ортопеда', CURDATE() + INTERVAL 60 DAY),
(@p3, 2, 'Зубной камень, налёт', 'Ультразвуковая чистка, AirFlow', 'Зубная паста с фтором', 'Гигиена 2 раза в год', CURDATE() + INTERVAL 20 DAY),
(@p3, 5, 'Перикоронит зуба 3.8', 'Иссечение капюшона, антибиотики', 'Метронидазол 250 мг 3р/день', 'Отёчность, болезненность', CURDATE() + INTERVAL 7 DAY),
(@p4, 6, 'Стираемость эмали', 'Реминерализирующая терапия', 'Кальций D3, фторсодержащая паста', 'Пациент скрипит зубами ночью', CURDATE() + INTERVAL 30 DAY),
(@p4, 7, 'Дефект коронки 2.1', 'Восстановление керамической вкладкой', NULL, 'Эстетическая реставрация', CURDATE() + INTERVAL 20 DAY),
(@p1, 8, 'Скученность фронтальных зубов', 'Брекет-система Damon', 'Ретейнер после снятия брекетов', 'План лечения 18 месяцев', CURDATE() + INTERVAL 180 DAY),
(@p2, 8, 'Дистальный прикус', 'Элайнеры Invisalign', 'Сменные капы каждые 2 недели', 'Контроль через 3 месяца', CURDATE() + INTERVAL 90 DAY),
(@p3, 10, 'Кариес молочного зуба 7.4', 'Серебрение / пломба', 'Гель с фтором', 'Ребёнок 5 лет, сотрудничество хорошее', CURDATE() + INTERVAL 30 DAY);

-- ============================================================
-- 12. Статистика по врачам
-- ============================================================
SELECT
    d.name AS Врач,
    COUNT(a.id) AS Всего_записей,
    SUM(CASE WHEN a.status = 'completed' THEN 1 ELSE 0 END) AS Принято,
    SUM(CASE WHEN a.status = 'cancelled' THEN 1 ELSE 0 END) AS Отменено,
    SUM(CASE WHEN a.status = 'scheduled' THEN 1 ELSE 0 END) AS Запланировано
FROM appointments a
JOIN time_slots ts ON a.slot_id = ts.id
JOIN doctors d ON ts.doctor_id = d.id
GROUP BY d.id
ORDER BY Всего_записей DESC;

-- ============================================================
-- 13. Финальное сообщение
-- ============================================================
SELECT 'База данных полностью создана и заполнена всеми данными!' AS status;