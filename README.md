# Shopee Video Automation (Offline)

Automação local para preparação em massa de vídeos para Shopee Vídeos como afiliado.

Projeto desenvolvido utilizando **Windows Batch Script + FFmpeg**, totalmente offline, sem uso de APIs ou Python.

## Objetivo

Automatizar a criação de vídeos únicos para evitar shadowban e permitir produção em massa.

## Funcionalidades

* Processamento em lote
* Intro automática com imagem do produto
* Overlay PNG aleatório (preto/branco)
* Conversão automática para 1080x1920
* Preservação de áudio original
* Anti duplicação leve
* Corte inicial aleatório
* Variação de velocidade
* FPS variável
* Remoção de metadados
* Suporte múltiplos formatos (.mp4 .mov .mkv .avi .webm)
* Criação automática de arquivo .txt com link
* Automação 100% offline
* Sem Python
* Sem APIs
* Sem n8n

## Estrutura do Projeto

```
C:\shopee-automacao

entrada/  -> arquivos novos
fotos/    -> overlays PNG
prontos/  -> vídeos finalizados
usados/   -> arquivos já processados
erro/     -> arquivos com erro
```

## Como usar

1. Coloque na pasta entrada:

* imagem do produto (.jpg .png)
* vídeo (.mp4 .mov .mkv ...)
* arquivo .txt com link

2. Execute:

```
processar.bat
```

3. O sistema irá:

* criar intro automática
* aplicar overlay aleatório
* converter para vertical
* manter áudio original
* remover metadados
* salvar em prontos/
* mover usados para usados/

## Tecnologias

* Windows Batch
* FFmpeg
* Automação local
* Processamento de vídeo
* Pipeline offline

## Exemplo de saída

```
prontos/
produto_12345_54321.mp4
produto_12345_54321.txt
```

## Status

Projeto estável e pronto para produção em massa.
