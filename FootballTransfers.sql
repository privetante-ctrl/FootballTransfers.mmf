USE master
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'FootballTransfers')
begin 
                       
    alter database FootballTransfers
    SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;
    drop database FootballTransfers
end;
GO

CREATE DATABASE FootballTransfers
GO

USE FootballTransfers
GO

-- ПУНКТ 1: ТАБЛИЦЫ УЗЛОВ


-- УЗЕЛ 1: Футболисты
CREATE TABLE Players (
    player_id        INT            IDENTITY(1,1),
    full_name        NVARCHAR(100)  NOT NULL,
    birth_date       DATE           NOT NULL,
    nationality      NVARCHAR(50)   NOT NULL,
    position         NVARCHAR(10)   NOT NULL, -- GK, CB, LB, RB, CDM, CM, CAM, LW, RW, ST
    height_cm        INT,
    dominant_foot    CHAR(1),                 -- 'L' или 'R'
    market_value_eur DECIMAL(12,2)
) AS NODE;

-- УЗЕЛ 2: Клубы
CREATE TABLE Clubs (
    club_id          INT            IDENTITY(1,1),
    club_name        NVARCHAR(100)  NOT NULL,
    country          NVARCHAR(50)   NOT NULL,
    city             NVARCHAR(50)   NOT NULL,
    founded_year     INT,
    league           NVARCHAR(80)   NOT NULL,
    stadium_name     NVARCHAR(100),
    stadium_capacity INT,
    budget_eur       DECIMAL(15,2)
) AS NODE;

-- УЗЕЛ 3: Агенты
CREATE TABLE Agents (
    agent_id         INT            IDENTITY(1,1),
    full_name        NVARCHAR(100)  NOT NULL,
    agency_name      NVARCHAR(100),
    country          NVARCHAR(50),
    license_number   NVARCHAR(30),
    founded_year     INT
) AS NODE;


-- ПУНКТ 2: ТАБЛИЦЫ РЁБЕР (EDGE TABLES) с CONNECTION CONSTRAINT
CREATE TABLE Transfer (
    transfer_date    DATE           NOT NULL,
    transfer_fee_eur DECIMAL(12,2)  DEFAULT 0,
    transfer_type    NVARCHAR(20)   NOT NULL,
    season           NVARCHAR(10)   NOT NULL,
    loan_end_date    DATE,
    from_club        NVARCHAR(100),
    notes            NVARCHAR(255)
) AS EDGE;

ALTER TABLE Transfer
    ADD CONSTRAINT EC_Transfer CONNECTION (Players TO Clubs);


CREATE TABLE CurrentlyPlaysFor (
    contract_start    DATE          NOT NULL,
    contract_end      DATE,
    shirt_number      INT,
    weekly_salary_eur DECIMAL(10,2),
    is_captain        BIT           DEFAULT 0,
    role_in_team      NVARCHAR(30)  DEFAULT N'Основа'
) AS EDGE;

ALTER TABLE CurrentlyPlaysFor
    ADD CONSTRAINT EC_CurrentlyPlaysFor CONNECTION (Players TO Clubs);


CREATE TABLE Represents (
    since_year        INT           NOT NULL,
    commission_pct    DECIMAL(4,2),
    contract_expires  DATE,
    is_exclusive      BIT           DEFAULT 1
) AS EDGE;

ALTER TABLE Represents
    ADD CONSTRAINT EC_Represents CONNECTION (Agents TO Players);



-- ПУНКТ 3: ДАННЫЕ УЗЛОВ — ИГРОКИ 

INSERT INTO Players
    (full_name, birth_date, nationality, position, height_cm, dominant_foot, market_value_eur)
