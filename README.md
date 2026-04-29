# NORI Development Environment (Docker)

Este repositório contém a infraestrutura Docker para desenvolver e simular o projeto **NORI** (New Open RAN Interface) no ns-3.

## 🚀 Requisitos

- **Docker** instalado.
- **Docker Compose** (opcional, mas recomendado).
- Sistema operacional Linux (testado em Fedora e Ubuntu).

## 🛠️ Configuração Inicial

Os arquivos `Dockerfile` e `docker-compose.yml` foram configurados para que o usuário dentro do contêiner tenha o mesmo **UID** e **GID** que o seu usuário no host. Isso evita problemas de permissão ao editar arquivos via volume.

### 1. Construir a Imagem

```bash
docker compose build
```

### 2. Iniciar o Contêiner

O comando abaixo inicia o contêiner, monta o volume do projeto e abre um terminal interativo:

```bash
docker compose run --rm nori-dev
```

---

## 🏗️ Compilando o Projeto (Dentro do Contêiner)

Uma vez dentro do terminal do contêiner, siga os passos abaixo para compilar as dependências e o simulador:

### 1. Compilar o E2Sim
O E2Sim é a biblioteca que permite a comunicação via interface E2.

```bash
cd e2sim/e2sim/
./build_e2sim.sh 3
cd ../..
```

### 2. Compilar o ns-3 (com NORI e NR)
Agora, configure e compile o ns-3. O módulo NORI e o NR já estão incluídos na estrutura de pastas.

```bash
cd ns-3-dev
./ns3 configure --enable-examples
./ns3 build -j $(nproc)
```

---

## 📂 Estrutura de Volumes

O diretório atual do seu host é montado em `/home/developer/nori-project`. 

- **Persistência:** Todas as mudanças feitas no código ou arquivos gerados durante o build (`build/` folders) serão refletidas na sua máquina real.
- **Permissões:** Como o UID/GID é sincronizado, você pode editar os arquivos no seu VS Code/Editor favorito no host sem precisar de `sudo`.

## 📡 Executando Exemplos

Após a compilação, você pode rodar os exemplos do NORI:

```bash
# Dentro da pasta ns-3-dev
./ns3 run nori-sample -- --ipE2TermRic="IP_DO_SEU_RIC"
```

---

## 📝 Notas de Solução de Problemas

- **Erro de Permissão no Docker:** Se receber `permission denied` ao rodar o docker, use `sudo` ou adicione seu usuário ao grupo `docker`.
- **Relógio Desincronizado:** O Dockerfile inclui uma flag para ignorar erros de data (`Check-Valid-Until=false`) caso o relógio do host esteja desalinhado com os repositórios do Ubuntu.
