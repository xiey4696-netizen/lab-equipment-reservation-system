# 实验室设备预约与借用管理系统

河南工学院软件工程 242 班第十组 Web 应用开发课程设计项目。系统基于 RuoYi-Vue 3.9.3 前后端分离框架二次开发，覆盖实验室设备台账、预约申请与审批、借出归还、维修报修、统计看板、系统管理和操作审计等业务。

## 在线演示

- 公网地址：<https://well-shaved-britney-atmospheric.trycloudflare.com>
- 打开后可点击“立即注册”创建学生账号；注册成功后自动登录，登录态通过 Cookie 保持 7 天。
- 演示账号：`admin / admin123`、`labadmin / admin123`、`teacher01 / admin123`、`student01`～`student05 / admin123`。
- 公网环境已关闭图形验证码；生产部署时应按实际安全要求重新开启验证码并修改默认密码。

## 技术栈

| 层次 | 技术 |
| --- | --- |
| 前端 | Vue 3、Vite、Element Plus、Pinia、Vue Router、Axios、ECharts |
| 后端 | Java 17+、Spring Boot、Spring Security、JWT、MyBatis、Redis |
| 数据库 | MySQL 8.x，字符集 utf8mb4 |
| 部署 | Docker Compose、Caddy、Cloudflare Tunnel、阿里云 ECS、Nginx |
| 测试 | Python Requests、Playwright、接口自动化、UI 冒烟、公网链路验收 |

## 功能模块

1. 实验室管理：实验室、设备分类、设备台账和设备状态管理。
2. 预约管理：学生提交预约、时段冲突校验、管理员审批、驳回原因和取消预约。
3. 借还管理：审批通过后借出登记、归还验收、逾期扫描和逾期清单。
4. 维修报修：学生/管理员报修、维修处理、完成维修和设备状态联动。
5. 统计看板：设备状态、预约趋势、分类统计、实验室分布、借用与报修分布、待办和逾期提醒。
6. 系统管理：用户、角色、菜单、部门、字典、参数、定时任务、登录日志和操作日志。

## 目录结构

```text
仓库根目录（即 GitHub 仓库根目录）
├── ruoyi-vue/          # Spring Boot 后端多模块工程
├── ruoyi-vue3/         # Vue 3 + Vite 前端工程
├── ruoyi-vue/sql/      # 若依基础库、Quartz、业务库和基线 SQL
├── scripts/sql/        # 业务表结构 SQL
├── deploy/             # Docker、Caddy/Nginx、systemd、备份和公网部署脚本
├── docs/               # 多环境配置、EXPLAIN 实测报告、Git 协作说明、离线接口文档
├── prototype/          # 页面原型
└── scripts/            # 接口测试、UI 冒烟和验收脚本
```

## 提交材料

仓库根目录同时归档课程设计提交材料：

