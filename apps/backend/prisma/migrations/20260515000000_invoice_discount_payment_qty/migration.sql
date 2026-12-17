-- Add quantity to service_items
ALTER TABLE "service_items"
  ADD COLUMN IF NOT EXISTS "quantity" INTEGER NOT NULL DEFAULT 1;

-- Add discount + payment_status to invoices
ALTER TABLE "invoices"
  ADD COLUMN IF NOT EXISTS "discount_type"   VARCHAR(10)   DEFAULT 'amount',
  ADD COLUMN IF NOT EXISTS "discount_value"  DECIMAL(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS "discount_amount" DECIMAL(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS "payment_status"  VARCHAR(20)   NOT NULL DEFAULT 'unpaid';
