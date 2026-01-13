#!/bin/bash

# Android emülatörden Excel dosyalarını çek
echo "📥 Pulling Excel files from Android emulator..."

# Hedef klasör
TARGET_DIR="lib/database/exports"
mkdir -p "$TARGET_DIR"

# ADB yolu
ADB="$HOME/Library/Android/sdk/platform-tools/adb"

# Emülatör kontrolü
if ! $ADB devices | grep -q "emulator"; then
    echo "❌ Android emulator is not running"
    exit 1
fi

# Excel dosyalarını listele
echo "📋 Available Excel files:"
$ADB shell "run-as com.example.habitsync ls -1 app_flutter/exports/" 2>/dev/null | grep ".xlsx"

# Her dosyayı çek
$ADB shell "run-as com.example.habitsync ls -1 app_flutter/exports/" 2>/dev/null | grep ".xlsx" | while read file; do
    echo "⬇️  Pulling: $file"
    $ADB exec-out run-as com.example.habitsync cat "app_flutter/exports/$file" > "$TARGET_DIR/$file"
done

echo ""
echo "✅ Done! Files in $TARGET_DIR:"
ls -lh "$TARGET_DIR"/*.xlsx 2>/dev/null || echo "No files found"
