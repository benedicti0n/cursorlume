#!/bin/zsh
set -e

SOURCE_DIR="owlet"
DEST_DIR="Resources/Cursors/owlet"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: $SOURCE_DIR not found in project root."
    exit 1
fi

mkdir -p "$DEST_DIR"
cp "$SOURCE_DIR"/*.png "$DEST_DIR/"

echo "Copied owlet assets to $DEST_DIR"
