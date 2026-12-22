# 归档脚本（不参与初始化）

- `hotel_more_data.legacy.sql`：早期“追加门店数据”补丁，其内容已被合并进 `../hotel_business.sql`
  （完整 9 家门店 / 27 房型 / 53 房间 / 18 订单）。**请勿再执行**，否则会与 `hotel_business.sql`
  的主键（酒店 id 5–9 等）冲突。`init-db.ps1` 不会导入本目录。
