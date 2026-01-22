----------------------------打匹配标签---------------------------------------

do $$
DECLARE var_sql text;
declare v_btime TIMESTAMP;
declare
    var_qrt varchar;
    var_mat  varchar;
    var_last_mat  varchar;

    var_project_id int;
    var_version varchar;
    var_last_version varchar;

    var_new_store_batch varchar;
    var_store_clean_tab varchar;

    var_dup_store_map_flag int;
    var_add_access_flag int;
    var_dup_select_type int;

    var_run_mode varchar;

BEGIN

 v_btime :=clock_timestamp();--  函数开始时间赋值

  var_project_id :=47;

 var_version := 'v1';
 var_add_access_flag :=1;     -- 是否默认补准入（0只准入药店通门店和客户指定准入门店，1会默认准入最新机构表采集数据满足医保药监经营许可证等准入条件的非药店通门店）
 var_dup_store_map_flag :=1;  -- 是否做主数据重复门店映射
 var_dup_select_type :=0;      -- 0:按默认的规则选择重复保留门店 1:优先保留上个版本的准入门店 2:优先保留客户指定保留的门店（来源于temp.lxm_designated_access_list表中designated_type=2的记录）
 var_run_mode := 'create'; -- create 或 update（在上个版本的基础上update)
 var_new_store_batch := '诺华20251022';
 var_store_clean_tab := '(select id::int id,nvs_code store_id,a1.统一社会信用代码 客户门店社会信用代码,a1.store_name storename_clean,a1.province_name province_clean,a1.city_name city_clean,a1.district_name district_clean,a1.address address_clean,a1.match_type,a1.match_id from temp.mas_33431016_result a1)';
 var_last_version := 'v'||(substr(var_version,2,length(var_version))::int-1)::varchar;

--  var_project_id :=44;
--
--  var_version := 'v1';
--  var_add_access_flag :=1;      -- 是否补准入（否的话只准入药店通门店和客户指定准入门店）
--  var_dup_store_map_flag :=0;  -- 是否做主数据重复门店映射
--  var_dup_select_type :=0;      -- 0:按默认的规则选择重复保留门店 1:优先保留上个版本的准入门店 2:优先保留客户指定保留的门店（来源于temp.lxm_designated_access_list表中designated_type=2的记录
--  var_run_mode := 'create'; -- create 或 update（在上个版本的基础上update)
--  var_new_store_batch := 'haleon20251023';
--  var_store_clean_tab := '(select id::int id,客户编码 store_id,客户名称 storename_clean, 地理省份, 地理地级市, 地理县级市, 注册地址, 经营地址, 社会统一信用代码 客户门店社会信用代码, store_name,address address_clean, province_name province_clean, city_name city_clean, district_name district_clean, match_id, match_type from temp.mas_35551022_result)';
--  var_last_version := 'v'||(substr(var_version,2,length(var_version))::int-1)::varchar;
--
--  var_version := 'v2';
--  var_add_access_flag :=1;
--  var_dup_store_map_flag :=1;
--  var_dup_select_type :=0;
--  var_run_mode := 'create';
--  var_new_store_batch := 'haleon20251023';
--  var_store_clean_tab := '(select id::int id,客户编码 store_id,客户名称 storename_clean, 地理省份, 地理地级市, 地理县级市, 注册地址, 经营地址, 社会统一信用代码 客户门店社会信用代码, store_name,address address_clean, province_name province_clean, city_name city_clean, district_name district_clean, match_id, match_type from temp.mas_35551022_result)';
--  var_last_version := 'v'||(substr(var_version,2,length(var_version))::int-1)::varchar;
--
--  var_version := 'v3';
--  var_add_access_flag :=1;
--  var_dup_store_map_flag :=1;
--  var_dup_select_type :=2;
--  var_run_mode := 'create';
--  var_new_store_batch := 'haleon20251107';
--  var_store_clean_tab := '(select id::int id,客户编码 store_id,客户名称 storename_clean, 地理省份, 地理地级市, 地理县级市, 注册地址, 经营地址, 社会统一信用代码 客户门店社会信用代码, store_name,address address_clean, province_name province_clean, city_name city_clean, district_name district_clean, match_id, match_type from temp.mas_35551022_result union all select id::int id,客户编码,客户名称, 地理省份, 地理地级市, 地理县级市, 注册地址, 经营地址, 补充社会信用代码, store_name,address, province_name, city_name, district_name, match_id, match_type from temp.mas_36631111_result)'; -- 763468
--  var_last_version := 'v'||(substr(var_version,2,length(var_version))::int-1)::varchar;
--
--  var_version := 'v4';
--  var_add_access_flag :=1;
--  var_dup_store_map_flag :=1;
--  var_dup_select_type :=2;
--  var_run_mode := 'update';
--  var_new_store_batch := 'haleon20251107';
--  var_store_clean_tab := '(select id::int id,客户编码 store_id,客户名称 storename_clean, 地理省份, 地理地级市, 地理县级市, 注册地址, 经营地址, 补充社会信用代码 客户门店社会信用代码, store_name,address address_clean, province_name province_clean, city_name city_clean, district_name district_clean, match_id, match_type from temp.mas_36631111_result)'; -- 4372
--  var_last_version := 'v2';

 var_qrt := '2025Q3';
 var_mat := SUBSTRING(var_qrt,1,4) || lpad((SUBSTRING(var_qrt,6) ::int2*3 ::int2) ::varchar,2,'0') ;
 var_last_mat := to_char(to_date(var_mat ,'YYYYMMDD') + interval '-3 month', 'yyyymm') ;

 raise notice 'var_version:%;var_dup_store_map_flag:%;var_last_version:%;var_new_store_batch:%;var_qrt:%;var_mat:%;',var_version,var_dup_store_map_flag,var_last_version,var_new_store_batch,var_qrt,var_mat;

/*
输入：
清洗结果表：temp.mas_35551022_result temp.mas_36631111_result
输出：
edw.sales_potential_project_store_match_result
 */

-- 药店通主数据部分整理
-- 基表
drop table if exists lxm_pharmacy_temp;
var_sql = 'create temporary table lxm_pharmacy_temp with (appendonly=true, orientation=column, compresslevel=5) as
    select * from temp.lxm_pharmacy_'||lower(var_qrt)||' distributed by(company_standard_Id)';
execute var_sql;
-- 取主要字段
drop table if exists lxm_ydt_temp1; -- 695226  686426
var_sql = 'create temporary table lxm_ydt_temp1 with (appendonly=true, orientation=column, compresslevel=5) as
select a1.company_standard_id ydt_standard_id,a1.entname 药店名称
,a13.province 省份,a13.city 城市,a13.district 区县,a13.address 地址
from lxm_pharmacy_temp a1 left join temp.dpc_stores_'||lower(var_qrt)||' a13
 on a1.company_standard_id=a13.company_standard_id
distributed by(ydt_standard_id)';
execute var_sql;
-- 取机构表数据
drop table if exists dws_cp_hin_base_temp;
create temporary table dws_cp_hin_base_temp with (appendonly=true, orientation=column, compresslevel=5) as
    select to_char(found_time,'yyyy-mm-dd') init_found_time,* from temp.dws_cp_hin_base distributed by(standard_id);
-- 取历史成立时间
drop table if exists lxm_found_time_temp;
var_sql = 'create temporary table lxm_found_time_temp as
select coalesce(b1.company_standard_id,b2.company_standard_id) company_standard_id,coalesce(b1.found_time,b2.found_time) found_time from temp.lxm_store_base_'||lower(var_qrt)||' b1 full join (select company_standard_id,to_char(min(found_time),''yyyy-mm-dd'') found_time from temp.map_cp_cpy_found_time_h where del_flag=0 group by 1) b2 on b1.company_standard_id=b2.company_standard_id distributed by(company_standard_id)';
execute var_sql;
-- 更新init_found_time
update dws_cp_hin_base_temp a1 set init_found_time=a2.found_time from lxm_found_time_temp a2 where a1.standard_id=a2.company_standard_id and (a1.init_found_time is null or a2.found_time<a1.init_found_time); -- 10,063 -> 41,794
-- 规整门店清洗结果表
drop table if exists lxm_store_clean_result;
var_sql = 'create temporary table lxm_store_clean_result as select * from '||var_store_clean_tab||' t distributed by(id)';
execute var_sql;

-- 取上个批次打标结果
drop table if exists lxm_temp2_last_version;
create temporary table lxm_temp2_last_version as
select * from edw.sales_potential_project_store_match_result
    where project_id=var_project_id and data_version=var_last_version
distributed by(cust_store_id);

