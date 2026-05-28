# Guía de Configuración e Integración: GitHub, Vercel y Supabase

Este documento describe detalladamente los pasos necesarios para conectar este proyecto local del ERP con **GitHub** para control de versiones, **Vercel** para despliegues continuos (CI/CD) automáticos con cada `git push`, y **Supabase** para aplicar migraciones de base de datos directamente desde el entorno local o el agente de IA.

---

## 🛠️ Requisitos Previos

Asegúrate de contar con cuentas creadas en las siguientes plataformas:
1. **GitHub**: [github.com](https://github.com)
2. **Vercel**: [vercel.com](https://vercel.com)
3. **Supabase**: [supabase.com](https://supabase.com)

---

## 1. Conexión con GitHub

Actualmente, el proyecto ya está inicializado con Git de forma local y tiene su commit inicial listo. Sigue estos pasos para subirlo a la nube:

1. Ve a tu cuenta de **GitHub** y haz clic en **"New"** para crear un nuevo repositorio.
2. Nómbralo como prefieras (ej. `people-care-erp`).
3. **IMPORTANTE**: Déjalo vacío. **No** selecciones inicializar con README, `.gitignore` ni Licencia (el proyecto local ya cuenta con todo esto).
4. Copia la URL del repositorio HTTPS que te proporciona GitHub (será similar a `https://github.com/tu-usuario/people-care-erp.git`).
5. Abre tu terminal en este directorio y ejecuta los siguientes comandos para enlazar y subir tu código:

```bash
# 1. Enlaza el repositorio remoto
git remote add origin https://github.com/tu-usuario/people-care-erp.git

# 2. Renombra la rama principal a 'main' si no está configurada así
git branch -M main

# 3. Sube el código local al repositorio remoto
git push -u origin main
```

---

## 2. Configuración de Despliegue Automático en Vercel (CI/CD)

Vercel se integrará directamente con tu repositorio de GitHub. De esta manera, cada cambio que subas a la rama `main` iniciará un despliegue automático en segundos.

1. Ve al panel de control de **Vercel** y haz clic en **"Add New..."** > **"Project"**.
2. Vercel te pedirá importar un repositorio. Selecciona tu cuenta de GitHub (si no está vinculada, haz clic en añadir cuenta) e importa el repositorio `people-care-erp`.
3. En la sección de **Configure Project**:
   - **Framework Preset**: Next.js (se detectará automáticamente).
   - **Root Directory**: `./`.
   - **Build and Output Settings**: Déjalos por defecto.
4. **Variables de Entorno (Environment Variables)**:
   - Expande la sección de variables de entorno y añade las credenciales de tu proyecto de Supabase (las obtendrás en el siguiente paso):
     - Nombre: `NEXT_PUBLIC_SUPABASE_URL` | Valor: *[Tu URL de Supabase]*
     - Nombre: `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Valor: *[Tu API Key Anon de Supabase]*
5. Haz clic en **"Deploy"**.

Una vez terminado el despliegue inicial, **cualquier comando `git push` a GitHub detonará un nuevo despliegue automático en Vercel**.

---

## 3. Configuración de Supabase para Migraciones desde la CLI

Para permitir que el agente de IA (o tú mismo) aplique esquemas y cambios SQL en la base de datos de Supabase de forma remota, configuramos la herramienta Supabase CLI:

### Paso A: Generar tu Token de Acceso Personal en Supabase
1. Ve a [Supabase Access Tokens](https://supabase.com/dashboard/account/tokens).
2. Haz clic en **"Generate new token"**.
3. Dale un nombre (ej. `erp-cli-token`) y copia el token generado. **Guárdalo en un lugar seguro**, ya que no podrás volver a verlo.

### Paso B: Autenticar la CLI Localmente
Ejecuta el siguiente comando en la terminal reemplazando `<TU_TOKEN>` con el token generado:

```bash
npx supabase login --token <TU_TOKEN>
```

### Paso C: Enlazar el Proyecto con Supabase Remoto
1. Ve a la consola web de tu proyecto de Supabase.
2. Entra en **Project Settings** (el icono de engranaje abajo a la izquierda) > **General**.
3. Copia el **Reference ID** (un código alfanumérico corto, ej: `abcdefghijklmnopqrsu`).
4. Ejecuta el comando de enlace local (reemplaza `<TU_REFERENCE_ID>` con el código copiado):

```bash
npx supabase link --project-ref <TU_REFERENCE_ID>
```

*Nota: Te pedirá ingresar la contraseña de la base de datos que configuraste al crear el proyecto en Supabase.*

---

## 🚀 Cómo Aplicar Cambios y Migraciones en Supabase en el Futuro

Una vez enlazados los servicios, el flujo para crear nuevas tablas, modificar tipos o actualizar políticas de seguridad es sumamente sencillo:

1. **Crear una nueva migración local**:
   Si quieres hacer un cambio (por ejemplo, agregar una tabla de `clientes`), podemos ejecutar:
   ```bash
   npx supabase migration new add_clientes_table
   ```
   Esto creará un archivo SQL en la carpeta `supabase/migrations/` con una marca de tiempo.

2. **Escribir el código SQL**:
   Escribiremos las sentencias DDL (`create table ...`, `alter table ...`) dentro de ese archivo de migración.

3. **Probar localmente (Opcional)**:
   Si tienes Docker instalado y corriendo, puedes levantar un entorno local de Supabase con `npx supabase start` y aplicar las migraciones localmente para validar que funcionen antes de ir a producción.

4. **Aplicar a Producción (Base de Datos Remota)**:
   Cuando los archivos estén listos y quieras que afecten la base de datos de producción conectada, simplemente indícame (o ejecuta tú mismo en la terminal):
   ```bash
   npx supabase db push
   ```
   Esto comparará las migraciones locales con las ya aplicadas en la base de datos remota de Supabase y ejecutará únicamente las nuevas de forma secuencial y transaccional.

---

## 📝 Resumen del Flujo Diario de Desarrollo

Cuando estemos programando y construyendo el ERP:
1. Yo crearé los componentes visuales de Next.js y los archivos de migración SQL.
2. Validaremos la compilación local (`npm run build`).
3. Haremos commit y push a GitHub:
   ```bash
   git add .
   git commit -m "feat: agregada pantalla de control y tabla de asistencia"
   git push origin main
   ```
4. **Vercel** desplegará la interfaz del ERP de inmediato en la web.
5. Si cambiamos la base de datos, ejecutaremos `npx supabase db push` para actualizar Supabase.
