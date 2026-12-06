# Root filesystem experimental — Motorola hawaiip

Este diretório contém somente a base inicial de um initramfs Linux para o perfil `motorola-hawaiip`.

Ele não é uma imagem instalável e não substitui Android por conta própria. O boot ainda depende de um kernel ARM64 compilado para o aparelho, device tree/DTBO, firmware compatível, parâmetros de boot, desbloqueio autorizado do bootloader e validação do layout de partições.

O script `scripts/build-moto-g22-rootfs.sh` usa um BusyBox **estático ARM64 fornecido externamente**. O repositório não baixa nem incorpora binários de terceiros automaticamente. A saída é um `initramfs.cpio.gz` para testes de boot, não um `system.img` nem um pacote de instalação USB.

O primeiro init apenas monta os pseudo-filesystems essenciais, mostra uma identificação do perfil e abre um shell de recuperação. A interface Roll iOS ainda não está integrada nesta camada.
