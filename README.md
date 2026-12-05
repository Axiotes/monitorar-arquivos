# EasyPack — Monitoramento do Servidor

Script de monitoramento de diretórios do EasyPack, desenvolvido em Bash, responsável por identificar alterações no sistema de arquivos e comunicar os eventos à API do projeto para geração de notificações vinculadas ao usuário.

O monitoramento permite acompanhar múltiplos diretórios simultaneamente, identificando a criação, modificação e remoção de arquivos e diretórios.

Projeto desenvolvido como parte da disciplina de Fábrica de Software.

Repositórios relacionados:

- Front-end (Angular): [app-easypack](https://github.com/Axiotes/app-easypack).
- Back-end (FastAPI): [api-easypack](https://github.com/Axiotes/api-easypack).

## Tecnologias

- **Bash** — execução do script e gerenciamento do monitoramento.
- **cURL** — comunicação HTTP com a API.
- **jq** — leitura e extração de informações das respostas JSON.
- **find** — identificação dos arquivos e diretórios monitorados.
- **stat** — obtenção da data de modificação dos arquivos.

## Pré-requisitos

- Linux com suporte a Bash.
- Bash 4+ (necessário para utilização de arrays associativos).
- `curl` instalado.
- `jq` instalado.
- `find`, `stat` e `realpath` disponíveis no sistema.
- API do EasyPack em execução em `http://localhost:8000`.
- Usuário correspondente ao usuário do sistema operacional cadastrado na API.

## Instalação das dependências

Em distribuições Ubuntu/Debian:

```bash
sudo apt update
sudo apt install curl jq findutils coreutils
```

O Bash normalmente já está instalado no sistema.

## Executando o monitoramento

Dê permissão de execução ao script:

```bash
chmod +x monitoramento.sh
```

Execute informando um ou mais diretórios:

```bash
./monitoramento.sh /home/usuario/diretorio1
```

Para monitorar múltiplos diretórios:

```bash
./monitoramento.sh /home/usuario/diretorio1 /home/usuario/diretorio2 /var/log
```

O script valida os diretórios informados, converte seus caminhos para caminhos absolutos e inicia o monitoramento.

Para encerrar a execução, pressione `Ctrl + C`.

## Como funciona

O monitoramento é realizado continuamente, com intervalo de verificação de 2 segundos.

Na inicialização, o script:

1. Valida os diretórios informados como argumentos.
2. Converte os caminhos para caminhos absolutos.
3. Identifica os arquivos e diretórios existentes.
4. Armazena o estado inicial utilizando seus caminhos e datas de modificação.
5. Obtém o usuário atual do sistema operacional.
6. Consulta a API para identificar o ID correspondente ao usuário.

Durante a execução, o script compara o estado atual dos diretórios com o estado da verificação anterior.

## Eventos monitorados

| Evento | Descrição |
|---|---|
| CRIAÇÃO | Identifica novos arquivos ou diretórios. |
| MODIFICAÇÃO | Identifica alterações na data de modificação. |
| REMOÇÃO | Identifica arquivos ou diretórios que deixaram de existir. |

As alterações identificadas são exibidas no terminal.

Exemplo de saída:

```text
Monitoramento iniciado:
- /home/usuario/diretorio1
- /home/usuario/diretorio2

Pressione Ctrl + C para encerrar.
----------------------------------------

[CRIACAO] Novo arquivo ou diretorio: /home/usuario/diretorio1/arquivo.txt

[MODIFICACAO] Arquivo ou diretorio alterado: /home/usuario/diretorio2/documento.txt

[REMOCAO] Arquivo ou diretorio removido: /home/usuario/diretorio1/antigo.txt
```

## Integração com a API

O script realiza duas operações principais para integrar o monitoramento ao EasyPack.

### 1. Identificação do usuário

Obtém o nome do usuário do sistema operacional por meio do comando `whoami` e consulta a API:

```http
GET /api/v1/usuarios/id?nm_usuario={nome_usuario}
```

A resposta fornece o identificador do usuário, utilizado posteriormente para registrar as notificações.

### 2. Envio de notificações

Sempre que uma ou mais alterações são identificadas durante uma verificação, o script envia uma notificação à API:

```http
POST /api/v1/notificacoes
Content-Type: application/json
```

Corpo da requisição:

```json
{
  "id_usuario": 17
}
```

O identificador enviado corresponde ao usuário obtido durante a inicialização do monitoramento.

Dessa forma, as alterações detectadas pelo script são comunicadas ao backend e vinculadas ao usuário responsável pela execução.

## Características do monitoramento

- Monitoramento simultâneo de N diretórios.
- Verificação recursiva de arquivos e subdiretórios.
- Identificação de criação, modificação e remoção.
- Intervalo de verificação de 2 segundos.
- Comparação de estados entre verificações consecutivas.
- Integração HTTP com o backend do EasyPack.
- Geração de notificações quando alterações são identificadas.

## Observações

- O script utiliza monitoramento por comparação periódica de estados, sem depender de ferramentas como `inotify`.
- A identificação de modificações utiliza a data de modificação retornada pelo comando `stat`.
- As notificações são enviadas somente quando pelo menos uma alteração é detectada em uma verificação.
- A API precisa estar disponível em `http://localhost:8000` durante a execução.
- O usuário do sistema operacional precisa possuir correspondência na base de usuários do EasyPack.

## Objetivo no projeto

O monitoramento complementa o EasyPack ao permitir acompanhar alterações nos diretórios selecionados do servidor e integrar esses eventos ao sistema de notificações.

Assim, além do controle de pacotes, correções, aprovações e histórico de operações, o projeto contempla também um mecanismo de monitoramento do ambiente de execução.
