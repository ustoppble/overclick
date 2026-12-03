ALTER TABLE "execution_attempt" ALTER COLUMN "tokens_in" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "execution_attempt" ALTER COLUMN "tokens_out" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "execution_attempt" ALTER COLUMN "tokens_cache" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "execution_attempt" ALTER COLUMN "duration_ms" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "execution_attempt" ALTER COLUMN "server_duration_ms" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt" ALTER COLUMN "tokens_in" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt" ALTER COLUMN "tokens_out" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt" ALTER COLUMN "tokens_cache" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt" ALTER COLUMN "duration_ms" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt" ALTER COLUMN "server_duration_ms" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt_report" ALTER COLUMN "tokens_in" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt_report" ALTER COLUMN "tokens_out" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt_report" ALTER COLUMN "tokens_cache" SET DATA TYPE bigint;--> statement-breakpoint
ALTER TABLE "mission_attempt_report" ALTER COLUMN "duration_ms" SET DATA TYPE bigint;