-- ============================================================
-- 数据修复 + 追加测试数据 (让各级账号权限区分更明显)
-- ============================================================

-- 1) 修复: 重庆观音桥店部门挂回重庆分公司
UPDATE sys_dept SET parent_id=101, ancestors='0,100,101' WHERE dept_id=10102;

-- 2) 新增部门(门店)
insert into sys_dept values(10103, 101, '0,100,101',    '八股文连锁酒店（重庆南岸店）', 3, '陈经理', '13812340001', 'nanyan@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10202, 102, '0,100,102',    '八股文连锁酒店（成都天府广场店）', 2, '周经理', '13811112222', 'tf@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10203, 102, '0,100,102',    '八股文连锁酒店（绵阳涪城店）', 3, '吴经理', '13755556666', 'my@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10302, 103, '0,100,103',    '八股文连锁酒店（贵阳观山湖店）', 2, '郑经理', '13677778888', 'gsh@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10303, 103, '0,100,103',    '八股文连锁酒店（遵义红花岗店）', 3, '冯经理', '13599990000', 'zy@baguwen.com', '0', '0', 'admin', sysdate(), '', null);

-- 3) 新增酒店
insert into hotel values(5, 10202, '八股文连锁酒店（成都天府广场店）', 'H202605005', '四星级', '成都市', '青羊区天府广场东御街 18 号', '028-61234567', '全天 24 小时', '0', '周经理', '13811112222', '市中心地标商圈', 'admin', sysdate(), '', null, '0');
insert into hotel values(6, 10203, '八股文连锁酒店（绵阳涪城店）', 'H202605006', '三星级', '绵阳市', '涪城区临园路东段 66 号', '0816-2233445', '全天 24 小时', '0', '吴经理', '13755556666', '火车站商圈', 'admin', sysdate(), '', null, '0');
insert into hotel values(7, 10302, '八股文连锁酒店（贵阳观山湖店）', 'H202605007', '四星级', '贵阳市', '观山湖区长岭北路 99 号', '0851-83332211', '全天 24 小时', '0', '郑经理', '13677778888', '观山湖核心区', 'admin', sysdate(), '', null, '0');
insert into hotel values(8, 10303, '八股文连锁酒店（遵义红花岗店）', 'H202605008', '三星级', '遵义市', '红花岗区中华路 150 号', '0852-28889900', '08:00-22:00', '0', '冯经理', '13599990000', '老城商圈', 'admin', sysdate(), '', null, '0');
insert into hotel values(9, 10103, '八股文连锁酒店（重庆南岸店）', 'H202605009', '四星级', '重庆市', '南岸区南滨路 88 号', '023-62998877', '全天 24 小时', '0', '陈经理', '13812340001', '南滨路江景', 'admin', sysdate(), '', null, '0');

