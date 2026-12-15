# Bibliotecas de ícones de serviços Huawei Cloud para draw.io

[![CI](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml/badge.svg)](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/wallacelw/drawio-libraries)](https://github.com/wallacelw/drawio-libraries/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

🌐 **Idioma**: [English](./README.md) | **Português**

[draw.io](https://www.drawio.com/) é uma ferramenta multiplataforma livre e de
código aberto para diagramas, que roda no navegador ou no desktop. Com as
bibliotecas deste repositório você pode desenhar arquiteturas de sistemas
[Huawei Cloud](https://www.huaweicloud.com/intl/pt-br/).

As 16 bibliotecas espelham o [catálogo oficial de
produtos](https://www.huaweicloud.com/intl/en-us/product/): 14 categorias de
serviço, mais uma categoria **Geral** de ícones agnósticos de fornecedor
(Internet, DC on-premises, usuários, dispositivos, infraestrutura
genérica) e uma biblioteca de **Grupos** com formas de contêiner de
arquitetura. Os ícones de catálogo são a arte colorida oficial do
Console e das páginas de produto — veja todos os serviços em
[SERVICES.md](./SERVICES.md) (em inglês).

Escolha o fluxo que combina com seu jeito de desenhar:

| Fluxo | Ideal para | Configuração |
|---|---|---|
| **1 — draw.io na web** | Diagramas rápidos, nada para instalar | Um clique |
| **2 — draw.io Desktop** | Máquinas offline / sem internet | Download + importação única |
| **3 — VS Code + agente de IA** | Diagramas como código, gerados por IA | Editor + agente + duas linhas |

## 🚀 Fluxo 1 — draw.io na web (um clique)

Abra o [app.diagrams.net](https://app.diagrams.net) com **todas as 16
bibliotecas carregadas de uma vez** — cada categoria aparece como seu próprio
grupo no painel **Formas** à esquerda. Nada para baixar ou descompactar:

[**Adicionar todas as bibliotecas ao draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20AI.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Analytics.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Business%20Applications.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Compute.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Containers%20%26%20Middleware.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Databases.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Developer%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20General.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Huawei%20Cloud%20Stack.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Media%20Services.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Migration%20%26%20O%26M%20Management.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Networking.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Security.xml;Uhttps%3A%2F%2Fraw.githubusercontent.com%2Fwallacelw%2Fdrawio-libraries%2Fv5.11%2Flibraries%2FHWC%20Storage.xml)

O link carrega as bibliotecas direto do [GitHub](https://github.com/wallacelw/drawio-libraries)
fixadas na tag da versão mais recente, então ele sempre serve a versão
publicada.

## 💿 Fluxo 2 — draw.io Desktop no Windows 11 (online ou offline)

1. Instale o [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)
   (`winget install JGraph.Draw`) se ainda não tiver.
2. Baixe o zip da release mais recente na página de
   [Releases](../../releases) e extraia-o.
3. No draw.io, clique em **File > Open Library from > Device…** e abra cada XML
   da pasta `libraries/` — configuração única (o draw.io aceita um arquivo
   por vez). Cada categoria então aparece como seu próprio grupo no painel
   de Formas.

   <img src="img/drawio-install-library.gif" width="480" alt="Adicionando bibliotecas ao draw.io" />

4. Para remover uma biblioteca depois, clique no **X** ao lado do nome dela no
   painel de Formas.

   <img src="img/drawio-remove-library.gif" width="480" alt="Removendo uma biblioteca do draw.io" />

## 🧩 Fluxo 3 — VS Code + seu agente de código com IA

Desenhe arquiteturas Huawei Cloud conversando com seu agente de código. O
editor e o agente são ferramentas separadas que se encontram no arquivo
`.drawio`: o VS Code renderiza, o agente escreve e edita.

> **A combinação documentada é VS Code + [opencode](https://opencode.ai)** —
> os passos abaixo a usam. Outras combinações funcionam igualmente bem:
> Claude Code, Cursor ou qualquer agente com suporte a skills/MCP no
> lugar do opencode, e qualquer editor que abra arquivos `.drawio` no
> lugar do VS Code.

### Configuração (uma vez)

1. **Editor** — VS Code com a extensão
   [Draw.io Integration](https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio)
   (`hediet.vscode-drawio`). Arquivos `.drawio` abrem como abas visuais
   mas continuam sendo XML em texto puro por baixo — diffs e merges
   funcionam como em qualquer código.

2. **Agente** — instale o [opencode](https://opencode.ai/terminal), ou
   use o agente que você já tem (Claude Code, Cursor e outros agentes
   com suporte a skills também funcionam).

3. **Skill** — dê ao agente o conhecimento de draw.io. Uma linha
   instala a skill oficial de
   [draw.io](https://github.com/jgraph/drawio-mcp/tree/main/plugins/claude-code)
   (instruções de criação de diagramas + busca de formas) nos agentes
   já presentes no seu sistema, pedindo confirmação por agente. Pode
   ser executada de novo sem problemas:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-agent.sh | bash
   ```

4. **Formas** — uma linha na raiz do seu projeto instala as mesmas
   formas para o editor e o agente:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
   ```

   Mostra um plano e pede confirmação (`--yes` pula o prompt para
   automação), baixa o release mais recente para `drawio-shapes/` e
   configura o VS Code:

   - `drawio-shapes/libraries/` — as 16 bibliotecas draw.io, mescladas
     no `.vscode/settings.json` (`hediet.vscode-drawio.customLibraries`),
     então cada categoria aparece como seu próprio grupo na barra de
     formas
   - `drawio-shapes/icons/<Categoria>/<Serviço>.svg` — os 276 SVGs
     puros que seu agente pode embutir em qualquer lugar
   - `drawio-shapes/groups/` — os 11 modelos de contêiner que seu
     agente pode copiar para os diagramas
   - `.vscode/extensions.json` — recomenda `hediet.vscode-drawio` se
     faltar

   Pode executar de novo (atualiza para o release mais recente).
   `--ref <tag>` fixa uma versão, `--dir <nome>` muda o diretório de
   instalação. Sem sudo; escreve apenas dentro do seu projeto.

### Usando

Peça um diagrama em linguagem natural — *"crie um .drawio de uma
arquitetura Huawei Cloud: um ELB na frente de dois servidores ECS, RDS
atrás deles e um cluster MRS"*. O agente escreve o arquivo usando as
formas em `drawio-shapes/`, a extensão renderiza, e iterar no chat
atualiza o diagrama conforme o XML muda. Recarregue a janela do VS Code
uma vez após instalar para as novas configurações terem efeito.

## 🌟 Exemplo de arquitetura

<img src="img/architecture.png" width="480" alt="Exemplo de diagrama de arquitetura Huawei Cloud" />

## 📚 Conteúdo das bibliotecas

**276 ícones: 263 ícones de serviços Huawei Cloud em 14 categorias, 13
ícones Genéricos agnósticos de fornecedor, mais 11 grupos de
arquitetura.** A lista completa — cada serviço com seu ícone e uma
descrição de uma linha — está em [SERVICES.md](./SERVICES.md) (em
inglês).

| Biblioteca | Formas |
|---|---|
| [AI](./SERVICES.md#ai-50) | 50 |
| [Analytics](./SERVICES.md#analytics-18) | 18 |
| [Business Applications](./SERVICES.md#business-applications-31) | 31 |
| [Compute](./SERVICES.md#compute-17) | 17 |
| [Containers & Middleware](./SERVICES.md#containers--middleware-17) | 17 |
| [Content Delivery & Edge Computing](./SERVICES.md#content-delivery--edge-computing-4) | 4 |
| [Databases](./SERVICES.md#databases-19) | 19 |
| [Developer Services](./SERVICES.md#developer-services-27) | 27 |
| [General](./SERVICES.md#general-13) | 13 |
| [Huawei Cloud Stack](./SERVICES.md#huawei-cloud-stack-1) | 1 |
| [Media Services](./SERVICES.md#media-services-8) | 8 |
| [Migration & O&M Management](./SERVICES.md#migration--om-management-22) | 22 |
| [Networking](./SERVICES.md#networking-15) | 15 |
| [Security](./SERVICES.md#security-21) | 21 |
| [Storage](./SERVICES.md#storage-13) | 13 |
| [Groups](./SERVICES.md#groups-container-shapes) | 11 |

## 🗂 Grupos (formas de contêiner)

A biblioteca **HWC Groups** traz 11 formas de contêiner de arquitetura —
a hierarquia de rede (**Huawei Cloud**, **Região**, **AZ**, **VPC**,
**Sub-rede**, **Security Group**), limites híbridos (**Enterprise DC**,
**HCS**) e limites
de cluster (**CCE**, **AS**, **MRS**) — todas contêineres uniformes de
160x120. Os grupos *não* são contêineres de propósito: ícones colocados
dentro deles não se movem quando você redimensiona o retângulo. Veja
cada grupo renderizado como aparece no draw.io em
[SERVICES.md](./SERVICES.md#groups-container-shapes).

## 🛠 Estrutura do repositório e como contribuir

```
.
├── libraries/                          # bibliotecas draw.io geradas — um XML por
│                                       # categoria, mais HWC Groups.xml (saída do build)
├── src/                                # fonte da verdade de tudo em libraries/
│   ├── icons/<Categoria>/<Serviço>.svg # um SVG por serviço, agrupado por categoria
│   ├── groups/<Grupo>.xml              # modelos de formas de grupo (XML mxGraphModel)
│   ├── groups/manifest.json            # ordem e metadados dos grupos
│   ├── manifest.json                   # ordem e metadados dos ícones por biblioteca
│   ├── libraries.json                  # quais bibliotecas existem e sua categoria
│   └── descriptions.json               # descrição de uma linha por serviço e grupo
├── tools/
│   ├── build.py                        # reconstrói libraries/ a partir de src/ (--check valida)
│   ├── extract.py                      # extrai bibliotecas .xml existentes de volta para src/
│   ├── links.py                        # regenera os links de instalação (--check valida)
│   ├── services.py                     # regenera o SERVICES.md (--check valida)
│   ├── render-groups.py                # renderiza formas de grupo em img/groups/ (--check)
│   ├── install-agent.sh                # uma linha: skill de draw.io no seu agente de IA
│   ├── install-shapes.sh               # uma linha: formas no seu workspace (editor + agente)
│   └── README.md                       # o fluxo de ida e volta, passo a passo
├── .github/workflows/                  # CI (validação + drift) e release
│                                       # (publica os XMLs + zip em tags v*)
├── .vscode/                            # recomendação da extensão draw.io + as 16
│                                       # bibliotecas customizadas do Fluxo 3
├── img/                                # mídias do README + renderizações de grupos (groups/)
├── SERVICES.md                         # catálogo por serviço gerado (ícones + descrições)
├── README.md / README.pt.md           # esta documentação (English / Português)
├── CHANGELOG.md                        # histórico de releases
├── LICENSE / NOTICE                    # licença MIT + avisos de marca Huawei
└── .gitignore
```

Para adicionar ou atualizar um ícone: coloque o SVG em `src/icons/<Categoria>/`,
adicione-o ao `src/manifest.json` (e ao `src/descriptions.json`), execute
`python3 tools/build.py` e `python3 tools/services.py` e abra um pull request.
Mantenha os SVGs quadrados (viewBox 40×40, como o resto do conjunto) e use o
nome oficial do serviço como título.

## 📄 Licença e avisos

O código e a documentação deste repositório estão licenciados sob a licença MIT —
veja [LICENSE](./LICENSE).

A arte dos ícones e os nomes dos serviços são © Huawei Technologies Co., Ltd.
Foram coletados das páginas públicas de produtos da Huawei Cloud e são
redistribuídos aqui para interoperabilidade de diagramas de arquitetura, sem
qualquer alegação de propriedade ou endosso oficial — exceto os 13 ícones
**Genéricos** agnósticos de fornecedor, que são arte original licenciada sob
a licença MIT. **Huawei Cloud** e os nomes dos serviços são marcas da
Huawei — veja [NOTICE](./NOTICE).

## 📝 Changelog

Veja [CHANGELOG.md](./CHANGELOG.md).
