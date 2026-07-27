-- ===============================================================================
-- Para ingresar a docker:
-- docker exec -it mi_postgres psql -U admin -d mi_app_db

-- para ejecutar el migrations:
-- \i migrations/0018_create_user_packs.sql
-- Si estás parado en otra carpeta:
-- \i C:/Personal/Desarrollo/mi_app_fullstack/mi_app/backend/migrations/0018_create_user_packs.sql

-- Desde VS Code
-- psql -U admin -d mi_app_db -f migrations/0018_create_user_packs.sql
-- ===============================================================================


-- =========================================
-- 🧩 TENANTS (universos del juego)
-- =========================================

CREATE TABLE IF NOT EXISTS tenants (
    id SERIAL PRIMARY KEY,

    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,

    logo_url TEXT,

    primary_color VARCHAR(30),
    secondary_color VARCHAR(30),

    is_active BOOLEAN DEFAULT true,

    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- =========================================
-- 👤 USERS EXTENSIONS (seguras)
-- =========================================

ALTER TABLE users
ADD COLUMN IF NOT EXISTS google_id TEXT;

ALTER TABLE users
ADD COLUMN IF NOT EXISTS photo_url TEXT;

ALTER TABLE users
ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT true;

ALTER TABLE users
ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT NOW();

ALTER TABLE users
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP DEFAULT NOW();

-- =========================================
-- 🔗 USER ↔ TENANT RELATIONSHIP
-- =========================================

CREATE TABLE IF NOT EXISTS user_tenants (
    id SERIAL PRIMARY KEY,

    user_id INT NOT NULL,
    tenant_id INT NOT NULL,

    role VARCHAR(50),

    is_default BOOLEAN DEFAULT false,

    created_at TIMESTAMP DEFAULT NOW(),

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

CREATE INDEX IF NOT EXISTS idx_user_tenants_user
ON user_tenants(user_id);

CREATE INDEX IF NOT EXISTS idx_user_tenants_tenant
ON user_tenants(tenant_id);

-- =========================================
-- 🔐 LOGIN HISTORY
-- =========================================

CREATE TABLE IF NOT EXISTS login_history (
    id SERIAL PRIMARY KEY,

    user_id INT,
    tenant_id INT,

    login_date TIMESTAMP DEFAULT NOW(),

    ip TEXT,
    user_agent TEXT,

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- =========================================
-- 🎴 FIGURITAS (referencia base del sistema)
-- =========================================

CREATE TABLE IF NOT EXISTS figuritas (
    id SERIAL PRIMARY KEY,

    tenant_id INT NOT NULL,

    name VARCHAR(255) NOT NULL,

    rarity VARCHAR(50) DEFAULT 'common',

    created_at TIMESTAMP DEFAULT NOW(),

    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- =========================================
-- 🎒 INVENTARIO (CORE DEL JUEGO)
-- =========================================

CREATE TABLE IF NOT EXISTS user_inventory_items (
    id SERIAL PRIMARY KEY,

    user_id INT NOT NULL,
    tenant_id INT NOT NULL,
    figurita_id INT NOT NULL,

    quantity INT NOT NULL DEFAULT 1,

    status VARCHAR(20) NOT NULL DEFAULT 'owned',
    -- owned / pasted / duplicate

    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    FOREIGN KEY (figurita_id) REFERENCES figuritas(id)
);

-- =========================================
-- INDEXES INVENTARIO (ESCALA)
-- =========================================

CREATE INDEX IF NOT EXISTS idx_inventory_user
ON user_inventory_items(user_id);

CREATE INDEX IF NOT EXISTS idx_inventory_tenant
ON user_inventory_items(tenant_id);

CREATE INDEX IF NOT EXISTS idx_inventory_user_tenant
ON user_inventory_items(user_id, tenant_id);

CREATE INDEX IF NOT EXISTS idx_inventory_figu
ON user_inventory_items(figurita_id);

-- =========================================
-- 📘 ALBUM (PEGADO DE FIGURITAS)
-- =========================================

CREATE TABLE IF NOT EXISTS user_album_items (
    id SERIAL PRIMARY KEY,

    user_id INT NOT NULL,
    tenant_id INT NOT NULL,
    figurita_id INT NOT NULL,

    page INT DEFAULT 1,
    position INT DEFAULT 0,

    created_at TIMESTAMP DEFAULT NOW(),

    UNIQUE (user_id, tenant_id, figurita_id),

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    FOREIGN KEY (figurita_id) REFERENCES figuritas(id)
);

-- =========================================
-- 🎁 PACKS (CONFIGURACIÓN BASE FUTURA)
-- =========================================

CREATE TABLE IF NOT EXISTS packs (
    id SERIAL PRIMARY KEY,

    tenant_id INT NOT NULL,

    name VARCHAR(100),
    type VARCHAR(50),
    price_coins INT DEFAULT 0,

    created_at TIMESTAMP DEFAULT NOW(),

    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- =========================================
-- 🎯 PACK CONTENT (DROPS CONFIG)
-- =========================================

CREATE TABLE IF NOT EXISTS pack_drops (
    id SERIAL PRIMARY KEY,

    pack_id INT NOT NULL,
    figurita_id INT NOT NULL,

    weight INT NOT NULL DEFAULT 1,

    FOREIGN KEY (pack_id) REFERENCES packs(id),
    FOREIGN KEY (figurita_id) REFERENCES figuritas(id)
);

ALTER TABLE users
ADD COLUMN IF NOT EXISTS coins INT DEFAULT 0;


-- =========================================
-- STORE CONFIG
-- =========================================

CREATE TABLE IF NOT EXISTS store_pack_options (

    id SERIAL PRIMARY KEY,

    tenant_id INT NOT NULL,

    title VARCHAR(100) NOT NULL,

    pack_quantity INT NOT NULL,

    price_usd NUMERIC(10,2) NOT NULL,

    row_position INT NOT NULL,

    col_position INT NOT NULL,

    is_active BOOLEAN DEFAULT true,

    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),

    FOREIGN KEY (tenant_id)
    REFERENCES tenants(id)
);

CREATE INDEX IF NOT EXISTS idx_store_tenant
ON store_pack_options(tenant_id);

---------------------------------------------------
-- Cargo datos en store_pack_options
---------------------------------------------------
-- INSERT INTO store_pack_options
-- (
-- tenant_id,
-- title,
-- pack_quantity,
-- price_usd,
-- row_position,
-- col_position
-- )
-- VALUES

-- (1,'Pack 1',1,1,1,1),
-- (1,'Pack 2',2,2,1,2),
-- (1,'Pack 5',5,5,1,3),

-- (1,'Pack 10',10,10,2,1),
-- (1,'Pack 15',15,15,2,2),
-- (1,'Pack 20',20,20,2,3),

-- (1,'Pack 25',25,25,3,1),
-- (1,'Pack 30',30,30,3,2),
-- (1,'Pack 50',50,50,3,3);
---------------------------------------------------
-- FIN Cargo datos en store_pack_options
---------------------------------------------------

-- =========================================
-- user_packs
-- =========================================

DROP TABLE IF EXISTS user_packs CASCADE;

CREATE TABLE user_packs (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL
    REFERENCES users(id),
    tenant_id INT NOT NULL
    REFERENCES tenants(id),
    pack_type VARCHAR(50)
    DEFAULT 'basic',
    quantity INT DEFAULT 0,
    created_at TIMESTAMP
    DEFAULT NOW(),
    updated_at TIMESTAMP
    DEFAULT NOW()
);
-- =========================================
-- FIN user_packs
-- =========================================

-- =========================================
-- INICIO tenants
-- =========================================

CREATE TABLE IF NOT EXISTS tenants (
	id SERIAL PRIMARY KEY,
	name VARCHAR(255) NOT NULL,
	slug VARCHAR(255) UNIQUE NOT NULL,
	logo_url TEXT,
	background_url TEXT,
	primary_color VARCHAR(20),
	secondary_color VARCHAR(20),
	language_code VARCHAR(10) DEFAULT 'es',
	is_active BOOLEAN DEFAULT true,
	created_at TIMESTAMP DEFAULT NOW(),
	updated_at TIMESTAMP DEFAULT NOW()
);
-- =========================================
ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS background_url TEXT;

ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS primary_color VARCHAR(20);

ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS secondary_color VARCHAR(20);

ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS language_code VARCHAR(10) DEFAULT 'es';

ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT true;

ALTER TABLE tenants
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP DEFAULT NOW();
-- =========================================
-- =========================================
-- INSERTO DATOS DEFAULT Tabla tenants
-- =========================================
-- INSERT INTO tenants (
-- 	name,
-- 	slug,
-- 	logo_url,
-- 	background_url,
-- 	primary_color,
-- 	secondary_color
-- )
-- VALUES (
-- 	'Retual Gaming',
-- 	'retual-gaming',
-- 	'https://miapp.com/logo.png',
-- 	'https://miapp.com/bg.png',
-- 	'#ff0000',
-- 	'#000000'
-- );
-- =========================================
-- UPDATE tenants
-- SET
-- 	logo_url = 'https://miapp.com/logo.png',
-- 	background_url = 'https://miapp.com/bg.png',
-- 	primary_color = '#ff0000',
-- 	secondary_color = '#000000',
-- 	language_code = 'es'
-- WHERE id = 1;
-- =========================================
-- FIN Tabla tenants
-- =========================================

-- =========================================
-- Modificación --> aplicar tenant a users
-- =========================================
ALTER TABLE users ADD COLUMN IF NOT EXISTS username VARCHAR(50); 
ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar_url TEXT; 
ALTER TABLE users ADD COLUMN IF NOT EXISTS language_code VARCHAR(10);
-- =========================================
-- 
-- =========================================

-- =========================================
-- 🤝 TRADES - Inicio
-- =========================================

-- Tabla TRADES ----------------------------
CREATE TABLE IF NOT EXISTS trades (
id SERIAL PRIMARY KEY,
tenant_id INT NOT NULL,
from_user_id INT NOT NULL,
to_user_id INT NOT NULL,
requested_figurita_id INT NOT NULL,
offered_figurita_id INT,
status VARCHAR(50) NOT NULL,
created_at TIMESTAMP DEFAULT NOW(),
updated_at TIMESTAMP DEFAULT NOW(),
completed_at TIMESTAMP,
FOREIGN KEY (tenant_id)
REFERENCES tenants(id),
FOREIGN KEY (from_user_id)
REFERENCES users(id),
FOREIGN KEY (to_user_id)
REFERENCES users(id),
FOREIGN KEY (requested_figurita_id)
REFERENCES figuritas(id),
FOREIGN KEY (offered_figurita_id)
REFERENCES figuritas(id)
);

-- =========================================
-- Tabla TRADE_EVENTS ----------------------
CREATE TABLE IF NOT EXISTS trade_events (
id SERIAL PRIMARY KEY,
trade_id INT NOT NULL,
event VARCHAR(100) NOT NULL,
performed_by_user_id INT NOT NULL,
metadata JSONB,
created_at TIMESTAMP DEFAULT NOW(),
FOREIGN KEY (trade_id)
REFERENCES trades(id),
FOREIGN KEY (performed_by_user_id)
REFERENCES users(id)
);
-- =========================================
-- Índices TRADE_EVENTS --------------------
CREATE INDEX IF NOT EXISTS idx_trades_from_user
ON trades(from_user_id);


CREATE INDEX IF NOT EXISTS idx_trades_to_user
ON trades(to_user_id);


CREATE INDEX IF NOT EXISTS idx_trade_events_trade
ON trade_events(trade_id);
-- =========================================

-- =========================================
-- TRADES - Fin
-- =========================================