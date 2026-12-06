# RollOS Native Launcher (Android)

Este módulo é a base nativa para que o RollOS funcione como tela inicial real do Android.

## Comportamento
- Declara a atividade como launcher HOME do Android.
- Consulta os aplicativos instalados que oferecem uma atividade de inicialização.
- Mostra automaticamente nome e ícone de cada aplicativo em uma grade.
- Abre o aplicativo ao tocar no ícone.
- Atualiza a grade quando aplicativos são instalados, removidos ou alterados e também ao voltar para a tela inicial.
- Não mantém uma lista manual: consulta o Package Manager do Android.

## Instalação e teste
Abra a pasta android-launcher no Android Studio, sincronize o Gradle, gere o APK de debug, instale em um aparelho Android e selecione RollOS como aplicativo de tela inicial padrão.

### Compilação pela linha de comando

O projeto inclui o Gradle Wrapper, portanto não é necessário instalar o Gradle manualmente. É necessário ter o Java/JDK 17 e o Android SDK com a plataforma Android 35. Na pasta `android-launcher`, execute:

```bash
./gradlew assembleDebug
```

No Windows PowerShell:

```powershell
.\gradlew.bat assembleDebug
```

O arquivo gerado fica em `app/build/outputs/apk/debug/app-debug.apk`. Para instalar com um aparelho conectado e com a depuração USB autorizada:

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

Também existe o workflow `Android APK` no GitHub Actions. Ele compila o APK e publica `rollos-debug-apk` como artefato para download, quando o Actions da conta estiver desbloqueado.

## Limitações
- O código-fonte Android ainda precisa ser compilado, instalado e testado em aparelho físico.
- Só aparecem aplicativos que oferecem uma atividade de inicialização. Componentes sem ícone de launcher não aparecem como aplicativos.
- QUERY_ALL_PACKAGES é uma permissão sensível; publicação na Google Play depende das políticas e aprovação aplicáveis.
- Isso não transforma o site Netlify em sistema operacional nem instala APKs. O launcher nativo exibe os aplicativos já instalados no Android.
