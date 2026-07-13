--tamrin 5--------------------------------------------------------------------------

INSERT INTO Customer (customer_fname, customer_lname, Phone_number, c_address)
VALUES
('Ali', 'Ahmadi', 9121111111, 'Tehran'),
('Sara', 'Karimi', 9122222222, 'Shiraz'),
('Reza', 'Mohammadi', 9123333333, 'Isfahan');

delete  from Customer;
DBCC CHECKIDENT ('Customer', RESEED, 0)


INSERT INTO Foods (food_name, price, category)
VALUES
('Soup', 50000, 'starter'),
('Kebab', 180000, 'Main course'),
('Pizza', 150000, 'Main course'),
('IceCream', 60000, 'desserts');

delete from Foods
DBCC CHECKIDENT ('Foods', RESEED, 0)
select * from Foods

INSERT INTO Courier (courier_fname, courier_lname, state)
VALUES
('Hossein', 'Abbasi', 'free'),
('Mehdi', 'Rahimi', 'busy');

delete from Courier
DBCC CHECKIDENT ('Courier', RESEED, 0)


INSERT INTO Tablee (state)
VALUES
('free'),
('reserved'),
('free');

DBCC CHECKIDENT ('Tablee', RESEED, 0)

delete from Tablee


INSERT INTO Bill ( total_price)
VALUES
( 360000),
( 150000),
( 180000);


INSERT INTO OrderItems (customer_id, food_id, quantity)
VALUES
(1, 2, 2),   -- Ali ordered 2 Kebabs
(2, 3, 1),   -- Sara ordered 3 Pizza
(3, 4, 3);   -- Reza ordered 4 IceCreams

select * from OrderItems
DBCC CHECKIDENT ('OrderItems', RESEED, 0)

delete from OrderItems


INSERT INTO Orderr (customer_id, courier_id, table_id, order_date, orderitem_id,bill_id)
VALUES
(1, null, 1, GETDATE(), 1,1),
(2, 2, null, GETDATE(), 2,2),
(3,null, 3, GETDATE(), 3,3);

delete from Orderr
DBCC CHECKIDENT ('Orderr', RESEED, 0)

delete from Bill
DBCC CHECKIDENT ('Bill', RESEED, 0)

UPDATE Customer
SET c_address = 'Tehran, Valiasr St', Phone_number = 9124444444
WHERE customer_id = 1;

UPDATE Foods
SET price = price * 1.10
WHERE category = 'Main course';

DELETE FROM Foods
WHERE food_name = 'Soup';

DELETE FROM Bill
WHERE total_price < 20000;

select COUNT(Foods.food_id)
from Foods
where Foods.category = 'Main course'

select SUM(OrderItems.quantity)
from OrderItems

select AVG(Foods.price) as avg_price , MIN(Foods.price) as min_price , MAX(Foods.price) as max_price
from Foods;

--view 
go
create view starters as
select food_name , food_id , Foods.price
from Foods
where Foods.category = 'starter';
go

select * from starters;

---tamrin 6-----------------------------------------------------------------------------------------------------

--Inner Join
--اطلاعات مشتری هایی که سفارش داشته اند
select   customer_lname , customer_fname , Orderr.order_id
from Customer 
inner join Orderr
on Orderr.customer_id = Customer.customer_id
order by Customer.customer_id;

--Right Join
--سفارشات بیرون بر و غیر بیرون بر 
select Bill.bill_id  , Orderr.table_id , Orderr.courier_id
from Bill
right join Orderr
on Orderr.bill_id = Bill.bill_id

--Left Join 
--تعداد سفارشات غذاها  
select  Foods.food_name , OrderItems.quantity 
from Foods
left join OrderItems
on Foods.food_id = OrderItems.food_id

--Full Join

select Courier.courier_id , Courier.state, order_date
from Courier 
full outer join Orderr
on Orderr.courier_id = Courier.courier_id

go 
--procedure
create procedure get_sum_sale
   	@food_name varchar(20) 
as
begin 
	declare @food_id int;

	select @food_id = Foods.food_id
	from Foods
	where Foods.food_name = @food_name;

	if @food_id is null
	begin
	print 'this food does not exists'
	return;
	end

	
	select sum(OrderItems.quantity) as sum , OrderItems.food_id
	from OrderItems
	inner join Orderr
	on Orderr.orderitem_id = OrderItems.orderitem_id
	where MONTH(Orderr.order_date) = MONTH(GETDATE()) and OrderItems.food_id = @food_id
	group by  OrderItems.food_id;

	
end;
go

exec get_sum_sale 'Kebab';

---tamrin 7------------------------------------------------------------------------------------------------------------

---select into

--1)Customers_Backup
select *
into Customers_Backup
from Customer;

--2)some_columns
select courier_id , state
into Couriers_info
from Courier;

--3)using_join (Couriers and Tables states)
select  Courier.state as courier_state , Courier.courier_id as courier_id , 
Tablee.state as table_state ,Tablee.table_id as table_id
into Couriers_AND_Tables_states
from Orderr
inner join Tablee
on Tablee.table_id = Orderr.table_id
inner join Courier
on Courier.courier_id = Orderr.courier_id;

--4)Empty Table with structure of Bill table 
select *
into Empty_Table
from Bill
where 1=0;

--Upper - Lower - Len Function
select 
customer_id ,
upper (customer_fname +' '+ customer_lname) as FullName_UPPER ,
lower (customer_fname +' '+ customer_lname) as FullName_LOWER ,
len (customer_fname +' '+ customer_lname) as FullName_LEN 
from Customer;
---tamrin 8----------------------------------------------------------------------------------------------------------------------

--And 
select Orderr.order_id as order_id
from Orderr
where Orderr.table_id = 1 and Orderr.customer_id = 1;

--Or
select Foods.food_name
from Foods
where Foods.category = 'starter' or Foods.category = 'Main course'; 

--Between 
select Foods.food_name , Foods.price
from Foods
where Foods.price between 50000 and 180000 ;

--IN (instead of several or )
select customer_id , quantity , food_id
from OrderItems
where quantity in (1,2,5)
order by food_id;

--Like(including)
select courier_fname 
from Courier
where courier_fname like '%hoss%';

--Top
select top 3 customer_fname
from Customer;

--Declare
declare @max_price money ;
select @max_price = max(price)
from Foods;
print 'max price' + cast(@max_price as varchar); 


declare @Restaurant_Name varchar(30);
set @Restaurant_Name = 'dark blue restaurant';

--IF & ELSE
declare @avrage_price decimal(10,2);
select @avrage_price = avg(price)
from Foods;

if @avrage_price > 60000
	print 'prices are too expencive'
else
	print 'prices are ok';

--While
declare @table_count int;
select @table_count = COUNT(table_id)
from Tablee
where Tablee.state = 'free'
while @table_count > 0
begin 
	print  'table is : free';
	set @table_count = @table_count-1;
end;

--Case

select 
	case
		when price > 100000 then 'expensive'
		when price < 100000 and price > 70000 then 'normal'
		when price < 70000 then 'cheap'
	end as prices_describtion
from Foods;

--Exists
if exists(
			select courier_id
			from Courier
			where Courier.state = 'free'

		  )
print 'there is a free Courier';

----------------------------------------------------------------------------------------------------------------
--Trigger
go
create trigger  upadated
on Foods
after update 
as 
begin
print 'the food table is updated.'
end;
go

----------------------------------------------------------------------------------------------------------------
--Index
create index Foods_FoodName
on Foods(food_name);


select *
from Foods
where food_name = 'Pizza'