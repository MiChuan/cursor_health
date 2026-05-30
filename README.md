# cursor_health

Vue 3 + uni-app 健康饮食记录：每日热量与饮水追踪，数据通过 `uni.setStorageSync` 本地持久化。

## 页面

- `src/pages/health-food/health-food.vue` — 记录食物与饮水、查看今日统计与饮食列表

## 运行（H5）

```bash
npm install
npm run dev:h5
```

若终端提示找不到 `npm`：先**完全退出并重启 Cursor**（新 PATH 才会生效），或在项目目录执行：

```powershell
.\dev-h5.ps1
```

## 功能

- 今日热量合计与目标（默认 2000 kcal）
- 今日饮水量（升）与目标（默认 2 L）
- 今日已吃食物列表（名称 + 热量）
- 添加食物、添加饮水（含快捷 +250ml / +500ml / +1L）
- 本地存储，重启后数据保留