- `提交材料/`：项目计划书、需求与设计文档、测试报告与用例、小组答辩 PPT、6 份个人答辩 PPT、演示视频、6 份个人实验报告 Word/PDF、部署说明、源码快照和运行截图。
- `项目管理/`：任务清单、项目总方案、公网访问地址、钉钉提交清单和提交说明。
- `参考资料/`：课程老师提供的 RuoYi 基线工程、规则文件和学习资料。
- GitHub Release：
  - **[v1.1.0 答辩终版（2026-12-30）](https://github.com/xiey4696-netizen/lab-equipment-reservation-system/releases/tag/v1.1.0)**：最新源码包（20261230，含 DTO/VO 与多环境增强）+ 35 页小组答辩 PPT（内嵌演示视频）。
  - [v1.0.0（2026-12-28）](https://github.com/xiey4696-netizen/lab-equipment-reservation-system/releases/tag/v1.0.0)：完整提交包（287MB）与课程设计档案袋压缩包；其中小组 PPT 为旧版，答辩请以 v1.1.0 为准。
  - 大体积压缩包作为 Release 附件发布，不放入 Git 历史。
- 2026-12-30 最终材料：六份报告已按课程设计模板红字要求完成字体、字号、序号、图表题注、参考文献和分页排版，无附录；答辩材料为 1 份 35 页小组答辩 PPT（含项目概述、时序图、ER 图、接口清单、核心代码、EXPLAIN 实测、部署架构与 Git 协作）和 6 份个人 PPT，演示视频为 4 分 20 秒克隆音色配音动画版。
- 2026-12-30 工程增强：预约/借用模块完成 DTO 入参 + VO 出参分层（不直接暴露实体）；新增 `dev`/`prod` 多环境配置，数据库口令、Redis 密码与 JWT 密钥全部环境变量化；新增 Knife4j 风格离线接口文档 `docs/离线接口文档.html`（38 个接口，可搜索、可打印 PDF）；新增 `docs/EXPLAIN索引实测报告.md`（MySQL 8.4 真实 EXPLAIN/ANALYZE 对比）；重构后 `scripts/api_test.py` 77/77 全部通过。

## 本地启动

### 1. 准备环境

- JDK 17 及以上
- Maven 3.8+
- Node.js 18+
- MySQL 8.x
- Redis 6+

### 2. 初始化数据库

创建数据库 `lab_equip`，依次导入：

```bash
mysql -uroot -p lab_equip < ruoyi-vue/sql/ry_20261117.sql
mysql -uroot -p lab_equip < ruoyi-vue/sql/quartz.sql
mysql -uroot -p lab_equip < ruoyi-vue/sql/lab_equip_business.sql
```

如使用完整演示基线，可直接导入 `ruoyi-vue/sql/lab_equip_baseline.sql`。数据库连接和 Redis 配置位于：

- `ruoyi-vue/ruoyi-admin/src/main/resources/application-druid.yml`
- `ruoyi-vue/ruoyi-admin/src/main/resources/application.yml`

### 3. 启动后端

```bash
cd ruoyi-vue
mvn clean package -DskipTests
java -jar ruoyi-admin/target/ruoyi-admin.jar
```

后端默认端口为 `8080`，接口前缀为 `/prod-api` 或 `/dev-api`，以实际前端代理配置为准。

### 多环境配置

- 默认激活 `dev` profile（`spring.profiles.group.dev=druid`，自动加载数据源配置），开启 springdoc 接口文档（`/swagger-ui.html`）与 Druid 监控台（`/druid/`）。
- 生产使用 `SPRING_PROFILES_ACTIVE=prod` 启动，数据库/Redis/Token 密钥通过环境变量注入，prod 仅监听 `127.0.0.1` 并关闭接口文档与监控台。完整变量清单见 [`docs/多环境配置说明.md`](docs/多环境配置说明.md)。

### 4. 启动前端

```bash
cd ruoyi-vue3
npm install
npm run dev
```

浏览器访问 Vite 输出的本地地址，通常为 `http://localhost:5173`。

## 公网部署

项目提供 Docker Compose 与一键部署脚本。将 `第十组_公网一键部署版.zip` 解压到 Ubuntu 22.04/24.04 服务器后执行：

```bash
sudo bash deploy_public.sh --tunnel
```

脚本会检查 Docker 环境，启动 MySQL、Redis、后端、Caddy 和隧道服务，并在结束时输出公网 HTTPS 地址。有域名且 80/443 可访问时可执行：

```bash
sudo bash deploy_public.sh 你的域名
```

部署时应通过环境变量设置数据库密码、Redis 密码和 JWT 密钥，不要把生产 `.env`、服务器密钥或真实口令提交到公开仓库。

## 测试与验收

- 接口自动化检查：77/77 通过（`scripts/api_test_results.json`）。
- UI 冒烟检查：22/22 通过（`scripts/ui_smoke_result.json`）。
- 生产同构冒烟检查：9/9 通过（`scripts/prod_smoke_result.json`）。
- 课程设计测试用例表共 93 条，覆盖功能、接口、权限、异常和兼容性；缺陷清单 17 项均已修复并回归关闭。
- 公网已验证自助注册、自动登录、7 天登录态、学生角色、预约写入 MySQL、列表回显和管理员查询。

## 小组分工

- 朱孟溪：组长、需求与文档统稿、答辩主讲。
- 谢昱阳：系统设计、后端基础、生产部署与公网验收。
- 郭子豪：设备档案、维修报修、统计看板后端。
- 司李昂：预约审批、借还、逾期任务与状态事务。
- 胡伟涛：Vue 前端、页面交互、看板与截图。
- 胡秉瀚：测试、部署演练、用户记录与材料归档。

## 说明

本仓库为课程设计提交材料，默认账号和本地配置仅用于教学演示。若用于真实生产环境，应修改全部默认密码、关闭演示数据、开启验证码、配置 HTTPS 证书、限制数据库和 Redis 端口，并定期备份数据。
