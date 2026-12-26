-- HK23 — 0013 · límites a lo que la llave pública (anon) puede escribir
--
-- NO SE HA CORRIDO. Córrelo tú en el SQL editor de Supabase (proyecto iiqhhglgjsbnuihythko).
-- Se puede correr dos veces: borra y vuelve a crear cada restricción.
--
-- Qué hace: la llave pública vive en el HTML, así que cualquiera puede escribir en estas
-- tablas. Este archivo NO apaga esas escrituras (VIGÍA, MVB, inquilinos y NeuralHub las
-- usan desde el navegador): les pone tope de tamaño y valores válidos, para que nadie
-- pueda meter textos gigantes, niveles inventados o fechas falsas.
--
-- Las restricciones van con NOT VALID: no revisan las filas que ya existen, solo las nuevas.
-- Para deshacer: alter table <tabla> drop constraint <nombre>;  (los nombres están abajo)
--
-- Lo que este archivo NO arregla (necesita que el dueño escriba por un /api con clave
-- de servidor, no con la llave pública):
--   · cualquiera puede editar o borrar una galaxia de inquilino (universe_galaxies, update anon)
--   · la columna universe_galaxies.code (código del inquilino) se puede leer con la llave pública
--   · cualquiera puede editar o borrar los nodos de NeuralHub (hk23.entities con meta->>'nh'='1')

begin;

-- ── VIGÍA · presencia ──
alter table universe_presence drop constraint if exists presence_limits;
alter table universe_presence add constraint presence_limits check (
      char_length(id) <= 24
  and (name is null or char_length(name) <= 40)
  and (tier is null or tier in ('visita','referido','obsesionado','socio'))
  and (last_seen is null or last_seen <= now() + interval '5 minutes')
) not valid;

-- ── MUNDO MVB · eventos ──
alter table universe_events drop constraint if exists events_limits;
alter table universe_events add constraint events_limits check (
      char_length(id) <= 24
  and coalesce(char_length(cat), 0)    <= 40
  and coalesce(char_length(name), 0)   <= 120
  and coalesce(char_length(venue), 0)  <= 120
  and coalesce(char_length(zona), 0)   <= 80
  and coalesce(char_length("when"), 0) <= 80
  and coalesce(char_length(price), 0)  <= 60
  and coalesce(char_length(lineup), 0) <= 2000
  and coalesce(char_length(tags), 0)   <= 500
  and coalesce(char_length(why), 0)    <= 2000
  and (fire is null or fire between 0 and 100)
  and (px is null or px between 0 and 1)
  and (py is null or py between 0 and 1)
  and (created_at is null or created_at <= now() + interval '5 minutes')
) not valid;

-- ── INQUILINOS · galaxias ──
alter table universe_galaxies drop constraint if exists galaxies_limits;
alter table universe_galaxies add constraint galaxies_limits check (
      slug ~ '^[a-z0-9-]{1,40}$'
  and coalesce(char_length(name), 0)   <= 80
  and coalesce(char_length(code), 0)   <= 40
  and coalesce(char_length(sub), 0)    <= 160
  and coalesce(char_length(bio), 0)    <= 2000
  and coalesce(char_length(color), 0)  <= 32
  and coalesce(char_length(form), 0)   <= 32
  and coalesce(char_length(bg), 0)     <= 500
  and (tier is null or tier in ('visita','referido','obsesionado'))   -- un inquilino nunca es socio
  and coalesce(char_length(agents), 0) <= 4000
  and coalesce(char_length(links), 0)  <= 4000
  and coalesce(char_length(nodes), 0)  <= 60000
) not valid;

commit;

-- Para comprobar después de correrlo (debe listar las tres):
-- select conrelid::regclass, conname from pg_constraint
--  where conname in ('presence_limits','events_limits','galaxies_limits');
