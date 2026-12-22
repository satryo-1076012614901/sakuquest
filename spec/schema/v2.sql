CREATE TABLE "user_profile" ("id" INTEGER NOT NULL CHECK("id" = 1), "name" TEXT NOT NULL, "birth_date" TEXT NOT NULL, "gender" TEXT NULL, "photo_path" TEXT NULL, "conditions" TEXT NOT NULL, "essential_monthly_expense" INTEGER NOT NULL, "coverage_months" INTEGER NOT NULL, PRIMARY KEY ("id"));

CREATE TABLE "envelopes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "kind" TEXT NOT NULL, "sort_order" INTEGER NOT NULL DEFAULT 0, "is_archived" INTEGER NOT NULL DEFAULT 0 CHECK ("is_archived" IN (0, 1)));

CREATE TABLE "debts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "category" TEXT NOT NULL, "remaining_principal" INTEGER NOT NULL, "monthly_installment" INTEGER NOT NULL, "due_date" TEXT NULL);

CREATE TABLE "risk_items" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "estimated_cost" INTEGER NOT NULL);

CREATE TABLE "transactions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "type" TEXT NOT NULL, "amount" INTEGER NOT NULL CHECK("amount" > 0), "from_envelope_id" INTEGER NULL REFERENCES envelopes (id), "to_envelope_id" INTEGER NULL REFERENCES envelopes (id), "debt_id" INTEGER NULL REFERENCES debts (id) ON DELETE SET NULL, "note" TEXT NULL, "occurred_at" INTEGER NOT NULL, "input_source" TEXT NOT NULL, "principal_amount" INTEGER NULL);

CREATE TABLE "level_status" ("level" TEXT NOT NULL, "achieved_at" INTEGER NOT NULL, "is_refilling" INTEGER NOT NULL CHECK ("is_refilling" IN (0, 1)), "last_target" INTEGER NOT NULL, PRIMARY KEY ("level"));
