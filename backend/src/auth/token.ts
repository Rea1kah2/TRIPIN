import { createHmac, timingSafeEqual } from 'node:crypto';

export interface AuthUser {
  id: string;
  nama: string;
  email: string;
}

interface TokenPayload {
  sub: string;
  nama: string;
  email: string;
  exp: number; // unix seconds
}

const TTL_DEFAULT_DETIK = 30 * 24 * 3600; // 30 hari

function tandaTangan(data: string, secret: string): Buffer {
  return createHmac('sha256', secret).update(data).digest();
}

export function buatToken(
  user: AuthUser,
  secret: string,
  ttlDetik = TTL_DEFAULT_DETIK,
  sekarangMs = Date.now(),
): string {
  const payload: TokenPayload = {
    sub: user.id,
    nama: user.nama,
    email: user.email,
    exp: Math.floor(sekarangMs / 1000) + ttlDetik,
  };
  const encoded = Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  const sig = tandaTangan(encoded, secret).toString('base64url');
  return `${encoded}.${sig}`;
}

export function verifikasiToken(token: string, secret: string, sekarangMs = Date.now()): AuthUser | null {
  if (!token || !secret) return null;
  const titik = token.indexOf('.');
  if (titik <= 0 || titik === token.length - 1 || token.indexOf('.', titik + 1) !== -1) return null;

  const encoded = token.slice(0, titik);
  const sigStr = token.slice(titik + 1);
  try {
    const sigMasuk = Buffer.from(sigStr, 'base64url');
    const sigBenar = tandaTangan(encoded, secret);
    if (sigMasuk.length !== sigBenar.length || !timingSafeEqual(sigMasuk, sigBenar)) return null;

    const payload = JSON.parse(Buffer.from(encoded, 'base64url').toString('utf8')) as Partial<TokenPayload>;
    if (
      typeof payload.sub !== 'string' ||
      typeof payload.nama !== 'string' ||
      typeof payload.email !== 'string' ||
      typeof payload.exp !== 'number'
    ) {
      return null;
    }
    if (payload.exp <= Math.floor(sekarangMs / 1000)) return null;
    return { id: payload.sub, nama: payload.nama, email: payload.email };
  } catch {
    return null;
  }
}

export function ambilBearerToken(authHeader: string | undefined): string | null {
  if (!authHeader) return null;
  const m = /^Bearer\s+(\S+)$/i.exec(authHeader.trim());
  return m ? m[1]! : null;
}
