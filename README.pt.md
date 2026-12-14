# Bibliotecas de ícones de serviços Huawei Cloud para draw.io

[![CI](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml/badge.svg)](https://github.com/wallacelw/drawio-libraries/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/wallacelw/drawio-libraries)](https://github.com/wallacelw/drawio-libraries/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

🌐 **Idioma**: [English](./README.md) | **Português**

[draw.io](https://www.drawio.com/) é uma ferramenta multiplataforma livre e de
código aberto para diagramas, que roda no navegador ou no desktop. Com as
bibliotecas deste repositório você pode desenhar arquiteturas de sistemas
[Huawei Cloud](https://www.huaweicloud.com/intl/pt-br/).

As 15 bibliotecas espelham o [catálogo oficial de
produtos](https://www.huaweicloud.com/intl/en-us/product/): 14 categorias de
serviço mais uma biblioteca de **Grupos** com formas de contêiner de
arquitetura. Todos os ícones são a arte colorida oficial do Console e das
páginas de produto — veja todos os serviços em
[SERVICES.md](./SERVICES.md) (em inglês).

Escolha o fluxo que combina com seu jeito de desenhar:

| Fluxo | Ideal para | Configuração |
|---|---|---|
| **1 — draw.io na web** | Diagramas rápidos, nada para instalar | Um clique |
| **2 — draw.io Desktop** | Máquinas offline / sem internet | Download + importação única |
| **3 — VS Code + CLI de IA** | Diagramas como código, gerados por IA | Extensão + agente |

## 🚀 Fluxo 1 — draw.io na web (um clique)

Abra o [app.diagrams.net](https://app.diagrams.net) com **todas as 15
bibliotecas carregadas de uma vez** — cada categoria aparece como seu próprio
grupo no painel **Formas** à esquerda. Nada para baixar ou descompactar:

[**Adicionar todas as bibliotecas ao draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20AI.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Analytics.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Business%20Applications.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Compute.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Containers%20%26%20Middleware.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Databases.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Developer%20Services.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Huawei%20Cloud%20Stack.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Media%20Services.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Migration%20%26%20O%26M%20Management.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Networking.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Security.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.5%2Flibraries%2FHWC%20Storage.xml)

O link carrega as bibliotecas do [jsDelivr](https://www.jsdelivr.com/)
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

## 🧩 Fluxo 3 — VS Code + seu CLI de IA (opencode ou Claude Code)

O editor e o agente são ferramentas separadas que se encontram no arquivo
`.drawio`: o VS Code renderiza o diagrama, e seu agente de código — opencode
ou Claude Code, sem GitHub Copilot — cria e edita o arquivo.

### Configuração única

1. **Editor**: instale a extensão
   [Draw.io Integration](https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio)
   (`hediet.vscode-drawio`) — o VS Code oferece automaticamente via
   recomendação de extensões do workspace. Arquivos `.drawio` abrem como
   diagramas editáveis, e o XML do diagrama continua sendo texto simples,
   com diff e merge como qualquer arquivo.
2. **Formas**: o `.vscode/settings.json` versionado carrega as 15 bibliotecas
   por categoria na barra lateral de formas do editor — cada categoria
   aparece como seu próprio grupo, sem configuração manual.
3. **Agente** — escolha um:
   - **opencode**: instale o CLI em [opencode.ai](https://opencode.ai),
     adicione a extensão oficial do VS Code (`sst-dev.opencode`, abre o
     opencode em um terminal dividido com `Ctrl+Esc`) — ou simplesmente
     execute `opencode` no terminal integrado. Depois dê a ele a skill
     drawio: copie a pasta da
     [skill drawio](https://github.com/jgraph/drawio-mcp/tree/main/plugins/claude-code)
     para `~/.config/opencode/skills/drawio/`. Opcionalmente adicione o
     servidor de ferramentas `@drawio/mcp` ao seu `opencode.json` para que os
     diagramas também abram no navegador:

     ```json
     "mcp_servers": {
       "drawio": { "type": "local", "command": ["npx", "-y", "@drawio/mcp"] }
     }
     ```

   - **Claude Code**: execute `claude` no terminal integrado (ou instale a
     extensão do VS Code) e adicione o plugin drawio:

     ```
     /plugin marketplace add jgraph/drawio-mcp
     /plugin install drawio@drawio
     ```

### Como funcionam juntos

- Peça um diagrama ao agente — *"crie um .drawio de uma arquitetura Huawei
  Cloud: um ELB na frente de dois servidores ECS, RDS atrás deles e um
  cluster MRS"*. Ele escreve o arquivo `.drawio` e o abre; a extensão
  renderiza em uma aba do editor.
- Itere no chat: o agente edita o XML do diagrama e o diagrama aberto
  atualiza conforme o arquivo muda — diffs e reviews funcionam como código.
- O agente pode usar as formas deste repositório diretamente:
  `src/icons/<Categoria>/<Serviço>.svg` são SVGs simples que ele pode
  embutir, e `src/groups/*.xml` são modelos de contêiner prontos (incluindo o
  cluster MRS) que ele pode copiar para os diagramas.

## 🌟 Exemplo de arquitetura

<img src="img/architecture.png" width="480" alt="Exemplo de diagrama de arquitetura Huawei Cloud" />

## 📚 Conteúdo das bibliotecas

**263 ícones de serviços em 14 categorias, mais 9 grupos de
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
| [Huawei Cloud Stack](./SERVICES.md#huawei-cloud-stack-1) | 1 |
| [Media Services](./SERVICES.md#media-services-8) | 8 |
| [Migration & O&M Management](./SERVICES.md#migration--om-management-22) | 22 |
| [Networking](./SERVICES.md#networking-15) | 15 |
| [Security](./SERVICES.md#security-21) | 21 |
| [Storage](./SERVICES.md#storage-13) | 13 |
| [Groups](./SERVICES.md#groups-container-shapes) | 9 |

## 🗂 Grupos (formas de contêiner)

A biblioteca **HWC Groups** traz 9 formas de contêiner de arquitetura —
de **Huawei Cloud** e **Região** até **VPC**, **Sub-rede** e o **cluster
MRS**. Os grupos *não* são contêineres de propósito: ícones colocados
dentro deles não se movem quando você redimensiona o retângulo. Veja a
lista completa em [SERVICES.md](./SERVICES.md#groups-container-shapes).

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
│   └── README.md                       # o fluxo de ida e volta, passo a passo
├── .github/workflows/                  # CI (validação + drift) e release
│                                       # (publica os XMLs + zip em tags v*)
├── .vscode/                            # recomendação da extensão draw.io + as 15
│                                       # bibliotecas customizadas do Fluxo 3
├── img/                                # capturas e GIFs do README
├── SERVICES.md                         # catálogo por serviço gerado (ícones + descrições)
├── README.md / README.pt.md           # esta documentação (English / Português)
├── CHANGELOG.md                        # histórico de releases
├── LICENSE / NOTICE                    # licença MIT + avisos de marca Huawei
└── .gitignore
```

Para adicionar ou atualizar um ícone: coloque o SVG em `src/icons/<Categoria>/`,
adicione-o ao `src/manifest.json` (e ao `src/descriptions.json`), execute
`python3 tools/build.py` e `python3 tools/services.py` e abra um pull request.
Mantenha os SVGs quadrados (viewBox 72×72 recomendado) e use o nome oficial do
serviço como título.

## 📄 Licença e avisos

O código e a documentação deste repositório estão licenciados sob a licença MIT —
veja [LICENSE](./LICENSE).

A arte dos ícones e os nomes dos serviços são © Huawei Technologies Co., Ltd.
Foram coletados das páginas públicas de produtos da Huawei Cloud e são
redistribuídos aqui para interoperabilidade de diagramas de arquitetura, sem
qualquer alegação de propriedade ou endosso oficial. **Huawei Cloud** e os nomes
dos serviços são marcas da Huawei — veja [NOTICE](./NOTICE).

## 📝 Changelog

Veja [CHANGELOG.md](./CHANGELOG.md).
