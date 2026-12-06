# Auditoria de hardware — Motorola Moto G22

## Identificação

O nome comercial Moto G22 corresponde à família/codename `hawaiip`. A página oficial da Motorola confirma o aparelho e seus componentes físicos, incluindo USB-C, câmeras, áudio, sensores e leitor de impressão digital [1]. A comunidade de desenvolvimento também registra variantes `XT2231-1` até `XT2231-5`; o código exato do aparelho precisa ser confirmado no próprio telefone antes de qualquer imagem ser escolhida [2].

O perfil versionado em `configs/device-profiles.json` usa `motorola-hawaiip` como família de pesquisa. Ele não libera instalação e não afirma que todas as variantes sejam intercambiáveis.

## Kernel disponível

A Motorola publicou a branch `android-12-release-STAS32.79-77-28-63-9` no repositório `kernel-mtk` para o build de referência do hawaiip. A própria instrução de compilação usa `p410ae_defconfig`, toolchain AArch64 GCC 4.9 e Clang `clang-r383902` [3]. Isso fornece uma base Android de kernel, mas não é uma imagem Linux RollOS pronta.

Há também fontes comunitárias do kernel hawaiip. O repositório de ilpianista se identifica como fonte de kernel do Moto G22, e a discussão técnica registra que o material não foi testado em todas as variantes [4] [5]. Uma discussão da própria fonte Motorola ainda documenta correções necessárias durante a compilação [3].

## O que ainda precisa ser feito

Antes de criar uma imagem RollOS gravável, ainda é necessário:

- confirmar o modelo completo do aparelho, como `XT2231-1` ou `XT2231-2`;
- reproduzir o build do kernel e obter uma configuração funcional;
- identificar o boot image, DTB/DTBO, vendor e firmware necessários;
- definir um root filesystem Linux e init;
- verificar se o bootloader do aparelho pode ser desbloqueado; a Motorola exige consulta ao programa oficial e informa que há restrições por modelo e operadora [6];
- mapear partições sem adivinhar nomes ou tamanhos;
- preservar a recuperação do Android original;
- testar primeiro boot, tela, toque, áudio, rede, armazenamento, câmera, sensores e modem;
- só então gerar um pacote e liberar o instalador USB.

O arquivo `configs/device-profiles.json` permanece deliberadamente como `research-only`. Ainda não existe `boot.img`, `system.img`, rootfs ou imagem RollOS para o Moto G22. Não foi baixada nem incorporada uma fonte de kernel inteira ao repositório para evitar adicionar centenas de megabytes e código de terceiros sem uma licença e um pipeline definidos.

## Resultado da auditoria

O Moto G22 é um ponto de partida viável para pesquisa porque há uma fonte de kernel Android identificada e uma comunidade de desenvolvimento. Porém, a evidência disponível não autoriza declarar suporte Linux mainline ou uma instalação RollOS funcional. O próximo marco técnico é compilar e auditar o kernel Android de referência fora do repositório principal, depois definir a adaptação Linux e os artefatos de boot.

## Referências

[1]: https://en-us.support.motorola.com/app/answers/detail/a_id/172927/p/30,6720/ "Motorola Hardware-Info — moto g22"
[2]: https://xdaforums.com/t/moto-g22-kernel-update-kexec-enabled-bootloop.4778722/ "XDA Moto G22 Kernel Update and variant warning"
[3]: https://github.com/MotorolaMobilityLLC/kernel-mtk/issues/211 "Motorola kernel source issue for XT2231-1 hawaiip"
[4]: https://github.com/ilpianista/android_kernel_motorola_hawaiip "Community Moto G22 hawaiip kernel source"
[5]: https://wiki.postmarketos.org/wiki/User:Ilpianista "postmarketOS contributor device list"
[6]: https://en-us.support.motorola.com/app/answers/detail/a_id/87215 "Motorola bootloader unlock program"
