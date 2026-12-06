# Instalação USB do RollOS

## Objetivo

O instalador final deverá rodar no computador, detectar o telefone no modo bootloader/fastboot, selecionar um perfil de hardware e gravar somente as imagens aprovadas para esse perfil. O resultado pretendido é substituir o sistema Android por um RollOS Linux compatível com o aparelho.

## O que está preparado

- Estrutura separada para o sistema operacional em `os/`.
- Manifesto de perfis em `configs/device-profiles.example.json`.
- Verificador de build em `scripts/build-rollos.sh`.
- Instalador USB em modo diagnóstico em `scripts/install-usb.sh`.
- Inspetor somente leitura em `scripts/inspect-moto-g22-device.sh`, para coletar identidade ADB/fastboot sem reiniciar, desbloquear ou gravar.
- Bloqueio explícito contra perfil `universal` e imagens genéricas.

## O que ainda impede uma instalação real

Para liberar um perfil é necessário fornecer e testar:

1. identificação exata do aparelho e codinome;
2. bootloader desbloqueável e procedimento oficial de recuperação;
3. kernel Linux compatível e sua configuração;
4. device tree/DTB e boot image;
5. root filesystem e init;
6. drivers de tela, toque, GPU, áudio, câmera, Wi-Fi, Bluetooth, sensores, energia e modem;
7. firmware redistribuível conforme as licenças;
8. mapa de partições e formato de imagem;
9. testes de boot, reinício, rede, armazenamento e recuperação;
10. cópia de segurança do Android original.

Sem esses itens, gerar uma imagem ou executar `fastboot flash` seria inventar compatibilidade e poderia inutilizar o aparelho.

## Dependências do computador

- Linux x86_64 ou outro ambiente de build suportado;
- Git, Python 3, Bash e utilitários GNU;
- compilador cruzado AArch64;
- Android Platform Tools (`adb` e `fastboot`);
- ferramentas específicas da base Linux escolhida;
- espaço para fontes, toolchain, rootfs e artefatos.

A instalação das dependências não cria kernel nem drivers automaticamente. Elas apenas permitem compilar fontes que precisam existir para o perfil selecionado.

## Fluxo seguro planejado

```text
build profile -> valida imagem -> backup/recuperação -> bootloader manual
-> fastboot no-op/diagnóstico -> confirmação explícita -> gravação por partição
-> primeiro boot -> testes -> rollback se necessário
```

O script atual permanece bloqueado na etapa de gravação até que exista um mapeamento de partições revisado para um perfil real.

## Diagnóstico do Moto G22

Com o telefone já conectado e autorizado em ADB ou colocado manualmente em fastboot, o relatório pode ser coletado com:

```bash
./scripts/inspect-moto-g22-device.sh
```

O resultado fica em `build/motorola-hawaiip/device-report.txt` e inclui propriedades do produto, codinome, slot e variáveis de leitura do bootloader quando o aparelho as fornece. O script não executa `adb reboot`, `fastboot flashing unlock`, `erase`, `flash` ou qualquer outra operação de escrita. A saída precisa ser conferida contra a variante real `XT2231-*` antes de qualquer trabalho específico de imagem.
