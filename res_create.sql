create database Restaurant01;
use Restaurant01;

-- Customer table
create table Customer(
    customer_id int identity(1,1),         -- primary key
    customer_fname varchar(20),        
    customer_lname varchar(20),          
    Phone_number int unique not null,     -- candidate key
    c_address text,                       

    constraint pk_Customer primary key (customer_id)
);


-- Foods table
create table Foods(
    food_id int identity(1,1),            -- primary key
    food_name varchar(20) unique not null, -- alternate/candidate key
    price money,
    category varchar(20),

    constraint pk_Foods primary key(food_id),
    constraint chk_food_category
        check (category in ('starter','Main course','desserts'))
);


-- OrderItems table
create table OrderItems(
    orderitem_id int identity(1,1),       -- primary key
    customer_id int,                      -- foreign key
    food_id int,                          -- foreign key
    quantity int,

    constraint pk_orderitem primary key(orderitem_id),
    constraint fk_orderitem_food foreign key(food_id) references Foods(food_id),
    constraint fk_orderitem_customer foreign key(customer_id) references Customer(customer_id)
);


-- Courier table
create table Courier(
    courier_id int identity(1,1),         -- primary key
    courier_fname varchar(20) not null,
    courier_lname varchar(20),
    state varchar(20),                    -- free or busy

    constraint chk_courier_state
        check (state in ('free','busy')),
    constraint pk_courier primary key(courier_id)
);


-- Tablee (restaurant tables)
create table Tablee(
    table_id int identity(1,1),           -- primary key
    state varchar(30),                    -- free or reserved

    constraint chk_table_state
        check (state in ('free','reserved')),
    constraint pk_tablee primary key(table_id)
);


-- Orderr table
create table Orderr(
    order_id int identity(1,1),           -- primary key
    customer_id int,                      -- foreign key
    courier_id int,                       -- foreign key
    table_id int,                         -- foreign key
    order_date datetime,
    orderitem_id int,                     -- foreign key

    constraint pk_orderr primary key(order_id),
    constraint fk_orderr_customer foreign key(customer_id) references Customer(customer_id),
    constraint fk_orderr_courier foreign key(courier_id) references Courier(courier_id),
    constraint fk_orderr_table foreign key(table_id) references Tablee(table_id),
    constraint fk_orderr_orderitem foreign key(orderitem_id) references OrderItems(orderitem_id)
);


-- Bill table
create table Bill(
    bill_id int identity(1,1),            -- primary key
    order_id int,                         -- foreign key
    total_price money,

    constraint pk_bill primary key(bill_id),
    constraint fk_bill_order foreign key(order_id) references Orderr(order_id)
);