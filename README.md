---
title: "Script Nueva Nota MarkDown"
tags: [ "linux", "scripts", ]
author: "Prof. Javier Rodríguez"
date: 26-04-2026
---

# 📝 Nueva Nota Markdown

Scripts en **Fish Shell** para crear rápidamente notas en formato Markdown con cabecera YAML (frontmatter), historial inteligente de etiquetas y apertura automática en [Apostrophe](https://gitlab.gnome.org/World/Apostrophe).

Incluye dos variantes:

- 💻 **CLI:** Interacción directa en terminal
- 🪟 **GUI:** Diálogos gráficos con `zenity` (compatible con entornos GNOME)

## ✨ Características

- ✅ Genera automáticamente el frontmatter YAML: `title`, `tags`, `author`, `date`
- 🏷️ **Historial de tags persistente:** Sugerencias automáticas basadas en uso previo (sin duplicados)
- 🔍 **Detección inteligente del editor:** Busca Apostrophe en PATH, Flatpak (`org.gnome.gitlab.somas.Apostrophe`), Snap o usa `xdg-open` como fallback
- 📅 Validación de fecha en formato `YYYY-MM-DD` con valor por defecto (hoy)
- 🔔 Notificaciones de escritorio al crear la nota
- 🛡️ Manejo robusto de errores y compatibilidad multi-distro

## 📦 Requisitos

- [Fish Shell](https://fishshell.com/) (v3.0 o superior)
- `zenity` (solo para la versión GUI)
- [Apostrophe](https://flathub.org/es/apps/org.gnome.gitlab.somas.Apostrophe) (recomendado, pero opcional gracias al fallback `xdg-open`)
- `libnotify` / `notify-send` (para notificaciones, opcional)

## 🚀 Instalación

### 1. Descargar y guardar los scripts
```bash
mkdir -p ~/.local/bin
# Guarda `nueva-nota-cli.fish` y `nueva-nota-gui.fish` en ~/.local/bin/
```
2. Dar permisos de ejecución

```bash
chmod +x ~/.local/bin/nueva-nota-cli.fish ~/.local/bin/nueva-nota-gui.fish
```

3. Añadir al PATH (si no está ya)

```bash
echo 'fish_add_path ~/.local/bin' >> ~/.config/fish/config.fish
source ~/.config/fish/config.fish
```

4. (Opcional) Crear alias rápidos

```bash
echo 'alias notac="~/.local/bin/nueva-nota-cli.fish"' >> ~/.config/fish/config.fish
echo 'alias notag="~/.local/bin/nueva-nota-gui.fish"' >> ~/.config/fish/config.fish
source ~/.config/fish/config.fish
```

🖥️ Uso
Versión Terminal (CLI)
```fish
notac
```

>Te pedirá: Título → Fecha → Tags
Las tags usadas se guardarán automáticamente y se sugerirán en futuros usos.

Versión Gráfica (GUI)

```fish
notag
```

>Aparecerán ventanas de zenity para introducir título, fecha y tags. Ideal para vincular a atajos de teclado en GNOME.

⌨️ Configurar Atajo de Teclado (GNOME)

    Ve a Configuración → Teclado → Ver y personalizar atajos → Atajos personalizados → +
    Nombre: Nueva Nota
    Comando: fish -c "notag"
    Asigna tu combinación preferida (ej: Ctrl+Shift+N)

⚙️ Configuración y Personalización

Edita las siguientes variables al inicio de ambos scripts según tus necesidades:

|          Variable          |        Descripción           |            Valor por defecto         |
|--------------------|--------------------|--------------------|
|         DIR_NOTAS           |    Directorio donde se guardarán las notas                |          ~/Documentos/Notas          |
|      HIST_FILE              |     Ruta del archivo de historial de tags               |        ~/.local/share/nota-tags-history.txt            |
|        AUTHOR            |       Autor por defecto en el YAML             |        "Prof. Javier Rodríguez"            |
|        EDITOR_CMD            |     Comando para abrir notas (auto-detectado)               |          "xdg-open"          |


	

	

💡 Personalizar frontmatter: 
Modifica el bloque begin ... end > $RUTA para añadir más campos YAML (ej: draft: false, category: blog, language: es).

🛠️ Solución de Problemas

|       Problema             |        Solución            |
|--------------------|--------------------|
|       read> aparece en terminal             |         Asegúrate de ejecutar con fish, no con sh o bash. El script ya usa read -P nativo de fish.           |
|     Zenity muestra: Esta opción no está disponible               |         Tu versión de zenity no incluye --calendar. El script ya usa --entry compatible como fallback automático.           |
|     Apostrophe no se abre               |       Verifica con flatpak list | grep apostrophe. El script detecta org.gnome.gitlab.somas.Apostrophe. Si falla, usa xdg-open y establece Apostrophe como editor .md por defecto en GNOME.             |
|      Tags no se sugieren              |      Revisa ~/.local/share/nota-tags-history.txt. Asegúrate de que el archivo existe y tiene permisos de lectura/escritura.              |
|  Fecha inválida| El script valida automáticamente YYYY-MM-DD. Si el formato falla, usará la fecha de hoy y mostrará una notificación. |



📂 Estructura de Archivos Generados

```
~/Documentos/Notas/
├── nota-20260427-143022.md
├── nota-20260428-091510.md
└── ...
```

### Contenido generado por el script:
```
---
title: "Mi Título"
tags: [ "linux", "fish", "markdown" ]
author: "Prof. Javier Rodríguez"
date: 2026-04-27
---

```


📜 Licencia
Código libre para uso personal, académico o profesional. Modifícalo, distribúyelo o adáptalo a tu flujo de trabajo sin restricciones.


![cc](JavxLogoNewBlanco.svg)
---
**Más información:**
[https://javxdesign.net](https://javxdesign.net)
