import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto';

const PANJANG_KUNCI = 32;
const PREFIX = 'scrypt';

function scryptAsync(password: string, salt: Buffer): Promise<Buffer> {
  return new Promise((resolve, reject) => {
    scrypt(password, salt, PANJANG_KUNCI, { N: 16384, r: 8, p: 1 }, (err, derived) => {
      if (err) reject(err);
      else resolve(derived);
    });
  });
}

/** Menghasilkan hash password format `scrypt$<saltBase64>$<hashBase64>`. */
export async function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(16);
  const hash = await scryptAsync(password, salt);
  return `${PREFIX}$${salt.toString('base64')}$${hash.toString('base64')}`;
}

/** Memverifikasi password polos terhadap hash tersimpan secara timing-safe. */
export async function verifikasiPassword(password: string, tersimpan: string): Promise<boolean> {
  const bagian = tersimpan.split('$');
  if (bagian.length !== 3 || bagian[0] !== PREFIX) return false;
  try {
    const salt = Buffer.from(bagian[1]!, 'base64');
    const target = Buffer.from(bagian[2]!, 'base64');
    if (salt.length < 8 || target.length !== PANJANG_KUNCI) return false;
    const hasil = await scryptAsync(password, salt);
    return hasil.length === target.length && timingSafeEqual(hasil, target);
  } catch {
    return false;
  }
}
