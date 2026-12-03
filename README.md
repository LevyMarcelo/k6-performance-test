# Testes de Performance com k6 e JavaScript

## 1. Visão geral do projeto

Projeto de testes de performance com Grafana k6 e JavaScript, aplicando diferentes modelos de carga para avaliar o comportamento de uma API REST.

## 2. Objetivos

Desenvolver uma solução de testes de performance, priorizando:

- Aplicação de diferentes tipos de testes de carga.
- Modelagem de workloads utilizando usuários virtuais (VUs), estágios e duração.
- Avaliação do comportamento da API sob diferentes condições de carga.
- Validação funcional das respostas durante a execução dos testes.
- Definição de thresholds para critérios objetivos de aprovação.
- Coleta e análise de métricas de performance.
- Organização e reutilização de componentes.
- Geração de relatórios e evidências das execuções.
- Integração dos testes ao processo de CI/CD.

## 3. API sob teste

[QuickPizza](https://quickpizza.grafana.com/), aplicação de demonstração disponibilizada pela Grafana Labs para aprendizado de observabilidade e testes de performance.

O projeto utiliza o endpoint `GET /api/quotes`, responsável por retornar uma coleção de frases.

| Informação | Valor |
|---|---|
| Aplicação | QuickPizza |
| Tipo | API REST |
| Método HTTP | GET |
| Endpoint | `/api/quotes` |
| URL completa | `https://quickpizza.grafana.com/api/quotes` |
| Autenticação | Não necessária para a operação selecionada |

**Documentação da API:** [QuickPizza OpenAPI Specification](https://github.com/grafana/quickpizza/blob/main/quickpizza-openapi.yaml).

A especificação OpenAPI descreve o contrato da operação, incluindo o método HTTP, a resposta de sucesso e a estrutura do payload.

**Ambiente de testes:** por se tratar de uma API pública e compartilhada, os testes utilizam cargas pequenas e controladas.

## 4. Tecnologias utilizadas

- **Grafana k6 2.4.0:** ferramenta de código aberto para testes de performance e geração de carga.
- **JavaScript:** linguagem utilizada na implementação dos scripts e componentes reutilizáveis.
- **Git:** controle de versão.
- **GitHub Actions:** ferramenta de CI/CD para automação das execuções.

## 5. Estratégia de testes

A estratégia contempla diferentes modelos de carga para avaliar o comportamento da API em condições distintas de utilização.

A definição dos tipos considera o objetivo de cada teste, o padrão de tráfego simulado e as restrições do ambiente utilizado.

### Performance: conceitos e tipos de teste

Teste de performance é uma disciplina que avalia características como velocidade, escalabilidade, estabilidade e confiabilidade de uma aplicação.

Teste de carga é uma das práticas dessa disciplina e consiste em simular diferentes volumes e padrões de utilização para observar o comportamento do sistema sob carga.

A Grafana k6 documenta seis tipos comuns de testes de carga:

![Grafana Load Test Types](https://grafana.com/media/docs/k6-oss/chart-load-test-types-overview.png)

**Fonte:** Grafana k6 - [Load test types](https://grafana.com/docs/k6/latest/testing-guides/test-types/). Imagem original da documentação oficial.

Cada tipo possui um objetivo específico:

**Smoke Test (Teste de Fumaça)**

Executa uma quantidade mínima de carga para verificar se o script e o sistema funcionam corretamente em condições básicas.

É utilizado como validação inicial antes de executar tipos mais exigentes.

**Average-load Test (Teste de Carga Média)**

Avalia o comportamento do sistema sob uma carga típica, representativa da utilização habitual da aplicação.

Busca verificar se o sistema mantém um comportamento adequado durante condições normais de utilização.

**Stress Test (Teste de Estresse)**

Submete o sistema a uma carga superior à média esperada, permitindo observar seu comportamento sob maior utilização.

Ajuda a identificar degradação de performance e problemas de estabilidade em condições mais exigentes.

**Soak Test (Teste de Resistência)**

Mantém o sistema sob carga durante um período prolongado, normalmente horas ou dias.

Busca identificar degradação gradual de performance, problemas de estabilidade e alterações no consumo de recursos ao longo do tempo.

**Spike Test (Teste de Pico)**

Simula aumentos repentinos e expressivos de tráfego, avaliando como o sistema reage a picos de utilização.

É útil para investigar situações como campanhas, lançamentos e eventos que podem provocar aumentos abruptos de acesso.

**Breakpoint Test (Teste de Ponto de Ruptura)**

Aumenta progressivamente a carga para identificar os limites de capacidade do sistema e observar em que condições começam a ocorrer falhas.

Esse tipo de teste requer um ambiente controlado e autorização para investigar os limites do serviço.

### Fluxo de Performance

O processo de testes de performance envolve mais do que a execução dos scripts. É necessário compreender o sistema, definir os objetivos, modelar a carga e estabelecer critérios para interpretar os resultados.

O fluxo adotado no projeto é:

```mermaid
flowchart TD
    A["Discovery e análise do sistema"] --> B["Definição da estratégia"]
    B --> C["Modelagem dos tipos de teste"]
    C --> D["Implementação dos scripts k6"]
    D --> E["Validação inicial - Smoke"]
    E --> F{"Execução aprovada?"}
    F -->|Não| G["Análise e correção"]
    G --> D
    F -->|Sim| H["Execução dos tipos planejados"]
    H --> I["Coleta de métricas e validações"]
    I --> J["Avaliação dos thresholds"]
    J --> K["Geração de relatórios e evidências"]
    K --> L["Análise e comunicação dos resultados"]
    L --> M["Evolução da estratégia"]
```

As principais etapas são:

- **Discovery e análise:** compreensão do sistema, da operação selecionada e das restrições do ambiente.
- **Estratégia:** definição dos tipos de teste e dos objetivos.
- **Modelagem de carga:** configuração de usuários virtuais, estágios e duração.
- **Implementação:** desenvolvimento dos scripts e componentes reutilizáveis.
- **Execução:** realização dos testes planejados.
- **Avaliação:** análise das validações, thresholds e métricas coletadas.
- **Resultados:** organização das evidências e interpretação do comportamento observado.

### Estratégia de execução

Os cinco tipos implementados podem ser executados individualmente pela CLI do k6 ou em sequência pela GitHub Actions.

Na CI/CD, a execução segue a seguinte ordem:

```mermaid
flowchart TD
    A["Início da pipeline"] --> B["Smoke"]
    B --> C["Average-load"]
    C --> D["Stress"]
    D --> E["Spike"]
    E --> F["Soak"]
    F --> G["Consolidação dos resultados"]
    G --> H["Relatórios e logs"]
```

A execução sequencial evita a concorrência desnecessária contra o ambiente público e facilita a análise individual dos resultados.

**Decisão sobre Breakpoint:** esse tipo não foi implementado porque o sistema sob teste é público e compartilhado. Não temos controle sobre sua infraestrutura nem autorização específica para investigar seus limites de capacidade. Por esse motivo, a execução desse tipo de teste foi considerada inadequada para o projeto.

## 6. Escopo de testes

O escopo implementado contempla cinco tipos de execução, utilizando diferentes configurações de usuários virtuais e duração.

### Tipos implementados

| Tipos | Configuração | Objetivo |
|---|---|---|
| Smoke | 1 VU e 1 iteração | Validar a operação com carga mínima |
| Load | Até 2 VUs, aproximadamente 40 segundos | Observar o comportamento sob carga baixa e controlada |
| Stress | Até 4 VUs, aproximadamente 45 segundos | Avaliar o comportamento com aumento de carga |
| Spike | De 1 a 8 VUs em 20 segundos, seguido de ramp-down | Observar o comportamento durante um aumento rápido de carga |
| Soak | 2 VUs durante 3 minutos, além dos períodos de ramp-up e ramp-down | Observar o comportamento durante uma execução contínua de curta duração |

Os tipos utilizam pausas entre iterações para controlar a geração de carga.

**Ressalvas sobre os tipos:** as configurações são demonstrativas e não representam uma modelagem de tráfego real de produção. O Load não foi calibrado com dados de utilização habitual; o Stress utiliza carga conservadora; o Spike possui uma rampa de 20 segundos, não um aumento instantâneo; e o Soak possui duração reduzida, não sendo equivalente a um teste tradicional de horas ou dias.

### Validações e critérios de aprovação

Cada requisição é submetida a verificações funcionais para garantir que a API continue retornando respostas válidas durante os testes.

As principais validações são:

- Status HTTP igual a `200`.
- Campo `quotes` presente e retornado como array.
- Todos os elementos de `quotes` devem ser strings.

Os critérios de aprovação são definidos por meio de thresholds:

```javascript
thresholds: {
  checks: ['rate==1'],
  http_req_failed: ['rate==0'],
},
```

| Métrica | Critério | Interpretação |
|---|---|---|
| `checks` | `rate == 1` | Todas as verificações devem passar |
| `http_req_failed` | `rate == 0` | Nenhuma requisição HTTP pode falhar |

Não foi definido um threshold de latência porque não existe um SLA ou SLO formal para o endpoint. Os tempos de resposta são coletados para análise, sem estabelecer limites arbitrários de aprovação.

## 7. Arquitetura do projeto

O projeto utiliza uma estrutura modular, separando configurações, requisições, validações e cenários de execução.

A arquitetura prioriza a reutilização da lógica HTTP e das validações, evitando duplicação entre os diferentes tipos de teste.

### Componentes

- **Config:** centralização das configurações utilizadas na execução, incluindo a URL base da API.
- **Requests:** encapsulamento da requisição HTTP para o endpoint Quotes.
- **Validations:** centralização das verificações funcionais das respostas.
- **Tests:** implementação dos diferentes tipos de carga.
- **Reports:** armazenamento dos relatórios HTML e logs das execuções.

### Estrutura do projeto

```text
k6-performance-test/
├── .github/
│   └── workflows/
│       └── k6-performance.yml
├── src/
│   ├── config/
│   │   └── config.js
│   ├── requests/
│   │   └── quotes-request.js
│   └── validations/
│       └── quotes-validation.js
├── tests/
│   └── quotes/
│       ├── smoke.js
│       ├── load.js
│       ├── stress.js
│       ├── spike.js
│       └── soak.js
├── reports/
│   ├── dashboard/
│   └── log/
├── .env.example
├── .gitignore
└── README.md
```

O diretório `reports/dashboard/` armazena os relatórios HTML das execuções, enquanto `reports/log/` armazena os logs individuais.

O arquivo `.env` é utilizado localmente e não deve ser versionado. O `.env.example` contém a referência de configuração para outros usuários do projeto.

## 8. Pré-requisitos

A execução dos testes requer:

- Grafana k6 2.4.0.
- Git.
- Git Bash ou PowerShell.
- Acesso à internet para comunicação com o QuickPizza.

O k6 deve estar instalado e disponível no `PATH` do sistema.

Para verificar a instalação:

```bash
k6 version
```

## 9. Instalação e configuração

**Clonar o repositório:**

```bash
git clone https://github.com/LevyMarcelo/k6-performance-test.git
```

**Acessar o diretório:**

```bash
cd k6-performance-test
```

**Verificar a instalação do k6:**

```bash
k6 version
```

### Configuração local

O projeto disponibiliza o arquivo `.env.example` como referência para a configuração da URL base da API.

Copie o arquivo para `.env`:

```bash
cp .env.example .env
```

Conteúdo esperado:

```env
BASE_URL=https://quickpizza.grafana.com
```

O arquivo `.env` é utilizado para facilitar a configuração local e deve permanecer no `.gitignore`.

**Importante:** o k6 não carrega arquivos `.env` automaticamente. É necessário disponibilizar a variável de ambiente antes de executar os testes.

Na CI/CD, a URL base é configurada por meio da variável `BASE_URL` cadastrada nas configurações do repositório GitHub.

## 10. Execução dos testes

Os testes podem ser executados individualmente pela CLI nativa do Grafana k6, utilizando Git Bash ou PowerShell.

### Preparação dos diretórios de relatórios

Antes de executar os testes com exportação de relatórios HTML, crie o diretório de destino.

**Git Bash:**

```bash
mkdir -p reports/dashboard
```

**PowerShell:**

```powershell
New-Item -ItemType Directory -Force -Path reports/dashboard
```

O comando cria o diretório caso ainda não exista, sem gerar erro se ele já estiver presente.

### Execução individual

**Git Bash:**

Carregue as variáveis do arquivo `.env`:

```bash
set -a
source .env
set +a
```

Execute o tipo desejado:

```bash
# Smoke Test
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/smoke.js

# Average-load Test
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/load.js

# Stress Test
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/stress.js

# Spike Test
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/spike.js

# Soak Test
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/soak.js
```

**PowerShell:**

Configure a variável de ambiente:

```powershell
$env:BASE_URL = "https://quickpizza.grafana.com"
```

Execute o tipo desejado:

```powershell
# Smoke Test
k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/smoke.js

# Average-load Test
k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/load.js

# Stress Test
k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/stress.js

# Spike Test
k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/spike.js

# Soak Test
k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/soak.js
```

Os comandos são independentes. É possível executar somente o tipo desejado ou executar os cinco em sequência.

### Execução com dashboard e relatório HTML

O k6 disponibiliza um dashboard integrado que permite acompanhar métricas durante a execução e exportar um relatório HTML.

**Exemplo no Git Bash:**

```bash
K6_WEB_DASHBOARD=true \
K6_WEB_DASHBOARD_PERIOD=250ms \
K6_WEB_DASHBOARD_OPEN=false \
K6_WEB_DASHBOARD_EXPORT=reports/dashboard/smoke.html \
k6 run -e "BASE_URL=$BASE_URL" tests/quotes/smoke.js
```

Para os demais tipos, o intervalo de agregação pode ser configurado em `1s`.

**Exemplo no PowerShell:**

```powershell
$env:K6_WEB_DASHBOARD = "true"
$env:K6_WEB_DASHBOARD_PERIOD = "250ms"
$env:K6_WEB_DASHBOARD_OPEN = "false"
$env:K6_WEB_DASHBOARD_EXPORT = "reports/dashboard/smoke.html"

k6 run -e "BASE_URL=$env:BASE_URL" tests/quotes/smoke.js
```

O relatório será exportado para o caminho definido em `K6_WEB_DASHBOARD_EXPORT`.

## 11. Integração contínua (CI/CD)

O projeto possui um workflow no GitHub Actions para automatizar a execução dos testes de performance.

A pipeline está configurada para execução em eventos de `push`, `pull_request` e também manualmente por `workflow_dispatch`.

O fluxo contempla:

- Checkout do repositório.
- Configuração do ambiente de execução.
- Instalação da versão definida do Grafana k6.
- Configuração da URL base da API por meio de uma variável do repositório (`BASE_URL`).
- Preparação dos diretórios `reports/dashboard/` e `reports/log/` para armazenamento dos relatórios HTML e logs de execução.
- Execução sequencial dos cinco tipos de teste, por comandos nativos do k6.
- Continuidade da execução dos testes seguintes mesmo quando algum tipo falhar.
- Upload dos relatórios HTML e logs como artefatos.
- Validação final dos resultados para determinar o status da pipeline.
- Controle de concorrência para evitar execuções simultâneas contra o ambiente público.

A execução individual de cada tipo permite identificar com maior facilidade eventuais falhas, preservando os resultados das demais etapas.

Os relatórios HTML e logs são configurados para publicação como artefatos de cada execução no GitHub Actions, com retenção configurada de 14 dias.

## 12. Relatórios e resultados

O projeto utiliza o dashboard integrado do Grafana k6 para gerar relatórios HTML das execuções.

Os resultados são organizados em dois diretórios:

**Relatórios HTML:**

```text
reports/dashboard/
├── smoke.html
├── load.html
├── stress.html
├── spike.html
└── soak.html
```

Armazena os relatórios HTML gerados pelas execuções locais individuais e pelas execuções automatizadas da GitHub Actions.

A geração do relatório Smoke na CI ainda requer validação específica devido à curta duração desse teste.

**Logs:**

```text
reports/log/
├── smoke.log
├── load.log
├── stress.log
├── spike.log
└── soak.log
```

Armazena os logs individuais de cada tipo de teste executado pela pipeline.

Os relatórios HTML e logs gerados na CI são disponibilizados como artefatos de cada execução no GitHub Actions, com retenção configurada de 14 dias.

### Métricas analisadas

As principais métricas utilizadas na avaliação são:

| Métrica | Descrição |
|---|---|
| `http_req_duration` | Duração total das requisições HTTP |
| `http_req_waiting` | Tempo aguardando a resposta do servidor (TTFB) |
| `http_req_failed` | Taxa de requisições HTTP com falha |
| `http_reqs` | Total de requisições realizadas |
| `iterations` | Total de iterações executadas |
| `vus` | Quantidade de usuários virtuais ativos |
| `checks` | Resultado das verificações funcionais |

Os percentis de latência, como p50, p90, p95 e p99, ajudam a compreender a distribuição dos tempos de resposta.

O p95, por exemplo, representa o tempo igual ou inferior ao observado em 95% das requisições.

### Resultados de execução

Uma execução local da suíte completa foi realizada sequencialmente contra o QuickPizza.

**Identificador da execução:** `20261202-180530-3730`

| Tipo | Requisições | Checks aprovados | p95 |
|---|---:|---:|---:|
| Smoke | 1 | 3/3 | 165,12 ms |
| Load | 63 | 189/189 | 168,67 ms |
| Stress | 132 | 396/396 | 172,82 ms |
| Spike | 108 | 324/324 | 166,95 ms |
| Soak | 320 | 960/960 | 172,48 ms |
| **Total** | **624** | **1.872/1.872** | — |

Na execução registrada:

- Os cinco tipos foram concluídos.
- Foram realizadas 624 requisições HTTP.
- Todos os 1.872 checks foram aprovados.
- Não foram registradas falhas HTTP.

Os resultados demonstram o comportamento observado durante essa execução específica. Não representam capacidade máxima, benchmark de produção ou comprovação de atendimento a um SLA.

### Evolução planejada - MVP2

A próxima evolução do projeto contempla a integração das métricas com Grafana para ampliar a visualização e a análise dos resultados, complementando os relatórios HTML gerados pelo dashboard integrado do k6.

Entre as melhorias planejadas estão:

- Dashboards para acompanhamento das métricas.
- Histórico de execuções.
- Comparação de resultados entre diferentes execuções.
- Visualização de latência, throughput e taxa de erros.
- Análise de tendências e possíveis regressões de performance.

A integração com Grafana faz parte do MVP2 e não está implementada nesta versão.