# RollOS OS — camada de sistema instalável

Esta pasta é destinada ao sistema operacional RollOS baseado em Linux, separado do launcher Android.

## Estado atual

A estrutura foi criada, mas ainda não existe uma imagem inicializável. Não há kernel, device tree, firmware, root filesystem ou perfil de hardware versionado neste repositório. Portanto, os scripts não gravam nada no celular e recusam a instalação até que uma imagem compatível seja fornecida.

## Arquitetura

```text
rollos.img / pacote por perfil
├── kernel Linux do aparelho
├── device tree / boot image
├── root filesystem Linux
├── firmware redistribuível permitido
├── interface Roll iOS
└── metadados de instalação e recuperação
```

A interface e os serviços podem ser compartilhados; kernel, boot, drivers, firmware e layout de partições precisam ser selecionados por perfil de hardware. Um instalador USB comum pode identificar o aparelho e escolher o pacote correto, mas não pode usar uma única imagem em qualquer Android.

## Regras de segurança

- Nenhuma partição é gravada automaticamente.
- O instalador começa em modo de diagnóstico/dry-run.
- Só perfis explicitamente aprovados podem avançar.
- É necessária uma imagem compatível e uma cópia de recuperação.
- Desbloqueio de bootloader e apagamento de dados continuam sendo ações manuais e conscientes do proprietário.