VALUES
(N'Эрлинг Холанд',              '2000-07-21', N'Норвегия',    'ST',  194, 'L', 200000000),
(N'Килиан Мбаппе',              '1998-12-20', N'Франция',     'ST',  178, 'R', 180000000),
(N'Виниcius Жуниор',            '2000-07-12', N'Бразилия',    'LW',  176, 'R', 180000000),
(N'Лионель Месси',              '1987-06-24', N'Аргентина',   'CAM', 170, 'L',  35000000),
(N'Гарри Кейн',                 '1993-07-28', N'Англия',      'ST',  188, 'R',  90000000),
(N'Жуде Беллингем',             '2003-06-29', N'Англия',      'CM',  186, 'R', 180000000),
(N'Педри',                      '2002-11-25', N'Испания',     'CM',  174, 'R', 120000000),
(N'Родри',                      '1996-06-22', N'Испания',     'CDM', 191, 'R', 120000000),
(N'Фил Фоден',                  '2000-05-28', N'Англия',      'CAM', 171, 'R', 150000000),
(N'Мартин Эдегор',              '1998-12-17', N'Норвегия',    'CAM', 178, 'R', 120000000),
(N'Вирджил ван Дейк',           '1991-07-08', N'Нидерланды',  'CB',  193, 'R',  50000000),
(N'Алессандро Бастони',         '1999-04-13', N'Италия',      'CB',  190, 'L',  70000000),
(N'Трент Александер-Арнольд',   '1998-10-07', N'Англия',      'RB',  180, 'R',  80000000),
(N'Тибо Куртуа',                '1992-05-11', N'Бельгия',     'GK',  199, 'L',  60000000),
(N'Алиссон Беккер',             '1992-10-02', N'Бразилия',    'GK',  193, 'R',  50000000);

-- ДАННЫЕ УЗЛОВ — КЛУБЫ 
INSERT INTO Clubs
    (club_name, country, city, founded_year, league, stadium_name, stadium_capacity, budget_eur)
VALUES
(N'Реал Мадрид',      N'Испания',           N'Мадрид',    1902, N'Ла Лига',      N'Сантьяго Бернабеу',   81044, 300000000),
(N'Барселона',        N'Испания',           N'Барселона',  1899, N'Ла Лига',      N'Монтжуик',            55926, 200000000),
(N'Манчестер Сити',   N'Англия',            N'Манчестер',  1880, N'Премьер-лига', N'Этихад',              53400, 350000000),
(N'Бавария Мюнхен',   N'Германия',          N'Мюнхен',     1900, N'Бундеслига',   N'Альянц Арена',        75024, 250000000),
(N'Ливерпуль',        N'Англия',            N'Ливерпуль',  1892, N'Премьер-лига', N'Энфилд',              61276, 220000000),
(N'Арсенал',          N'Англия',            N'Лондон',     1886, N'Премьер-лига', N'Эмирейтс',            60704, 200000000),
(N'Интер Милан',      N'Италия',            N'Милан',      1908, N'Серия А',      N'Сан Сиро',            80018, 150000000),
(N'Атлетико Мадрид',  N'Испания',           N'Мадрид',     1903, N'Ла Лига',      N'Метрополитано',       68456, 180000000),
(N'Борусия Дортмунд', N'Германия',          N'Дортмунд',   1909, N'Бундеслига',   N'Сигнал Идуна Парк',   81365, 160000000),
(N'Пари Сен-Жермен',  N'Франция',           N'Париж',      1970, N'Лига 1',       N'Парк де Пренс',       47929, 300000000),
(N'Аль-Хиляль',       N'Саудовская Аравия', N'Эр-Рияд',   1957, N'Про Лига',     N'Арена Мрсул',         47006,  80000000),
(N'Интер Майами',     N'США',               N'Майами',     2020, N'МЛС',          N'Чейз Стэдиум',        19100,  50000000);

-- ДАННЫЕ УЗЛОВ — АГЕНТЫ 
INSERT INTO Agents
    (full_name, agency_name, country, license_number, founded_year)
