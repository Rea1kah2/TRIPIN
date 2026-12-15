import 'dotenv/config';

export interface Config {
  port: number;
  host: string;
  geminiApiKey: string;
  geminiModel: string;
  /** Dicoba berurutan saat model utama kena limit/error (kuota free tier dihitung per model). */
  geminiFallbackModels: string[];
  /** Opsional: bila diisi, cari_info_umum memakai Tavily untuk pencarian web real-time sebelum fallback ke Wikipedia. */
  tavilyApiKey?: string;
  /** Connection string PostgreSQL (Neon). Jika kosong, fitur auth/sync mengembalikan 503 namun Tripy AI tetap jalan. */
  databaseUrl?: string;
  /** Kunci rahasia penandatangan token sesi (min. 32 karakter). */
  authSecret?: string;
  appKey: string;
  rateLimitPerMinute: number;
}

const DEFAULT_FALLBACK_MODELS =
  'gemini-3.5-flash-lite,gemini-3.1-flash-lite,gemini-3.6-flash,gemini-3.5-flash,gemini-3.7-flash,gemini-3.8-flash';

/** Memetakan nama model lama/pensiun ke model aktif agar env lawas tidak mematikan Tripy. */
export function normalisasiModel(m: string): string {
  const model = m.trim();
  if (model === 'gemini-2.0-flash' || model === 'gemini-1.5-flash') return 'gemini-2.5-flash';
  if (model === 'gemini-2.0-flash-lite' || model === 'gemini-2.5-flash-lite' || model === 'gemini-1.5-flash-8b') {
    return 'gemini-3.5-flash-lite';
  }
  return model;
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  const modelUtama = normalisasiModel(env.GEMINI_MODEL || 'gemini-2.5-flash');
  const fallbacks = (env.GEMINI_FALLBACK_MODELS ?? DEFAULT_FALLBACK_MODELS)
    .split(',')
    .map(normalisasiModel)
    .filter((m) => m && m !== modelUtama);

  return {
    port: Number(env.PORT ?? 3000),
    host: env.HOST ?? '0.0.0.0',
    geminiApiKey: env.GEMINI_API_KEY ?? '',
    geminiModel: modelUtama,
    geminiFallbackModels: [...new Set(fallbacks)],
    tavilyApiKey: (env.TAVILY_API_KEY ?? '').trim(),
    databaseUrl: (env.DATABASE_URL ?? '').trim(),
    authSecret: (env.AUTH_SECRET ?? '').trim(),
    appKey: env.APP_KEY ?? '',
    rateLimitPerMinute: Number(env.RATE_LIMIT_PER_MINUTE ?? 20),
  };
}
