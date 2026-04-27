#!/usr/bin/env fish
# ~/.local/bin/nueva-nota-cli.fish

set DIR_NOTAS "$HOME/Documentos/Notas"
set HIST_FILE "$HOME/.local/share/nota-tags-history.txt"
mkdir -p (dirname $HIST_FILE) $DIR_NOTAS

# 🔍 Detección inteligente del editor (ID CORRECTO)
set EDITOR_CMD "xdg-open"

if command -v apostrophe >/dev/null 2>&1
    set EDITOR_CMD "apostrophe"
else if command -v flatpak >/dev/null 2>&1 && flatpak list --app 2>/dev/null | grep -q "org.gnome.gitlab.somas.Apostrophe"
    set EDITOR_CMD "flatpak run org.gnome.gitlab.somas.Apostrophe"
else if command -v snap >/dev/null 2>&1 && snap list 2>/dev/null | grep -qi apostrophe
    set EDITOR_CMD "snap run apostrophe"
end

# 📝 Título (read -P es nativo de fish y no muestra "read>")
read -P "📝 Título: " TITULO
test -z "$TITULO" && set TITULO "Sin título"

# 📅 Fecha
set FECHA_DEF (date +%d-%m-%Y)
read -P "📅 Fecha (DD-MM-YYYY) [$FECHA_DEF]: " FECHA_IN
test -z "$FECHA_IN" && set FECHA $FECHA_DEF || set FECHA $FECHA_IN

# 🏷️ Tags con sugerencias
set SUG ""
test -f $HIST_FILE && set SUG (string join ", " (cat $HIST_FILE | sort -u | tail -10))
read -P "🏷️ Tags (sep. comas/espacios) [$SUG]: " TAGS_IN
test -z "$TAGS_IN" && set TAGS_IN "tag1, tag2"

# 🔀 Procesar tags
set RAW (string replace , ' ' "$TAGS_IN" | string trim)
set LIST (string split ' ' $RAW)
set CLEAN (string match -v '^$' $LIST)
set YAML (for t in $CLEAN; echo "\"$t\""; end | string join ", ")

# 📚 Actualizar historial (sin duplicados)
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
set SAFE_NAME (string replace -a ' ' '-' (string lower "$TITULO")).md
test "$SAFE_NAME" = ".md" && set SAFE_NAME "nota-$TS.md"
set RUTA "$DIR_NOTAS/$SAFE_NAME"
test -f $RUTA && set RUTA "$DIR_NOTAS/nota-$TS-$SAFE_NAME"

begin
    echo "---"
    echo "title: \"$TITULO\""
    echo "tags: [ $YAML ]"
    echo "author: \"Prof. Javier Rodríguez\""
    echo "date: $FECHA"
    echo "---"
    echo ""
end > $RUTA

eval $EDITOR_CMD $RUTA & 
echo "✅ Nota creada: $RUTA"
