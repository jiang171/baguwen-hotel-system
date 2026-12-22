-- =====================================================================
-- 携程式体验升级脚本：酒店评分 / 房型价格 / 订单总价
-- 说明：由 init-db.ps1 在导入 hotel_business.sql 之后执行。
--       脚本基于「全新建库」假设（init-db 会先 DROP DATABASE），请勿对
--       已升级过的库重复执行，否则 ADD COLUMN 会报重复列错误。
-- =====================================================================

-- 1) 酒店：评分 + 点评数
ALTER TABLE hotel
  ADD COLUMN score        decimal(3,1) default 4.8 comment '评分(0-5)',
  ADD COLUMN review_count int          default 0   comment '点评数';

-- 2) 房型：每晚价格 / 早餐方案 / 取消政策 / 标签
ALTER TABLE hotel_room_type
  ADD COLUMN price         decimal(10,2) default 0.00 comment '每晚价格(元)',
  ADD COLUMN breakfast_type char(1)      default '0'  comment '早餐(0无早 1单早 2双早)',
  ADD COLUMN cancel_policy  varchar(255) default '入住前1天18:00前可免费取消' comment '取消政策',
  ADD COLUMN tags           varchar(255) default ''   comment '房型标签';

-- 3) 订单：房价快照 / 间数 / 人数 / 总价 / 预计到店
ALTER TABLE hotel_order
  ADD COLUMN room_price   decimal(10,2) default 0.00 comment '每晚房价(元)',
  ADD COLUMN room_count   int           default 1    comment '间数',
  ADD COLUMN guest_count  int           default 1    comment '入住人数',
  ADD COLUMN total_amount decimal(10,2) default 0.00 comment '订单总价(元)',
  ADD COLUMN arrival_time varchar(20)   default ''   comment '预计到店时间';

-- 4) 演示数据：酒店评分 / 点评数
UPDATE hotel SET score = 4.8, review_count = 218 WHERE hotel_id = 1;
UPDATE hotel SET score = 4.7, review_count = 356 WHERE hotel_id = 2;
UPDATE hotel SET score = 4.9, review_count = 502 WHERE hotel_id = 3;
UPDATE hotel SET score = 4.5, review_count = 88  WHERE hotel_id = 4;
UPDATE hotel SET score = 4.8, review_count = 431 WHERE hotel_id = 5;
UPDATE hotel SET score = 4.6, review_count = 176 WHERE hotel_id = 6;
UPDATE hotel SET score = 4.7, review_count = 263 WHERE hotel_id = 7;
UPDATE hotel SET score = 4.4, review_count = 94  WHERE hotel_id = 8;
UPDATE hotel SET score = 4.8, review_count = 321 WHERE hotel_id = 9;

-- 5) 演示数据：房型价格 / 早餐 / 标签
UPDATE hotel_room_type SET price=189, breakfast_type='0', tags='无窗,内走廊' WHERE room_type_id=1;
UPDATE hotel_room_type SET price=289, breakfast_type='2', tags='含双早,带阳台' WHERE room_type_id=2;
UPDATE hotel_room_type SET price=339, breakfast_type='2', tags='含行政早餐,免费迷你吧' WHERE room_type_id=3;
UPDATE hotel_room_type SET price=159, breakfast_type='0', tags='经济实惠' WHERE room_type_id=4;
UPDATE hotel_room_type SET price=299, breakfast_type='2', tags='含双早' WHERE room_type_id=5;
UPDATE hotel_room_type SET price=459, breakfast_type='2', tags='家庭房,含四早' WHERE room_type_id=6;
UPDATE hotel_room_type SET price=259, breakfast_type='2', tags='标准配置' WHERE room_type_id=7;
UPDATE hotel_room_type SET price=319, breakfast_type='1', tags='含商务早餐' WHERE room_type_id=8;
UPDATE hotel_room_type SET price=599, breakfast_type='2', tags='行政酒廊,套房' WHERE room_type_id=9;
UPDATE hotel_room_type SET price=149, breakfast_type='0', tags='简约舒适' WHERE room_type_id=10;
UPDATE hotel_room_type SET price=219, breakfast_type='2', tags='标准配置' WHERE room_type_id=11;
UPDATE hotel_room_type SET price=269, breakfast_type='1', tags='含商务早餐' WHERE room_type_id=12;
UPDATE hotel_room_type SET price=279, breakfast_type='2', tags='标准配置' WHERE room_type_id=13;
UPDATE hotel_room_type SET price=339, breakfast_type='1', tags='含商务早餐' WHERE room_type_id=14;
UPDATE hotel_room_type SET price=629, breakfast_type='2', tags='行政酒廊,套房' WHERE room_type_id=15;
UPDATE hotel_room_type SET price=139, breakfast_type='0', tags='经济实惠' WHERE room_type_id=16;
UPDATE hotel_room_type SET price=209, breakfast_type='2', tags='标准配置' WHERE room_type_id=17;
UPDATE hotel_room_type SET price=289, breakfast_type='2', tags='含双早' WHERE room_type_id=18;
UPDATE hotel_room_type SET price=199, breakfast_type='0', tags='无窗,内走廊' WHERE room_type_id=19;
UPDATE hotel_room_type SET price=289, breakfast_type='2', tags='含双早,带阳台' WHERE room_type_id=20;
UPDATE hotel_room_type SET price=329, breakfast_type='1', tags='含行政早餐' WHERE room_type_id=21;
UPDATE hotel_room_type SET price=129, breakfast_type='0', tags='简约舒适' WHERE room_type_id=22;
UPDATE hotel_room_type SET price=199, breakfast_type='2', tags='标准配置' WHERE room_type_id=23;
UPDATE hotel_room_type SET price=259, breakfast_type='1', tags='含商务早餐' WHERE room_type_id=24;
UPDATE hotel_room_type SET price=299, breakfast_type='2', tags='含双早,江景' WHERE room_type_id=25;
UPDATE hotel_room_type SET price=469, breakfast_type='2', tags='家庭房,含四早' WHERE room_type_id=26;
UPDATE hotel_room_type SET price=319, breakfast_type='1', tags='含行政早餐' WHERE room_type_id=27;

-- 6) 为历史订单回填总价（按房型现价 × 1 间 × 租期，租期为 0 时按 1 晚）
UPDATE hotel_order o
  LEFT JOIN hotel_room_type t ON t.room_type_id = o.room_type_id
SET o.room_price   = IFNULL(t.price, 0),
    o.room_count   = IFNULL(o.room_count, 1),
    o.guest_count  = IFNULL(o.guest_count, 1),
    o.total_amount = IFNULL(t.price, 0) * IFNULL(o.room_count, 1) * GREATEST(IFNULL(o.rent_days, 1), 1)
WHERE (o.total_amount IS NULL OR o.total_amount = 0);
