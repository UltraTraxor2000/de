CREATE TABLE public.customers (
    id       VARCHAR(20) PRIMARY KEY,
    name     TEXT NOT NULL,
    inn      VARCHAR(20),
    address  TEXT,
    phone    VARCHAR(30)
);

CREATE TABLE public.products (
    code    VARCHAR(20) PRIMARY KEY,
    name    TEXT NOT NULL UNIQUE,
    unit    VARCHAR(30) NOT NULL,
    price   NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE public.materials (
    code    VARCHAR(20) PRIMARY KEY,
    name    TEXT NOT NULL UNIQUE,
    unit    VARCHAR(30) NOT NULL,
    price   NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE public.operations (
    code    VARCHAR(20) PRIMARY KEY,
    name    TEXT NOT NULL UNIQUE,
    unit    VARCHAR(30) NOT NULL,
    price   NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE public.specifications (
    product_code  VARCHAR(20) NOT NULL REFERENCES public.products(code) ON UPDATE CASCADE ON DELETE RESTRICT,
    material_code VARCHAR(20) NOT NULL REFERENCES public.materials(code) ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity      NUMERIC(12,3) NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (product_code, material_code)
);

CREATE TABLE public.product_operations (
    product_code   VARCHAR(20) NOT NULL REFERENCES public.products(code) ON UPDATE CASCADE ON DELETE RESTRICT,
    operation_code VARCHAR(20) NOT NULL REFERENCES public.operations(code) ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity       NUMERIC(12,3) NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (product_code, operation_code)
);

CREATE TABLE public.orders (
    order_number VARCHAR(20) PRIMARY KEY,
    order_date   DATE NOT NULL,
    customer_id  VARCHAR(20) NOT NULL REFERENCES public.customers(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE public.order_items (
    order_number VARCHAR(20) NOT NULL REFERENCES public.orders(order_number) ON UPDATE CASCADE ON DELETE CASCADE,
    product_code VARCHAR(20) NOT NULL REFERENCES public.products(code) ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    price        NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    PRIMARY KEY (order_number, product_code)
);

CREATE TABLE public.production_orders (
    production_number VARCHAR(20) PRIMARY KEY,
    production_date   DATE NOT NULL,
    order_number      VARCHAR(20) NOT NULL UNIQUE REFERENCES public.orders(order_number) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE public.users (
    login           VARCHAR(50) PRIMARY KEY,
    password_hash   VARCHAR(120) NOT NULL
                    CHECK (password_hash ~ '^sha256:[0-9a-f]{64}$'),
    role            VARCHAR(20) NOT NULL DEFAULT 'user'
                    CHECK (role IN ('admin', 'user')),
    is_blocked      BOOLEAN NOT NULL DEFAULT FALSE,
    failed_attempts INTEGER NOT NULL DEFAULT 0 CHECK (failed_attempts >= 0)
);
