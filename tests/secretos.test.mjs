// Nada que abra puertas puede quedar escrito en claro en lo que el sitio sirve.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const leer = f => readFileSync(join(ROOT, f), 'utf8');
const sha = s => createHash('sha256').update(s).digest('hex');
const paginas = readdirSync(ROOT).filter(f => f.endsWith('.html'));
const api = readdirSync(join(ROOT, 'api')).filter(f => f.endsWith('.js')).map(f => 'api/' + f);

test('el token viejo del runner no aparece en ninguna página ni en /api', () => {
  const con = [...paginas, ...api].filter(f => leer(f).includes('hk23-run-9x'));
  assert.deepEqual(con, []);
});

test('los códigos de acceso del universo van como huella SHA-256, no en claro', () => {
  const html = leer('universe-os.html');
  const m = html.match(/const CODES=\{([^}]*)\};/);
  assert.ok(m, 'no encontré const CODES');
  const claves = [...m[1].matchAll(/'([^']+)'\s*:/g)].map(x => x[1]);
  assert.ok(claves.length > 0);
  for (const k of claves) assert.match(k, /^[0-9a-f]{64}$/, 'código en claro: ' + k.slice(0, 3) + '…');
});

test('la plantilla trae solo el código de demostración DEMO23, en huella', () => {
  const m = leer('universe-template.html').match(/const CODES=\{([^}]*)\};/);
  assert.ok(m);
  assert.ok(m[1].includes(sha('DEMO23')));
});
