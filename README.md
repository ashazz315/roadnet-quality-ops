# RoadNet Quality Ops

面向路网数据运营岗位的作品集项目。项目以北京望京区域为样例，使用公开路网与模拟运营数据，构建一条从数据生成、质量规则识别、异常工单分级、空间核验到 Streamlit 看板展示的完整链路。

> 数据声明：本项目不包含真实用户数据、企业内部数据或非公开流程。用户报错、GPS 轨迹、外部道路数据均为模拟或演示数据，仅用于求职作品集展示。

## 项目目标

这个项目希望展示的不只是“会写脚本”，而是能把路网数据质量运营拆成可执行的工作闭环：

1. 生成或获取样例路网数据。
2. 清洗为统一字段结构。
3. 识别疑似缺路、断头路、方向异常、多源不一致等问题。
4. 生成可分派、可核验、可复盘的异常工单。
5. 用 SQL 统计指标，用 Folium 做空间核验，用 Streamlit 做面试展示看板。

## 在线访问

公网看板地址：

```text
https://roadnet-quality-ops.streamlit.app/
```

该地址用于简历、作品集和面试展示。部署到 Streamlit Community Cloud 后，任何人都可以用电脑、平板或手机浏览器直接打开，无需安装 Python 或运行本地服务。

## 本次能力范围

项目已升级为可运行的数据质量运营工作台，覆盖：

- Streamlit 数据上传入口：支持 CSV / JSON / GeoJSON / GeoPackage。
- FastAPI 数据接入端口：`POST /ingest`、`GET /schemas`、`GET /health`。
- Schema 校验、字段映射、错误提示和上传记录。
- CRS 校验与统一转换，地图展示统一使用 `EPSG:4326`。
- 缺路、道路偏移、断头路、重复路段、方向异常、限速异常、道路等级异常、名称缺失、多源冲突、反馈聚集、疑似废弃道路等问题分类。
- 修正前/修正后对比：保留原始路网，新增 `correction_tasks` 和 `corrected_roads`。
- Folium 分层地图：基础路网、GPS 热力、用户反馈、异常工单、多源问题、高频区域、修正建议道路。

## 本地运行

```bash
pip install -r requirements.txt

python scripts/01_fetch_osm_roads.py
python scripts/02_generate_mock_data.py
python scripts/03_clean_roads.py
python scripts/04_detect_issues.py
python scripts/05_build_database.py
python scripts/06_generate_map.py
python scripts/07_export_report_tables.py

streamlit run app/streamlit_app.py --server.port 8502
```

本地备用地址：

```text
http://127.0.0.1:8502/
```

地图文件：

```text
data/output/road_quality_map.html
```

API 本地启动：

```bash
uvicorn api.main:app --host 127.0.0.1 --port 8000
```

## 看板页面说明

Streamlit 看板位于 `app/streamlit_app.py`，定位为“路网数据质量运营工作台 Demo”。页面包含：

- **顶部 Hero 区域**：说明项目背景、数据声明和作品集定位。
- **核心 KPI 区域**：展示基础路段数、用户报错数、GPS 轨迹点数、异常工单数、未关闭工单数、多源一致性问题数。
- **质量概览区**：用交互式图表分析异常类型、工单优先级、报错来源和高频报错区域。
- **工单明细区**：展示每条异常工单的类型、优先级、状态、来源、识别方法、问题摘要和建议运营动作。
- **运营闭环流程**：展示从报错接入到复核关闭、质量复盘的工作流。
- **空间核验地图**：嵌入 Folium 地图，辅助讲解空间分布和核验思路。
- **项目能力映射与总结**：说明项目对应岗位能力、当前局限和后续扩展方向。

## 地图图层说明

Folium 地图由 `scripts/06_generate_map.py` 生成，输出到 `data/output/road_quality_map.html`。

