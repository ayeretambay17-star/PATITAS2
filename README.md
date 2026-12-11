# Patitas

Aplicación estática en HTML, CSS y JavaScript vanilla. Los datos se guardan en Supabase; no usa servidor propio ni proceso de compilación.

## Archivos principales

- `index.html`, `styles.css`, `app.js`: interfaz y lógica del prototipo.
- `supabase-config.js`: URL pública y clave publishable/anon del proyecto Supabase.
- `supabase/migrations/20261130180000_initial_schema.sql`: tablas, RLS y operaciones seguras de stock/ventas.

## Preparación de Supabase

1. Creá un proyecto en Supabase.
2. Abrí **SQL Editor -> New query**, pegá el contenido del archivo de migración y ejecutalo una sola vez en el proyecto nuevo.
3. En **Project Settings -> API**, copiá la Project URL y la clave pública `publishable` (o `anon`).
4. Reemplazá los dos valores de `supabase-config.js`. Esos valores son públicos en una aplicación web; no pegues una clave `service_role` ahí.
5. En **Authentication -> Settings -> User Signups**, desactivá **Allow new users to sign up**. Luego, en **Authentication -> Users**, creá las cuentas autorizadas.
6. La base inicia vacía. Cargá los registros desde el sistema; no se importan automáticamente los datos que haya en el `localStorage` del prototipo.

RLS queda habilitado en las cuatro tablas. Todo usuario autenticado del proyecto comparte los mismos datos y permisos, según el alcance elegido. No hay separación por clínica ni roles de administrador en esta primera versión.

## Ejecutar localmente

Abrí esta carpeta en VS Code, instalá la extensión **Live Server** si todavía no la tenés, y elegí **Open with Live Server** sobre `index.html`. Se necesita servir la página por HTTP para que el navegador se comunique correctamente con Supabase; no hay compilación ni servidor de aplicación.

La página se puede abrir directamente para revisar el diseño, pero para iniciar sesión y cargar o guardar información necesitás configurar la URL/clave y haber ejecutado el SQL.

## GitHub y Vercel

1. Creá un repositorio vacío en GitHub y subí el contenido de esta carpeta a la rama `main`. No subas archivos `.env`, respaldos ni claves `service_role`.
2. En Vercel, elegí **Add New -> Project**, importá ese repositorio y desplegá la rama `main`. No hace falta framework, build command ni output directory; el proyecto se sirve como sitio estático desde la raíz.
3. Para esta página estática, Vercel no inserta variables de entorno automáticamente en JavaScript del navegador. La configuración pública se realiza en `supabase-config.js`; luego de actualizarlo, subí el cambio para que Vercel despliegue la configuración.
4. Revisá la consola del navegador y los logs de despliegue si hay errores. Nunca publiques la clave `service_role`.

No se han creado commits, repositorios remotos ni despliegues.