VALUES
(N'Хорхе Мендес',        N'Gestifute',          N'Португалия',        N'FIFA-PT-001', 1996),
(N'Джонатан Барнетт',    N'Stellar Group',      N'Англия',            N'FIFA-GB-002', 1990),
(N'Пини Захави',          N'Zahavi Sports',      N'Израиль',           N'FIFA-IL-003', 1985),
(N'Фабиан Парратт',      N'CAA Sports',         N'Аргентина',         N'FIFA-AR-004', 2005),
(N'Горан Блашич',        N'Haaland Management', N'Норвегия',          N'FIFA-NO-005', 2010),
(N'Иван Лалер',          N'Laler Agency',       N'Испания',           N'FIFA-ES-006', 2008),
(N'Сами Хайос',          N'Sport Cover',        N'Германия',          N'FIFA-DE-007', 2001),
(N'Педро Барилло',       N'Pro Sport',          N'Бразилия',          N'FIFA-BR-008', 2003),
(N'Роб Дрейпер',         N'Draper Agency',      N'Англия',            N'FIFA-GB-009', 2000),
(N'Луис Карраско',       N'Global Soccer Mgmt', N'Испания',           N'FIFA-ES-010', 2012);


-- ПУНКТ 4: ДАННЫЕ РЁБЕР — Transfer

INSERT INTO Transfer
    ($from_id, $to_id,
     transfer_date, transfer_fee_eur, transfer_type, season, from_club, notes)
SELECT
    p.$node_id,
    c.$node_id,
    v.transfer_date,
    v.transfer_fee_eur,
    v.transfer_type,
    v.season,
    v.from_club,
    v.notes
