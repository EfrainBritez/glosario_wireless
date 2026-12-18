# Glosario Wireless

Flashcards para estudiar el glosario de redes inalámbricas (95 términos).
Funciona 100 % sin internet y sin servidor: los datos están en
`assets/data/glosario_wireless.json`.

## Gestos

| Acción | Gesto |
|---|---|
| Cambiar de tarjeta | 1 dedo, izquierda o derecha |
| Dar la vuelta (EN ↔ ES) | 1 toque con 1 dedo |
| Abrir el ejemplo o fórmula | 2 dedos, de abajo hacia arriba |
| Cerrar el ejemplo | 2 dedos, de arriba hacia abajo |

Si la tarjeta está dada la vuelta y el ejemplo está abierto, todo gira junto y
el ejemplo aparece en el otro idioma. Al cambiar de tarjeta, la nueva empieza en
inglés y con el ejemplo cerrado.

En la PC: `←` `→` cambian de tarjeta, `Espacio` voltea, `↑` abre y `↓` cierra.

Qué muestra cada cara:

| | Frente (EN) | Reverso (ES) |
|---|---|---|
| Grande | Abbreviation | Siglas |
| Mediano | Full name | Nombre completo |
| Pequeño | Brief description | Descripcion corta |
| Panel | Example or formula | Ejemplo o formula |

Los términos sin sigla (`"-"` en el JSON) muestran el nombre completo como
texto grande. Las potencias como `2^56` se dibujan como superíndice.

## Empezar en la PC

1. Instala Flutter: <https://docs.flutter.dev/get-started/install>
2. En esta carpeta, genera las plataformas que quieras probar (no pisa tu código):

   ```bash
   flutter create --platforms=android,windows,web .
   ```

3. Ejecuta:

   ```bash
   flutter pub get
   flutter run -d chrome      # o: -d windows, o un celular conectado
   ```

## Generar el APK sin instalar el SDK de Android (GitHub Actions)

1. Sube esta carpeta a un repositorio de GitHub.
2. Ve a la pestaña **Actions → Build APK → Run workflow** (o haz push a `main`).
3. Cuando termine, descarga `glosario-wireless-apk` desde **Artifacts** e instala
   el `app-release.apk` en tu celular (hay que permitir instalar apps de origen desconocido).

El APK queda firmado con la clave de debug: sirve para instalar y probar, no para
publicar en Play Store.

## Estructura

```
assets/data/glosario_wireless.json   ← base de datos
lib/main.dart                        ← arranque y carga del JSON
lib/models/term.dart                 ← modelo (EN y ES de cada término)
lib/data/term_repository.dart        ← lectura del JSON
lib/screens/viewer_screen.dart       ← los 3 gestos y el visor
lib/widgets/term_card.dart           ← tarjeta, vuelta 3D y panel de ejemplo
lib/widgets/auto_fit_text.dart       ← ajusta siglas largas al tamaño de la tarjeta
lib/utils/power_text.dart            ← superíndices (2^56 → 2⁵⁶)
.github/workflows/build-apk.yml      ← compilación del APK en la nube
```

## Para agregar o corregir términos

Edita `assets/data/glosario_wireless.json`. Cada término necesita estas 8 claves:
`Siglas`, `Nombre completo`, `Descripcion corta`, `Ejemplo o formula`,
`Abbreviation`, `Full name`, `Brief description`, `Example or formula`.
Usa `"-"` en la sigla cuando no exista.
