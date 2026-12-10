# google_mlkit_text_recognition refers to the Chinese, Devanagari, Japanese
# and Korean recognizers, which the app does not ship (it reads Latin digits
# only). Without these lines R8 stops the release build with
# "Missing classes detected while running R8".
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