FROM (VALUES
  -- Эрлинг Холанд: Брюн -> Зальцбург -> Дортмунд -> Манчестер Сити
  (N'Эрлинг Холанд',    N'Борусия Дортмунд',  '2020-01-10',  20000000, N'Покупка',    '2019/20', N'РБ Зальцбург',      NULL),
  (N'Эрлинг Холанд',    N'Манчестер Сити',    '2022-07-01',  60000000, N'Покупка',    '2022/23', N'Борусия Дортмунд',  N'Активировал release clause'),
  -- Килиан Мбаппе: Монако -> ПСЖ -> Реал Мадрид
  (N'Килиан Мбаппе',    N'Пари Сен-Жермен',   '2018-07-01', 145000000, N'Покупка',    '2018/19', N'Монако',            NULL),
  (N'Килиан Мбаппе',    N'Реал Мадрид',       '2024-07-01',         0, N'Своб.агент', '2024/25', N'Пари Сен-Жермен',   N'Свободный агент'),
  -- Жуде Беллингем: Бирмингем -> Дортмунд -> Реал Мадрид
  (N'Жуде Беллингем',   N'Борусия Дортмунд',  '2020-07-23',  25000000, N'Покупка',    '2020/21', N'Бирмингем Сити',    N'Самый молодой капитан Дортмунда'),
  (N'Жуде Беллингем',   N'Реал Мадрид',       '2023-07-01', 103000000, N'Покупка',    '2023/24', N'Борусия Дортмунд',  N'Рекорд для полузащитника'),
  -- Виниcius Жуниор: Фламенго -> Реал Мадрид
  (N'Виниcius Жуниор',  N'Реал Мадрид',       '2018-07-01',  45000000, N'Покупка',    '2018/19', N'Фламенго',          NULL),
  -- Лионель Месси: Барселона -> ПСЖ -> Интер Майами
  (N'Лионель Месси',    N'Пари Сен-Жермен',   '2021-08-10',         0, N'Своб.агент', '2021/22', N'Барселона',         N'Финансовый кризис Барсы'),
  (N'Лионель Месси',    N'Интер Майами',       '2023-07-15',         0, N'Своб.агент', '2023/24', N'Пари Сен-Жермен',   NULL),
  -- Гарри Кейн: академия Тоттенхэм -> Бавария
  (N'Гарри Кейн',       N'Бавария Мюнхен',    '2023-08-12', 100000000, N'Покупка',    '2023/24', N'Тоттенхэм',         N'Рекорд Бундеслиги'),
  -- Педри: Лас-Пальмас -> Барселона
  (N'Педри',            N'Барселона',         '2020-09-01',   5000000, N'Покупка',    '2020/21', N'Лас-Пальмас',       NULL),
  -- Родри: Вильярреал -> Атлетико -> Манчестер Сити
  (N'Родри',            N'Атлетико Мадрид',   '2018-07-01',  20000000, N'Покупка',    '2018/19', N'Вильярреал',        NULL),
  (N'Родри',            N'Манчестер Сити',    '2019-07-04',  70000000, N'Покупка',    '2019/20', N'Атлетико Мадрид',   NULL),
  -- Фил Фоден: академия -> Манчестер Сити (вырос в клубе)
  (N'Фил Фоден',        N'Манчестер Сити',    '2017-05-01',         0, N'Академия',   '2016/17', N'Академия МС',       NULL),
  -- Мартин Эдегор: Стремсгодсет -> Реал -> аренда -> Арсенал
  (N'Мартин Эдегор',    N'Реал Мадрид',       '2015-01-22',   3000000, N'Покупка',    '2014/15', N'Стремсгодсет',      N'Самый молодой дебютант Ла Лиги'),
  (N'Мартин Эдегор',    N'Арсенал',           '2021-01-18',         0, N'Аренда',     '2020/21', N'Реал Мадрид',       NULL),
  (N'Мартин Эдегор',    N'Арсенал',           '2021-08-18',  35000000, N'Покупка',    '2021/22', N'Реал Мадрид',       NULL),
  -- Вирджил ван Дейк: Гронинген -> Селтик -> Саутгемптон -> Ливерпуль
  (N'Вирджил ван Дейк', N'Ливерпуль',         '2018-01-07',  84650000, N'Покупка',    '2017/18', N'Саутгемптон',       N'Рекорд мира для защитника на тот момент'),
  -- Алессандро Бастони: Аталанта -> Интер Милан
  (N'Алессандро Бастони',N'Интер Милан',      '2017-07-01',  31000000, N'Покупка',    '2017/18', N'Аталанта',          NULL),
  -- Трент Александер-Арнольд: академия -> Ливерпуль
  (N'Трент Александер-Арнольд','Ливерпуль',   '2016-11-08',         0, N'Академия',   '2016/17', N'Академия ЛФК',      NULL),
  -- Тибо Куртуа: Генк -> Челси -> аренда Атлетико -> Реал Мадрид
  (N'Тибо Куртуа',      N'Атлетико Мадрид',   '2011-07-01',         0, N'Аренда',     '2011/12', N'Челси',             N'Аренда на 3 года'),
  (N'Тибо Куртуа',      N'Реал Мадрид',       '2018-07-10',  35000000, N'Покупка',    '2018/19', N'Челси',             NULL),
  -- Алиссон Беккер: Рома -> Ливерпуль
  (N'Алиссон Беккер',   N'Ливерпуль',         '2018-07-19',  72500000, N'Покупка',    '2018/19', N'Рома',              N'Рекорд мира для вратаря на тот момент')
) AS v(pname, cname, transfer_date, transfer_fee_eur, transfer_type, season, from_club, notes)
JOIN Players p ON p.full_name = v.pname
JOIN Clubs   c ON c.club_name = v.cname;

-- ДАННЫЕ РЁБЕР — CurrentlyPlaysFor (текущие контракты)
INSERT INTO CurrentlyPlaysFor
    ($from_id, $to_id,
     contract_start, contract_end, shirt_number, weekly_salary_eur, is_captain, role_in_team)
