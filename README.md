# 八股文科技连锁酒店管理系统（后台管理 + 前台官网 + 小程序 + 若依后端）

基于原型（`*.html`）实现的连锁酒店管理系统，共四个部分：

| 目录 | 说明 | 技术栈 |
| --- | --- | --- |
| `backend/` | 若依 SpringBoot3 前后端分离后端 + 酒店业务接口 | RuoYi-Vue 3.9.2 (SpringBoot 3.5 / MyBatis / Druid / Redis / JWT) |
| `ruoyi-ui/` | 后台管理前端 | RuoYi-Vue3 (Vue3 + Element Plus + Vite) |
| `website/` | 前台官网（面向顾客） | Vue3 + Element Plus + Vite |
| `miniapp/` | 微信小程序（租客端） | 原生微信小程序 |
| `sql/` | 数据库初始化脚本 | MySQL |

---

## 一、功能清单

### 后台管理（ruoyi-ui + backend）
- 系统管理：用户 / 角色 / 菜单 / 部门 / 岗位 / 字典 / 参数 / 通知（若依原生）
- 首页看板：酒店总数、房间总数、在住房间、订单状态分布、各酒店订单分布、最近订单
- 酒店运营：
  - 酒店管理（新增/修改/删除/导出，新增时自动创建部门，实现多租户）
  - 房间类型管理
  - 房间管理（房间状态：空闲/已入住/已预订/维修；清洁状态）
  - 预约管理（待确认 → 已预订 → 取消）
  - 开房管理（办理入住 / 退房，自动同步房间状态）
  - 退房管理（退房记录，自动计算租期天数）
  - 租客管理（日租/月租/年租）
  - 数据大屏（深色大屏看板，30 秒自动刷新）

### 前台官网（website）
- 首页：品牌横幅 + 酒店搜索 + 营业中酒店列表
- 酒店详情：酒店信息 + 房型与可订房间
- 在线预约：选酒店/房型/时间，提交后生成订单号
- 我的订单：手机号查询 + 取消预约
- 关于我们

### 微信小程序（miniapp）
- 首页：酒店列表 + 搜索
- 酒店详情：房型列表 + 可订房间数
- 在线预约：提交预约
- 自助办理入住：选酒店/空闲房间，直接入住
- 我的订单：查询/取消
- 登录/注册：手机号 + 密码

---

## 二、数据权限设计（若依原生 @DataScope）

采用「小型多租户」概念：**每个酒店对应一个部门（sys_dept）**，组织层级为
`总部 → 省级分公司 → 门店酒店`，业务表均带有 `dept_id`，查询使用若依原生 `@DataScope` 自动过滤。

| 角色 | data_scope | 可见范围 |
| --- | --- | --- |
| 超级管理员（总部 admin） | 1 全部数据权限 | 所有酒店 |
| 省级管理员（province） | 4 本部门及以下数据权限 | 本省 + 下级所有酒店 |
| 酒店管理员（hotel） | 3 本部门数据权限 | 仅本酒店 |

### 演示账号（密码均为 admin123）

共 **9 家门店**，总部 / 省级 / 门店三级账号的完整清单见 [`账号密码一览.md`](./账号密码一览.md)。
常用：`admin`（总部，全部 9 家）、`cq_admin` / `sc_admin` / `gz_admin`（省级）、`cq_hotel` 等（门店，仅本店）。

---

## 三、环境要求

- JDK 17+
- Maven 3.9+
- Node.js 18+ / npm
- MySQL 8+（本机 root 密码 `abc123`）
- Redis（本机默认端口，无需密码）
- 微信开发者工具（运行小程序用）

---

## 四、快速启动

> 前提：本机已启动 MySQL（默认 root 密码 `abc123`，如不同请改 `sql/init-db.ps1` 与 `application-druid.yml`）与 Redis。

### 0. 构建（首次克隆后必做）

```powershell
# 需要已安装 JDK17+、Maven、Node18+
powershell -ExecutionPolicy Bypass -File .\build-all.ps1
```

该脚本依次编译后端 jar、构建后台与官网前端，并复制到 nginx。
也可手动：后端 `cd backend; mvn -DskipTests package`；后台 `cd ruoyi-ui; npm install; npm run build:prod`；官网 `cd website; npm install; npm run build`；最后 `.\deploy-nginx.ps1`。

### 1. 初始化数据库

```powershell
powershell -ExecutionPolicy Bypass -File .\sql\init-db.ps1
```

脚本会创建 `ruoyi_hotel` 数据库，导入若依基础表 + 定时任务表 + 业务表/权限/演示数据。

### 2. 启动后端 + nginx（对外只开 80 端口）

```powershell
# 一键启动（后端 127.0.0.1:8080 + nginx 80）
powershell -ExecutionPolicy Bypass -File .\start-all.ps1
# 一键停止
powershell -ExecutionPolicy Bypass -File .\stop-all.ps1
```

nginx 已将三个端统一代理到 **80 端口**：

| 入口 | 地址 | 说明 |
| --- | --- | --- |
| 前台官网 | http://localhost/ | 官网 SPA（`website/dist`） |
| 后台管理 | http://localhost/admin/ | 若依后台（`ruoyi-ui/dist`，账号 admin / admin123） |
| 后端接口 | http://localhost/api/、/prod-api/ | 代理到 127.0.0.1:8080 |

