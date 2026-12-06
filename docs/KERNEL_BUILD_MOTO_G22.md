# Kernel de referência do Moto G22

## Fonte fixada

A fonte oficial identificada para a família `hawaiip` é:

- repositório: `https://github.com/MotorolaMobilityLLC/kernel-mtk.git`
- branch: `android-12-release-STAS32.79-77-28-63-9`
- commit verificado: `df4186e7473503bd2a96ad59ad612d928d0dfa85`
- configuração: `arch/arm64/configs/p410ae_defconfig`

O script `scripts/fetch-moto-g22-kernel.sh` baixa a árvore fora do Git e confere o commit. A árvore do kernel não é copiada para o repositório RollOS porque é grande e tem licença/origem próprias.

## Dependências

A instrução publicada pela Motorola usa um host Linux x86, o GCC AArch64 Android 4.9, Clang `clang-r383902`, GNU Make, binutils, flex, bison, bc, OpenSSL, Perl e ferramentas de configuração do kernel. A documentação `Documentation/process/changes.rst` também lista os requisitos mínimos do kernel 4.x.

O ambiente atual do Manus é ARM64. O AAPT2 e alguns binários Android baixados para ele são x86_64, então o build precisa ser executado em um host compatível ou com uma camada de emulação/toolchain adequada. Não trate uma falha de arquitetura do host como falha do kernel.

O script `scripts/build-moto-g22-kernel.sh` automatiza o fluxo abaixo e exige explicitamente os binários antigos esperados pela Motorola. Ele não aceita silenciosamente Clang moderno como substituto.

## Reprodução da compilação Android de referência

Depois de baixar a fonte e os toolchains indicados pela instrução oficial, o fluxo de referência é equivalente a:

```bash
export ARCH=arm64
export SUBARCH=arm64
export HEADER_ARCH=arm64
export CLANG_TRIPLE=aarch64-linux-gnu-
export KERNEL_SRC="$HOME/src/kernel-mtk-hawaiip"
export OUT="$KERNEL_SRC/out"
export CROSS_COMPILE="$HOME/src/toolchains/aarch64-linux-android-4.9/bin/aarch64-linux-android-"
export CC="$HOME/src/toolchains/clang-r383902/bin/clang"
export LD="$HOME/src/toolchains/clang-r383902/bin/ld.lld"

make -C "$KERNEL_SRC" O="$OUT" ARCH=arm64 CC="$CC" LD="$LD" p410ae_defconfig
make -C "$KERNEL_SRC" O="$OUT" ARCH=arm64 CC="$CC" LD="$LD" CROSS_COMPILE="$CROSS_COMPILE" -j"$(nproc)"
```

## Resultado do teste neste ambiente

Foi possível baixar a fonte, gerar o `p410ae_defconfig` e compilar centenas de megabytes de objetos usando Clang 18, GCC AArch64 13 e LLD 18. O build não terminou: o código antigo do driver GPU MediaTek apresenta incompatibilidades de tipos com essa toolchain e alguns avisos de código antigo viram erros. Uma tentativa diagnóstica adicional usou flags para não transformar avisos antigos em erros e criou apenas na cópia temporária um alias de capitalização para `xt_mark.h`. Ela avançou mais, mas encontrou outro header Netfilter ausente (`xt_connmark.h`) e casts incompatíveis no driver de modem `ccci_hif_dpmaif.c`. A árvore contém `include/uapi/linux/netfilter/xt_CONNMARK.h`, mas isso não é substituto automático para o header interno incluído por `net/netfilter/xt_connmark.c`; `headers_install` não resolve esse defeito da fonte. Esses aliases e flags não foram enviados ao repositório nem devem ser tratados como correções de kernel. Também não há GCC Android 4.9 nem Clang `clang-r383902` disponíveis localmente neste host ARM64. Isso confirma que a fonte existe e inicia o build, mas não autoriza produzir uma imagem instalável. O caminho correto é repetir com as toolchains oficiais em um host Linux x86, como prescrito pela instrução da Motorola, antes de adaptar qualquer driver.

Esse fluxo gera um kernel Android de referência. Ainda não gera `boot.img` do RollOS, porque faltam rootfs, init, device tree/DTBO final, firmware, AVB/vbmeta, mapeamento de partições e testes no aparelho.

## Critério para avançar

O perfil `motorola-hawaiip` só poderá mudar de `research-only` quando a compilação for reproduzida, o modelo/variante for confirmado, o boot for entendido e o kernel for testado sem apagar o Android. A primeira execução no telefone deve ser um procedimento de recuperação/boot temporário quando suportado; só depois se considera uma instalação persistente.
