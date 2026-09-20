# 📘 Guía de Trabajo en Equipo (Git & GitHub)

Bienvenido al repositorio. Para mantener el código ordenado y evitar conflictos, utilizamos un flujo de trabajo basado en ramas personales y revisiones de código.

## 📌 La Regla de Oro
**Nadie sube código directamente a la rama `main`.** 
La rama `main` está protegida. Todo el trabajo se realiza en nuestras respectivas ramas personales y, cuando está listo, se integra mediante un **Pull Request (PR)**.

---

## 🔄 1. Antes de empezar a programar (Actualizar)
Antes de escribir cualquier línea de código nuevo, asegúrate de tener la última versión del proyecto.

```bash
git switch main
git pull origin main
```

## 🌿 2. Trabajar en tu rama personal
Nunca trabajes en `main`. Muévete a tu rama asignada antes de modificar archivos.

**Para cambiarte a tu rama:**
```bash
git switch nombre-de-tu-rama
```
*(Ejemplo: `git switch Adri` o `git switch Guille`)*

**Si necesitas actualizar tu rama con lo último de main:**
```bash
git merge main
```

## 💾 3. Guardar y subir tus cambios
Cuando hayas terminado una tarea o quieras respaldar tu trabajo en GitHub, sigue estos pasos (asegúrate de estar en tu rama):

1. **Ver qué archivos modificaste:**
   ```bash
   git status
   ```
2. **Preparar todos los archivos modificados:**
   ```bash
   git add .
   ```
3. **Empaquetar los cambios con un mensaje claro:**
   ```bash
   git commit -m "Agrega la sección de contacto en el inicio"
   ```
4. **Subir los cambios a tu rama en GitHub:**
   ```bash
   git push origin nombre-de-tu-rama
   ```

## 🚀 4. Cómo pasar tus cambios a la rama principal (main)
Como `main` está bloqueada, no puedes usar `git push origin main`. Debes hacer lo siguiente:

1. Sube los cambios a tu rama personal (Paso 3).
2. Ve a la página del repositorio en **GitHub**.
3. Verás un botón verde que dice **"Compare & pull request"**. Haz clic ahí.
4. Ponle un título descriptivo a tu trabajo y crea el Pull Request.
5. **Avisa a tu compañero** para que entre a GitHub, revise tu código y apruebe (Approve) el Pull Request.
6. Una vez aprobado, presiona **"Merge pull request"** para unirlo finalmente a `main`.

---

## 🛠️ Comandos Útiles (Cheat Sheet)

* `git status` : Muestra en qué rama estás y qué archivos han sido modificados. **¡Úsalo siempre si tienes dudas!**
* `git branch` : Lista todas las ramas que tienes en tu computadora. La rama actual tendrá un asterisco (*).
* `git log` : Muestra el historial de "commits" (guardados) que se han hecho. Presiona `q` para salir.
* `git checkout -- <archivo>` : Descarta los cambios no guardados en un archivo específico y lo devuelve a como estaba en el último commit.
* `git stash` : Guarda temporalmente cambios que aún no quieres "commitear" para dejar tu espacio limpio. (`git stash pop` para recuperarlos).