SELECT p.$node_id, c.$node_id, v.cs, v.ce, v.num, v.sal, v.cap, v.role
FROM (VALUES
  (N'Эрлинг Холанд',            N'Манчестер Сити',  '2022-07-01','2027-06-30',  9, 375000, 0, N'Основа'),
  (N'Килиан Мбаппе',            N'Реал Мадрид',     '2024-07-01','2029-06-30',  9, 500000, 0, N'Основа'),
  (N'Виниcius Жуниор',          N'Реал Мадрид',     '2018-07-01','2027-06-30',  7, 400000, 0, N'Основа'),
  (N'Лионель Месси',            N'Интер Майами',    '2023-07-15','2025-12-31', 10, 150000, 1, N'Основа'),
  (N'Гарри Кейн',               N'Бавария Мюнхен',  '2023-08-12','2027-06-30',  9, 300000, 0, N'Основа'),
  (N'Жуде Беллингем',           N'Реал Мадрид',     '2023-07-01','2029-06-30',  5, 450000, 0, N'Основа'),
  (N'Педри',                    N'Барселона',       '2021-09-01','2026-06-30',  8, 100000, 0, N'Основа'),
  (N'Родри',                    N'Манчестер Сити',  '2019-07-04','2025-06-30', 16, 250000, 0, N'Основа'),
  (N'Фил Фоден',                N'Манчестер Сити',  '2017-05-01','2027-06-30', 47, 200000, 0, N'Основа'),
  (N'Мартин Эдегор',            N'Арсенал',         '2021-08-18','2025-06-30', 10, 200000, 1, N'Основа'),
  (N'Вирджил ван Дейк',         N'Ливерпуль',       '2018-01-07','2025-06-30',  4, 220000, 1, N'Основа'),
  (N'Алессандро Бастони',       N'Интер Милан',     '2017-07-01','2027-06-30', 95, 130000, 0, N'Основа'),
  (N'Трент Александер-Арнольд', N'Ливерпуль',       '2016-11-08','2025-06-30', 66, 180000, 0, N'Основа'),
  (N'Тибо Куртуа',              N'Реал Мадрид',     '2018-07-10','2026-06-30',  1, 280000, 0, N'Основа'),
  (N'Алиссон Беккер',           N'Ливерпуль',       '2018-07-19','2027-06-30',  1, 200000, 0, N'Основа')
) AS v(pname, cname, cs, ce, num, sal, cap, role)
JOIN Players p ON p.full_name = v.pname
JOIN Clubs   c ON c.club_name = v.cname;

-- ДАННЫЕ РЁБЕР — Represents (агент -> игрок)
INSERT INTO Represents
    ($from_id, $to_id, since_year, commission_pct, contract_expires, is_exclusive)
SELECT ag.$node_id, p.$node_id, v.sy, v.comm, v.exp, v.excl
FROM (VALUES
  (N'Горан Блашич',       N'Эрлинг Холанд',            2016, 5.00, '2026-12-31', 1),
  (N'Хорхе Мендес',       N'Килиан Мбаппе',             2017, 5.00, '2025-12-31', 1),
  (N'Хорхе Мендес',       N'Виниcius Жуниор',           2018, 4.50, '2025-12-31', 1),
  (N'Фабиан Парратт',     N'Лионель Месси',             2001, 3.00, '2026-12-31', 1),
  (N'Сами Хайос',         N'Гарри Кейн',                2009, 5.00, '2026-06-30', 1),
  (N'Пини Захави',         N'Жуде Беллингем',            2020, 4.00, '2026-06-30', 1),
  (N'Иван Лалер',         N'Педри',                     2021, 4.00, '2025-06-30', 1),
  (N'Иван Лалер',         N'Родри',                     2019, 4.00, '2025-06-30', 1),
  (N'Роб Дрейпер',        N'Фил Фоден',                 2016, 3.50, '2026-06-30', 1),
  (N'Луис Карраско',      N'Мартин Эдегор',             2019, 4.00, '2025-12-31', 1),
  (N'Педро Барилло',      N'Вирджил ван Дейк',          2012, 4.50, '2025-06-30', 1),
  (N'Педро Барилло',      N'Алессандро Бастони',        2017, 4.00, '2026-06-30', 1),
  (N'Джонатан Барнетт',   N'Трент Александер-Арнольд', 2014, 4.00, '2025-06-30', 1),
  (N'Пини Захави',         N'Тибо Куртуа',              2009, 3.50, '2025-12-31', 1),
  (N'Педро Барилло',      N'Алиссон Беккер',            2013, 4.00, '2026-06-30', 1)
) AS v(aname, pname, sy, comm, exp, excl)
JOIN Agents  ag ON ag.full_name = v.aname
JOIN Players p  ON p.full_name  = v.pname;



-- ПУНКТ 5: ЗАПРОСЫ С MATCH 


