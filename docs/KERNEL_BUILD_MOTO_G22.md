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

Esse fluxo gera um kernel Android de referência. Ainda não gera `boot.img` do RollOS, porque faltam rootfs, init, device tree/DTBO final, firmware, AVB/vbmeta, mapeamento de partições e testes no aparelho.

## Critério para avançar

O perfil `motorola-hawaiip` só poderá mudar de `research-only` quando a compilação for reproduzida, o modelo/variante for confirmado, o boot for entendido e o kernel for testado sem apagar o Android. A primeira execução no telefone deve ser um procedimento de recuperação/boot temporário quando suportado; só depois se considera uma instalação persistente.
