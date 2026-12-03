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

A definição dos perfis considera o objetivo de cada tipo de teste, o padrão de tráfego simulado e as restrições do ambiente utilizado.

### Performance: conceitos e tipos de teste

Teste de performance é uma disciplina que avalia características como velocidade, escalabilidade, estabilidade e confiabilidade de uma aplicação.

Teste de carga é uma das práticas dessa disciplina e consiste em simular diferentes volumes e padrões de utilização para observar o comportamento do sistema sob carga.

A Grafana k6 documenta seis tipos comuns de testes de carga:

![Grafana Load Test Types](https://grafana.com/media/docs/k6-oss/chart-load-test-types-overview.png)

*Fonte: Grafana k6 - [Load test types](https://grafana.com/docs/k6/latest/testing-guides/test-types/). Imagem original da documentação oficial.*

Cada tipo possui um objetivo específico:

**Smoke Test (Teste de Fumaça)**

Executa uma quantidade mínima de carga para verificar se o script e o sistema funcionam corretamente em condições básicas.

É utilizado como validação inicial antes de executar perfis mais exigentes.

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
    B --> C["Modelagem dos perfis de carga"]
    C --> D["Implementação dos scripts k6"]
    D --> E["Validação inicial - Smoke"]
    E --> F{"Execução aprovada?"}
    F -->|Não| G["Análise e correção"]
    G --> D
    F -->|Sim| H["Execução dos perfis planejados"]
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

Os cinco perfis implementados são executados sequencialmente, seguindo a progressão de uma validação mínima para modelos de carga mais exigentes.

```mermaid
flowchart TD
    A["Início da suíte"] --> B["Smoke"]
    B --> C["Load"]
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

O projeto  utiliza uma estrutura modular, separando configurações, requisições, validações e cenários de execução.

A arquitetura prioriza a reutilização da lógica HTTP e das validações, evitando duplicação entre os diferentes perfis de carga.

### Componentes

- **Config:** centralização das configurações utilizadas na execução, incluindo a URL base da API.
- **Requests:** encapsulamento da requisição HTTP para o endpoint Quotes.
- **Validations:** centralização das verificações funcionais das respostas.
- **Tests:** implementação dos diferentes tipos de carga.
- **Scripts:** execução individual dos tipos e orquestração da suíte completa.
- **Reports:** armazenamento dos relatórios HTML e logs das execuções.

### Estrutura do projeto

```text
k6-performance-test/
│
├── .github/
│   └── workflows/
│       └── k6-performance.yml
│
├── src/
│   ├── config/
│   │   └── config.js
│   │
│   ├── requests/
│   │   └── quotes-request.js
│   │
│   └── validations/
│       └── quotes-validation.js
│
├── tests/
│   └── quotes/
│       ├── smoke.js
│       ├── load.js
│       ├── stress.js
│       ├── spike.js
│       └── soak.js
│
├── scripts/
│   ├── run-k6.sh
│   └── run-suite.sh
│
├── reports/
│   ├── dashboard-single/
│   ├── dashboard-suite/
│   └── log/
│
├── .env.example
├── .gitignore
└── README.md
```

## 8. Pré-requisitos

A execução dos testes requer:

- Grafana k6 2.4.0.
- Git.
- Bash.
- Acesso à internet para comunicação com o QuickPizza.

Os scripts utilizam a versão do k6 indicada no projeto.

## 9. Instalação e configuração

**Clonar o repositório:**

```bash
git clone https://github.com/LevyMarcelo/k6-performance-test
```

**Acessar o diretório:**

```bash
cd k6-performance-test
```

**Configuração do ambiente:**

Crie um arquivo `.env` na raiz do projeto, utilizando o `.env.example` como referência.

```properties
BASE_URL=https://quickpizza.grafana.com
```

A URL base é utilizada pelos scripts para compor o endereço da operação testada.

O arquivo `.env` é destinado à configuração local e não deve ser versionado no Git.

## 10. Execução dos testes

O projeto permite executar os tipos individualmente ou executar a suíte completa.

### Execução individual

```bash
# Smoke
./scripts/run-k6.sh smoke

# Load
./scripts/run-k6.sh load

# Stress
./scripts/run-k6.sh stress

# Spike
./scripts/run-k6.sh spike

# Soak
./scripts/run-k6.sh soak
```

### Execução com dashboard

Para executar um tipo com o dashboard integrado do k6 e exportar o relatório HTML:

```bash
./scripts/run-k6.sh load --dashboard
```

O dashboard permite acompanhar métricas durante a execução e gerar um relatório HTML independente.

### Execução da suíte completa

```bash
./scripts/run-suite.sh
```

A suíte executa os cinco tipos sequencialmente e organiza os relatórios e logs de acordo com o identificador de cada execução.

As execuções devem ser realizadas individualmente, sem concorrência entre suítes contra o ambiente público.

## 11. Integração contínua (CI/CD)

O projeto possui um workflow no GitHub Actions para automatizar a execução dos testes de performance.

A pipeline está configurada para execução em eventos de `push`, `pull_request` e também manualmente por `workflow_dispatch`.

O fluxo contempla:

- Checkout do repositório.
- Configuração do ambiente de execução.
- Instalação da versão definida do Grafana k6.
- Configuração da URL base da API.
- Execução sequencial da suíte completa.
- Upload dos relatórios HTML e logs como artefatos.
- Controle de concorrência para evitar execuções simultâneas contra o ambiente público.

Os relatórios HTML e logs são configurados para publicação como artefatos de cada execução no GitHub Actions.

## 12. Relatórios e resultados

O projeto utiliza o dashboard integrado do Grafana k6 para gerar relatórios HTML das execuções.

Os resultados são organizados em diretórios específicos:

**Relatórios individuais:**

```text
reports/dashboard-single/
```

Armazena os relatórios HTML gerados pelas execuções individuais.

**Relatórios da suíte completa:**

```text
reports/dashboard-suite/
└── <execution-id>/
    ├── index.html
    ├── smoke.html
    ├── load.html
    ├── stress.html
    ├── spike.html
    └── soak.html
```

O arquivo `index.html` funciona como índice da execução, permitindo acessar os relatórios individuais de cada tipo.

**Logs:**

```text
reports/log/
```

Armazena os logs de cada tipo, identificados pelo ID da execução.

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

A suíte completa foi executada sequencialmente contra o QuickPizza.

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

- Os cinco tipos  foram concluídos.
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
