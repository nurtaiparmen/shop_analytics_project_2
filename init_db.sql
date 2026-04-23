-- Часть 1: Создание таблиц
CREATE TABLE IF NOT EXISTS "categories" (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS "medicines" (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category_id INT REFERENCES categories(id),
    price DECIMAL(10, 2) NOT NULL,
    cost_price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS "sales" (
    medicine_id INT REFERENCES medicines(id),
    sale_date DATE NOT NULL,
    quantity INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    branch_id INT NOT NULL
);

-- Часть 2: Наполнение базовыми данными
INSERT INTO "categories" (name) VALUES
('Antibiotics'), ('Vitamins'), ('Painkillers'), ('Antipyretic'), ('Antihistamines');

-- Пример вставки лекарств
INSERT INTO "medicines" (name, category_id, price, cost_price) VALUES
('Amoxicillin', 1, 3500.00, 2100.00),
('Vitamin C', 2, 1200.00, 600.00),
('Ibuprofen', 3, 2500.00, 1300.00),
('Paracetamol', 4, 800.00, 400.00),
('Loratadine', 5, 2100.00, 1100.00);

-- (Далее в этом файле в реальном проекте шли бы остальные 1000 строк INSERT для продаж)