-- 取匹配结果
drop table if exists lxm_match_result_temp;
create temporary table lxm_match_result_temp as
select a1.客户门店社会信用代码,a1.store_id,a1.storename_clean,a1.province_clean,a1.city_clean,a1.district_clean,a1.address_clean,a1.match_type,a1.match_id standard_id,a2.business_status,a2.repeat_tag,a2.source_label,coalesce(a3.批次,var_new_store_batch) 批次,null::varchar update_log
from lxm_store_clean_result a1
left join dws_cp_hin_base_temp a2 on a1.match_id=a2.standard_id
left join (select cust_store_id store_id,batch 批次 from lxm_temp2_last_version) a3 on a1.store_id=a3.store_id distributed by(store_id);
-- 有些standard_id被合并了重新匹配
update lxm_match_result_temp a1 set standard_id=a2.new_standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='调整为history_id匹配' from (select c1.*,c2.standard_id new_standard_id,c2.business_status,c2.repeat_tag,c2.source_label from (select b1.store_id,b1.standard_id from lxm_match_result_temp b1 left join dws_cp_hin_base_temp b2 on b1.standard_id=b2.standard_id where b1.standard_id is not null and b2.standard_id is null) c1 inner join dws_cp_hin_base_temp c2 on position(c1.standard_id in c2.history_id)>0) a2 where a1.store_id=a2.store_id;
update lxm_match_result_temp a1 set standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='工商状态为空调整为repeat_tag匹配' from (select * from dws_cp_hin_base_temp where standard_id not like 'ZCPAB%' and business_status is not null) a2 where a1.repeat_tag=a2.standard_id and (a1.business_status is null or a1.standard_id like 'ZCPAB%');
-- 已下架standard_id置空清洗结果
update lxm_match_result_temp a1 set standard_id=null,update_log='机构表已下架standard_id置空;' from (select b1.store_id,b1.standard_id from lxm_match_result_temp b1 left join dws_cp_hin_base_temp b2 on b1.standard_id=b2.standard_id where b1.standard_id is not null and b2.standard_id is null) a2 where a1.store_id=a2.store_id;
-- 补standard_id匹配（含无经营状态重匹配部分）
update lxm_match_result_temp a1 set match_type='精准：base_week现用名',standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='机构表name补充匹配' from (select * from (select b1.store_id,b2.standard_id,b2.business_status,b2.repeat_tag,b2.source_label,row_number() over(partition by b1.store_id order by case when b2.business_status!~'注销|吊销|停业' then 1 else 2 end,b2.found_time desc,b2.standard_id desc) sec from (select * from lxm_match_result_temp where business_status is null) b1 inner join (select * from dws_cp_hin_base_temp where business_status is not null) b2 on replace(replace(b1.storename_clean,'（','('),'）',')')=replace(replace(b2.name,'（','('),'）',')') and b1.city_clean=b2.mz_city) t where sec=1) a2 where a1.store_id=a2.store_id; --5
update lxm_match_result_temp a1 set match_type='精准：base_week现用名',standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='机构表standard_name补充匹配' from (select * from (select b1.store_id,b2.standard_id,b2.business_status,b2.repeat_tag,b2.source_label,row_number() over(partition by b1.store_id order by case when b2.business_status!~'注销|吊销|停业' then 1 else 2 end,b2.found_time desc,b2.standard_id desc) sec from (select * from lxm_match_result_temp where business_status is null) b1 inner join (select * from dws_cp_hin_base_temp where business_status is not null) b2 on replace(replace(b1.storename_clean,'（','('),'）',')')=replace(replace(b2.standard_name,'（','('),'）',')') and b1.city_clean=b2.mz_city) t where sec=1) a2 where a1.store_id=a2.store_id;

-- 现用名多个匹配->优先药店能准入门店
-- 名称+城市
update lxm_match_result_temp a1 set match_type='精准：base_week现用名',standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='药店通在营药店表entname补充匹配1' from (select b1.store_id,b3.standard_id,b3.business_status,b3.repeat_tag,b3.source_label from (select * from lxm_match_result_temp a1 left join lxm_pharmacy_temp a2 on a1.standard_id=a2.company_standard_id where a2.company_standard_Id is null) b1 inner join lxm_pharmacy_temp b2 on replace(replace(b1.storename_clean,'（','('),'）',')')=replace(replace(b2.entname,'（','('),'）',')') and b1.city_clean=b2.city inner join dws_cp_hin_base_temp b3 on b2.company_standard_id=b3.standard_id and b2.entname=b3.name) a2 where a1.store_id=a2.store_id; -- 148
-- 仅名称
update lxm_match_result_temp a1 set match_type='精准：base_week现用名',standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='药店通在营药店表entname补充匹配2' from (select b1.store_id,b3.standard_id,b3.business_status,b3.repeat_tag,b3.source_label from (select * from lxm_match_result_temp a1 left join lxm_pharmacy_temp a2 on a1.standard_id=a2.company_standard_id where a2.company_standard_Id is null) b1 inner join lxm_pharmacy_temp b2 on replace(replace(b1.storename_clean,'（','('),'）',')')=replace(replace(b2.entname,'（','('),'）',')') inner join dws_cp_hin_base_temp b3 on b2.company_standard_id=b3.standard_id and b2.entname=b3.name) a2 where a1.store_id=a2.store_id; -- 11
 --　仅名称 但药店通表名称和最新机构表名称不一致
update lxm_match_result_temp a1 set match_type='精准：base_week曾用名',standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='药店通在营药店表entname补充匹配3' from (select b1.store_id,b3.standard_id,b3.business_status,b3.repeat_tag,b3.source_label from (select * from lxm_match_result_temp a1 left join lxm_pharmacy_temp a2 on a1.standard_id=a2.company_standard_id where a2.company_standard_Id is null) b1 inner join lxm_pharmacy_temp b2 on replace(replace(b1.storename_clean,'（','('),'）',')')=replace(replace(b2.entname,'（','('),'）',')') left join dws_cp_hin_base_temp b3 on b2.company_standard_id=b3.standard_id) a2 where a1.store_id=a2.store_id;
-- 按匹配的机构表名称（准入部分）
update lxm_match_result_temp a1 set /*match_type='精准：药店通pharmacy现用名2',*/standard_id=a2.standard_id,business_status=a2.business_status,repeat_tag=a2.repeat_tag,source_label=a2.source_label,update_log='药店通在营药店表entname补充匹配4' from (select b1.store_id,b3.standard_id,b3.business_status,b3.repeat_tag,b3.source_label from (select * from lxm_match_result_temp a1 left join lxm_pharmacy_temp a2 on a1.standard_id=a2.company_standard_id where a2.company_standard_Id is null) b1 left join dws_cp_hin_base_temp b4 on b1.standard_id=b4.standard_id inner join lxm_pharmacy_temp b2 on b4.name=b2.entname and b4.mz_city=b2.city left join dws_cp_hin_base_temp b3 on b2.company_standard_id=b3.standard_id) a2 where a1.store_id=a2.store_id;
-- 生成需要的标签字段
drop table if exists lxm_temp1;
create temporary table lxm_temp1 as
select a1.*,a2.province,a2.city,a2.district,a2.latest_name,a2.label,a2.latest_address,a2.found_time,a2.init_found_time,a2.cancel_date,最新经营许可证,最新定点编码,特殊门店属性,a3.ydt_standard_id company_standard_id
from lxm_match_result_temp a1
left join (select b1.store_id,b1.standard_id,b2.name latest_name,b2.mz_province province,b2.mz_city city,b2.mz_district district,b2.register_address_detail latest_address,b2.label,b2.business_status,b2.repeat_tag,to_char(b2.found_time,'yyyy-mm-dd') found_time,init_found_time,b2.cancel_date,b2.business_license_number 最新经营许可证,b2.insurance_code 最新定点编码,b2.store_attribute_label 特殊门店属性 from lxm_match_result_temp b1 left join dws_cp_hin_base_temp b2 on b1.standard_id=b2.standard_id) a2 on a1.store_id=a2.store_id
left join lxm_ydt_temp1 a3 on a2.standard_id=a3.ydt_standard_id distributed by(store_id);
-- select * from lxm_temp1 where standard_id is not null and latest_name is null;
-- 修改机构标签
var_sql = 'update lxm_temp1 a1 set label=''连锁企业'' from (select * from (select a1.label,a2.all_sto_cnt,a2.cur_sto_cnt,a1.* from lxm_temp1 a1 inner join (select parent_id,count(case when cpy_status is null then 1 end) all_sto_cnt,count(case when status!~''注销|吊销|停业'' and cpy_status is null then 1 end) cur_sto_cnt from temp.lxm_store_base_'||lower(var_qrt)||' group by 1) a2 on a1.standard_id=a2.parent_id where a1.label in (''其他'',''医药总公司'',''医药其他企业'') order by cur_sto_cnt desc nulls last,all_sto_cnt desc nulls last) t where all_sto_cnt>=3 and storename_clean~''药|堂'' or all_sto_cnt>=10 and storename_clean~''健康|医疗|生物'' order by all_sto_cnt desc) a2 where a1.label in (''其他'',''医药总公司'',''医药其他企业'') and a1.store_id=a2.store_id';
execute var_sql;
-- -- 已在上一步做了
-- --　按名称补充匹配（准入部分）
-- update lxm_temp1 a1 set company_standard_id=a2.company_standard_id from (select a1.store_id,a2.company_standard_id from (select b1.* from lxm_match_result_temp b1 inner join (select store_id from lxm_temp1 where company_standard_id is null) b2 on b1.store_id=b2.store_id) a1 inner join lxm_pharmacy_temp a2 on a1.storename_clean=a2.entname and a1.city_clean=a2.city) a2 where a1.company_standard_id is null and a1.store_id=a2.store_id;
-- -- 按原始匹配名称
-- update lxm_temp1 a1 set company_standard_id=a2.company_standard_id from lxm_pharmacy_temp a2 where a1.company_standard_id is null and a1.latest_name=a2.entname and a1.city=a2.city;

