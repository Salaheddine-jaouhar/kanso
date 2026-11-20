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

# ML Kit finds its parts at start-up by name and creates them with an
# empty constructor ("component registrars"). R8 removed those
# constructors, so text reading silently failed in the release app
# ("NoSuchMethodException: …TextRegistrar.<init>", seen on the phone in
# M10). Keep ML Kit's classes as they are.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { <init>(); }
-dontwarn com.google.firebase.components.ComponentRegistrar
