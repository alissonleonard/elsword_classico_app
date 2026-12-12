# Incluído automaticamente pelo plugin do Flutter no build de release.

# O plugin do ML Kit referencia os modelos de chinês, devanágari, japonês e
# coreano, mas o app só usa o alfabeto latino (leitura do print de status) e
# esses pacotes não vão no APK.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
