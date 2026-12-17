create table if not exists cases(id integer primary key,
orders integer not null check(orders>=0),
units_per_order integer not null check(units_per_order>=0),
components_in_stock integer not null check(components_in_stock>=0),
unit_cost integer not null check(unit_cost>=0),
sale_price integer not null check(sale_price>=0));
create table if not exists changes(stamp text, case_id int, action text, payload text);
create trigger if not exists log_insert after insert on cases
begin
  insert into changes values(datetime('now'),new.id,'insert',json_array(new.orders,new.units_per_order,new.components_in_stock,new.unit_cost,new.sale_price));
end;
create trigger if not exists log_update after update on cases
begin
  insert into changes values(datetime('now'),new.id,'update',json_array(new.orders,new.units_per_order,new.components_in_stock,new.unit_cost,new.sale_price));
end;
create view if not exists report as
with plan as (select *,orders*units_per_order demand from cases)
select *,max(0,demand-components_in_stock) purchase_qty,
case when demand>components_in_stock then 'Replenish' else 'Released' end status,
min(orders,components_in_stock/units_per_order) buildable,
case when demand<=components_in_stock then orders*sale_price else 0 end receivable,
case when demand<=components_in_stock then orders*sale_price-demand*unit_cost else 0 end gross_profit from plan;
