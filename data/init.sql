-- Criar tabela de usuários com dados sensíveis
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    ssn VARCHAR(11), -- Coluna sensível
    credit_card VARCHAR(19), -- Coluna sensível
    password VARCHAR(255), -- Coluna sensível
    department VARCHAR(50),
    salary DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserir dados de exemplo
INSERT INTO users (name, email, ssn, credit_card, password, department, salary) VALUES
('John Doe', 'john@company.com', '123-45-6789', '4532-1234-5678-9012', 'hashed_password_1', 'engineering', 75000.00),
('Jane Smith', 'jane@company.com', '987-65-4321', '5432-9876-5432-1098', 'hashed_password_2', 'analytics', 65000.00),
('Mike Johnson', 'mike@company.com', '456-78-9012', '4111-1111-1111-1111', 'hashed_password_3', 'sales', 55000.00),
('Sarah Wilson', 'sarah@company.com', '789-01-2345', '4000-0000-0000-0002', 'hashed_password_4', 'marketing', 60000.00),
('Tom Brown', 'tom@company.com', '234-56-7890', '4444-3333-2222-1111', 'hashed_password_5', 'engineering', 80000.00);

-- Criar tabela de produtos
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2),
    description TEXT,
    in_stock BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserir produtos de exemplo
INSERT INTO products (name, category, price, description, in_stock) VALUES
('Laptop Pro', 'electronics', 1299.99, 'High-performance laptop for professionals', true),
('Wireless Mouse', 'electronics', 29.99, 'Ergonomic wireless mouse', true),
('Office Chair', 'furniture', 249.99, 'Comfortable office chair with lumbar support', true),
('Standing Desk', 'furniture', 399.99, 'Adjustable standing desk', false),
('Monitor 4K', 'electronics', 449.99, '27-inch 4K monitor', true);

-- Criar tabela de vendas
CREATE TABLE sales (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    product_id INTEGER REFERENCES products(id),
    quantity INTEGER DEFAULT 1,
    total_amount DECIMAL(10,2),
    sale_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserir vendas de exemplo
INSERT INTO sales (user_id, product_id, quantity, total_amount, sale_date) VALUES
(1, 1, 1, 1299.99, '2024-01-15 10:30:00'),
(2, 2, 2, 59.98, '2024-01-16 14:20:00'),
(3, 3, 1, 249.99, '2024-01-17 09:15:00'),
(1, 5, 1, 449.99, '2024-01-18 16:45:00'),
(4, 4, 1, 399.99, '2024-01-19 11:30:00');

-- ======================================================================
-- Domínio Imobiliário: tabelas para testar Row Filter em vendas de imóveis
-- ======================================================================

-- Proprietários de imóveis
CREATE TABLE owners (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO owners (full_name, email, phone) VALUES
('Carlos Silva', 'carlos@exemplo.com', '+55 11 91234-0001'),
('Mariana Souza', 'mariana@exemplo.com', '+55 11 91234-0002'),
('João Pereira', 'joao@exemplo.com', '+55 11 91234-0003');

-- Corretores (agentes)
CREATE TABLE agents (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    license VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO agents (full_name, email, license) VALUES
('Ana Corretora', 'ana@imob.com', 'CRECI-12345'),
('Bruno Corretor', 'bruno@imob.com', 'CRECI-67890');

-- Imóveis
CREATE TABLE properties (
    id SERIAL PRIMARY KEY,
    address VARCHAR(200) NOT NULL,
    city VARCHAR(100),
    state VARCHAR(50),
    zip VARCHAR(15),
    property_type VARCHAR(30),
    bedrooms INTEGER,
    bathrooms INTEGER,
    area_sqft INTEGER,
    has_garage BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO properties (address, city, state, zip, property_type, bedrooms, bathrooms, area_sqft, has_garage) VALUES
('Rua A, 100', 'São Paulo', 'SP', '01000-000', 'apartment', 2, 2, 70, true),
('Rua B, 200', 'São Paulo', 'SP', '02000-000', 'house', 3, 3, 150, true),
('Av. Central, 300', 'Rio de Janeiro', 'RJ', '22000-000', 'apartment', 2, 2, 85, false),
('Rua das Flores, 400', 'Rio de Janeiro', 'RJ', '23000-000', 'house', 4, 3, 200, true),
('Av. Brasil, 500', 'Curitiba', 'PR', '80000-000', 'apartment', 1, 1, 45, false);

-- Anúncios de imóveis (listings) com controle de acesso
CREATE TABLE listings (
    id SERIAL PRIMARY KEY,
    property_id INTEGER NOT NULL REFERENCES properties(id),
    owner_id INTEGER NOT NULL REFERENCES owners(id),
    agent_id INTEGER NOT NULL REFERENCES agents(id),
    listing_date DATE DEFAULT CURRENT_DATE,
    listing_price DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    has_3p_access_control BOOLEAN NOT NULL DEFAULT false
);

INSERT INTO listings (property_id, owner_id, agent_id, listing_date, listing_price, status, has_3p_access_control) VALUES
(1, 1, 1, '2024-02-01', 550000.00, 'active', false),
(2, 2, 2, '2024-02-03', 1250000.00, 'active', true),
(3, 3, 1, '2024-02-05', 750000.00, 'active', false),
(4, 1, 2, '2024-02-07', 1800000.00, 'inactive', true),
(5, 2, 1, '2024-02-10', 420000.00, 'active', false);

-- Vendas de imóveis com controle de acesso
CREATE TABLE real_estate_sales (
    id SERIAL PRIMARY KEY,
    listing_id INTEGER NOT NULL REFERENCES listings(id),
    buyer_name VARCHAR(150) NOT NULL,
    sale_price DECIMAL(12,2) NOT NULL,
    sale_date DATE NOT NULL,
    has_3p_access_control BOOLEAN NOT NULL DEFAULT false
);

INSERT INTO real_estate_sales (listing_id, buyer_name, sale_price, sale_date, has_3p_access_control) VALUES
(1, 'Empresa X', 545000.00, '2024-03-01', false),
(2, 'Parceiro 3P Y', 1230000.00, '2024-03-05', true),
(3, 'Cliente Z', 740000.00, '2024-03-08', false),
(4, 'Parceiro 3P W', 1750000.00, '2024-03-12', true),
(5, 'Cliente K', 415000.00, '2024-03-15', false);