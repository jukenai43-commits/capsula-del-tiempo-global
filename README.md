# Cápsula del Tiempo Global

Sitio estático conectado a Supabase. Identidad visual human + relic + immersive.

## Publicar en GitHub Pages
1. En el repositorio abre **Settings → Pages**.
2. En Build and deployment selecciona **Deploy from a branch**.
3. Selecciona `main` y `/ (root)`, guarda.
4. Espera a que GitHub Pages publique el sitio.

## Configuración
`config.js` contiene únicamente la URL y la publishable key de Supabase. Nunca publicar una `service_role` key.

La recepción permanece cerrada hasta que Supabase active el lanzamiento y exista una edición en estado `collecting`. La edición 2027 está en preparación.

## Importante antes del lanzamiento
Probar envío de texto, fotografías, archivo público, reportes, acceso administrador y eliminación de aportaciones. Revisar aviso de privacidad, consentimiento, moderación y protección anti-spam. No activar la recepción hasta completar estas pruebas.
