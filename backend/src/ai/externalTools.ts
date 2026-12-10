import type { Posisi } from '../data/katalog.js';

const TIMEOUT_EKSTERNAL_MS = 7_000;
const USER_AGENT = 'TRIPIN-Assistant/1.0 (https://github.com/Rea1kah2/TRIPIN)';

function deskripsiCuacaWmo(kode: number | undefined): string {
  switch (kode) {
    case 0:
      return 'Cerah';
    case 1:
      return 'Cerah berawan';
    case 2:
      return 'Berawan sebagian';
    case 3:
      return 'Mendung / berawan tebal';
    case 45:
    case 48:
      return 'Berkabut';
    case 51:
      return 'Gerimis ringan';
    case 53:
      return 'Gerimis sedang';
    case 55:
      return 'Gerimis lebat';
    case 56:
    case 57:
      return 'Gerimis dingin';
    case 61:
      return 'Hujan ringan';
    case 63:
      return 'Hujan sedang';
    case 65:
      return 'Hujan lebat';
    case 66:
    case 67:
      return 'Hujan dingin';
    case 71:
    case 73:
    case 75:
    case 77:
      return 'Salju';
    case 80:
      return 'Hujan lokal ringan';
    case 81:
      return 'Hujan lokal sedang';
    case 82:
      return 'Hujan lokal deras';
    case 85:
    case 86:
      return 'Hujan salju';
    case 95:
      return 'Badai petir';
    case 96:
    case 99:
      return 'Badai petir disertai hujan es';
    default:
      return 'Kondisi tidak diketahui';
  }
}

async function fetchJsonDenganTimeout<T>(
  url: string,
  init: RequestInit | undefined,
  fetchFn: typeof fetch,
  timeoutMs = TIMEOUT_EKSTERNAL_MS,
): Promise<T> {
  const ac = new AbortController();
  const timer = setTimeout(() => ac.abort(), timeoutMs);
  try {
    const res = await fetchFn(url, { ...init, signal: ac.signal });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return (await res.json()) as T;
  } finally {
    clearTimeout(timer);
  }
}

interface GeoResult {
  name: string;
  admin1?: string;
  country?: string;
  country_code?: string;
  latitude: number;
  longitude: number;
}

interface GeoResponse {
  results?: GeoResult[];
}

interface ForecastResponse {
  timezone?: string;
  current?: {
    time?: string;
    temperature_2m?: number;
    relative_humidity_2m?: number;
    apparent_temperature?: number;
    precipitation?: number;
    weather_code?: number;
    wind_speed_10m?: number;
  };
  daily?: {
    time?: string[];
    weather_code?: number[];
    temperature_2m_max?: number[];
    temperature_2m_min?: number[];
    precipitation_probability_max?: number[];
  };
}

