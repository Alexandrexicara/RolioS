# Roll iOS para Androids variados

## Objetivo desta camada

O Roll iOS é uma interface inicial inspirada no iOS que roda sobre o Android existente. Ele é distribuído como aplicativo Android e pode ser selecionado como aplicativo de tela inicial padrão. Essa é a camada universal do projeto: o mesmo APK pode ser instalado em aparelhos de fabricantes diferentes, desde que cumpram os requisitos mínimos do Android.

```text
Android do fabricante
└── Roll iOS como tela inicial, catálogo e interface visual
```

O launcher não troca o kernel, não altera partições e não precisa de um kernel Linux próprio. O Android já usa o kernel Linux internamente; o Roll iOS usa as APIs Android públicas para manter compatibilidade entre aparelhos.

## Compatibilidade planejada

- Android 6.0 (API 23) ou superior.
- Arquiteturas ARM32, ARM64 e x86/x86_64 suportadas pelo Android, desde que o APK e o aparelho consigam executar o código Kotlin/Android incluído.
- Fabricantes como Motorola, Samsung, Xiaomi, Redmi e outros, sem código específico de um modelo.
- O aparelho precisa permitir selecionar um aplicativo de terceiros como tela inicial.

A compatibilidade real ainda precisa ser validada em aparelhos físicos de fabricantes e versões diferentes. `minSdk` é apenas o limite de instalação; não é uma declaração de que todos os aparelhos foram testados.

## Recursos e limitações

O launcher consulta atividades públicas que se declaram como aplicativos de inicialização, exibe nomes e ícones, abre os aplicativos e atualiza a grade quando os pacotes mudam. Ele não pode controlar o painel, modem, bootloader, partições, drivers ou funções exclusivas do fabricante por meio das APIs comuns.

`QUERY_ALL_PACKAGES` é usado para que a tela inicial consiga descobrir os aplicativos instalados. Essa permissão tem restrições para publicação na Google Play. Distribuição por teste direto ou por uma loja compatível precisa respeitar as regras aplicáveis.

## Instalação de teste

1. Gerar `app-debug.apk` com `./gradlew assembleDebug` ou pelo workflow `Android APK`.
2. Instalar pelo Android Studio, `adb install -r` ou pelo gerenciador de arquivos do Android.
3. Abrir o Roll iOS e selecionar a opção de torná-lo o aplicativo de tela inicial padrão.
4. Para voltar à tela inicial original, selecionar o launcher do fabricante nas configurações de aplicativos padrão.

## Por que não existe uma imagem Linux universal para substituir qualquer Android

Uma imagem que substitua o Android precisa conter kernel, device tree, boot image, drivers, firmware, partições e regras de inicialização compatíveis com um hardware específico. Uma imagem universal para todos os Androids não é tecnicamente realista. Essa camada universal, portanto, é o launcher Android; uma futura camada de sistema operacional teria de ser organizada por família de hardware e não deve ser misturada com este APK.
