-- =====================================================================
-- 连锁酒店管理系统 - 业务表结构 + 权限初始化 + 演示数据
-- 适用数据库: ruoyi_hotel (MySQL 8+/9+)
-- 说明: 在运行 若依基础脚本(ry_20260417.sql / quartz.sql) 之后执行
-- =====================================================================
USE `ruoyi_hotel`;

-- =====================================================================
-- 一、业务表结构
-- =====================================================================

-- 1. 酒店信息表 (每个酒店关联一个部门 dept_id, 用于 @DataScope 数据权限)
drop table if exists hotel;
create table hotel (
  hotel_id        bigint(20)    not null auto_increment    comment '酒店ID',
  dept_id         bigint(20)    default null               comment '关联部门ID(数据权限)',
  hotel_name      varchar(100)  not null                   comment '酒店名称',
  hotel_code      varchar(30)   default ''                 comment '酒店编号',
  star_level      varchar(20)   default ''                 comment '所属星级',
  city            varchar(50)   default ''                 comment '所在城市',
  address         varchar(255)  default ''                 comment '详细地址',
  phone           varchar(20)   default ''                 comment '联系电话',
  business_hours  varchar(50)   default ''                 comment '营业时间',
  status          char(1)       default '0'                comment '酒店状态(0营业中 1装修中 2已停业)',
  manager         varchar(50)   default ''                 comment '负责人',
  manager_phone   varchar(20)   default ''                 comment '负责人电话',
  remark          varchar(500)  default null               comment '备注',
  create_by       varchar(64)   default ''                 comment '创建者',
  create_time     datetime      default null               comment '创建时间',
  update_by       varchar(64)   default ''                 comment '更新者',
  update_time     datetime      default null               comment '更新时间',
  del_flag        char(1)       default '0'                comment '删除标志(0存在 2删除)',
  primary key (hotel_id)
) engine=innodb auto_increment=100 comment = '酒店信息表';

-- 2. 房间类型表
drop table if exists hotel_room_type;
create table hotel_room_type (
  room_type_id    bigint(20)    not null auto_increment    comment '房间类型ID',
  dept_id         bigint(20)    default null               comment '所属酒店(部门ID)',
  type_name       varchar(50)   not null                   comment '房间类型',
  type_code       varchar(30)   default ''                 comment '类型编号',
  short_name      varchar(30)   default ''                 comment '房型简称',
  image           varchar(255)  default ''                 comment '房型图片',
  capacity        int(4)        default 1                  comment '可住人数',
  area            varchar(20)   default ''                 comment '房间面积',
  floors          varchar(50)   default ''                 comment '所属楼层',
  remark          varchar(500)  default null               comment '备注',
  create_by       varchar(64)   default ''                 comment '创建者',
  create_time     datetime      default null               comment '创建时间',
  update_by       varchar(64)   default ''                 comment '更新者',
  update_time     datetime      default null               comment '更新时间',
  del_flag        char(1)       default '0'                comment '删除标志(0存在 2删除)',
  primary key (room_type_id)
) engine=innodb auto_increment=100 comment = '房间类型表';

-- 3. 房间表
drop table if exists hotel_room;
create table hotel_room (
  room_id         bigint(20)    not null auto_increment    comment '房间ID',
  dept_id         bigint(20)    default null               comment '所属酒店(部门ID)',
  room_no         varchar(30)   not null                   comment '房间号',
  room_type_id    bigint(20)    default null               comment '房间类型ID',
  bed_type        varchar(50)   default ''                 comment '床型',
  capacity        int(4)        default 1                  comment '可住人数',
  area            varchar(20)   default ''                 comment '房间面积',
  floor           varchar(50)   default ''                 comment '所属楼层',
  room_status     char(1)       default '0'                comment '房间状态(0空闲 1已入住 2已预订 3维修)',
  clean_status    char(1)       default '0'                comment '清洁状态(0已清洁 1待清洁 2清洁中)',
  remark          varchar(500)  default null               comment '备注',
  create_by       varchar(64)   default ''                 comment '创建者',
  create_time     datetime      default null               comment '创建时间',
  update_by       varchar(64)   default ''                 comment '更新者',
  update_time     datetime      default null               comment '更新时间',
  del_flag        char(1)       default '0'                comment '删除标志(0存在 2删除)',
  primary key (room_id)
) engine=innodb auto_increment=100 comment = '房间表';

