#!/usr/bin/env fish

set DIR_NOTAS "$HOME/Documentos/Notas"
set HIST_FILE "$HOME/.local/share/nota-tags-history.txt"
mkdir -p (dirname $HIST_FILE) $DIR_NOTAS

if not command -v zenity >/dev/null 2>&1
    echo "⚠️ zenity requerido. Instálalo desde tu gestor de paquetes."
    exit 1
end

# 🔍 Detección robusta del editor
set EDITOR_CMD "xdg-open"
if command -v apostrophe >/dev/null 2>&1
    set EDITOR_CMD "apostrophe"
else if flatpak list --app 2>/dev/null | grep -q "org.gnome.gitlab.somas.Apostrophe"
    set EDITOR_CMD "flatpak run org.gnome.gitlab.somas.Apostrophe"
else if command -v snap >/dev/null 2>&1 && snap list 2>/dev/null | grep -qi apostrophe
    set EDITOR_CMD "snap run apostrophe"
end

# 📝 Título
set TITULO (zenity --entry --title="Nueva Nota" --text="Escribe el título:" --entry-text="Título")
test $status -ne 0 && exit 0
test -z "$TITULO" && set TITULO "Sin título"

# 📅 Fecha (Fallback compatible + validación automática)
set FECHA_DEF (date +%d-%m-%Y)
set FECHA (zenity --entry --title="Fecha" --text="Formato: YYYY-MM-DD (hoy por defecto):" --entry-text="$FECHA_DEF")
test $status -ne 0 && exit 0
test -z "$FECHA" && set FECHA $FECHA_DEF

# Validar formato DD-MM-YYYY
if not string match -q '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' "$FECHA"
    notify-send "⚠️ Formato inválido" "Se usará la fecha de hoy: $FECHA_DEF"
    set FECHA $FECHA_DEF
end

# 🏷️ Tags
set SUG ""
test -f $HIST_FILE && set SUG (string join ", " (cat $HIST_FILE | sort -u | tail -10))
set TAGS_IN (zenity --entry --title="Tags" --text="Separados por comas o espacios:" --entry-text="$SUG")
test $status -ne 0 && exit 0
test -z "$TAGS_IN" && set TAGS_IN "tag1, tag2"

# 🔀 Procesar tags
set RAW (string replace , ' ' "$TAGS_IN" | string trim)
set LIST (string split ' ' $RAW)
set CLEAN (string match -v '^$' $LIST)
set YAML (for t in $CLEAN; echo "\"$t\""; end | string join ", ")

# 📚 Historial (sin duplicados)
set EXIST ""
test -f $HIST_FILE && set EXIST (cat $HIST_FILE)
for t in $CLEAN
    if not contains $t $EXIST
        echo "$t" >> $HIST_FILE
        set EXIST $EXIST $t
    end
end

# 📄 Crear archivo
set TS (date +%d%m%Y-%H%M%S)
set RUTA "$DIR_NOTAS/nota-$TS.md"

begin
    echo "---"
    echo "title: \"$TITULO\""
    echo "tags: [ $YAML ]"
    echo "author: \"Prof. Javier Rodríguez\""
    echo "date: $FECHA"
    echo "---"
    echo ""
end > $RUTA

notify-send "✅ Nota creada" "$RUTA" -i text-x-markdown 2>/dev/null
eval $EDITOR_CMD "$RUTA" &
