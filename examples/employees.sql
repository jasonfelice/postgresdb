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

-- Cities
INSERT INTO city (id, name) VALUES
(1, 'New York'),
(2, 'London'),
(3, 'Berlin'),
(4, 'Tokyo');

-- Organizations
INSERT INTO organization (id, name, city_id) VALUES
(1, 'Google', 1),
(2, 'Microsoft', 1),
(3, 'Amazon', 2),
(4, 'Spotify', 2),
(5, 'SAP', 3),
(6, 'Sony', 4),
(7, 'OpenAI', 1);

-- Employees
INSERT INTO employee (id, name, org_id) VALUES
(1, 'Alice', 1),
(2, 'Bob', 1),
(3, 'Charlie', 2),
(4, 'David', 2),
(5, 'Eve', 3),
(6, 'Frank', 3),
(7, 'Grace', 4),
(8, 'Helen', 5),
(9, 'Ian', 5),
(10, 'Jack', 6),
(11, 'Kate', 7),
(12, 'Leo', 7);

-- Get employee, company, and city
SELECT e.name as employee, o.name as company, c.name as city
from organization o
left join EMPLOYEE e on e.org_id = o.id
left join city c on o.city_id = c.id;

-- Get number of employee work in each organization
select o.name as org, count(distinct e.id) as number_of_employees
from organization o
left join employee e on e.org_id = o.id
group by o.name;

-- Get number of employee from each city
select c.name as city, count(distinct e.id) as number_of_employees
from city c
left join organization o on o.city_id = c.id
left join employee e on o.id = e.org_id
group by c.name;