-- ЗАПРОС 1: Цепочка Players -> Transfer -> Clubs
-- "Все трансферы дороже 50 млн евро: игрок, клуб, сумма, сезон"
SELECT
    p.full_name             AS Игрок,
    p.nationality           AS Национальность,
    p.position              AS Позиция,
    t.transfer_date         AS Дата,
    t.season                AS Сезон,
    t.transfer_fee_eur      AS Сумма_евро,
    t.from_club             AS Откуда,
    c.club_name             AS Куда,
    c.league                AS Лига
FROM Players p, Transfer t, Clubs c
WHERE MATCH(p-(t)->c)
  AND t.transfer_fee_eur > 50000000
ORDER BY t.transfer_fee_eur DESC;

-- ЗАПРОС 2: Цепочка Players -> CurrentlyPlaysFor -> Clubs
-- "Текущие составы клубов: кто играет в Испании, зарплата, номер, является ли капитаном"
SELECT
    c.club_name                 AS Клуб,
    c.league                    AS Лига,
    p.full_name                 AS Игрок,
    p.position                  AS Позиция,
    cpf.shirt_number            AS Номер,
    cpf.weekly_salary_eur       AS Зарплата_нед_евро,
    CASE cpf.is_captain
        WHEN 1 THEN N'Да' ELSE N'Нет'
    END                         AS Капитан,
    cpf.contract_end            AS Контракт_до
FROM Players p, CurrentlyPlaysFor cpf, Clubs c
WHERE MATCH(p-(cpf)->c)
  AND c.country = N'Испания'
ORDER BY c.club_name, cpf.weekly_salary_eur DESC;

-- ЗАПРОС 3: Цепочка Agents -> Represents -> Players -> Transfer -> Clubs
-- "Найти все трансферы, которые курировал каждый агент:
--  агент -> его игрок -> в какой клуб перешёл и за сколько"
SELECT
    ag.full_name            AS Агент,
    ag.agency_name          AS Агентство,
    p.full_name             AS Игрок,
    p.position              AS Позиция,
    t.transfer_date         AS Дата_трансфера,
    t.transfer_fee_eur      AS Сумма_евро,
    t.transfer_type         AS Тип_трансфера,
    c.club_name             AS Клуб_назначения,
    c.country               AS Страна_клуба
FROM Agents ag, Represents r, Players p, Transfer t, Clubs c
WHERE MATCH(ag-(r)->p-(t)->c)
ORDER BY ag.full_name, t.transfer_fee_eur DESC;

-- ЗАПРОС 4: Цепочка Agents -> Represents -> Players -> CurrentlyPlaysFor -> Clubs
-- "Найти агентов, чьи подопечные сейчас играют в Англии —
--  агент, игрок, клуб, зарплата"
SELECT
    ag.full_name            AS Агент,
    ag.agency_name          AS Агентство,
    r.commission_pct        AS Комиссия_проц,
    p.full_name             AS Игрок,
    p.position              AS Позиция,
    c.club_name             AS Клуб,
    cpf.weekly_salary_eur   AS Зарплата_нед_евро,
    cpf.contract_end        AS Контракт_до
FROM Agents ag, Represents r, Players p, CurrentlyPlaysFor cpf, Clubs c
WHERE MATCH(ag-(r)->p-(cpf)->c)
  AND c.country = N'Англия'
ORDER BY ag.full_name;

-- ЗАПРОС 5: Цепочка Players -> Transfer -> Clubs + агрегация
-- "Рейтинг клубов по суммарным тратам на трансферы (только покупки)"
SELECT
    c.club_name             AS Клуб,
    c.country               AS Страна,
    c.league                AS Лига,
    COUNT(t.$edge_id)       AS Куплено_игроков,
    SUM(t.transfer_fee_eur) AS Итого_потрачено_евро,
    MAX(t.transfer_fee_eur) AS Самый_дорогой_трансфер,
    AVG(t.transfer_fee_eur) AS Средняя_сумма
