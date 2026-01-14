import { z } from "zod";

const serverSchema = z.object({
  ADMIN_TOKEN: z.string().min(16),
  NODE_ENV: z.enum(["development", "test", "production"]).optional(),
});

export const env = serverSchema.parse({
  ADMIN_TOKEN: process.env.ADMIN_TOKEN,
  NODE_ENV: process.env.NODE_ENV,
});
