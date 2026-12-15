import cors from '@fastify/cors';
import rateLimit from '@fastify/rate-limit';
import Fastify, { type FastifyInstance } from 'fastify';
import { buatGeminiClient } from './ai/gemini.js';
import type { LlmClient } from './ai/llm.js';
import type { Config } from './config.js';
import { pastikanMigrasi } from './db/migrate.js';
import { buatDatabase, type Database } from './db/pool.js';
import { registerAuthRoutes } from './routes/auth.js';
import { registerChatRoute } from './routes/chat.js';
import { registerReviewRoutes } from './routes/reviews.js';
import { registerUserDataRoutes } from './routes/userData.js';

export async function buatApp(
  cfg: Config,
  llmOverride?: LlmClient,
  dbOverride?: Database,
): Promise<FastifyInstance> {
  const app = Fastify({
    logger: process.env.NODE_ENV !== 'test',
    bodyLimit: 256 * 1024, // cukup untuk sinkronisasi rencana + pengeluaran dalam jumlah banyak
    trustProxy: process.env.TRUST_PROXY === 'true' || Boolean(process.env.RENDER),
  });

  await app.register(cors, { origin: true });
  await app.register(rateLimit, {
    global: false,
    errorResponseBuilder: (_req, ctx) => ({
      statusCode: 429,
      error: `Terlalu banyak permintaan. Coba lagi dalam ${Math.ceil(ctx.ttl / 1000)} detik.`,
    }),
  });

  const llm = llmOverride ?? (cfg.geminiApiKey ? buatGeminiClient(cfg.geminiApiKey, cfg.geminiModel) : undefined);

  let db: Database | undefined = dbOverride;
  let dbTerhubung = Boolean(dbOverride);
  if (!db && cfg.databaseUrl) {
    db = buatDatabase(cfg.databaseUrl);
    try {
      await pastikanMigrasi(db);
      dbTerhubung = true;
    } catch (err) {
      // Jangan jatuhkan seluruh server saat cold boot Neon; Tripy AI tetap hidup dan DB akan dicoba lagi saat request masuk.
      app.log.warn({ err }, 'Migrasi awal Neon gagal; akan dicoba ulang saat permintaan DB pertama masuk.');
    }
    const dbRef = db;
    app.addHook('onClose', async () => {
      await dbRef.close();
    });
  }

  app.get('/health', async () => ({
    status: 'ok',
    asisten: llm ? 'siap' : 'belum-dikonfigurasi',
    model: cfg.geminiModel,
    cadangan: cfg.geminiFallbackModels,
    cuaca: 'open-meteo',
    infoUmum: cfg.tavilyApiKey ? 'tavily+wikipedia' : 'wikipedia',
    database: !db ? 'belum-dikonfigurasi' : dbTerhubung ? 'terhubung' : 'menunggu-koneksi',
    auth: db && cfg.authSecret ? 'siap' : 'belum-dikonfigurasi',
  }));

  registerChatRoute(app, cfg, llm, [cfg.geminiModel, ...cfg.geminiFallbackModels]);
  registerAuthRoutes(app, cfg, db);
  registerReviewRoutes(app, cfg, db);
  registerUserDataRoutes(app, cfg, db);
  return app;
}