-- 4) 新增房型 (id 13-27)
insert into hotel_room_type values(13, 10202, '标准双床房', 'TFC-STD-01', '标双', '', 2, '26㎡', '2-6 层', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(14, 10202, '商务大床房', 'TFC-BUS-02', '商大', '', 3, '28㎡', '7-12 层', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(15, 10202, '行政套房', 'TFC-EXE-03', '行政', '', 3, '50㎡', '13-18 层', '含行政酒廊', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(16, 10203, '经济单人间', 'MY-ECO-01', '经单', '', 1, '18㎡', '1-4 层', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(17, 10203, '标准双人间', 'MY-STD-02', '标双', '', 2, '25㎡', '5-9 层', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(18, 10203, '豪华大床房', 'MY-DEL-03', '豪大', '', 2, '32㎡', '10-14 层', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(19, 10302, '标准单人间', 'GSH-STD-01', '标单', '', 1, '22㎡', '1-5 层', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(20, 10302, '豪华双人间', 'GSH-DEL-02', '豪双', '', 2, '30㎡', '3-8 层', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(21, 10302, '商务大床房', 'GSH-BUS-03', '商大', '', 3, '28㎡', '6-10 层', '含行政早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(22, 10303, '普通单人间', 'ZY-NOR-01', '普单', '', 1, '16㎡', '1-3 层', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(23, 10303, '标准双人间', 'ZY-STD-02', '标双', '', 2, '25㎡', '4-8 层', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(24, 10303, '商务大床房', 'ZY-BUS-03', '商大', '', 3, '28㎡', '9-12 层', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(25, 10103, '豪华双人间', 'NA-DEL-01', '豪双', '', 2, '30㎡', '5-10 层', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(26, 10103, '家庭套房', 'NA-FAM-02', '家庭', '', 4, '45㎡', '11-16 层', '含四人早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(27, 10103, '商务大床房', 'NA-BUS-03', '商大', '', 3, '28㎡', '6-12 层', '含行政早餐', 'admin', sysdate(), '', null, '0');

-- 5) 新增房间 (id 24-53)
insert into hotel_room values(24, 10202, '1101', 13, '1.2m 双床', 2, '26㎡', '2-6 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(25, 10202, '1102', 13, '1.2m 双床', 2, '26㎡', '2-6 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(26, 10202, '2101', 14, '1.8m 大床', 3, '28㎡', '7-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(27, 10202, '2102', 14, '1.8m 大床', 3, '28㎡', '7-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(28, 10202, '3101', 15, '1.8m 大床', 3, '50㎡', '13-18 层', '0', '0', '含行政酒廊', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(29, 10202, '3102', 15, '1.8m 大床', 3, '50㎡', '13-18 层', '0', '0', '含行政酒廊', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(30, 10203, '1001', 16, '1.2m 单人床', 1, '18㎡', '1-4 层', '0', '0', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(31, 10203, '1002', 16, '1.2m 单人床', 1, '18㎡', '1-4 层', '0', '0', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(32, 10203, '2001', 17, '1.2m 双床', 2, '25㎡', '5-9 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(33, 10203, '2002', 17, '1.2m 双床', 2, '25㎡', '5-9 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(34, 10203, '3001', 18, '1.8m 大床', 2, '32㎡', '10-14 层', '0', '0', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(35, 10203, '3002', 18, '1.8m 大床', 2, '32㎡', '10-14 层', '0', '0', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(36, 10302, '1001', 19, '1.2m 单人床', 1, '22㎡', '1-5 层', '0', '0', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(37, 10302, '1002', 19, '1.2m 单人床', 1, '22㎡', '1-5 层', '0', '0', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(38, 10302, '2001', 20, '1.5m 双床', 2, '30㎡', '3-8 层', '0', '0', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(39, 10302, '2002', 20, '1.5m 双床', 2, '30㎡', '3-8 层', '0', '0', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(40, 10302, '3001', 21, '1.8m 大床', 3, '28㎡', '6-10 层', '0', '0', '含行政早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(41, 10302, '3002', 21, '1.8m 大床', 3, '28㎡', '6-10 层', '0', '0', '含行政早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(42, 10303, '1001', 22, '1.2m 单人床', 1, '16㎡', '1-3 层', '0', '0', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(43, 10303, '1002', 22, '1.2m 单人床', 1, '16㎡', '1-3 层', '0', '0', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(44, 10303, '2001', 23, '1.2m 双床', 2, '25㎡', '4-8 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(45, 10303, '2002', 23, '1.2m 双床', 2, '25㎡', '4-8 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(46, 10303, '3001', 24, '1.8m 大床', 3, '28㎡', '9-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(47, 10303, '3002', 24, '1.8m 大床', 3, '28㎡', '9-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(48, 10103, '5001', 25, '1.5m 双床', 2, '30㎡', '5-10 层', '0', '0', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(49, 10103, '5002', 25, '1.5m 双床', 2, '30㎡', '5-10 层', '0', '0', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(50, 10103, '6001', 26, '1.8m 大床+上下铺', 4, '45㎡', '11-16 层', '0', '0', '含四人早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(51, 10103, '6002', 26, '1.8m 大床+上下铺', 4, '45㎡', '11-16 层', '0', '0', '含四人早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(52, 10103, '7001', 27, '1.8m 大床', 3, '28㎡', '6-12 层', '0', '0', '含行政早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(53, 10103, '7002', 27, '1.8m 大床', 3, '28㎡', '6-12 层', '0', '0', '含行政早餐', 'admin', sysdate(), '', null, '0');

-- 6) 新增客户 (id 9-18)
insert into hotel_customer values(9, '13811112222', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '周九', '510107199004110911', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(10, '13755556666', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '吴十', '510108199105120920', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(11, '13677778888', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '郑十一', '520102199206130937', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(12, '13599990000', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '冯十二', '520103198907140945', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(13, '13812340001', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '陈十三', '500102199308150951', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(14, '13700001111', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '褚十四', '500103199409160960', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(15, '13600002222', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '卫十五', '510112199510170977', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(16, '13500003333', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '蒋十六', '520113199611180988', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(17, '13400004444', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '沈十七', '500104199712190990', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(18, '13300005555', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '韩十八', '510113199801201004', '0', '', '0', sysdate(), sysdate());

-- 7) 新增订单 (id 201-210, 覆盖不同酒店/状态)
insert into hotel_order values(201, 'ORD-20260825-101', 10202, 24, 13, '1', '周九', '13811112222', '510107199004110911', 2, '2026-08-27 14:00:00', '2026-08-29 12:00:00', 200, '已预订', '已清洁', '0', 2, '2', 9, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(202, 'ORD-20260825-102', 10202, 26, 14, '0', '吴十', '13755556666', '510108199105120920', 1, '2026-08-28 14:00:00', '2026-08-30 12:00:00', 100, '空闲', '已清洁', '0', 2, '3', 10, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(203, 'ORD-20260825-103', 10203, 30, 16, '2', '郑十一', '13677778888', '520102199206130937', 0, '2026-08-25 14:00:00', '2026-08-28 12:00:00', 100, '已入住', '已清洁', '0', 3, '1', 11, '前台开房', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(204, 'ORD-20260825-104', 10301, 19, 10, '0', '冯十二', '13599990000', '520103198907140945', 1, '2026-08-28 14:00:00', '2026-08-30 12:00:00', 100, '空闲', '已清洁', '0', 2, '3', 12, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(205, 'ORD-20260825-105', 10302, 36, 19, '1', '蒋十六', '13500003333', '520113199611180988', 1, '2026-08-26 14:00:00', '2026-08-28 12:00:00', 200, '已预订', '已清洁', '0', 2, '2', 16, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(206, 'ORD-20260825-106', 10303, 42, 22, '3', '韩十八', '13300005555', '510113199801201004', 0, '2026-08-22 14:00:00', '2026-08-24 12:00:00', 100, '空闲', '待清洁', '0', 2, '1', 18, '日租两晚，已退房', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(207, 'ORD-20260825-107', 10103, 48, 25, '1', '陈十三', '13812340001', '500102199308150951', 2, '2026-08-29 14:00:00', '2026-08-31 12:00:00', 200, '已预订', '已清洁', '0', 2, '2', 13, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(208, 'ORD-20260825-108', 10103, 50, 26, '0', '褚十四', '13700001111', '500103199409160960', 3, '2026-08-28 14:00:00', '2026-08-30 12:00:00', 200, '空闲', '已清洁', '0', 2, '3', 14, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(209, 'ORD-20260825-109', 10101, 5, 2, '1', '卫十五', '13600002222', '510112199510170977', 2, '2026-08-30 14:00:00', '2026-09-01 12:00:00', 200, '已预订', '已清洁', '0', 2, '2', 15, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(210, 'ORD-20260825-110', 10102, 11, 5, '0', '沈十七', '13400004444', '500104199712190990', 1, '2026-08-29 14:00:00', '2026-08-31 12:00:00', 100, '空闲', '已清洁', '0', 2, '3', 17, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');

-- 8) 同步房间状态 (已预订/已入住的房间)
UPDATE hotel_room SET room_status='2' WHERE room_id IN (24,36,48,5);
UPDATE hotel_room SET room_status='1' WHERE room_id=30;

-- 9) 重置自增, 避免后续插入冲突
alter table hotel auto_increment = 100;
alter table hotel_room_type auto_increment = 100;
alter table hotel_room auto_increment = 100;
alter table hotel_order auto_increment = 100;
alter table hotel_customer auto_increment = 100;