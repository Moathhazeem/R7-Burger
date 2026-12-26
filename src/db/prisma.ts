import { PrismaClient } from '@prisma/client';

const prismaGlobal = globalThis as typeof globalThis & { r7Prisma?: PrismaClient };

export const prisma = prismaGlobal.r7Prisma ?? new PrismaClient();

if (process.env.NODE_ENV !== 'production') prismaGlobal.r7Prisma = prisma;

let shutdownRegistered = false;
if (!shutdownRegistered) {
  shutdownRegistered = true;
  for (const signal of ['SIGINT', 'SIGTERM'] as const) {
    process.once(signal, () => {
      void prisma.$disconnect().finally(() => process.exit(0));
    });
  }
}
