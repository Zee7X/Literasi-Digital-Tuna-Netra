# Liditune hanya memakai model ML Kit huruf Latin (mencakup Bahasa Indonesia).
# Plugin google_mlkit_text_recognition mereferensikan model aksara lain yang
# tidak disertakan, jadi peringatan R8 untuk kelas tersebut diabaikan.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
