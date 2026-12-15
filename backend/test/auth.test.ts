import { describe, expect, it } from 'vitest';
import { buatApp } from '../src/app.js';
import { hashPassword, verifikasiPassword } from '../src/auth/crypto.js';
import { buatToken, verifikasiToken } from '../src/auth/token.js';
import type { Config } from '../src/config.js';
import { buatFakeDb } from './fakeDb.js';
import { fakeLlm, teks } from './fakeLlm.js';

const baseCfg: Config = {
  port: 0,
  host: '127.0.0.1',
  geminiApiKey: '',
  geminiModel: 'test',
  geminiFallbackModels: [],
  authSecret: 'rahasia-super-panjang-minimal-32-karakter-untuk-uji',
  appKey: '',
  rateLimitPerMinute: 100,
};

describe('auth crypto & token', () => {
  it('hashPassword menghasilkan garam unik dan verifikasi timing-safe', async () => {
    const h1 = await hashPassword('sandi123');
    const h2 = await hashPassword('sandi123');
    expect(h1).toMatch(/^scrypt\$/);
    expect(h1).not.toBe(h2);
    expect(h1).not.toContain('sandi123');
    expect(await verifikasiPassword('sandi123', h1)).toBe(true);
    expect(await verifikasiPassword('salah', h1)).toBe(false);
    expect(await verifikasiPassword('sandi123', 'rusak')).toBe(false);
  });

  it('token menolak manipulasi signature dan token kadaluarsa', () => {
    const user = { id: 'u1', nama: 'Ariel', email: 'ariel@usu.ac.id' };
    const t = buatToken(user, baseCfg.authSecret!, 60, 1_000_000);
    expect(verifikasiToken(t, baseCfg.authSecret!, 1_030_000)).toEqual(user);
    expect(verifikasiToken(t, baseCfg.authSecret!, 1_070_000)).toBeNull(); // expired
    expect(verifikasiToken(`${t}x`, baseCfg.authSecret!, 1_030_000)).toBeNull(); // tampered
    expect(verifikasiToken(t, 'secret-salah', 1_030_000)).toBeNull();
  });
});

describe('REST /api/auth/*', () => {
  it('register -> login -> /api/auth/me berhasil dan menolak email duplikat beda huruf', async () => {
    const db = buatFakeDb();
    const app = await buatApp(baseCfg, fakeLlm([teks('ok')]), db);

    const reg = await app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: { nama: 'Ariel Afriza', email: 'Ariel@USU.ac.id', password: 'password123' },
    });
    expect(reg.statusCode).toBe(201);
    const { user } = reg.json();
    expect(user.email).toBe('ariel@usu.ac.id');
    expect(db.users[0]!.password_hash).toMatch(/^scrypt\$/);

    const dup = await app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: { nama: 'Lain', email: '  ariel@usu.ac.id ', password: 'password456' },
    });
    expect(dup.statusCode).toBe(409);
    expect(dup.json().error).toBe('Email sudah terdaftar');

    const salah = await app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'ariel@usu.ac.id', password: 'salah' },
    });
    expect(salah.statusCode).toBe(401);

    const login = await app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'ARIEL@USU.AC.ID', password: 'password123' },
    });
    expect(login.statusCode).toBe(200);
    const { token, user: logged } = login.json();
    expect(token).toBeTruthy();
    expect(logged.id).toBe(user.id);

    const me = await app.inject({
      method: 'GET',
      url: '/api/auth/me',
      headers: { authorization: `Bearer ${token}` },
    });
    expect(me.statusCode).toBe(200);
    expect(me.json().user).toEqual(logged);
  });

  it('tanpa DATABASE_URL: /health tetap 200 dan /api/chat tetap hidup, /api/auth menjawab 503 ramah', async () => {
    const app = await buatApp({ ...baseCfg, databaseUrl: '' }, fakeLlm([teks('Tripy tetap hidup')]));
    const health = await app.inject({ method: 'GET', url: '/health' });
    expect(health.statusCode).toBe(200);
    expect(health.json().database).toBe('belum-dikonfigurasi');

    const chat = await app.inject({
      method: 'POST',
      url: '/api/chat',
      payload: { pesan: [{ role: 'user', text: 'halo' }] },
    });
    expect(chat.statusCode).toBe(200);
    expect(chat.payload).toContain('Tripy tetap hidup');

    const reg = await app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: { nama: 'Tes User', email: 'tes@example.com', password: 'password123' },
    });
    expect(reg.statusCode).toBe(503);
  });
});
