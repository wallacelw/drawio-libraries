# Huawei Cloud services icons libraries for draw.io

🌐 **Language**: **English** | [Português](./README.pt.md)

[draw.io](https://www.drawio.com/) is a free, open source, cross-platform
diagramming tool that runs in the browser or on the desktop. With the
libraries in this repo you can draw [Huawei Cloud](https://www.huaweicloud.com/intl/en-us/)
system architectures.

The 15 libraries mirror the official
[product catalog](https://www.huaweicloud.com/intl/en-us/product/): 14
service categories (Compute, Networking, Databases, Analytics, and so on)
plus a **Groups** library with architecture container shapes (Huawei Cloud,
Region, AZ, VPC, Subnet, Security Group, CCE, AS Group and the **MRS
cluster**). All icons are the color icons you see in the Console and in the
product pages — browse every service, with its icon and a one-line
description, in [SERVICES.md](./SERVICES.md).

> ℹ️ The old black-and-white **line** libraries were removed in v4.0.

## 🚀 Workflow 1 — draw.io on the web (one click)

Open [app.diagrams.net](https://app.diagrams.net) with **all 15 libraries
loaded at once** — each category appears as its own group in the left
**Shapes** panel. Nothing to download or unzip:

[**Add all libraries to draw.io**](https://app.diagrams.net/?splash=0&libs=0&clibs=Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20AI%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Analytics%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Business%20Applications%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Compute%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Containers%20%26%20Middleware%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Content%20Delivery%20%26%20Edge%20Computing%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Databases%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Developer%20Services%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Groups.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Huawei%20Cloud%20Stack%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Media%20Services%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Migration%20%26%20O%26M%20Management%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Networking%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Security%20%28color%29.xml;Uhttps%3A%2F%2Fcdn.jsdelivr.net%2Fgh%2Fwallacelw%2Fdrawio-libraries%40v5.0%2Fcolor%2FHWC%20Storage%20%28color%29.xml)

The link loads the libraries from [jsDelivr](https://www.jsdelivr.com/)
pinned to the latest release tag, so it always serves the published version.

## 💿 Workflow 2 — draw.io Desktop on Windows 11 (online or offline)

1. Install [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)
   (`winget install JGraph.Draw`) if you don't have it yet.
2. Download the latest release zip from the [Releases](../../releases) page
   and extract it.
3. In draw.io, click **File > Open Library from > Device…** and open each XML
   from the `color/` folder — a one-time setup (draw.io takes one file at a
   time). Every category then appears as its own group in the Shapes panel.
4. To remove a library later, click the **X** beside its name in the Shapes panel.

![Adding libraries to draw.io](img/drawio-install-library.gif)

## 🧩 Workflow 3 — VS Code + your AI CLI (opencode or Claude Code)

The editor and the agent are separate tools that meet on the `.drawio` file:
VS Code renders the diagram, and your coding agent — opencode or Claude Code,
no GitHub Copilot involved — creates and edits it.

### One-time setup

1. **Editor**: install the
   [Draw.io Integration](https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio)
   extension (`hediet.vscode-drawio`) — VS Code offers it automatically via
   the workspace extension recommendation. `.drawio` files open as editable
   diagrams, and the diagram XML stays plain text, so it diffs and merges
   like any other file.
2. **Shapes**: the committed `.vscode/settings.json` loads all 15
   per-category libraries into the editor's shape sidebar — each category
   appears as its own group, with no manual library setup.
3. **Agent** — pick one:
   - **opencode**: install the CLI from [opencode.ai](https://opencode.ai),
     add the official VS Code extension (`sst-dev.opencode`, opens opencode
     in a split terminal with `Ctrl+Esc`) — or simply run `opencode` in the
     integrated terminal. Then give it the drawio skill: copy the
     [drawio skill](https://github.com/jgraph/drawio-mcp/tree/main/plugins/claude-code)
     folder into `~/.config/opencode/skills/drawio/`. Optionally add the
     `@drawio/mcp` tool server to your `opencode.json` to have diagrams also
     open in the browser:

     ```json
     "mcp_servers": {
       "drawio": { "type": "local", "command": ["npx", "-y", "@drawio/mcp"] }
     }
     ```

   - **Claude Code**: run `claude` in the integrated terminal (or install its
     VS Code extension) and add the drawio plugin:

     ```
     /plugin marketplace add jgraph/drawio-mcp
     /plugin install drawio@drawio
     ```

### How it plays together

- Ask the agent for a diagram — *"create a .drawio of a Huawei Cloud
  architecture: an ELB in front of two ECS servers, RDS behind them, and an
  MRS cluster"*. It writes the `.drawio` file and opens it; the extension
  renders it in an editor tab.
- Iterate in chat: the agent edits the diagram XML and the open diagram
  refreshes as the file changes — diffs and reviews work like code.
- The agent can use this repo's shapes directly: `src/icons/<Category>/<Service>.svg`
  are plain SVGs it can embed, and `src/groups/*.xml` are ready-made
  container templates (including the MRS cluster) it can copy into diagrams.

## 🌟 Architecture examples

![Architecture 1](img/architecture-1.png)

![Architecture 2](img/architecture-2.png)

## 📚 Library contents

All 263 services, grouped by category — [SERVICES.md](./SERVICES.md)
adds each service's icon and a one-line description.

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

## 🗂 Groups (container shapes)

The **HWC Groups** library contains architecture container shapes:
**Huawei Cloud**, **Region**, **Availability Zone (AZ)**, **Virtual Private
Cloud (VPC)**, **Subnet**, **Security Group**, **Cloud Container Engine (CCE)**,
**Auto Scaling Group** and the **MRS cluster** (with Master / Core / Task node
groups). Groups are intentionally *not* containers: icons placed inside them do
not move when you resize the bounding rectangle.

## 🛠 Repository structure and contributing

```
src/icons/<Category>/<Service>.svg   # source SVG icons (editable)
src/groups/<Group>.xml               # group shape templates
src/manifest.json                    # icon order and metadata per library
src/descriptions.json                # one-line description per service and group
tools/extract.py                     # extract existing .xml libraries into src/
tools/build.py                       # rebuild color/ from src/ (use --check to validate)
tools/links.py                       # regenerate the one-click install links
tools/services.py                    # regenerate SERVICES.md (use --check to validate)
color/                               # generated draw.io libraries, one per category
SERVICES.md                          # generated per-service catalog (icons + blurbs)
.vscode/                             # draw.io extension and library config
```

To add or update an icon: drop the SVG in `src/icons/<Category>/`, add it to
`src/manifest.json` (and `src/descriptions.json`), run `python3 tools/build.py`
and `python3 tools/services.py`, and open a pull request. Please keep SVGs
square (72×72 viewBox recommended) and use the official service name as the
title.

## 📄 License and notices

The code and documentation in this repository are licensed under the MIT
License — see [LICENSE](./LICENSE).

Icon artwork and service names are © Huawei Technologies Co., Ltd. They are
collected from Huawei Cloud public product pages and redistributed here for
architecture-diagram interoperability, with no claim of ownership or official
endorsement. **Huawei Cloud** and the service names are trademarks of Huawei —
see [NOTICE](./NOTICE).

## 📝 Changelog

See [CHANGELOG.md](./CHANGELOG.md).