if var_dup_store_map_flag=1 then
    -- 重复药店映射（映射到准入门店） 75条重复映射的（后面追溯一下是不是某个重复识别逻辑有问题）
    -- 20251124: 第一优先级还是改成latest_address=t3.register_address_detail、要不受客户信息的影响太多
    update lxm_temp1 a1 set company_standard_id=a2.company_standard_id -- 12,042
    from (select t1.store_id,t1.address_clean,t1.standard_id,t1.latest_name,t1.latest_address,t3.company_standard_id,t3.entname,t3.register_address_detail,t3.province,t3.city,t3.district,count(*) over(partition by t1.store_id) dup_cnt,row_number() over(partition by t1.store_id order by case when t1.latest_address=t3.register_address_detail then 1 when t1.address_clean=t3.register_address_detail then 2 else 3 end,t3.priority,t3.company_standard_id) sec
    from (select * from lxm_temp1 where company_standard_Id is null and standard_id not in (select standard_id from lxm_temp1 where store_id in (select store_id from temp.lxm_cancel_dup_mapping_list where project_id=var_project_id and store_id is not null group by 1) and standard_id is not null union select standard_id from temp.lxm_cancel_dup_mapping_list where project_id=var_project_id and standard_id is not null)) t1
    inner join (select company_standard_id,auto_id from temp.lxm_dup_store_mapping where mat=var_mat and map_type='post' group by 1,2) t2 on t1.standard_id=t2.company_standard_id
    inner join (select b1.company_standard_id,b1.auto_id,b2.entname,b2.province,b2.city,b2.district,b2.register_address_detail,min(priority) priority from temp.lxm_dup_store_mapping b1 inner join lxm_pharmacy_temp b2 on b1.company_standard_id=b2.company_standard_id where mat=var_mat and map_type='post' group by 1,2,3,4,5,6,7) t3 on t2.auto_id=t3.auto_id) a2 where a2.sec=1 and a1.store_id=a2.store_id;
    -- 重复药店映射（映射到客户门店里优先级高的）
    -- 20251106: 第一优先级还是改成latest_address=t3.register_address_detail、要不受客户信息的影响太多
    -- 20251124: 只映射到在营店
    -- 20251202: 如果是增量更新还要考虑把上个版本lxm_temp2_last_version的company_standard_id也放进来映射 ->【暂不考虑】这种可能导致上个批次的匹配结果改变 ->把增量加进来重复时 优先映射到上个批次的门店以减少修改上个批次的结果
    update lxm_temp1 a1 set company_standard_id=a2.company_standard_id
    from (select * from (select t1.store_id,t1.standard_id,t1.latest_name,t1.business_status status,t3.company_standard_id,t3.entname,t3.business_status status2,t3.priority,row_number() over(partition by t1.store_id order by case when t3.business_status!~'注销|吊销|停业' then 1 else 2 end,case when t3.label~'药店' then 1 else 2 end,case when t1.latest_address=t3.register_address_detail then 1 when t1.address_clean=t3.register_address_detail then 2 else 3 end,t3.批次,t3.priority,t3.company_standard_id) sec
    from (select * from lxm_temp1 where company_standard_Id is null and standard_id not in (select standard_id from lxm_temp1 where store_id in (select store_id from temp.lxm_cancel_dup_mapping_list where project_id=var_project_id and store_id is not null group by 1) and standard_id is not null union select standard_id from temp.lxm_cancel_dup_mapping_list where project_id=var_project_id and standard_id is not null)) t1
    inner join (select company_standard_id,auto_id,min(priority) priority from temp.lxm_dup_store_mapping where mat=var_mat and map_type='post' group by 1,2) t2 on t1.standard_id=t2.company_standard_id inner join (select b1.company_standard_id,b2.entname,b2.business_status,b2.label,b2.register_address_detail,b2.批次,b1.auto_id,min(b1.priority) priority from temp.lxm_dup_store_mapping b1 inner join (select standard_id,latest_name entname,latest_address register_address_detail,business_status,label,min(批次) 批次 from lxm_temp1 where standard_id is not null and company_standard_id is null and replace(substr(init_found_time,1,7),'-','')<=var_mat and business_status!~'注销|吊销|停业' group by 1,2,3,4,5) b2 on b1.company_standard_id=b2.standard_id where mat=var_mat and map_type='post' group by 1,2,3,4,5,6,7) t3 on t2.auto_id=t3.auto_id order by standard_id,sec) t where sec=1 and standard_id<>company_standard_id) a2 where a1.store_id=a2.store_id; -- 54
end if;

-- 成立时间在区间内的都参与生成重复门店store_id
update lxm_temp1 a1 set company_standard_id=standard_id where standard_id is not null and company_standard_id is null and (replace(substr(init_found_time,1,7),'-','')<=var_mat or init_found_time is null); -- 99,380  99,467 99,948
-- 客户补准入门店(新成立的也用于判断重复
update lxm_temp1 a1 set company_standard_id=a2.standard_id from (select * from lxm_temp1 where store_id in (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=1 and store_id is not null group by 1)) a2 where a1.company_standard_id is null and a1.standard_id=a2.standard_id; -- 29 19 0
-- select * from lxm_temp1 where standard_id is not null and company_standard_id is null; -- 0
-- 整合信息
drop table if exists lxm_temp2;
create temporary table lxm_temp2 as
select a1.*,a4.business_status ydt_business_status,a4.label ydt_label,a4.name ydt_name,a4.parent_id cp_parent_id,a4.parent_name cp_parent_name,case when a5.parent_id is not null then 1 else 0 end::Int yb_parent_flag
     ,case when a6.store_id is not null then '是' end::varchar 是否客户补准入门店
     ,null::varchar 重复门店store_id,null::varchar 重复门店状态,null::varchar 主数据匹配类型
     ,case when a2.ydt_standard_id is not null then '是' end::varchar 是否最新期药店通准入药店
     ,a2.*
 from lxm_temp1 a1 left join lxm_ydt_temp1 a2 on a1.company_standard_id=a2.ydt_standard_id
 left join dws_cp_hin_base_temp a4 on a1.company_standard_id=a4.standard_id
 left join dws_cp_hin_base_temp a4_2 on a1.standard_id=a4_2.standard_id
 left join temp.lxm_yb_parent_base_2025panel a5 on a4_2.parent_id=a5.parent_id
 left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=1 and store_id is not null group by 1) a6 on a1.store_id=a6.store_id distributed by(store_id); -- 759,096