| 图层 | 表达方式 | 业务含义 |
| --- | --- | --- |
| 基础路网 | 灰色线条，主干路略粗 | 作为所有质量核验的空间底图 |
| GPS 轨迹热力 | 蓝色热力图 | 表示轨迹活跃区域，用于判断疑似缺路或方向异常 |
| 用户报错点 | MarkerCluster 聚合点 | 表示用户侧反馈的质量问题输入 |
| 异常工单 | 按优先级设置点大小和颜色 | 表示进入运营处理队列的问题 |
| 多源一致性问题 | 紫色点单独图层 | 强调基础路网与外部数据存在冲突 |
| 高频报错区域 | 半透明圆形缓冲区 | 辅助判断是否需要专项人工核验 |

## 指标解释

| 指标 | 解释 | 运营含义 |
| --- | --- | --- |
| 基础路段数 | 纳入质量监控的道路对象规模 | 反映样例区域的路网覆盖范围 |
| 用户报错数 | 模拟用户、UGC 或投诉中的路网问题输入 | 用于衡量用户侧质量反馈压力 |
| GPS 轨迹点数 | 可用于空间核验的轨迹证据规模 | 辅助判断缺路、偏移、方向和限速异常 |
| 异常工单数 | 自动规则初筛后进入处理流程的问题数 | 表示运营工单池规模 |
| 未关闭工单数 | 待核实、核实中或待修复的问题积压量 | 衡量当前运营压力和 SLA 风险 |
| 多源一致性问题数 | 基础路网与外部道路数据冲突数量 | 用于评估供应商数据或内部数据同步问题 |

## 异常类型说明

| 异常类型 | 说明 | 建议运营动作 |
| --- | --- | --- |
| 疑似道路缺失 | GPS 轨迹或外部道路显示存在未覆盖道路 | 结合 GPS 热力和外部道路数据人工核验，确认后补充新增道路 |
| 用户报错聚集 | 同区域或同路段出现多条相似用户反馈 | 优先核查高频反馈，判断是否为系统性属性问题 |
| 疑似断头路 | 道路端点连接异常，可能影响路径可达 | 检查端点拓扑关系，确认是否存在未连接路口或错误断开 |
| 多源数据不一致 | 基础路网与外部数据在几何或属性上冲突 | 比对供应商数据，确认名称、方向、道路等级是否需要同步 |
| 疑似方向/单行属性异常 | 单行方向可能与轨迹或用户反馈冲突 | 结合轨迹方向和通行规则核验单行属性 |
| 限速属性异常 | 限速与道路等级或常识不一致 | 核验道路等级与限速字段，必要时回传属性修正 |
| 道路名称缺失 | 道路名称或别名缺失 | 补充名称或别名，提高搜索、导航和反馈匹配能力 |

## 项目截图占位符

后续可将截图放入 `reports/figures/`，并在 README 中替换以下占位：

```text
reports/figures/dashboard_overview.png
reports/figures/quality_map.png
reports/figures/issue_orders_table.png
```

建议截图：

- Streamlit 首页和 KPI 卡片
- 异常类型分布图
- Folium 空间核验地图
- 工单明细与建议运营动作

## 目录结构

```text
.
├── app/streamlit_app.py
├── api/main.py
├── scripts/
│   ├── 01_fetch_osm_roads.py
│   ├── 02_generate_mock_data.py
│   ├── 03_clean_roads.py
│   ├── 04_detect_issues.py
│   ├── 05_build_database.py
│   ├── 06_generate_map.py
│   ├── 07_export_report_tables.py
│   └── 08_ingest_data.py
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_quality_metrics.sql
│   └── 03_issue_analysis.sql
├── .streamlit/config.toml
├── docs/
│   ├── workflow.md
│   ├── project_report.md
│   ├── data_contract.md
│   ├── deployment.md
│   └── interview_script.md
├── data/
│   ├── raw/
│   ├── processed/
│   └── output/
├── reports/
└── road_quality.db
```