- nginx 位于 `tools/nginx/`（配置 `tools/nginx/conf/nginx.conf`）
- 前端改动后重新构建并部署：
  ```powershell
  cd ruoyi-ui; npm run build:prod      # 后台生产包 (base=/admin/, 接口走 /prod-api)
  cd website; npm run build            # 官网生产包 (接口走 /api)
  powershell -ExecutionPolicy Bypass -File .\deploy-nginx.ps1   # 复制到 nginx html 并 reload
  ```
- 手动管理 nginx：
  ```powershell
  tools\nginx\nginx.exe -t -p tools\nginx -c conf\nginx.conf          # 测试配置
  tools\nginx\nginx.exe -s reload -p tools\nginx -c conf\nginx.conf   # 重载
  ```

### 3. 运行微信小程序

用微信开发者工具「导入项目」选择 `miniapp/` 目录（AppID 使用测试号即可），
并在「详情 → 本地设置」勾选 **不校验合法域名**，即可连接 `http://localhost/api`（经 nginx 80 端口）。
如需真机调试，将 `miniapp/app.js` 中的 `baseUrl` 改为服务器局域网 IP（如 `http://192.168.x.x/api`）。

---

## 五、后端接口速览

### 管理端（需登录，`Authorization: Bearer <token>`）
| 接口 | 说明 |
| --- | --- |
| GET `/hotel/hotel/list` | 酒店列表（@DataScope） |
| POST/PUT/DELETE `/hotel/hotel` | 酒店增改删 |
| GET `/hotel/roomType/list`、`/hotel/room/list` | 房型 / 房间列表（@DataScope） |
| GET `/hotel/order/list?statuses=0,1` | 预约列表（`2` 开房 / `3` 退房） |
| PUT `/hotel/order/confirm|cancel|checkin|checkout/{id}` | 预约确认/取消/入住/退房 |
| GET `/hotel/guest/list` | 租客列表 |
| GET `/hotel/dashboard/stats`、`/hotel/dashboard/bigscreen` | 统计 / 大屏数据 |
| POST `/login` | 登录（验证码 + JWT） |

### 门户端（无需登录）
| 接口 | 说明 |
| --- | --- |
| GET `/portal/hotels` | 营业中的酒店 |
| GET `/portal/hotel/{id}` | 酒店详情 |
| GET `/portal/roomTypes?hotelId=` | 酒店房型 |
| GET `/portal/rooms?hotelId=&roomTypeId=` | 可订房间 |
| POST `/portal/order/reserve` | 提交预约（官网/小程序） |
| POST `/portal/order/checkin` | 小程序自助入住 |
| GET `/portal/order/my?phone=` | 我的订单 |
| PUT `/portal/order/cancel?orderNo=&phone=` | 取消订单 |
| POST `/portal/auth/register`、`/portal/auth/login` | 租客注册/登录 |

---

## 六、数据库表

| 表 | 说明 |
| --- | --- |
| sys_dept | 组织架构（总部/省级分公司/门店酒店 = 多租户部门树） |
| sys_user / sys_role / sys_menu | 若依原生用户/角色/菜单 |
| hotel | 酒店信息（dept_id 关联部门） |
| hotel_room_type | 房间类型 |
| hotel_room | 房间 |
| hotel_order | 订单（预约/入住/退房/租客统一生命周期） |
| hotel_customer | 小程序/官网租客用户 |

---

## 七、目录结构说明

```
.
├── backend/                 # 若依 SpringBoot3 后端
│   ├── ruoyi-admin/         #   启动入口 + 控制器（hotel/portal）
│   ├── ruoyi-system/        #   业务 domain/mapper/service + mapper xml
│   └── sql/                 #   若依基础脚本（ry_20260417.sql / quartz.sql）
├── ruoyi-ui/                # 后台管理（Vue3 + Element Plus）
│   └── src/views/hotel/     #   酒店业务页面
├── website/                 # 前台官网（Vue3 + Element Plus）
├── miniapp/                 # 微信小程序
├── sql/                     # 业务表 + 演示数据 + 一键初始化脚本(init-db.ps1)
├── docs/                    # 部署 / 小程序运行指南
├── tools/nginx/             # 内置 nginx（Windows），单端口 80 反代
├── 原型稿/                  # 早期 HTML 原型（Axure 导出，仅供设计参考）
├── start-all.ps1            # 启动后端 + nginx
├── build-all.ps1            # 构建后端 + 前端 + 部署
├── stop-all.ps1             # 停止服务
└── README.md
```

> 说明：`node_modules/`、`backend/**/target/`、`ruoyi-ui/dist/`、`website/dist/`、`deploy-package/`、
> `tools/nginx/html/`、`logs/`、`证书/` 等构建产物或本地敏感文件已通过 `.gitignore` 排除，克隆后由 `build-all.ps1` 重新生成。

---

## 八、常见问题

- **后端连不上 MySQL**：确认 MySQL 已启动、root 密码为 `abc123`，或修改
  `backend/ruoyi-admin/src/main/resources/application-druid.yml`。
- **登录提示验证码错误**：验证码结果存于 Redis，确认 Redis 已启动。
- **端口被占用**：对外只需 80（nginx）。如 80 被其他程序占用，请先停止该程序；
  后端监听 127.0.0.1:8080，如需改动见 `tools/nginx/conf/nginx.conf`。
- **小程序请求失败**：开发者工具勾选「不校验合法域名」，且 nginx 与后端已启动（`start-all.ps1`）。
