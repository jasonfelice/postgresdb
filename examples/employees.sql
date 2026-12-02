-- create
create table city (
  id integer primary key,
  name text not null
);

create table organization (
  id integer primary key,
  name text not null,
  city_id integer,
  foreign key (city_id) references city(id)
);

CREATE TABLE EMPLOYEE (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  org_id integer,
  foreign key (org_id) references organization(id)
);

-- insert
insert into city values (1, 'New York');
insert into city values (2, 'Tallin');
insert into city values (3, 'Bejing');
insert into city values (4, 'Tokyo');


insert into organization values (1, 'Evo', 4);
insert into organization values  (2, 'Meet', 1);


INSERT INTO EMPLOYEE VALUES (1, 'Clark', 2);
INSERT INTO EMPLOYEE VALUES (2, 'Dave', 2);
INSERT INTO EMPLOYEE VALUES (3, 'Ava', 1);

-- Get employee, company, and city
SELECT e.name as employee, o.name as company, c.name as city
from organization o
left join EMPLOYEE e on e.org_id = o.id
left join city c on o.city_id = c.id;

-- Get number of employee work in each organization
select o.name as org, count(e.id) as number_of_employees
from organization o
left join employee e on e.org_id = o.id
group by o.name;
