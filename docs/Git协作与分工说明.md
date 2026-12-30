# Git 版本管理与小组协作说明

> 仓库：https://github.com/xiey4696-netizen/lab-equipment-reservation-system
> 公开仓库 · 主分支 `master`（以实际默认分支为准）· 更新日期：2026-12-30

## 1. 仓库内容

- `ruoyi-vue/`：后端多模块 Maven 工程（`ruoyi-admin` 启动模块、`ruoyi-system` 业务模块、
  `ruoyi-framework`、`ruoyi-common`、`ruoyi-quartz`、`ruoyi-generator` 等）；
  业务代码独立在 `com.ruoyi.lab` 包（controller / service / mapper / domain / dto / vo）。
- `ruoyi-vue3/`：Vue 3 + Element Plus + ECharts 前端工程。
- `scripts/sql/`：完整数据库初始化脚本 `schema.sql`（37 张表，含 6 张业务表与演示数据）；
  `ruoyi-vue/sql/lab_equip_business.sql` 为业务库单独脚本。
- `scripts/api_test.py`：77 条接口自动化用例（Python + urllib，无需额外依赖）。
- `deploy/`：Docker Compose、Caddy/Nginx、systemd、环境变量模板、备份与部署脚本、
  阿里云 ECS 部署手册。
- `docs/`：多环境配置说明、EXPLAIN 索引实测报告、离线接口文档（HTML）、本说明。
- `提交材料/`：按钉钉/微信提交要求整理的报告、PPT、计划书、测试与运行材料镜像。

## 2. 提交历史（截至 2026-12-30）

```
3d22778 docs: 最终定稿学号报告与公网验收材料
447057e docs: 更新最终验收说明和公网复核记录
05cc25c docs: 删除六份报告附录并更新目录排版
58d598b docs: 按最新模板更新六份个人实验报告
bf03a14 chore: 整理最终提交材料并同步发布口径
8312d0d 更新模板版实验报告、动画PPT和克隆配音演示视频
414712b docs: 补充 GitHub Release 下载地址
76fe1c1 docs: 回填公开仓库地址并同步终版提交材料
2f46e34 feat: 实验室设备预约与借用管理系统课程设计终版
```

2026-12-30 下午工程增强提交（DTO/VO 分层、dev/prod 多环境、离线接口文档、
EXPLAIN 实测报告、回归 77/77）以最新提交为准，提交信息为
`feat: DTO/VO分层、dev/prod多环境配置与索引实测等工程增强`。

## 3. 协作方式与如实说明

实训小组共 6 人，按模块分工并行开发：

| 成员（学号） | 角色 | 主要交付模块 |
|---|---|---|
| 朱孟溪（2407364250） | 组长 / 需求 / 统稿 / 主讲 | 需求流程、状态机、异常场景、文档统稿、答辩主讲与材料一致性核对 |
| 谢昱阳（2407364239） | 设计 / 后端 / 部署 | 分层架构、数据库设计、接口、事务与条件更新、DTO/VO 分层、多环境配置、Nginx/Caddy/公网部署 |
| 郭子豪（2407364233） | 设备 / 维修 / 看板后端 | 分类实验室、设备台账、报废、维修闭环、看板聚合 SQL |
| 司李昂（2407364221） | 预约 / 借还 / 逾期 | 冲突判定、审批、借出归还、逾期定时任务、状态联动 |
| 胡伟涛（2407364203） | 前端 / 看板 / 交互 | 8 个业务页面、7 个 API 模块、6 组 ECharts、表单与交互优化 |
| 胡秉瀚（2403244417） | 测试 / 自动化 / 验收 | 77 条接口自动化、UI 冒烟、缺陷回归、同构演练、日志与测试材料 |

**关于 Git 提交作者的说明（答辩口径）**：

- 仓库为课程设计**集中集成仓库**，历史提交由集成负责人谢昱阳统一完成，
  提交信息按“需求 / 开发 / 测试 / 部署 / 文档”阶段标注，因此 `git log` 中
  作者显示为同一账号；
- 六位成员的**实际模块贡献**以以下材料交叉佐证，而非仅以 Git 作者为准：
  1. 六人分工表与每人贡献总结（团队 PPT 第 21 页、项目计划书）；
  2. 六份个人实验报告（每人对应不同分工，含本人模块真实运行截图）；
  3. 六份个人答辩 PPT；
  4. 模块交付快照（`提交材料/06_运行材料/` 内按模块整理的代码与截图）；
  5. 接口测试用例与缺陷清单中按模块标注的用例编号。
- 我们**没有伪造多人提交历史**；如老师要求保留每人独立提交记录，
  可在后续按模块分支（`feature/equipment`、`feature/reservation`、
  `feature/borrow`、`feature/repair`、`feature/dashboard`、`feature/frontend`）
  补充提交，或在 Gitee/GitHub 新建组织仓库后按成员账号重新推送。

## 4. 分支、标签与 Release

- `master`：可运行的终版主线，与公网部署版本一致；
- 标签：`v1.0`（课程设计终版）、`v1.1`（2026-12-30 工程增强版，如已创建）；
- GitHub Releases：提供源码压缩包（Source code zip/tar.gz）与
  课程设计材料压缩包下载；超过 GitHub 单文件 100 MB 限制的部署包不进入 Git 历史，
  通过 Release 附件分发。

## 5. 本地复现与提交规范

```powershell
# 后端
cd ruoyi-vue
mvn -DskipTests package
java -jar ruoyi-admin\target\ruoyi-admin.jar

# 接口回归（先恢复 SQL 基线并清理 Redis，见 04_API接口设计.md 第七节）
python ..\scripts\api_test.py

# 提交前自查：不提交 target/、node_modules/、*.log、.env、真实密钥与大体积 zip
git status
git add ruoyi-vue ruoyi-vue3 scripts deploy docs
git commit -m "feat: 简述本次改动"
git push origin master
```

提交信息约定：`feat` 新功能 / `fix` 缺陷修复 / `docs` 文档材料 /
`test` 测试 / `chore` 构建与杂项 / `deploy` 部署配置。
