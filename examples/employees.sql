-- create
create table organization (
  orgID integer primary key,
  name text not null
);

CREATE TABLE EMPLOYEE (
  empId INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  organizationId integer,
  foreign key (organizationId) references organization(orgID)
);

-- insert
insert into organization values (1, 'Evo');
insert into organization values  (2, 'Meet');


INSERT INTO EMPLOYEE VALUES (1, 'Clark', 2);
INSERT INTO EMPLOYEE VALUES (2, 'Dave', 2);
INSERT INTO EMPLOYEE VALUES (3, 'Ava', 1);

-- fetch 
SELECT e.name, o.name from organization o
left join EMPLOYEE e on e.organizationId = o.orgID;
