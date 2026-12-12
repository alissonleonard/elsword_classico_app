# Elsword Clássico

App Android (Flutter) de guia do servidor Elsword Clássico: bosses, itens e sets, guia de up e simulador de build. Funciona 100% no aparelho, sem internet.

## Comandos

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera os .g.dart (não versionados)
flutter run
flutter analyze
flutter test
flutter build apk --release
```

O site estático é outro projeto, em `C:\Aplicativos\elsword_classico_site`.
