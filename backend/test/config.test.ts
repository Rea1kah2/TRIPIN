import { describe, expect, it } from 'vitest';
import { loadConfig, normalisasiModel } from '../src/config.js';

describe('config', () => {
  it('menormalkan nama model pensiun ke model aktif', () => {
    expect(normalisasiModel('gemini-2.0-flash')).toBe('gemini-2.5-flash');
    expect(normalisasiModel('gemini-1.5-flash')).toBe('gemini-2.5-flash');
    expect(normalisasiModel('gemini-2.0-flash-lite')).toBe('gemini-3.5-flash-lite');
    expect(normalisasiModel('gemini-2.5-flash-lite')).toBe('gemini-3.5-flash-lite');
    expect(normalisasiModel('gemini-1.5-flash-8b')).toBe('gemini-3.5-flash-lite');
    expect(normalisasiModel('gemini-2.5-flash')).toBe('gemini-2.5-flash');
  });

  it('loadConfig memetakan env lama dan men-deduplikasi cadangan terhadap model utama', () => {
    const cfg = loadConfig({
      GEMINI_MODEL: 'gemini-2.0-flash',
      GEMINI_FALLBACK_MODELS: 'gemini-2.0-flash,gemini-3.5-flash-lite,gemini-2.5-flash-lite,gemini-3.1-flash-lite',
      TAVILY_API_KEY: '  tvly-demo  ',
    });
    expect(cfg.geminiModel).toBe('gemini-2.5-flash');
    expect(cfg.geminiFallbackModels).toEqual(['gemini-3.5-flash-lite', 'gemini-3.1-flash-lite']);
    expect(cfg.tavilyApiKey).toBe('tvly-demo');
  });

  it('loadConfig memakai default gemini-2.5-flash dengan rantai cadangan lengkap', () => {
    const cfg = loadConfig({});
    expect(cfg.geminiModel).toBe('gemini-2.5-flash');
    expect(cfg.geminiFallbackModels[0]).toBe('gemini-3.5-flash-lite');
    expect(cfg.geminiFallbackModels.length).toBeGreaterThanOrEqual(4);
    expect(cfg.geminiFallbackModels).not.toContain('gemini-2.5-flash');
  });
});
