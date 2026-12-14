# Bibliotecas de ícones de serviços Huawei Cloud para draw.io

🌐 **Idioma**: [English](./README.md) | **Português**

[draw.io](https://www.drawio.com/) é uma ferramenta multiplataforma livre e de
código aberto para diagramas, que roda no navegador ou no desktop. Com as
bibliotecas deste repositório você pode desenhar arquiteturas de sistemas
[Huawei Cloud](https://www.huaweicloud.com/intl/pt-br/).

As 15 bibliotecas espelham o [catálogo oficial de
produtos](https://www.huaweicloud.com/intl/en-us/product/): 14 categorias de
serviço (Computação, Redes, Bancos de dados, Analytics etc.) mais uma
biblioteca de **Grupos** com formas de contêiner de arquitetura (Huawei
Cloud, Região, AZ, VPC, Sub-rede, Security Group, CCE, AS Group e o **cluster
MRS**). Todos os ícones são os ícones coloridos que você vê no Console e nas
páginas de produto — navegue por todos os serviços, com ícone e descrição de
uma linha, em [SERVICES.md](./SERVICES.md) (em inglês).

> ℹ️ As antigas bibliotecas em **linha** (preto e branco) foram removidas na
> v4.0.

## 🚀 Fluxo 1 — draw.io na web (um clique)

Abra o [app.diagrams.net](https://app.diagrams.net) com **todas as 15
bibliotecas carregadas de uma vez** — cada categoria aparece como seu próprio
grupo no painel **Formas** à esquerda. Nada para baixar ou descompactar:

[**Adicionar todas as bibliotecas ao draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20AI%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Analytics%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Business%20Applications%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Compute%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Containers%20%26%20Middleware%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Databases%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Developer%20Services%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Huawei%20Cloud%20Stack%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Media%20Services%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Migration%20%26%20O%26M%20Management%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Networking%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Security%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Storage%20%28color%29.xml)

O link carrega as bibliotecas do [jsDelivr](https://www.jsdelivr.com/)
fixadas na tag da versão mais recente, então ele sempre serve a versão
publicada.

## 💿 Fluxo 2 — draw.io Desktop no Windows 11 (online ou offline)

1. Instale o [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)
   (`winget install JGraph.Draw`) se ainda não tiver.
2. Baixe o zip da release mais recente na página de
   [Releases](../../releases) e extraia-o.
3. No draw.io, clique em **File > Open Library from > Device…** e abra cada XML
   da pasta `color/` — configuração única (o draw.io aceita um arquivo por
   vez). Cada categoria então aparece como seu próprio grupo no painel de
   Formas.
4. Para remover uma biblioteca depois, clique no **X** ao lado do nome dela no
   painel de Formas.

![Adicionando bibliotecas ao draw.io](img/drawio-install-library.gif)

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

## 🌟 Exemplos de arquitetura

![Arquitetura 1](img/architecture-1.png)

![Arquitetura 2](img/architecture-2.png)

## 📚 Conteúdo das bibliotecas

Todos os 263 serviços, agrupados por categoria — o
[SERVICES.md](./SERVICES.md) (em inglês) adiciona o ícone e uma
descrição de uma linha para cada serviço.

- **[AI](./SERVICES.md#ai) (50)** — Automatic Speech Recognition (ASR), Card OCR, Celebrity Recognition (ROC), City Intelligent Twins (iCityS), CloudRobo, Conversational Bot Service (CBS), Domain OCR, DRIS, e-Government Intelligent Twin, EI Health, EI Industrial, Face Recognition Service (FRS), General OCR, GeoGenius, Graph Engine Service (GES), HiLens, Identity Verification Solution (IVS), Image, Image Search, Image Tagging, Intelligent PhoneBot, Intelligent QABot (CBSQA), Intelligent Quality Inspection Speech Analysis (CBSSA), Intelligent Voice Assistant (CBSC), Long Audio Transcription (ASRC), ModelArts, ModelArts Studio (MaaS), ModelArts Versatile, Moderation, Moderation (Image), Moderation (Text), NLP Customization (NLPC), NLP Fundamentals (NLPF), NLP Language Generation (NLPG), NLP Language Understanding (NLPU), Octopus, Optical Character Recognition (OCR), Pangu Large Models, Real-time Automatic Speech Recognition (RASR), Receipt OCR, Recommender System (RES), Smart OCR, Speech Interaction Service (SIS), Text to Speech (TTS), TrafficGo, Video Content Moderation (VCM), Video Content Processing (VCP), Video Content Tagging (VCT), Video Fingerprinting (VFP), Video Ingestion and Analysis Service (VIAS)
- **[Analytics](./SERVICES.md#analytics) (18)** — AI DataLake, Cloud Search Service (CSS), Cloud Stream Service (CS), CloudTable, Data Ingestion Service (DIS), Data Lake Insight (DLI), Data Lake Visualization (DLV), DataArts Fabric, DataArts Insight (Modern BI), DataArts Studio, FlexusInsight, FlexusSearch, GaussDB(DWS), KooSearch, LakeFormation, Log Analysis Service (LOG), MapReduce Service (MRS), Trusted Intelligent Computing Service (TICS)
- **[Business Applications](./SERVICES.md#business-applications) (31)** — CloudSite, Customer Engagement Center (CEC), Domains, Edge Data Center Management (EDCM), Enterprise Mail, Enterprise Self-Service Management (ESM), Exchange Data Space (EDS), FlexusMeeting, Global SIM Link (GSL), InnoStage Workbench (HaydnCSF), IoT Analytics, IoT Communication, IoT Device Access (IoTDA), IoT Device Management (IoTDM), IoT Edge, IoT Stage, Kaitian Enterprise Workbench (MSSE), Kaitian Integrated Workbench (MSSI), KooDrive, KooMap, KooMessage, LiteOS, Meeting, Message & SMS (MSGSMS), Private Number, ROMA Connect, ROMA Exchange, Trademark, Voice Call, WeLink, Workspace
- **[Compute](./SERVICES.md#compute) (17)** — Auto Scaling (AS), Bare Metal Server (BMS), Cloud Phone (CPH), CloudDC, Dedicated Cloud (DeC), Dedicated Computing Cluster (DCC), Dedicated Host (DeH), Elastic Cloud Server (ECS), Flexus, FlexusL, FlexusX, FPGA Accelerated Cloud Server (FACS), FunctionGraph, GPU Accelerated Cloud Server (GACS), Huawei Cloud EulerOS, Image Management Service (IMS), KooPhone
- **[Containers & Middleware](./SERVICES.md#containers--middleware) (17)** — API Gateway (APIG), Application Service Mesh (ASM), CCE Autopilot, Cloud Container Engine (CCE), Cloud Container Instance (CCI), Cloud Service Engine (CSE), Distributed Message Service (DMS), Distributed Message Service (DMS) for RocketMQ, EventGrid (EG), FlexusCCI, Intelligent EdgeFabric (IEF), Kafka, Memcached (deprecated), Multi-Site High Availability Service (MAS), RabbitMQ, SoftWare Repository for Container (SWR), Ubiquitous Cloud Native Service (UCS)
- **[Content Delivery & Edge Computing](./SERVICES.md#content-delivery--edge-computing) (4)** — CloudPond (IES), Content Delivery Network (CDN), Intelligent EdgeCloud (IEC), Whole Site Acceleration (WSA)
- **[Databases](./SERVICES.md#databases) (19)** — Data Admin Service (DAS), Data Replication Service (DRS), Database and Application Migration (UGO), Distributed Cache Service (DCS) for Redis, Distributed Database Middleware (DDM), Document Database Service (DDS), FlexusRDS, GaussDB, GeminiDB, GeminiDB for Cassandra, GeminiDB for Influx, GeminiDB for Mongo, GeminiDB for Redis, RDS for MariaDB, RDS for MySQL, RDS for PostgreSQL, RDS for SQL Server, Relational Database Service (RDS), TaurusDB
- **[Developer Services](./SERVICES.md#developer-services) (27)** — APIHub, AppGallery Connect, Cloud Application Engine (CAE), CodeArts, CodeArts Artifact, CodeArts Board, CodeArts Build, CodeArts Check, CodeArts Defect, CodeArts Deploy, CodeArts Doer, CodeArts Governance, CodeArts IDE, CodeArts IDE Online, CodeArts Link, CodeArts Modeling, CodeArts PerfTest, CodeArts Pipeline, CodeArts Release, CodeArts Repo, CodeArts Req, CodeArts TestPlan, HMS Core, Huawei Cloud Astro Zero, Mirrors, Mobile App Test, ServiceStage
- **[Huawei Cloud Stack](./SERVICES.md#huawei-cloud-stack) (1)** — Huawei Cloud Stack (HCS)
- **[Media Services](./SERVICES.md#media-services) (8)** — FlexusMetastudio, Industry Video Management (IVM), Live, Media Processing Center (MPC), Meta Studio, SparkRTC, Video Ingestion Service (VIS), Video On-Demand (VOD)
- **[Migration & O&M Management](./SERVICES.md#migration--om-management) (22)** — Application Operation Management (AOM), Application Performance Management (APM), Cloud Data Migration (CDM), Cloud Eye Service (CES), Cloud Operations Center (COC), Cloud Trace Service (CTS), Config (RMS), IAM Identity Center, Identity and Access Management (IAM), Log Tank Service (LTS), MgC Edge, Migration Center (MgC), Object Migration Service (OMS), OneAccess, Optimization Advisor (OA), Organizations, OrgID, Resource Access Manager (RAM), Resource Formation Service (RFS), Resource Governance Center (RGC), Server Migration Service (SMS), Simple Message Notification (SMN)
- **[Networking](./SERVICES.md#networking) (15)** — Cloud Connect (CC), Cloud Managed Network (CMN), Direct Connect, Domain Name Service (DNS), Elastic IP (EIP), Elastic Load Balance (ELB), Enterprise Connect (EC), Enterprise Router (ER), Enterprise Switch (ESW), Global Accelerator (GA), NAT Gateway, Software-Defined WAN (SDWAN), Virtual Private Cloud (VPC), Virtual Private Network (VPN), VPC Endpoint (VPCEP)
- **[Security](./SERVICES.md#security) (21)** — Advanced Anti-DDoS (AAD) (deprecated), Anti-DDoS, Blockchain Service (BCS), Cloud Bastion Host (CBH), Cloud Certificate Manager (CCM), Cloud Firewall (CFW), CodeArts Inspector, Compliance Compass, Container Security Service (CGS), Data Encryption Workshop (DEW), Data Security Center (DSC), Database Security Service (DBSS), Edge Security (EdgeSec), Host Security Service (HSS), Key Management Service (KMS), Managed Detection and Response (MDR), Managed Threat Detector (MTD), Network Detection and Response (NDR), SecMaster, Trusted Cross-Chain Service (TCS), Web Application Firewall (WAF)
- **[Storage](./SERVICES.md#storage) (13)** — Cloud Backup and Recovery (CBR), Cloud Server Backup Service (CSBS) (deprecated), Cloud Storage Gateway (CSG), Data Express Service (DES), Data Workshop (DWR), Dedicated Distributed Storage Service (DSS), Elastic Volume Service (EVS), Map Data Service (MapDS), Object Storage Service (OBS), Scalable File Service (SFS), Scalable File Service (SFS) Turbo, Storage Disaster Recovery Service (SDRS), Volume Backup Service (VBS) (deprecated)
- **[Groups](./SERVICES.md#groups-container-shapes) (9)** — Huawei Cloud, Region, Availability Zone (AZ), Virtual Private Cloud (VPC), Subnet, Security Group, Cloud Container Engine (CCE), Auto Scaling Group (AS Group), MRS Cluster

## 🗂 Grupos (formas de contêiner)

A biblioteca **HWC Groups** contém formas de contêiner de arquitetura:
**Huawei Cloud**, **Região**, **Zona de Disponibilidade (AZ)**, **Virtual
Private Cloud (VPC)**, **Sub-rede**, **Security Group**, **Cloud Container
Engine (CCE)**, **Auto Scaling Group** e o **cluster MRS** (com grupos de nós
Master / Core / Task). Os grupos *não* são contêineres de propósito: ícones
colocados dentro deles não se movem quando você redimensiona o retângulo.

## 🛠 Estrutura do repositório e como contribuir

```
src/icons/<Categoria>/<Serviço>.svg   # ícones SVG de origem (editáveis)
src/groups/<Grupo>.xml                 # modelos de formas de grupo
src/manifest.json                     # ordem e metadados dos ícones por biblioteca
src/descriptions.json                 # descrição de uma linha por serviço e grupo
tools/extract.py                      # extrai as bibliotecas .xml existentes para src/
tools/build.py                        # reconstrói color/ a partir de src/ (use --check para validar)
tools/links.py                        # regenera os links de instalação com um clique
tools/services.py                     # regenera o SERVICES.md (use --check para validar)
color/                                # bibliotecas draw.io geradas, uma por categoria
SERVICES.md                           # catálogo por serviço gerado (ícones + descrições)
.vscode/                              # configuração da extensão draw.io e da biblioteca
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