FROM Players p, Transfer t, Clubs c
WHERE MATCH(p-(t)->c)
  AND t.transfer_type = N'Покупка'
GROUP BY c.club_name, c.country, c.league
ORDER BY Итого_потрачено_евро DESC;

-- ЗАПРОС 6: Цепочка Players -> Transfer -> Clubs (фильтр: аренды)
-- "Все игроки, у которых в карьере была аренда —
--  кто, куда, от какого агента"
SELECT
    p.full_name             AS Игрок,
    p.nationality           AS Страна,
    t.transfer_date         AS Дата_аренды,
    t.from_club             AS Из_клуба,
    c.club_name             AS Клуб_аренды,
    t.loan_end_date         AS Конец_аренды,
    ag.full_name            AS Агент_игрока
FROM Players p, Transfer t, Clubs c,
     Represents rp, Agents ag
WHERE MATCH(p-(t)->c AND ag-(rp)->p)
  AND t.transfer_type = N'Аренда'
ORDER BY t.transfer_date;


-- ПУНКТ 6: вспомогательное ребро ClubLink
-- Ребро ClubLink: клуб -> клуб означает: "из клуба A в клуб B перешёл какой-то игрок"
CREATE TABLE ClubLink (
    player_name  NVARCHAR(100),
    season       NVARCHAR(10),
    transfer_fee DECIMAL(12,2)
) AS EDGE;

ALTER TABLE ClubLink
    ADD CONSTRAINT EC_ClubLink CONNECTION (Clubs TO Clubs);

-- Заполняем: берём все трансферы, где известен клуб-источник
-- и находим его в таблице Clubs по названию поля from_club
-- Заполняем: берём все трансферы, где известен клуб-источник
-- и находим его в таблице Clubs по названию поля from_club
INSERT INTO ClubLink ($from_id, $to_id, player_name, season, transfer_fee)
SELECT
    c_from.$node_id,
    c_to.$node_id,
    p.full_name,
    t.season,
    t.transfer_fee_eur
FROM 
    Players p, 
    Transfer t, 
    Clubs c_to, 
    Clubs c_from  
WHERE MATCH(p-(t)->c_to)
  AND c_from.club_name = t.from_club  
  AND t.from_club IS NOT NULL
  AND t.transfer_type IN (N'Покупка', N'Аренда');

-- Проверка
SELECT
    c1.club_name AS Из_клуба,
    lnk.player_name AS Через_игрока,
    c2.club_name AS В_клуб,
    lnk.season
FROM Clubs c1, ClubLink lnk, Clubs c2
WHERE MATCH(c1-(lnk)->c2);




-- ЗАПРОС 1: 

WITH GraphPaths AS (
    SELECT
        c_start.club_name AS Стартовый_клуб,
        STRING_AGG(c_path.club_name, N' -> ') 
            WITHIN GROUP (GRAPH PATH) AS Промежуточные_и_конечный_узлы,
        LAST_VALUE(c_path.club_name) 
            WITHIN GROUP (GRAPH PATH) AS Финальный_клуб
    FROM
        Clubs c_start,
        ClubLink FOR PATH lnk,
        Clubs FOR PATH c_path
    WHERE 
        MATCH(SHORTEST_PATH(c_start(-(lnk)->c_path){1,5}))
        AND c_start.club_name = N'Борусия Дортмунд'
)
SELECT * FROM GraphPaths 
WHERE Финальный_клуб = N'Манчестер Сити';



-- ЗАПРОС 2: 

SELECT
    c_start.club_name AS Стартовый_клуб,
    STRING_AGG(c_path.club_name, N' -> ') 
        WITHIN GROUP (GRAPH PATH) AS Полный_путь_трансферов,
    LAST_VALUE(c_path.club_name) 
        WITHIN GROUP (GRAPH PATH) AS Достигнутый_клуб
FROM
    Clubs c_start,
    ClubLink FOR PATH lnk,
    Clubs FOR PATH c_path
WHERE 
    MATCH(SHORTEST_PATH(c_start(-(lnk)->c_path)+))
    AND c_start.club_name = N'Борусия Дортмунд';