-- 4. 订单表 (预约 / 开房入住 / 退房 / 租客 统一生命周期)
drop table if exists hotel_order;
create table hotel_order (
  order_id         bigint(20)    not null auto_increment    comment '订单ID',
  order_no         varchar(50)   not null                   comment '订单号',
  dept_id          bigint(20)    default null               comment '所属酒店(部门ID)',
  room_id          bigint(20)    default null               comment '房间ID',
  room_type_id     bigint(20)    default null               comment '房间类型ID',
  order_status     char(1)       default '0'                comment '订单状态(0待确认 1已预订 2已入住 3已退房 4已取消)',
  guest_name       varchar(50)   default ''                 comment '登记人/预约人/租客姓名',
  phone            varchar(20)   default ''                 comment '联系电话',
  id_card          varchar(30)   default ''                 comment '身份证号',
  breakfast_count  int(4)        default 0                  comment '早餐份数',
  check_in_time    datetime      default null               comment '入住时间',
  check_out_time   datetime      default null               comment '退房时间',
  deposit          decimal(10,2) default 0.00               comment '押金(元)',
  room_status      varchar(20)   default ''                 comment '房间状态快照',
  clean_status     varchar(20)   default ''                 comment '清洁状态快照',
  rent_type        char(1)       default '0'                comment '租赁类型(0日租 1月租 2年租)',
  rent_days        int(4)        default 0                  comment '租期天数',
  source           char(1)       default '1'                comment '订单来源(1后台 2官网 3小程序)',
  customer_id      bigint(20)    default null               comment '客户ID(小程序用户)',
  remark           varchar(500)  default null               comment '备注',
  create_by        varchar(64)   default ''                 comment '创建者',
  create_time      datetime      default null               comment '创建时间',
  update_by        varchar(64)   default ''                 comment '更新者',
  update_time      datetime      default null               comment '更新时间',
  del_flag         char(1)       default '0'                comment '删除标志(0存在 2删除)',
  primary key (order_id)
) engine=innodb auto_increment=100 comment = '订单表';

-- 5. 小程序/官网 租客用户表
drop table if exists hotel_customer;
create table hotel_customer (
  customer_id   bigint(20)    not null auto_increment    comment '客户ID',
  phone         varchar(20)   not null                   comment '手机号(登录账号)',
  password      varchar(100)  default ''                 comment '密码',
  real_name     varchar(50)   default ''                 comment '姓名',
  id_card       varchar(30)   default ''                 comment '身份证号',
  sex           char(1)       default '2'                comment '性别(0男 1女 2未知)',
  avatar        varchar(255)  default ''                 comment '头像',
  status        char(1)       default '0'                comment '状态(0正常 1停用)',
  create_time   datetime      default null               comment '注册时间',
  update_time   datetime      default null               comment '更新时间',
  primary key (customer_id)
) engine=innodb auto_increment=100 comment = '租客/客户表';

-- =====================================================================
-- 二、组织机构初始化(总部 -> 省级分公司 -> 门店酒店)
-- =====================================================================
delete from sys_user_role where role_id in (1,2,3);
delete from sys_role_menu where role_id in (1,2,3);
delete from sys_user where user_id in (1,2);
delete from sys_role where role_id in (1,2,3);
delete from sys_dept where dept_id in (100,101,102,103,104,105,106,107,108,109);

