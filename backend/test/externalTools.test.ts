import { describe, expect, it, vi } from 'vitest';
import { cariInfoUmum, cekCuaca } from '../src/ai/externalTools.js';

function jsonRes(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

describe('externalTools', () => {
  it('cekCuaca: mengambil koordinat kota dan cuaca real-time dari Open-Meteo', async () => {
    const fetchFn = vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes('geocoding-api.open-meteo.com')) {
        return jsonRes({
          results: [
            { name: 'Medan', admin1: 'Sumatera Utara', country: 'Indonesia', country_code: 'ID', latitude: 3.5952, longitude: 98.6722 },
          ],
        });
      }
      return jsonRes({
        timezone: 'Asia/Jakarta',
        current: {
          time: '2026-12-10T09:00',
          temperature_2m: 29.5,
          apparent_temperature: 33.1,
          relative_humidity_2m: 78,
          wind_speed_10m: 8.2,
          precipitation: 0,
          weather_code: 1,
        },
        daily: {
          time: ['2026-12-10', '2026-12-11'],
          weather_code: [1, 61],
          temperature_2m_min: [24, 23],
          temperature_2m_max: [32, 30],
          precipitation_probability_max: [20, 75],
        },
      });
    }) as unknown as typeof fetch;

    const hasil = await cekCuaca({ lokasi: 'Medan', fetchFn });
    expect(hasil.error).toBeUndefined();
    expect(hasil.lokasi).toBe('Medan, Sumatera Utara, Indonesia');
    expect((hasil.saatIni as Record<string, unknown>).kondisi).toBe('Cerah berawan');
    expect((hasil.saatIni as Record<string, unknown>).suhuC).toBe(29.5);
    expect((hasil.prakiraan3Hari as Array<Record<string, unknown>>)[1]?.kondisi).toBe('Hujan ringan');
  });

  it('cekCuaca: memakai posisi GPS bila nama lokasi tidak disebut', async () => {
    const fetchFn = vi.fn(async () =>
      jsonRes({
        timezone: 'Asia/Jakarta',
        current: { time: '2026-12-10T09:00', temperature_2m: 26, weather_code: 0 },
        daily: { time: [], weather_code: [], temperature_2m_min: [], temperature_2m_max: [], precipitation_probability_max: [] },
      }),
    ) as unknown as typeof fetch;

    const hasil = await cekCuaca({ posisi: { lat: 3.59, lng: 98.67 }, fetchFn });
    expect(hasil.lokasi).toBe('Lokasi pengguna saat ini');
    expect(fetchFn).toHaveBeenCalledTimes(1); // langsung forecast tanpa geocoding
  });

  it('cekCuaca: mengembalikan pesan error ramah tanpa melempar bila lokasi & posisi kosong', async () => {
    const hasil = await cekCuaca({});
    expect(String(hasil.error)).toMatch(/Sebutkan nama kota/);
  });

  it('cariInfoUmum: memakai Wikipedia ID bila TAVILY_API_KEY kosong', async () => {
    const fetchFn = vi.fn(async () =>
      jsonRes({
        query: {
          pages: {
            '1': { index: 1, title: 'Kota Medan', extract: 'Kota Medan adalah ibu kota provinsi Sumatera Utara.' },
          },
        },
      }),
    ) as unknown as typeof fetch;

    const hasil = await cariInfoUmum({ query: 'Kota Medan', fetchFn });
    expect(hasil.sumber).toBe('Wikipedia (ID)');
    expect((hasil.hasil as Array<{ judul: string }>)[0]?.judul).toBe('Kota Medan');
  });

  it('cariInfoUmum: memakai Tavily bila API key ada, lalu fallback ke Wikipedia bila Tavily error', async () => {
    const fetchTavilyOk = vi.fn(async () =>
      jsonRes({
        answer: 'Bandara Kualanamu beroperasi 24 jam.',
        results: [{ title: 'KNO', content: 'Operasional 24 jam setiap hari.', url: 'https://example.com' }],
      }),
    ) as unknown as typeof fetch;

    const resOk = await cariInfoUmum({ query: 'jam buka Kualanamu', tavilyApiKey: 'tvly-key', fetchFn: fetchTavilyOk });
    expect(resOk.sumber).toBe('Web Search (Tavily real-time)');
    expect(resOk.ringkasan).toMatch(/24 jam/);

    const fetchFallback = vi.fn(async (input: RequestInfo | URL) => {
      if (String(input).includes('tavily.com')) return jsonRes({ error: 'quota' }, 429);
      return jsonRes({
        query: {
          pages: { '2': { index: 1, title: 'Bandar Udara Internasional Kualanamu', extract: 'Bandara utama di Deli Serdang.' } },
        },
      });
    }) as unknown as typeof fetch;

    const resFallback = await cariInfoUmum({ query: 'Kualanamu', tavilyApiKey: 'tvly-key', fetchFn: fetchFallback });
    expect(resFallback.sumber).toBe('Wikipedia (ID)');
    expect((resFallback.hasil as Array<{ judul: string }>)[0]?.judul).toMatch(/Kualanamu/);
  });
});
