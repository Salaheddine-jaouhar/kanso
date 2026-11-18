# Rules for R8, the tool that shrinks the release app.
#
# Kanso uses ML Kit for Latin script only (TECHNICAL_REFERENCES.md §3).
# The ML Kit Flutter plugin still mentions the Chinese, Japanese, Korean and
# Devanagari readers, which we deliberately do not include. These lines tell
# R8 that those classes are missing on purpose. Kanso never asks for them,
# so this changes nothing at runtime.
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