update lxm_temp2 a1 set yb_parent_flag=1 from (select a1.store_id from lxm_temp2 a1 inner join temp.lxm_yb_parent_base_2025panel a2 on position(a2.parent_name in a1.latest_name)=1 where a1.yb_parent_flag=0 group by 1) a2 where a1.store_id=a2.store_id;-- 6311 6297
-- 修改ydt_label
var_sql = 'update lxm_temp2 a1 set ydt_label=''连锁企业'' from (select * from (select a1.ydt_label,a2.all_sto_cnt,a2.cur_sto_cnt,a1.* from lxm_temp2 a1 inner join (select parent_id,count(case when cpy_status is null then 1 end) all_sto_cnt,count(case when status!~''注销|吊销|停业'' and cpy_status is null then 1 end) cur_sto_cnt from temp.lxm_store_base_'||lower(var_qrt)||' group by 1) a2 on a1.company_standard_id=a2.parent_id where a1.ydt_label in (''其他'',''医药总公司'',''医药其他企业'') order by cur_sto_cnt desc nulls last,all_sto_cnt desc nulls last) t where all_sto_cnt>=3 and storename_clean~''药|堂'' or all_sto_cnt>=10 and storename_clean~''健康|医疗|生物'' order by all_sto_cnt desc) a2 where a1.ydt_label in (''其他'',''医药总公司'',''医药其他企业'') and a1.store_id=a2.store_id';
execute var_sql;
-- 打标无匹配结果
update lxm_temp2 a1 set 主数据匹配类型='无法匹配' where standard_id is null; -- 44,071
-- 打标非药店（药店通准入门店不参与）
update lxm_temp2 a1 set 主数据匹配类型='非中康标准门店' where (a1.ydt_standard_id is null or a1.standard_id<>a1.company_standard_id) and a1.主数据匹配类型 is null and (a1.label!~'药店' and a1.label~'批发企业|连锁企业|制药企业|卫生机构|医疗卫生企业' or a1.label~'其他' and a1.最新经营许可证~'AA|AB' or a1.label~'医疗卫生企业|卫生机构' and latest_name!~'(药房)$' and latest_name!~'(药店)$' and latest_name!~'(药商店)$');
-- select label,latest_name,ydt_label,ydt_name,* from lxm_temp2 where 主数据匹配类型='非中康标准门店';
update lxm_temp2 a1 set 主数据匹配类型='非中康标准门店' where (a1.ydt_standard_id is null or a1.standard_id<>a1.company_standard_id) and a1.主数据匹配类型 is null and (latest_name!~'葯|药|堂|健康|加盟|生物科技|医疗科技' and yb_parent_flag=0 or a1.latest_name~'便利店|食品|电子商务|生活用品|器械' and latest_name!~'(药房)$' and latest_name!~'(药店)$' and latest_name!~'(药商店)$' /*or latest_name~'(连锁有限责任公司)$' or latest_name~'(连锁有限公司)$' or latest_name~'(服务有限公司)$'*/ or latest_name~'(物流有限责任公司)$' or latest_name~'(投资有限公司)$' or latest_name~'(集团)$'); -- 6106 6232 6186
-- 若打标非标准门店则不再做重复门店映射 -> 之后优化脚本 同步加入 temp.lxm_cancel_dup_mapping_list
update lxm_temp2 a1 set company_standard_id=standard_id,ydt_standard_id=null,是否最新期药店通准入药店=null,ydt_name=latest_name,ydt_business_status=business_status,ydt_label=label,update_log='@1;'||coalesce(a1.update_log,'') from (select a1.store_id from lxm_temp2 a1 left join (select standard_id,主数据匹配类型 from lxm_temp2 group by 1,2) a2 on a1.company_standard_id=a2.standard_id where a1.主数据匹配类型='非中康标准门店' and coalesce(a2.主数据匹配类型,'')<>'非中康标准门店' or a2.主数据匹配类型='非中康标准门店' and coalesce(a1.主数据匹配类型,'')<>'非中康标准门店') a2 where a1.store_id=a2.store_id;
update lxm_temp2 a1 set company_standard_id=standard_id,ydt_standard_id=null,是否最新期药店通准入药店=null,ydt_name=latest_name,ydt_business_status=business_status,ydt_label=label,update_log='@1_1;'||coalesce(a1.update_log,'') where a1.ydt_standard_id is not null and a1.standard_id<>a1.company_standard_id and a1.主数据匹配类型='非中康标准门店';
-- 粒度用到了客户门店名称
update lxm_temp2 a1 set 主数据匹配类型='非中康标准门店' where (a1.ydt_standard_id is null or a1.standard_id<>a1.company_standard_id) and a1.主数据匹配类型 is null and (a1.label!~'药店' or storename_clean<>latest_name or storename_clean~'电子商务.*有限公司$' or storename_clean~'网上药店体验店$' or storename_clean~'电商店$' or storename_clean~'药柜$' or storename_clean~'网销店$') and (a1.storename_clean~'物流|苏宁|天猫|B2C|拼多多|电商|电子商务|网店|虚拟|中心仓|O2O商城|移动医保|优品商城|药柜|药柜|药品柜' and a1.storename_clean!~'医药物流' or a1.address_clean~'虚拟'); --19
-- 【非标准门店】和前面匹配类型不一致 且 为【人工匹配】时  把清洗结果置空
update lxm_temp2 a1 set standard_id=null,company_standard_id=null,ydt_standard_id=null,是否最新期药店通准入药店=null,match_type='错误人工匹配置空',update_log='@2;'||coalesce(a1.update_log,'') from (select a1.standard_id from lxm_temp2 a1 inner join (select standard_id from lxm_temp2 where 主数据匹配类型='非中康标准门店' group by 1) a2 on a1.standard_id=a2.standard_id where coalesce(a1.主数据匹配类型,'')<>'非中康标准门店' group by 1) a2 where a1.standard_id=a2.standard_id and a1.主数据匹配类型='非中康标准门店' and a1.match_type!~'精准'; -- 1
-- 生成重复门店id和状态 60,186 -> 60184
update lxm_temp2 a1 set 重复门店store_id=a2.重复门店store_id,重复门店状态=a2.重复门店状态 from (select company_standard_id,string_agg(store_id,',' order by case when business_status!~'注销|吊销|停业' then 1 else 2 end,store_id) 重复门店store_id,string_agg(business_status,',' order by case when business_status!~'注销|吊销|停业' then 1 else 2 end,store_id) 重复门店状态 from (select *,count(*) over(partition by company_standard_id) cnt from lxm_temp2 where company_standard_id is not null) t where cnt>1 group by 1) a2 where a1.company_standard_id=a2.company_standard_id;
-- 打标准入部分：重复门店
update lxm_temp2 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end
from (select store_id,row_number() over(partition by b1.company_standard_id order by case when b1.standard_id=b1.company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp2 b1 inner join (select company_standard_id from lxm_temp2 where ydt_standard_id is not null or 是否客户补准入门店='是' group by 1) b2 on b1.company_standard_id=b2.company_standard_id where b1.主数据匹配类型 is null and b1.重复门店store_id is not null) a2 where a1.store_id=a2.store_id and a1.主数据匹配类型 is null;
-- -- 重复准入保持一致性 ->已在上一步实现
-- update lxm_temp2 a1 set 主数据匹配类型='重复门店-潜力为空',update_log='@3;'||coalesce(a1.update_log,'') from (select 重复门店store_id from lxm_temp2 where 主数据匹配类型~'重复门店' group by 1) a2 where a1.重复门店store_id=a2.重复门店store_id and a1.主数据匹配类型 is null;
-- 打标准入部分：唯一匹配
update lxm_temp2 a1 set 主数据匹配类型='在营药店，唯一匹配' where a1.主数据匹配类型 is null and ydt_standard_id is not null; --557,543
update lxm_temp2 a1 set 主数据匹配类型='在营药店，唯一匹配' where a1.主数据匹配类型 is null and 是否客户补准入门店='是'; -- 客户指定准入药店 5187  5179
-- 补准入部分
if var_add_access_flag=1 then
     -- 重复门店
    update lxm_temp2 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end
    from (select store_id,row_number() over(partition by b1.company_standard_id order by case when b1.standard_id=b1.company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec
    from lxm_temp2 b1 inner join (select company_standard_id from lxm_temp2 where ydt_label~'药店' /*and (coalesce(ydt_label,label)!~'医疗卫生企业|卫生机构' and latest_name!~'便利|食品|电子商务|生活用品|器械' or latest_name~'(药房)$' or latest_name~'(药店)$' or latest_name~'(药商店)$') and (latest_name~'葯|药|堂|健康|加盟|生物科技|医疗科技' or yb_parent_flag=1)*/ and coalesce(ydt_business_status,business_status)!~'注销|吊销|停业' and replace(substr(init_found_time,1,7),'-','')<=var_mat and (最新经营许可证 is not null or 最新定点编码 is not null or 特殊门店属性 is not null) group by 1) b2 on b1.company_standard_id=b2.company_standard_id where b1.主数据匹配类型 is null and b1.重复门店store_id is not null) a2 where a1.store_id=a2.store_id and a1.主数据匹配类型 is null;
    -- 唯一匹配
    update lxm_temp2 a1 set 主数据匹配类型='在营药店，唯一匹配' where a1.主数据匹配类型 is null and (ydt_label~'药店' /*and (coalesce(a1.ydt_label,a1.label)!~'医疗卫生企业|卫生机构' and latest_name!~'便利|食品|电子商务|生活用品|器械' or latest_name~'(药房)$' or latest_name~'(药店)$' or latest_name~'(药商店)$') and (latest_name~'葯|药|堂|健康|加盟|生物科技|医疗科技' or a1.yb_parent_flag=1)*/ and coalesce(ydt_business_status,business_status)!~'注销|吊销|停业' and replace(substr(init_found_time,1,7),'-','')<=var_mat and (最新经营许可证 is not null or 最新定点编码 is not null or 特殊门店属性 is not null));
end if;

-- 打标非准入部分
update lxm_temp2 a1 set 主数据匹配类型='门店已注销' where a1.主数据匹配类型 is null and coalesce(a1.ydt_business_status,a1.business_status)~'注销|吊销|停业'; -- 56,542  56,509
-- select 主数据匹配类型,* from lxm_temp2 where coalesce(company_standard_id,standard_id)='ZCPDM0525081';
update lxm_temp2 a1 set 主数据匹配类型=substr(upper(var_qrt),3,4)||'后新成立门店' where a1.主数据匹配类型 is null and replace(substr(init_found_time,1,7),'-','')>var_mat; -- 0
update lxm_temp2 a1 set 主数据匹配类型='疑似非真实在营药店' where a1.主数据匹配类型 is null; --【工商状态为空】【成立时间为空】的也会包含在这里


if var_run_mode = 'create' then

    if var_dup_select_type=1 then
        -- 优先保留的上个版本的准入门店
        drop table if exists lxm_temp3;
        create temporary table lxm_temp3 as
        select case when b2.store_id is not null then 1 else 0 end::int init_output_store,b1.* from lxm_temp2 b1
        left join (select cust_store_id store_id,match_result_label from lxm_temp2_last_version where match_result_label in ('在营药店，唯一匹配','重复门店-潜力赋值')) b2 on b1.store_id=b2.store_id where b1.主数据匹配类型~'重复' distributed by(store_id);
        -- select count(*),count(distinct store_id) from lxm_temp3; -- 58748
        update lxm_temp3 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end from (select store_id,row_number() over(partition by company_standard_id order by init_output_store desc,case when standard_id=company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp3) a2 where a1.store_id=a2.store_id;
        update lxm_temp2 a1 set 主数据匹配类型=a2.主数据匹配类型 from lxm_temp3 a2 where a1.store_id=a2.store_id;

    elseif var_dup_select_type=2 then
        -- 优先保留的客户指定保留的门店（temp.lxm_designated_access_list中designated_type=2）
        drop table if exists lxm_temp3;
        create temporary table lxm_temp3 as
        select case when b2.store_id is not null then 1 else 0 end::int target_output_store,b1.*
        from lxm_temp2 b1
        left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=2 group by 1) b2 on b1.store_id=b2.store_id where b1.主数据匹配类型~'重复' distributed by(store_id);
        -- select count(*),count(distinct store_id) from lxm_temp3; -- 58748
        update lxm_temp3 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end from (select store_id,row_number() over(partition by company_standard_id order by target_output_store desc,case when standard_id=company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp3) a2 where a1.store_id=a2.store_id;
        update lxm_temp2 a1 set 主数据匹配类型=a2.主数据匹配类型 from lxm_temp3 a2 where a1.store_id=a2.store_id;

    end if;

    -- 存储结果打标结果
    delete from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_version;
    insert into edw.sales_potential_project_store_match_result
    select var_project_id::int project_id,upper(var_qrt) period,var_version::varchar data_version,b1.* from lxm_temp2 b1;

elseif var_run_mode = 'update' then
    -- 取上个批次打标结果
    update lxm_temp2_last_version set data_version=var_version,update_flag=0;
    -- 从上个批次补插入需要更新的部分
    insert into lxm_temp2
    select cust_creditcode, cust_store_id, cust_storename, cust_province, cust_city, cust_district, cust_address, match_type, standard_id, business_status, repeat_tag, source_label, batch, update_log, province, city, district, latest_name, label, latest_address, found_time, init_found_time, cancel_date, latest_license_number, latest_insurance_code, latest_store_attribute_label, a1.company_standard_id, ydt_business_status, ydt_label, ydt_name, cp_parent_id, cp_parent_name, yb_parent_flag, case when a3.store_id is not null then '是' end::varchar cust_designated_store, dup_store_id_list, dup_store_status_list, match_result_label, ydt_apply_store, ydt_apply_standard_id, ydt_apply_name, ydt_apply_province, ydt_apply_city, ydt_apply_district, ydt_apply_address
    from lxm_temp2_last_version a1
    inner join (select company_standard_id from lxm_temp2 where 主数据匹配类型~'唯一|重复' group by 1) a2 on a1.company_standard_id=a2.company_standard_id
    left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=1 and store_id is not null group by 1) a3 on a1.cust_store_id=a3.store_id
    where not exists (select 1 from lxm_temp2 a4 where a1.cust_store_id=a4.store_id);


    if var_add_access_flag=1 then

        -- 客户指定准入门店未准入
        insert into lxm_temp2
        with target_store as
            (select t1.*,t4.store_id add_access_storeid
                from (select a1.* from lxm_temp2_last_version a1 left join lxm_temp2 a2 on a1.cust_store_id=a2.store_id where a1.company_standard_id is not null and a2.store_id is null) t1
                left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=1 and store_id is not null group by 1) t4 on t1.cust_store_id=t4.store_id)
        select cust_creditcode, cust_store_id, cust_storename, cust_province, cust_city, cust_district, cust_address, match_type, standard_id, business_status, repeat_tag, source_label, batch, update_log, province, city, district, latest_name, label, latest_address, found_time, init_found_time, cancel_date, latest_license_number, latest_insurance_code, latest_store_attribute_label, t1.company_standard_id, ydt_business_status, ydt_label, ydt_name, cp_parent_id, cp_parent_name, yb_parent_flag, case when add_access_storeid is not null then '是' end::varchar cust_designated_store, dup_store_id_list, dup_store_status_list, match_result_label, ydt_apply_store, ydt_apply_standard_id, ydt_apply_name, ydt_apply_province, ydt_apply_city, ydt_apply_district, ydt_apply_address from target_store t1
            inner join (select company_standard_id from target_store where add_access_storeid is not null and match_result_label!~'重复|唯一|非中康标准门店' group by 1) t2 on t1.company_standard_id=t2.company_standard_id;
    end if;

    -- 更新重复门店id和状态
    update lxm_temp2 a1 set 重复门店store_id=a2.重复门店store_id,重复门店状态=a2.重复门店状态 from (select company_standard_id,string_agg(store_id,',' order by case when business_status!~'注销|吊销|停业' then 1 else 2 end,store_id) 重复门店store_id,string_agg(business_status,',' order by case when business_status!~'注销|吊销|停业' then 1 else 2 end,store_id) 重复门店状态 from (select *,count(*) over(partition by company_standard_id) cnt from lxm_temp2 where company_standard_id is not null) t where cnt>1 group by 1) a2 where a1.company_standard_id=a2.company_standard_id and coalesce(a1.重复门店store_id,'')<>coalesce(a2.重复门店store_id,'');
    -- 更新准入部分：重复门店保留门店
    update lxm_temp2 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end
    from (select store_id,row_number() over(partition by b1.company_standard_id order by case when b1.standard_id=b1.company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp2 b1 inner join (select company_standard_id from lxm_temp2 where ydt_standard_id is not null or 是否客户补准入门店='是' or 主数据匹配类型~'重复|唯一' group by 1) b2 on b1.company_standard_id=b2.company_standard_id where b1.重复门店store_id is not null) a2 where a1.store_id=a2.store_id;
    -- 客户指定准入部分
    update lxm_temp2 set 主数据匹配类型='在营药店，唯一匹配' where 是否客户补准入门店='是' and 主数据匹配类型!~'重复|唯一|非中康标准门店';

    if var_dup_select_type=1 then

        -- 优先保留的上个版本的准入门店
        drop table if exists lxm_temp3;
        create temporary table lxm_temp3 as
        select case when b2.store_id is not null then 1 else 0 end::int init_output_store,b1.*
        from lxm_temp2 b1 left join (select cust_store_id store_id from lxm_temp2_last_version group by 1) b2 on b1.store_id=b2.store_id
        where b1.主数据匹配类型~'重复' distributed by(store_id);
        -- select count(*),count(distinct store_id) from lxm_temp3; -- 58748
        update lxm_temp3 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end from (select store_id,row_number() over(partition by company_standard_id order by init_output_store desc,case when standard_id=company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp3) a2 where a1.store_id=a2.store_id;
        update lxm_temp2 a1 set 主数据匹配类型=a2.主数据匹配类型 from lxm_temp3 a2 where a1.store_id=a2.store_id;

    elseif var_dup_select_type=2 then

        -- 需要更新重复保留门店的历史批次门店
        insert into lxm_temp2
        with target_store as
            (select t1.*,t2.store_id dup_keep_storeid,t4.store_id add_access_storeid
                from (select a1.* from lxm_temp2_last_version a1 left join lxm_temp2 a2 on a1.cust_store_id=a2.store_id where a1.company_standard_id is not null and a2.store_id is null) t1
                left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=2 and store_id is not null group by 1) t2 on t1.cust_store_id=t2.store_id
                left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=1 and store_id is not null group by 1) t4 on t1.cust_store_id=t4.store_id)
        select cust_creditcode, cust_store_id, cust_storename, cust_province, cust_city, cust_district, cust_address, match_type, standard_id, business_status, repeat_tag, source_label, batch, update_log, province, city, district, latest_name, label, latest_address, found_time, init_found_time, cancel_date, latest_license_number, latest_insurance_code, latest_store_attribute_label, t1.company_standard_id, ydt_business_status, ydt_label, ydt_name, cp_parent_id, cp_parent_name, yb_parent_flag, case when add_access_storeid is not null then '是' end::varchar cust_designated_store, dup_store_id_list, dup_store_status_list, match_result_label, ydt_apply_store, ydt_apply_standard_id, ydt_apply_name, ydt_apply_province, ydt_apply_city, ydt_apply_district, ydt_apply_address from target_store t1
            inner join (select company_standard_id from target_store where match_result_label='重复门店-潜力为空' and dup_keep_storeid is not null group by 1) t2 on t1.company_standard_id=t2.company_standard_id
            left join (select company_standard_id from target_store where match_result_label='重复门店-潜力赋值' and dup_keep_storeid is not null group by 1) t3 on t1.company_standard_id=t3.company_standard_id
            where t3.company_standard_id is null;

        -- 优先保留的客户指定保留的门店（temp.lxm_designated_access_list中designated_type=2）
        drop table if exists lxm_temp3;
        create temporary table lxm_temp3 as
        select case when b2.store_id is not null then 1 else 0 end::int target_output_store,b1.*
        from lxm_temp2 b1
        left join (select store_id from temp.lxm_designated_access_list where project_id=var_project_id and designated_type=2 group by 1) b2 on b1.store_id=b2.store_id where b1.主数据匹配类型~'重复' distributed by(store_id);
        -- select count(*),count(distinct store_id) from lxm_temp3; -- 58748
        update lxm_temp3 a1 set 主数据匹配类型=case when sec=1 then '重复门店-潜力赋值' else '重复门店-潜力为空' end from (select store_id,row_number() over(partition by company_standard_id order by target_output_store desc,case when standard_id=company_standard_id then 1 else 2 end,case when 是否客户补准入门店='是' then 1 else 2 end, case when business_status!~'注销|吊销|停业' then 1 else 2 end,found_time desc,case when replace(replace(storename_clean,'（','('),'）',')')=ydt_name then 1 else 2 end,case when match_type~'精准' then 1 else 2 end,批次,case when replace(replace(storename_clean,'（','('),'）',')')=latest_name then 1 else 2 end,case when address_clean is not null then 1 else 2 end,store_id) sec from lxm_temp3) a2 where a1.store_id=a2.store_id;
        -- 调整重复保留门店
        update lxm_temp2 a1 set 主数据匹配类型=a2.主数据匹配类型 from lxm_temp3 a2 where a1.store_id=a2.store_id;

    end if;

    -- 存储结果打标结果
    -- alter table edw.sales_potential_project_store_match_result add update_flag int default 0;
    delete from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_version;
    insert into edw.sales_potential_project_store_match_result
    select var_project_id::int project_id,upper(var_qrt) period,var_version::varchar data_version,b1.*,1::int update_flag from lxm_temp2 b1
    union all select * from lxm_temp2_last_version b1 where not exists (select 1 from lxm_temp2 b2 where b1.cust_store_id=b2.store_id);

end if;

--------------------------------- 打标重复判断依据 --------------------------------------

drop table if exists lxm_dup_store;
create temporary table lxm_dup_store as
with match_result_tab as (select * from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_version)
select case when a3.all_match_type~'现用名' and a3.all_match_type~'曾用名' then '现用名匹配与曾用名匹配' when a3.all_match_type~'现用名' and a3.all_match_type~'信用代码' then '现用名匹配与信用代码匹配' when a3.all_match_type~'曾用名' and a3.all_match_type~'信用代码' then '曾用名匹配与信用代码匹配' when a3.all_match_type~'曾用名' then '曾用名匹配' when a3.all_match_type~'现用名' and a3.all_match_type!~'曾用名|信用代码' and a3.all_match_type~'精准.+精准' then '店名相似' when a3.all_match_type is not null then '人工清洗重复' end::varchar dup_src,null::varchar dup_src2,null::varchar standard_id对应历史定点医保编码,a2.use_name standard_id对应曾用名,a1.standard_id 原始匹配standard_id,a1.latest_name 原始匹配机构名称,a1.business_status 原始匹配门店状态,a2.legal_representative_name 原始匹配企业负责人,a3.all_match_type,a1.*
from match_result_tab a1 left join dws_cp_hin_base_temp a2 on a1.standard_id=a2.standard_id
left join (select standard_id,count(*) raw_dup_cnt,string_agg(match_type,',' order by match_type) all_match_type from match_result_tab where standard_id is not null group by 1 having count(*)>1 order by raw_dup_cnt desc) a3 on a1.standard_id=a3.standard_id where match_result_label~'重复门店' distributed by(cust_store_id);
-- 匹配历史定点编码 16,367
var_sql = 'update lxm_dup_store a1 set standard_id对应历史定点医保编码=a2.insurance_store_code
from (select t1.*,t2.standard_id from (select store_standard_id,insurance_store_code,count(*) over(partition by insurance_store_code) insurance_cnt from (select *,row_number() over(partition by store_standard_id order by case when del_flag=0 then 1 when del_flag=1 then 2 else 3 end,create_time desc,length(insurance_store_code) desc,insurance_store_code) sec from temp.mdm_cp_insurance_store_base_'||lower(var_qrt)||') t where sec=1) t1 left join dws_cp_hin_base_temp t2 on t1.store_standard_id=t2.store_standard_id) a2 where a1.standard_id=a2.standard_id';
execute var_sql;
-- select dup_cnt1,count(*) cnt from (select count(*) over(partition by company_standard_Id) dup_cnt1,count(*) over(partition by storename_clean) dup_cnt2,count(*) over(partition by address_clean) dup_cnt3,* from lxm_dup_store) t group by 1 order by cnt desc;
update lxm_dup_store a1 set dup_src=coalesce(a1.dup_src,'')||'|'||a2.dup_src from (select coalesce(case when dup_cnt1=dup_cnt4 then '社会信用代码相同' end,'')||'|'||coalesce(case when dup_cnt1=dup_cnt2 then '店名相同' end,'')||'|'||coalesce(case when dup_cnt1=dup_cnt3 then '地址相同' end,'')::varchar dup_src,standard_id,company_standard_id,cust_store_id,cust_storename,cust_address from (select count(*) over(partition by company_standard_Id) dup_cnt1,count(cust_storename) over(partition by company_standard_id,cust_storename) dup_cnt2,count(cust_address) over(partition by company_standard_id,cust_address) dup_cnt3,count(cust_creditcode) over(partition by company_standard_id,cust_creditcode) dup_cnt4,* from lxm_dup_store) t where dup_cnt1=dup_cnt2 or dup_cnt1=dup_cnt3 or dup_cnt1=dup_cnt4) a2 where a1.cust_store_id=a2.cust_store_id; -- 11,043 6244
-- 历史医保编码相同
update lxm_dup_store a1 set dup_src=coalesce(a1.dup_src,'')||'|历史医保编码相同' from (select company_standard_id from (select company_standard_id,standard_id,standard_id对应历史定点医保编码,count(*) over(partition by company_standard_id) cnt1,count(distinct standard_id对应历史定点医保编码) over(partition by company_standard_id) cnt2 from lxm_dup_store where standard_id对应历史定点医保编码 is not null group by 1,2,3) t where cnt1>cnt2 group by 1) a2 where a1.company_standard_id=a2.company_standard_id;-- 11,865
-- select dup_src,count(*) cnt from lxm_dup_store group by 1 order by cnt desc;
update lxm_dup_store a1 set dup_src=coalesce(a1.dup_src,'')||'|'||a2.dup_src from (
select mapping_standard_id,string_agg(src,'|' order by src) dup_src from (select mapping_standard_id,src from (select mapping_standard_id,standard_id,count(distinct standard_id) over(partition by mapping_standard_id) dup_cnt,case when src~'qcc_ent_id相同' then '历史qcc_ent_id相同' when src~'人工维护' then '人工维护' else 'src-'||src end src
from (select a2.standard_id,a2.company_standard_id mapping_standard_id,a1.* from temp.lxm_dup_store_pair a1 inner join (select * from (select standard_id,company_standard_id,count(*) over(partition by company_standard_id) cnt from lxm_dup_store group by 1,2) t where cnt>1) a2 on a1.company_standard_id=a2.standard_id where a1.stop_mat is null and a1.company_standard_id<>a1.src_company_standard_id
union select a2.standard_id,a2.company_standard_id mapping_standard_id,a1.* from temp.lxm_dup_store_pair a1 inner join (select * from (select standard_id,company_standard_id,count(*) over(partition by company_standard_id) cnt from lxm_dup_store group by 1,2) t where cnt>1) a2 on a1.src_company_standard_id=a2.standard_id where a1.stop_mat is null and a1.company_standard_id<>a1.src_company_standard_id) t) t where dup_cnt>1 group by 1,2) t group by 1) a2 where a1.dup_src is null and a1.company_standard_id=a2.mapping_standard_id;
-- 只命中一条的置空
update lxm_dup_store a1 set dup_src=null where company_standard_id in (select company_standard_id from lxm_dup_store where dup_src is null group by 1) and dup_src is not null; -- 2

-- 重复判断依据规整
update lxm_dup_store a1 set dup_src2=a2.dup_src2
from (select company_standard_id,dup_src,case when dup_src~'现用名匹配与曾用名匹配' then '现用名匹配与曾用名匹配' when dup_src~'现用名匹配与信用代码匹配' then '现用名匹配与信用代码匹配' when dup_src~'曾用名匹配' then '曾用名匹配' when dup_src~'医保编码相同|定点编码相同' and dup_src!~'src' then '历史医保编码相同' when dup_src~'店名相同' and dup_src!~'同城市店名相同' then '店名相同' when dup_src~'同连锁相同区域店名重复|店名相似' then '店名相似'  when dup_src~'地址相同' then '地址相同' when dup_src like '%注册地址+负责人或店名+连锁重复店数%' then '疑似重复连锁（两连锁同区县内店名或地址相似门店数10家及以上）间店名或地址相似的门店' when dup_src~'连锁单体重复' then '连锁店与单体店地址及负责人相同' end::varchar dup_src2 from (select company_standard_id,string_agg(dup_src,',' order by dup_src) dup_src,string_agg(all_match_type,',' order by all_match_type) all_match_type from (select company_standard_id,dup_src,string_agg(all_match_type,',' order by all_match_type) all_match_type from lxm_dup_store group by 1,2) t group by 1) t) a2 where a1.company_standard_id=a2.company_standard_id; -- 50,323
update lxm_dup_store a1 set dup_src2='店名和地址相似'
from (select a1.company_standard_id from (select * from lxm_dup_store where dup_src2 is null) a1 inner join (select * from lxm_dup_store where dup_src2 is null) a2 on a1.company_standard_id=a2.company_standard_id and a1.cust_store_id<>a2.cust_store_id where position(a1.cust_address in a2.cust_address)>0 or position(a2.cust_address in a1.cust_address)>0 group by 1) a2 where a1.dup_src2 is null and a1.company_standard_id=a2.company_standard_id;
update lxm_dup_store a1 set dup_src2='同连锁同区县店名主体相同' from (select company_standard_id from lxm_dup_store where dup_src2 is null and dup_src~'同连锁相同区域店名重复' group by 1) a2 where a1.dup_src2 is null and a1.company_standard_id=a2.company_standard_id;
update lxm_dup_store set dup_src2='历史信息重复或人工清洗等其他复杂判断情形' where dup_src2 is null; -- 240

-- 存物理表
delete from edw.sales_potential_project_dup_store_src where project_id=var_project_id and data_version=var_version;
insert into edw.sales_potential_project_dup_store_src
    select var_project_id project_id, var_qrt period, var_version data_version, dup_src, dup_src2, all_match_type, cust_creditcode, cust_store_id, cust_storename, cust_province, cust_city, cust_district, cust_address, match_type, standard_id, business_status, repeat_tag, source_label, batch, update_log, province, city, district, latest_name, label, latest_address, found_time, init_found_time,cancel_date, latest_license_number, latest_insurance_code, latest_store_attribute_label, standard_id对应历史定点医保编码 hist_insurance_code, standard_id对应曾用名 use_name, 原始匹配企业负责人 legal_representative_name, company_standard_id company_standard_id, ydt_business_status ydt_business_status, ydt_label ydt_label, ydt_name ydt_name, dup_store_id_list, dup_store_status_list from lxm_dup_store;

end $$


------------------------------ 把补采门店插入到项目待补门店表 --------------------

do $$
DECLARE var_sql text;
declare v_btime TIMESTAMP;
declare
    var_qrt varchar;
    var_mat varchar;
    var_part_dt  varchar;
    var_project_id int;
    var_version varchar;
    var_store_clean_tab varchar;

BEGIN

 v_btime :=clock_timestamp();--  函数开始时间赋值

 var_project_id :=47;
 var_version := 'v1';
 var_part_dt := '20251202';
 var_store_clean_tab := '(select a2.nvs_code store_id, a2.机构名称 pharmacy_name, null pharmacy_use_name, a2.省份 province_name, a2.城市 city_name, null district_name, null chaincode, a2.所属连锁名称 chain_name, null pharmacy_property1,null pharmacy_property2,null ecommerce,a2.地址 address, a2.统一社会信用代码 unified_social_creditcode from temp.mas_33431016_result a2)';

 var_qrt := '2025Q3';
 var_mat := SUBSTRING(var_qrt,1,4) || lpad((SUBSTRING(var_qrt,6) ::int2*3 ::int2) ::varchar,2,'0') ;

-- 基表
drop table if exists lxm_store_base_temp;
var_sql = 'create temporary table lxm_store_base_temp with (appendonly=true, orientation=column, compresslevel=5) as
    select * from temp.lxm_store_base_'||lower(var_qrt)||' distributed by(company_standard_Id)';
execute var_sql;
-- 规整门店清洗结果表
drop table if exists lxm_store_clean_result;
var_sql = 'create temporary table lxm_store_clean_result as select * from '||var_store_clean_tab||' t distributed by(store_id)';
execute var_sql;

-- delete from edw.sales_potential_project_sup_store where part_dt='20251202';
-- select * from edw.sales_potential_project_sup_store
delete from edw.sales_potential_project_sup_store where project_id=var_project_id and mat=var_mat and part_dt=var_part_dt;
insert into edw.sales_potential_project_sup_store
select var_project_id::int project_id,var_mat::varchar mat, a1.store_id pharmacy_code, a2.pharmacy_name, null pharmacy_use_name, a2.province_name, a2.city_name, a2.district_name, a2.chaincode, a2.chain_name, a2.pharmacy_property1, a2.pharmacy_property2,a1.standard_id,now() insert_time,a2.ecommerce,a2.address,var_part_dt part_dt, a2.unified_social_creditcode, a1.match_result_label
from  (select cust_store_id store_id,standard_id,match_result_label from edw.sales_potential_project_store_match_result a1 where project_id=var_project_id and data_version=var_version and standard_id is not null and not exists (select 1 from lxm_store_base_temp a2 where a1.standard_id=a2.company_standard_id) group by 1,2,3) a1
inner join lxm_store_clean_result a2 on a1.store_id=a2.store_id;

end $$

------------------------------- 生成出数临时表并出数 ------------------------------

-- 查询出数
-- (1) 匹配结果表 763468
select * from lxm_match_temp1 order by 重复门店store_id nulls last,case when 最终匹配中康机构id=原始匹配standard_id then 1 else 2 end,case when 是否最新期药店通准入药店='是' then 1 else 2 end,最终匹配中康机构id nulls last;
-- （2）重复判断依据 58656
select * from lxm_match_dup_temp1 order by 重复门店判断依据（规整后） desc,company_standard_id（重复门店映射后）;

-- 生成出数临时表
do $$
DECLARE var_sql text;
declare v_btime TIMESTAMP;
declare
    var_qrt varchar;
    var_mat varchar;
    var_part_dt  varchar;
    var_project_id int;
    var_version varchar;
    var_last_version varchar;
    var_store_clean_tab varchar;

BEGIN

 v_btime :=clock_timestamp();--  函数开始时间赋值

--  var_project_id :=47;
--  var_version := 'v1';
--  var_last_version := 'v'||(substr(var_version,2,length(var_version))::int-1)::varchar;
--  var_store_clean_tab := '(select a2.nvs_code store_id, a2.机构名称 pharmacy_name, null::varchar pharmacy_use_name, a2.省份 province_name, a2.城市 city_name, null::varchar district_name, null::varchar chaincode, a2.所属连锁名称 chain_name, null::varchar pharmacy_property1,null::varchar pharmacy_property2,null::varchar ecommerce,a2.地址 address, a2.统一社会信用代码 unified_social_creditcode from temp.mas_33431016_result a2)';

 var_project_id :=44;
 var_version := 'v4';
 var_last_version := 'v2';
 var_store_clean_tab := '(select 客户编码 store_id, 客户名称 pharmacy_name, null::varchar pharmacy_use_name, 地理省份 province_name, 地理地级市 city_name, 地理县级市 district_name, null::varchar chaincode, null::varchar chain_name, null::varchar pharmacy_property1,null::varchar pharmacy_property2,null::varchar ecommerce,注册地址 address, 社会统一信用代码 unified_social_creditcode from temp.mas_35551022_result union all select 客户编码 store_id, 客户名称 pharmacy_name, null::varchar pharmacy_use_name, 地理省份 province_name, 地理地级市 city_name, 地理县级市 district_name, null::varchar chaincode, null::varchar chain_name, null::varchar pharmacy_property1,null::varchar pharmacy_property2,null::varchar ecommerce,注册地址 address, 补充社会信用代码 unified_social_creditcode from temp.mas_36631111_result)';

 var_qrt := '2025Q3';
 var_mat := SUBSTRING(var_qrt,1,4) || lpad((SUBSTRING(var_qrt,6) ::int2*3 ::int2) ::varchar,2,'0') ;

-- 基表
drop table if exists lxm_store_base_temp;
var_sql = 'create temporary table lxm_store_base_temp with (appendonly=true, orientation=column, compresslevel=5) as
    select * from temp.lxm_store_base_'||lower(var_qrt)||' distributed by(company_standard_Id)';
execute var_sql;
-- 规整门店清洗结果表
drop table if exists lxm_store_clean_result;
var_sql = 'create temporary table lxm_store_clean_result as select * from '||var_store_clean_tab||' t distributed by(store_id)';
execute var_sql;

-- 出匹配结果
drop table if exists lxm_match_temp1;
create temporary table lxm_match_temp1 as
select a1.match_type --,a1.update_log
--      ,case when a1.ydt_standard_id is not null then '药店' else a1.ydt_label end company_standarad_id对应机构类型
     ,a1.ydt_label company_standarad_id对应机构类型
     ,a1.batch 批次,a1.match_result_label 主数据匹配类型,a6.match_result_label 上次输出时主数据匹配类型
     ,case when a1.match_result_label<>a6.match_result_label then 1 end 是否与首次输出主数据匹配类型不一致
     ,case when a1.ydt_apply_standard_id is not null then '是' end::varchar 是否最新期药店通准入药店
     ,a1.dup_store_id_list 重复门店store_id,a1.dup_store_status_list 重复门店状态,a4.dup_src 重复原因,a4.dup_src2 规整后重复原因

     ,a1.cust_store_id 客户_门店编码, a1.cust_designated_store 是否客户补准入门店
     ,a5.pharmacy_name 客户_门店名称,a5.unified_social_creditcode 客户_门店社会信用代码 ,a5.pharmacy_use_name 客户门店曾用名
     ,a5.chain_name 客户_所属连锁名称, a5.province_name 客户_省份, a5.city_name 客户_城市 ,a5.district_name 客户_区县
     ,a5.address 客户_地址

     ,a1.standard_id 原始匹配standard_id,latest_name 原始匹配机构名称,a1.label 原机构类型,business_status 原始匹配门店状态,latest_address 原始匹配企业地址
     ,coalesce(a1.company_standard_id,a1.standard_id) 最终匹配中康机构id,a1.ydt_business_status 最新工商登记状态
     ,coalesce(a2.status,a1.ydt_business_status) "药店通最新期工商登记状态"
     ,case when a2.company_standard_id is not null then a2.entname else a1.latest_name end::varchar 中康机构名称
     ,case when a2.company_standard_id is not null then a2.province else a1.province end::varchar 中康机构所在省份
     ,case when a2.company_standard_id is not null then a2.city else a1.city end::varchar 中康机构所在城市
     ,case when a2.company_standard_id is not null then a2.register_address_detail else a1.latest_address end::varchar 中康机构注册地址
     ,a2.business_address_detail 中康药店经营地址
from (select * from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_version) a1
left join (select company_standard_id,entname,province,city,register_address_detail,business_address_detail,status,label from lxm_store_base_temp) a2 on a1.company_standard_id=a2.company_standard_id
left join (select cust_store_id,dup_src,dup_src2 from edw.sales_potential_project_dup_store_src where project_id=var_project_id and data_version=var_version) a4 on a1.cust_store_id=a4.cust_store_id
left join lxm_store_clean_result a5 on a1.cust_store_id=a5.store_id
left join (select cust_store_id,match_result_label from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_last_version and coalesce(company_standard_id,standard_id) is not null) a6 on a1.cust_store_id=a6.cust_store_id
order by a1.dup_store_id_list nulls last,case when a1.company_standard_id=a1.standard_id then 1 else 2 end,case when a1.ydt_apply_standard_id is not null then 1 else 2 end,a1.company_standard_id nulls last distributed by(客户_门店编码);

-- 输出重复判断依据
drop table if exists lxm_match_dup_temp1;
create temporary table lxm_match_dup_temp1 as
select a5.dup_store_id_list 重复门店store_id, a5.match_result_label 主数据匹配类型, a5.dup_store_status_list 重复门店状态
,a1.dup_src 重复门店判断依据, a1.dup_src2 重复门店判断依据（规整后）,a1.batch 批次, a1.cust_store_id 客户_门店编码
,a4.pharmacy_name 客户_门店名称,a4.unified_social_creditcode 客户_门店社会信用代码 ,a4.pharmacy_use_name 客户门店曾用名
,a4.chain_name 客户_所属连锁名称, a4.province_name 客户_省份, a4.city_name 客户_城市 ,a4.district_name 客户_区县,a4.address 客户_地址
,a5.match_type,a5.standard_id 原始匹配standard_id,a5.latest_name 原始匹配机构名称,a5.business_status 原始匹配门店状态,a1.legal_representative_name 原始匹配企业负责人, a5.latest_address 原始匹配企业地址,a1.hist_insurance_code standard_id对应历史定点医保编码, a1.use_name standard_id对应曾用名
,a5.province, a5.city, a5.district, a5.label, a5.init_found_time found_time, to_char(a5.cancel_date,'yyyy-mm-dd') cancel_date, a5.latest_license_number 最新经营许可证, a5.latest_insurance_code 最新定点编码, a5.latest_store_attribute_label 特殊门店属性
,a1.company_standard_id company_standard_id（重复门店映射后）
,a5.ydt_business_status company_standard_id对应工商登记状态
,case when a5.ydt_apply_standard_id is not null then '是' end::varchar 是否最新期药店通准入药店
,a2.entname 中康机构名称, a2.province 中康机构所在省份, a2.city 中康机构所在城市, a2.register_address_detail 中康机构注册地址, a2.business_address_detail 中康药店经营地址
from (select * from edw.sales_potential_project_dup_store_src where project_id=var_project_id and data_version=var_version) a1
left join (select * from edw.sales_potential_project_store_match_result where project_id=var_project_id and data_version=var_version) a5 on a1.cust_store_id=a5.cust_store_id
left join (select company_standard_id,entname,province,city,district,register_address_detail,business_address_detail from lxm_store_base_temp) a2 on a1.company_standard_id=a2.company_standard_id
left join lxm_store_clean_result a4 on a1.cust_store_id=a4.store_id
order by dup_src2 desc,company_standard_id（重复门店映射后） distributed by(客户_门店编码);


end $$