-- 部门树
insert into sys_dept values(100,  0,    '0',           '八股文科技集团（总部）', 0, '王总',     '13800000001', 'hq@baguwen.com',  '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(101,  100,  '0,100',       '重庆分公司',           1, '王经理',   '13800000002', 'cq@baguwen.com',   '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(102,  100,  '0,100',       '四川分公司',           2, '李经理',   '13800000003', 'sc@baguwen.com',   '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(103,  100,  '0,100',       '贵州分公司',           3, '张经理',   '13800000004', 'gz@baguwen.com',   '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10101,101, '0,100,101',    '八股文连锁酒店（重庆解放碑店）', 1, '王经理', '13887654321', 'cqjfb@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10102,101, '0,100,101',    '八股文连锁酒店（重庆观音桥店）', 2, '刘店长', '13611112222', 'cqgyq@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10201,102, '0,100,102',    '八股文连锁酒店（成都春熙路店）', 1, '李店长', '13887654321', 'cdcxl@baguwen.com', '0', '0', 'admin', sysdate(), '', null);
insert into sys_dept values(10301,103, '0,100,103',    '八股文连锁酒店（贵阳喷水池店）', 1, '张主管', '13711223344', 'gypcs@baguwen.com', '0', '0', 'admin', sysdate(), '', null);

-- 角色: 1超级管理员(全部) 2省级管理员(本部门及以下) 3酒店管理员(本部门)
insert into sys_role values('1', '超级管理员', 'admin',    1, 1, 1, 1, '0', '0', 'admin', sysdate(), '', null, '总部超级管理员，可查看所有酒店数据');
insert into sys_role values('2', '省级管理员', 'province', 2, 4, 1, 1, '0', '0', 'admin', sysdate(), '', null, '省级管理员，可查看本省及下级所有酒店数据');
insert into sys_role values('3', '酒店管理员', 'hotel',    3, 3, 1, 1, '0', '0', 'admin', sysdate(), '', null, '门店酒店管理员，只能查看本酒店数据');

-- 用户 (密码均为 admin123)
insert into sys_user values(1,  100,  'admin',    '总部管理员', '00', 'hq@baguwen.com',  '13800000001', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '总部管理员');
insert into sys_user values(2,  101,  'cq_admin', '重庆省级管理员', '00', 'cq@baguwen.com', '13800000002', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '重庆省级管理员');
insert into sys_user values(3,  102,  'sc_admin', '四川省级管理员', '00', 'sc@baguwen.com', '13800000003', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '四川省级管理员');
insert into sys_user values(4,  103,  'gz_admin', '贵州省级管理员', '00', 'gz@baguwen.com', '13800000004', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '贵州省级管理员');
insert into sys_user values(5,  10101,'cq_hotel', '重庆解放碑店长', '00', 'cqjfb@baguwen.com', '13887654321', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '重庆解放碑店长');
insert into sys_user values(6,  10102,'cq2_hotel', '重庆观音桥店长', '00', 'cqgyq@baguwen.com', '13611112222', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '重庆观音桥店长');
insert into sys_user values(7,  10201,'cd_hotel',  '成都春熙路店长', '00', 'cdcxl@baguwen.com', '13887654322', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '成都春熙路店长');
insert into sys_user values(8,  10301,'gy_hotel',  '贵阳喷水池店长', '00', 'gypcs@baguwen.com', '13711223344', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '贵阳喷水池店长');

-- 用户-角色
insert into sys_user_role values (1, 1);
insert into sys_user_role values (2, 2);
insert into sys_user_role values (3, 2);
insert into sys_user_role values (4, 2);
insert into sys_user_role values (5, 3);
insert into sys_user_role values (6, 3);
insert into sys_user_role values (7, 3);
insert into sys_user_role values (8, 3);
insert into sys_user values(9, 10202, 'sc2_hotel', '成都天府广场店长', '00', 'tf@baguwen.com', '13811112222', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '成都天府广场店长');
insert into sys_user_role values (9, 3);
insert into sys_user values(10, 10203, 'sc3_hotel', '绵阳涪城店长', '00', 'my@baguwen.com', '13755556666', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '绵阳涪城店长');
insert into sys_user_role values (10, 3);
insert into sys_user values(11, 10302, 'gz2_hotel', '贵阳观山湖店长', '00', 'gsh@baguwen.com', '13677778888', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '贵阳观山湖店长');
insert into sys_user_role values (11, 3);
insert into sys_user values(12, 10303, 'gz3_hotel', '遵义红花岗店长', '00', 'zy@baguwen.com', '13599990000', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '遵义红花岗店长');
insert into sys_user_role values (12, 3);
insert into sys_user values(13, 10103, 'cq3_hotel', '重庆南岸店长', '00', 'nanyan@baguwen.com', '13812340001', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', sysdate(), sysdate(), 'admin', sysdate(), '', null, '重庆南岸店长');
insert into sys_user_role values (13, 3);
-- 补充: 新增5家门店的店长账号


-- 移除若依官网菜单(基础脚本自带的 http://ruoyi.vip 外链)
delete from sys_role_menu where menu_id = 4;
delete from sys_menu where menu_id = 4;

-- =====================================================================
-- 三、业务菜单初始化
-- =====================================================================
-- 目录: 酒店运营
insert into sys_menu values('2000', '酒店运营', '0',   '2', 'hotel', null, 'HotelOps','HotelOps', 1, 0, 'M', '0', '0', '', 'example', 'admin', sysdate(), '', null, '酒店运营目录');

-- 酒店管理
insert into sys_menu values('2001', '酒店管理', '2000', '1', 'hotel',   'hotel/hotel/index',   '','HotelManage', 1, 0, 'C', '0', '0', 'hotel:hotel:list',   'build',    'admin', sysdate(), '', null, '酒店管理菜单');
insert into sys_menu values('2002', '酒店查询', '2001', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:hotel:query',   '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2003', '酒店新增', '2001', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:hotel:add',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2004', '酒店修改', '2001', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:hotel:edit',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2005', '酒店删除', '2001', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:hotel:remove',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2006', '酒店导出', '2001', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:hotel:export',  '#', 'admin', sysdate(), '', null, '');

-- 房间类型
insert into sys_menu values('2011', '房间类型', '2000', '2', 'roomType', 'hotel/roomType/index', '','RoomType', 1, 0, 'C', '0', '0', 'hotel:roomType:list', 'list',      'admin', sysdate(), '', null, '房间类型菜单');
insert into sys_menu values('2012', '房型查询', '2011', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:roomType:query',   '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2013', '房型新增', '2011', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:roomType:add',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2014', '房型修改', '2011', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:roomType:edit',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2015', '房型删除', '2011', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:roomType:remove',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2016', '房型导出', '2011', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:roomType:export',  '#', 'admin', sysdate(), '', null, '');

-- 房间管理
insert into sys_menu values('2021', '房间管理', '2000', '3', 'room', 'hotel/room/index', '','RoomManage', 1, 0, 'C', '0', '0', 'hotel:room:list',   'table',     'admin', sysdate(), '', null, '房间管理菜单');
insert into sys_menu values('2022', '房间查询', '2021', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:room:query',   '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2023', '房间新增', '2021', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:room:add',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2024', '房间修改', '2021', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:room:edit',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2025', '房间删除', '2021', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:room:remove',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2026', '房间导出', '2021', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:room:export',  '#', 'admin', sysdate(), '', null, '');

-- 预约管理
insert into sys_menu values('2031', '预约管理', '2000', '4', 'reservation', 'hotel/order/reservation', '','Reservation', 1, 0, 'C', '0', '0', 'hotel:order:reservationList', 'date',      'admin', sysdate(), '', null, '预约管理菜单');
insert into sys_menu values('2032', '预约查询', '2031', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:query',      '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2033', '预约新增', '2031', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:add',        '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2034', '预约修改', '2031', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:edit',       '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2035', '预约删除', '2031', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:remove',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2036', '预约确认', '2031', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:confirm',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2037', '预约取消', '2031', '6', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:cancel',     '#', 'admin', sysdate(), '', null, '');

-- 开房管理
insert into sys_menu values('2041', '开房管理', '2000', '5', 'checkin', 'hotel/order/checkin', '','Checkin', 1, 0, 'C', '0', '0', 'hotel:order:checkinList', 'form',      'admin', sysdate(), '', null, '开房管理菜单');
insert into sys_menu values('2042', '开房查询', '2041', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:query',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2043', '开房新增', '2041', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:add',      '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2044', '开房修改', '2041', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:edit',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2045', '开房删除', '2041', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:remove',   '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2046', '办理入住', '2041', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:checkin',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2047', '办理退房', '2041', '6', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:checkout', '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2048', '开房导出', '2041', '7', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:export',   '#', 'admin', sysdate(), '', null, '');

-- 退房管理
insert into sys_menu values('2051', '退房管理', '2000', '6', 'checkout', 'hotel/order/checkout', '','Checkout', 1, 0, 'C', '0', '0', 'hotel:order:checkoutList', 'clipboard', 'admin', sysdate(), '', null, '退房管理菜单');
insert into sys_menu values('2052', '退房查询', '2051', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:query',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2053', '退房新增', '2051', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:add',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2054', '退房删除', '2051', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:remove', '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2055', '退房导出', '2051', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:order:export', '#', 'admin', sysdate(), '', null, '');

-- 租客管理
insert into sys_menu values('2061', '租客管理', '2000', '7', 'guest', 'hotel/guest/index', '','Guest', 1, 0, 'C', '0', '0', 'hotel:guest:list', 'people',    'admin', sysdate(), '', null, '租客管理菜单');
insert into sys_menu values('2062', '租客查询', '2061', '1', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:guest:query',   '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2063', '租客新增', '2061', '2', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:guest:add',     '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2064', '租客修改', '2061', '3', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:guest:edit',    '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2065', '租客删除', '2061', '4', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:guest:remove',  '#', 'admin', sysdate(), '', null, '');
insert into sys_menu values('2066', '租客导出', '2061', '5', '', '', '', '', 1, 0, 'F', '0', '0', 'hotel:guest:export',  '#', 'admin', sysdate(), '', null, '');

-- 数据大屏
insert into sys_menu values('2071', '数据大屏', '2000', '8', 'bigscreen', 'hotel/bigscreen/index', '','BigScreen', 1, 0, 'C', '0', '0', 'hotel:bigscreen:view', 'chart',     'admin', sysdate(), '', null, '数据大屏菜单');

-- =====================================================================
-- 四、角色-菜单授权
-- =====================================================================
-- 超级管理员 拥有全部业务菜单
insert into sys_role_menu values (1, 2000);
insert into sys_role_menu values (1, 2001); insert into sys_role_menu values (1, 2002); insert into sys_role_menu values (1, 2003);
insert into sys_role_menu values (1, 2004); insert into sys_role_menu values (1, 2005); insert into sys_role_menu values (1, 2006);
insert into sys_role_menu values (1, 2011); insert into sys_role_menu values (1, 2012); insert into sys_role_menu values (1, 2013);
insert into sys_role_menu values (1, 2014); insert into sys_role_menu values (1, 2015); insert into sys_role_menu values (1, 2016);
insert into sys_role_menu values (1, 2021); insert into sys_role_menu values (1, 2022); insert into sys_role_menu values (1, 2023);
insert into sys_role_menu values (1, 2024); insert into sys_role_menu values (1, 2025); insert into sys_role_menu values (1, 2026);
insert into sys_role_menu values (1, 2031); insert into sys_role_menu values (1, 2032); insert into sys_role_menu values (1, 2033);
insert into sys_role_menu values (1, 2034); insert into sys_role_menu values (1, 2035); insert into sys_role_menu values (1, 2036);
insert into sys_role_menu values (1, 2037);
insert into sys_role_menu values (1, 2041); insert into sys_role_menu values (1, 2042); insert into sys_role_menu values (1, 2043);
insert into sys_role_menu values (1, 2044); insert into sys_role_menu values (1, 2045); insert into sys_role_menu values (1, 2046);
insert into sys_role_menu values (1, 2047); insert into sys_role_menu values (1, 2048);
insert into sys_role_menu values (1, 2051); insert into sys_role_menu values (1, 2052); insert into sys_role_menu values (1, 2053);
insert into sys_role_menu values (1, 2054); insert into sys_role_menu values (1, 2055);
insert into sys_role_menu values (1, 2061); insert into sys_role_menu values (1, 2062); insert into sys_role_menu values (1, 2063);
insert into sys_role_menu values (1, 2064); insert into sys_role_menu values (1, 2065); insert into sys_role_menu values (1, 2066);
insert into sys_role_menu values (1, 2071);

-- 省级管理员 拥有业务菜单(不含系统管理)
insert into sys_role_menu values (2, 2000);
insert into sys_role_menu values (2, 2001); insert into sys_role_menu values (2, 2002); insert into sys_role_menu values (2, 2003);
insert into sys_role_menu values (2, 2004); insert into sys_role_menu values (2, 2005); insert into sys_role_menu values (2, 2006);
insert into sys_role_menu values (2, 2011); insert into sys_role_menu values (2, 2012); insert into sys_role_menu values (2, 2013);
insert into sys_role_menu values (2, 2014); insert into sys_role_menu values (2, 2015); insert into sys_role_menu values (2, 2016);
insert into sys_role_menu values (2, 2021); insert into sys_role_menu values (2, 2022); insert into sys_role_menu values (2, 2023);
insert into sys_role_menu values (2, 2024); insert into sys_role_menu values (2, 2025); insert into sys_role_menu values (2, 2026);
insert into sys_role_menu values (2, 2031); insert into sys_role_menu values (2, 2032); insert into sys_role_menu values (2, 2033);
insert into sys_role_menu values (2, 2034); insert into sys_role_menu values (2, 2035); insert into sys_role_menu values (2, 2036);
insert into sys_role_menu values (2, 2037);
insert into sys_role_menu values (2, 2041); insert into sys_role_menu values (2, 2042); insert into sys_role_menu values (2, 2043);
insert into sys_role_menu values (2, 2044); insert into sys_role_menu values (2, 2045); insert into sys_role_menu values (2, 2046);
insert into sys_role_menu values (2, 2047); insert into sys_role_menu values (2, 2048);
insert into sys_role_menu values (2, 2051); insert into sys_role_menu values (2, 2052); insert into sys_role_menu values (2, 2053);
insert into sys_role_menu values (2, 2054); insert into sys_role_menu values (2, 2055);
insert into sys_role_menu values (2, 2061); insert into sys_role_menu values (2, 2062); insert into sys_role_menu values (2, 2063);
insert into sys_role_menu values (2, 2064); insert into sys_role_menu values (2, 2065); insert into sys_role_menu values (2, 2066);
insert into sys_role_menu values (2, 2071);

-- 酒店管理员 拥有业务菜单(不含系统管理)
insert into sys_role_menu values (3, 2000);
insert into sys_role_menu values (3, 2001); insert into sys_role_menu values (3, 2002);
insert into sys_role_menu values (3, 2011); insert into sys_role_menu values (3, 2012); insert into sys_role_menu values (3, 2013);
insert into sys_role_menu values (3, 2014); insert into sys_role_menu values (3, 2015);
insert into sys_role_menu values (3, 2021); insert into sys_role_menu values (3, 2022); insert into sys_role_menu values (3, 2023);
insert into sys_role_menu values (3, 2024); insert into sys_role_menu values (3, 2025);
insert into sys_role_menu values (3, 2031); insert into sys_role_menu values (3, 2032); insert into sys_role_menu values (3, 2033);
insert into sys_role_menu values (3, 2034); insert into sys_role_menu values (3, 2035); insert into sys_role_menu values (3, 2036);
insert into sys_role_menu values (3, 2037);
insert into sys_role_menu values (3, 2041); insert into sys_role_menu values (3, 2042); insert into sys_role_menu values (3, 2043);
insert into sys_role_menu values (3, 2044); insert into sys_role_menu values (3, 2045); insert into sys_role_menu values (3, 2046);
insert into sys_role_menu values (3, 2047); insert into sys_role_menu values (3, 2048);
insert into sys_role_menu values (3, 2051); insert into sys_role_menu values (3, 2052); insert into sys_role_menu values (3, 2053);
insert into sys_role_menu values (3, 2054); insert into sys_role_menu values (3, 2055);
insert into sys_role_menu values (3, 2061); insert into sys_role_menu values (3, 2062); insert into sys_role_menu values (3, 2063);
insert into sys_role_menu values (3, 2064); insert into sys_role_menu values (3, 2065);
insert into sys_role_menu values (3, 2071);

-- =====================================================================
-- 五、业务演示数据
-- =====================================================================

-- 酒店
insert into hotel values(1, 10101, '八股文连锁酒店（重庆解放碑店）', 'H202605001', '三星级', '重庆市', '渝中区解放碑八一路 123 号', '023-61234567', '全天 24 小时', '0', '王经理', '13887654321', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel values(2, 10102, '八股文连锁酒店（重庆观音桥店）', 'H202605004', '四星级', '重庆市', '江北区观音桥步行街 88 号', '023-68888888', '全天 24 小时', '0', '刘店长', '13611112222', '核心商圈，交通便利', 'admin', sysdate(), '', null, '0');
insert into hotel values(3, 10201, '八股文连锁酒店（成都春熙路店）', 'H202605002', '四星级', '成都市', '锦江区春熙路步行街 45 号', '028-87654321', '07:00-23:00', '0', '李店长', '13887654321', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel values(4, 10301, '八股文连锁酒店（贵阳喷水池店）', 'H202605003', '无星级', '贵阳市', '云岩区喷水池中华北路 78 号', '0851-81112222', '全天 24 小时', '1', '张主管', '13711223344', '装修中，暂停营业', 'admin', sysdate(), '', null, '0');

-- 房间类型
insert into hotel_room_type values(1, 10101, '标准单人间', 'STD-S-01', '标单', '', 1, '22㎡', '1-5 层', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(2, 10101, '豪华双人间', 'DEL-D-02', '豪双', '', 2, '30㎡', '3-8 层', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(3, 10101, '商务大床房', 'BUS-K-03', '商务大床', '', 3, '28㎡', '6-10 层', '含行政早餐，免费迷你吧', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(4, 10102, '经济单人间', 'ECO-S-01', '经单', '', 1, '18㎡', '1-4 层', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(5, 10102, '豪华大床房', 'DEL-K-02', '豪大', '', 2, '32㎡', '5-9 层', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(6, 10102, '家庭套房', 'FAM-T-03', '家庭', '', 4, '45㎡', '10-15 层', '含四人早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(7, 10201, '标准双床房', 'STD-T-01', '标双', '', 2, '26㎡', '2-6 层', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(8, 10201, '商务双人间', 'BUS-D-02', '商双', '', 2, '30㎡', '7-12 层', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(9, 10201, '行政套房', 'EXE-S-03', '行政', '', 3, '50㎡', '13-18 层', '含行政酒廊', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(10, 10301, '普通单人间', 'NOR-S-01', '普单', '', 1, '16㎡', '1-3 层', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(11, 10301, '标准双人间', 'STD-D-02', '标双', '', 2, '25㎡', '4-8 层', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room_type values(12, 10301, '商务大床房', 'BUS-K-03', '商大', '', 3, '28㎡', '9-12 层', '含商务早餐', 'admin', sysdate(), '', null, '0');

-- 房间 (解放碑店)
insert into hotel_room values(1, 10101, '1001', 1, '1.2m 单人床', 1, '22㎡', '1-5 层', '0', '0', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(2, 10101, '1002', 1, '1.2m 单人床', 1, '22㎡', '1-5 层', '0', '1', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(3, 10101, '1003', 1, '1.2m 单人床', 1, '22㎡', '1-5 层', '0', '0', '无窗，内走廊房', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(4, 10101, '2001', 2, '1.5m 双床', 2, '30㎡', '3-8 层', '0', '0', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(5, 10101, '2002', 2, '1.5m 双床', 2, '30㎡', '3-8 层', '0', '0', '含双早，带阳台', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(6, 10101, '3001', 3, '1.8m 大床 + 沙发床', 3, '28㎡', '6-10 层', '1', '0', '含行政早餐，免费迷你吧', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(7, 10101, '3002', 3, '1.8m 大床 + 沙发床', 3, '28㎡', '6-10 层', '0', '2', '含行政早餐，免费迷你吧', 'admin', sysdate(), '', null, '0');
-- 房间 (观音桥店)
insert into hotel_room values(8, 10102, '4001', 4, '1.2m 单人床', 1, '18㎡', '1-4 层', '0', '0', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(9, 10102, '4002', 4, '1.2m 单人床', 1, '18㎡', '1-4 层', '0', '0', '经济实惠', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(10, 10102, '5001', 5, '1.8m 大床', 2, '32㎡', '5-9 层', '1', '0', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(11, 10102, '5002', 5, '1.8m 大床', 2, '32㎡', '5-9 层', '0', '1', '含双早', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(12, 10102, '6001', 6, '1.8m 大床 + 上下铺', 4, '45㎡', '10-15 层', '0', '0', '含四人早餐', 'admin', sysdate(), '', null, '0');
-- 房间 (成都春熙路店)
insert into hotel_room values(13, 10201, '7001', 7, '1.2m 双床', 2, '26㎡', '2-6 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(14, 10201, '7002', 7, '1.2m 双床', 2, '26㎡', '2-6 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(15, 10201, '7003', 7, '1.2m 双床', 2, '26㎡', '2-6 层', '1', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(16, 10201, '8001', 8, '1.5m 双床', 2, '30㎡', '7-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(17, 10201, '8002', 8, '1.5m 双床', 2, '30㎡', '7-12 层', '0', '1', '含商务早餐', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(18, 10201, '9001', 9, '1.8m 大床', 3, '50㎡', '13-18 层', '0', '0', '含行政酒廊', 'admin', sysdate(), '', null, '0');
-- 房间 (贵阳喷水池店)
insert into hotel_room values(19, 10301, '3001', 10, '1.2m 单人床', 1, '16㎡', '1-3 层', '0', '0', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(20, 10301, '3002', 10, '1.2m 单人床', 1, '16㎡', '1-3 层', '0', '0', '简约舒适', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(21, 10301, '4001', 11, '1.2m 双床', 2, '25㎡', '4-8 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(22, 10301, '4002', 11, '1.2m 双床', 2, '25㎡', '4-8 层', '0', '0', '标准配置', 'admin', sysdate(), '', null, '0');
insert into hotel_room values(23, 10301, '5001', 12, '1.8m 大床', 3, '28㎡', '9-12 层', '0', '0', '含商务早餐', 'admin', sysdate(), '', null, '0');

-- 订单
insert into hotel_order values(1, 'ORD-20260824-001', 10101, 1, 1, '0', '小敏', '15975345612', '500227199001010121', 0, '2026-08-25 14:00:00', '2026-08-27 12:00:00', 100.00, '空闲', '已清洁', '0', 2, '3', 1, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(2, 'ORD-20260824-002', 10101, 4, 2, '1', '小安', '45612873694', '500115199203150287', 2, '2026-08-26 15:30:00', '2026-08-28 12:00:00', 200.00, '空闲', '已清洁', '0', 2, '2', 2, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(3, 'ORD-20260823-003', 10101, 6, 3, '2', '张三', '15978456123', '500775198812030314', 3, '2026-08-23 14:00:00', '2026-08-26 12:00:00', 100.00, '已入住', '已清洁', '0', 3, '1', 3, '前台开房', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(4, 'ORD-20260820-004', 10101, 2, 1, '3', '李四', '13812345678', '500101199005050471', 0, '2026-08-18 14:00:00', '2026-08-20 12:00:00', 100.00, '空闲', '待清洁', '0', 2, '1', 4, '日租两晚，已退房', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(5, 'ORD-20260824-005', 10102, 8, 4, '0', '王五', '13722223333', '500113199306120539', 1, '2026-08-26 14:00:00', '2026-08-28 12:00:00', 100.00, '空闲', '已清洁', '0', 2, '3', 5, '小程序预约，待确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(6, 'ORD-20260822-006', 10102, 10, 5, '2', '赵六', '13633334444', '500115199107230615', 2, '2026-08-22 14:00:00', '2026-09-22 12:00:00', 300.00, '已入住', '已清洁', '1', 30, '1', 6, '月租，押金300', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(7, 'ORD-20260824-007', 10201, 13, 7, '1', '钱七', '13544445555', '510107199208030796', 2, '2026-08-27 14:00:00', '2026-08-29 12:00:00', 200.00, '空闲', '已清洁', '0', 2, '2', 7, '官网预约，已确认', 'admin', sysdate(), '', null, '0');
insert into hotel_order values(8, 'ORD-20260821-008', 10201, 16, 8, '3', '孙八', '13455556666', '510108199309040850', 2, '2026-08-19 14:00:00', '2026-08-21 12:00:00', 100.00, '空闲', '已清洁', '0', 2, '1', 8, '商务出差，已退房', 'admin', sysdate(), '', null, '0');

-- 租客/小程序客户 (密码均为 admin123)
insert into hotel_customer values(1, '15975345612', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '小敏', '500227199001010121', '1', '', '0', sysdate(), sysdate());
insert into hotel_customer values(2, '45612873694', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '小安', '500115199203150287', '1', '', '0', sysdate(), sysdate());
insert into hotel_customer values(3, '15978456123', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '张三', '500775198812030314', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(4, '13812345678', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '李四', '500101199005050471', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(5, '13722223333', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '王五', '500113199306120539', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(6, '13633334444', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '赵六', '500115199107230615', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(7, '13544445555', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '钱七', '510107199208030796', '0', '', '0', sysdate(), sysdate());
insert into hotel_customer values(8, '13455556666', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '孙八', '510108199309040850', '0', '', '0', sysdate(), sysdate());

-- 重置自增
alter table hotel auto_increment = 100;
alter table hotel_room_type auto_increment = 100;
alter table hotel_room auto_increment = 100;
alter table hotel_order auto_increment = 100;
alter table hotel_customer auto_increment = 100;

-- 数据修复 + 追加测试数据 (让各级账号权限区分更明显)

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