export async function cekCuaca(opsi: {
  lokasi?: string;
  posisi?: Posisi;
  fetchFn?: typeof fetch;
}): Promise<Record<string, unknown>> {
  const fetchFn = opsi.fetchFn ?? fetch;
  const namaLokasi = opsi.lokasi?.trim();

  let lat: number;
  let lng: number;
  let labelLokasi: string;

  try {
    if (namaLokasi) {
      const cariGeo = async (pakaiId: boolean) => {
        const lang = pakaiId ? '&language=id' : '';
        const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(namaLokasi)}&count=5${lang}&format=json`;
        return fetchJsonDenganTimeout<GeoResponse>(url, { headers: { 'User-Agent': USER_AGENT } }, fetchFn);
      };

      let geo = await cariGeo(true);
      if (!geo.results?.length) geo = await cariGeo(false);
      const daftar = geo.results ?? [];
      if (daftar.length === 0) {
        return { error: `Lokasi "${namaLokasi}" tidak ditemukan untuk pengecekan cuaca. Coba sebutkan nama kota terdekat.` };
      }

      // Utamakan lokasi di Indonesia bila pengguna hanya menyebut nama kota singkat yang ambigu.
      const terpilih = daftar.find((r) => r.country_code === 'ID') ?? daftar[0]!;
      lat = terpilih.latitude;
      lng = terpilih.longitude;
      labelLokasi = [terpilih.name, terpilih.admin1, terpilih.country].filter(Boolean).join(', ');
    } else if (opsi.posisi) {
      lat = opsi.posisi.lat;
      lng = opsi.posisi.lng;
      labelLokasi = 'Lokasi pengguna saat ini';
    } else {
      return { error: 'Sebutkan nama kota atau wilayah yang ingin dicek cuacanya (mis. Medan, Berastagi, Danau Toba).' };
    }

    const forecastUrl =
      `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lng}` +
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m' +
      '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max' +
      '&timezone=auto&forecast_days=3';

    const data = await fetchJsonDenganTimeout<ForecastResponse>(
      forecastUrl,
      { headers: { 'User-Agent': USER_AGENT } },
      fetchFn,
    );

    const c = data.current;
    const d = data.daily;
    const prakiraan3Hari = (d?.time ?? []).map((tanggal, i) => ({
      tanggal,
      kondisi: deskripsiCuacaWmo(d?.weather_code?.[i]),
      suhuMinC: d?.temperature_2m_min?.[i],
      suhuMaksC: d?.temperature_2m_max?.[i],
      peluangHujanPersen: d?.precipitation_probability_max?.[i],
    }));

    return {
      sumber: 'Open-Meteo (real-time)',
      lokasi: labelLokasi,
      zonaWaktu: data.timezone,
      saatIni: c
        ? {
            waktu: c.time,
            kondisi: deskripsiCuacaWmo(c.weather_code),
            suhuC: c.temperature_2m,
            terasaSepertiC: c.apparent_temperature,
            kelembapanPersen: c.relative_humidity_2m,
            anginKmh: c.wind_speed_10m,
            curahHujanMm: c.precipitation,
          }
        : undefined,
      prakiraan3Hari,
    };
  } catch (err) {
    const msg = err instanceof Error ? err.message : String(err);
    return { error: `Gagal mengambil data cuaca saat ini (${msg}).` };
  }
}

interface TavilyResponse {
  answer?: string;
  results?: Array<{ title?: string; content?: string; url?: string }>;
}

interface WikiPage {
  title?: string;
  extract?: string;
  index?: number;
}

interface WikiResponse {
  query?: { pages?: Record<string, WikiPage> };
}

async function cariWikipedia(
  query: string,
  bahasa: 'id' | 'en',
  fetchFn: typeof fetch,
): Promise<Array<{ judul: string; ringkasan: string }>> {
  const url =
    `https://${bahasa}.wikipedia.org/w/api.php?action=query&generator=search` +
    `&gsrsearch=${encodeURIComponent(query)}&gsrlimit=3&prop=extracts&exintro=1&explaintext=1&exchars=750&format=json&utf8=1`;
  const data = await fetchJsonDenganTimeout<WikiResponse>(url, { headers: { 'User-Agent': USER_AGENT } }, fetchFn);
  const pages = Object.values(data.query?.pages ?? {});
  pages.sort((a, b) => (a.index ?? 99) - (b.index ?? 99));
  return pages
    .map((p) => ({
      judul: (p.title ?? '').trim(),
      ringkasan: (p.extract ?? '').replace(/\s+/g, ' ').trim().slice(0, 750),
    }))
    .filter((p) => p.judul && p.ringkasan);
}

export async function cariInfoUmum(opsi: {
  query: string;
  tavilyApiKey?: string;
  fetchFn?: typeof fetch;
}): Promise<Record<string, unknown>> {
  const fetchFn = opsi.fetchFn ?? fetch;
  const query = opsi.query.trim();
  if (!query) return { error: 'Kata kunci pencarian tidak boleh kosong.' };

  // 1. Bila TAVILY_API_KEY tersedia, pakai pencarian web real-time terlebih dahulu.
  if (opsi.tavilyApiKey) {
    try {
      const data = await fetchJsonDenganTimeout<TavilyResponse>(
        'https://api.tavily.com/search',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'User-Agent': USER_AGENT },
          body: JSON.stringify({
            api_key: opsi.tavilyApiKey,
            query,
            search_depth: 'basic',
            max_results: 4,
            include_answer: true,
          }),
        },
        fetchFn,
      );
      const hasil = (data.results ?? [])
        .map((r) => ({
          judul: (r.title ?? '').trim(),
          ringkasan: (r.content ?? '').replace(/\s+/g, ' ').trim().slice(0, 450),
          sumber: r.url,
        }))
        .filter((r) => r.judul || r.ringkasan);
      if (data.answer || hasil.length > 0) {
        return {
          sumber: 'Web Search (Tavily real-time)',
          query,
          ringkasan: data.answer,
          hasil,
        };
      }
    } catch {
      // Jatuh dengan mulus ke Wikipedia bila Tavily sedang error atau habis kuota.
    }
  }

  // 2. Fallback / default gratis tanpa API key: Wikipedia Indonesia lalu Wikipedia Inggris.
  try {
    let bahasa: 'id' | 'en' = 'id';
    let hasil = await cariWikipedia(query, 'id', fetchFn);
    if (hasil.length === 0) {
      bahasa = 'en';
      hasil = await cariWikipedia(query, 'en', fetchFn);
    }
    return {
      sumber: `Wikipedia (${bahasa.toUpperCase()})`,
      query,
      hasil,
      ...(hasil.length === 0
        ? { catatan: 'Artikel spesifik tidak ditemukan; jawab dari pengetahuan umum jika yakin, atau sampaikan keterbatasan info terbaru.' }
        : {}),
    };
  } catch (err) {
    const msg = err instanceof Error ? err.message : String(err);
    return { error: `Gagal mencari info eksternal (${msg}). Jawab dari pengetahuan umum jika memungkinkan.` };
  }
}
