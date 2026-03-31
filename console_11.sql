create  database hospital_db;
create table  patients (
    patient_id serial primary key  ,
    full_name varchar(100) ,
    phone varchar(50) ,
    symptoms text[]
);
create table doctors (
    doctor_id serial primary key ,
    full_name varchar(100) ,
    department varchar(50)
);
create table appointments (
    appointment_id serial primary key  ,
    patient_id int references  patients(patient_id) ,
    doctor_id int references  doctors(doctor_id) ,
    appointment_date date ,
    diagnosis varchar(200) ,
    fee numeric(18,2)
);
INSERT INTO patients (full_name, patient_id, phone) VALUES
                 ('Nguyễn Văn A', 25, '09094578'),
                 ('Trần Thị B', 30, '098586985'),
                 ('Lê Văn C', 40, '0856734738'),
                 ('Phạm Thị D', 35, '0654635385'),
                 ('Hoàng Văn E', 28, '095746352');
INSERT INTO doctors (doctor_id, department) VALUES
                 ('Bác sĩ Minh', 'Tim mạch'),
                 ('Bác sĩ Lan', 'Da liễu'),
                 ('Bác sĩ Hùng', 'Nhi khoa'),
                 ('Bác sĩ Hoa', 'Thần kinh'),
                 ('Bác sĩ Nam', 'Xương khớp');
INSERT INTO appointments (patient_id, doctor_id, appointment_date) VALUES
                 (1, 1, '2024-01-10'),
                 (2, 2, '2024-01-11'),
                 (3, 3, '2024-01-12'),
                 (4, 4, '2024-01-13'),
                 (5, 5, '2024-01-14'),
                 (1, 2, '2024-01-15'),
                 (2, 3, '2024-01-16'),
                 (3, 4, '2024-01-17'),
                 (4, 5, '2024-01-18'),
                 (5, 1, '2024-01-19');
ALTER TABLE patients ADD COLUMN city VARCHAR(50);
UPDATE patients SET city = 'Hà Nội' WHERE patient_id IN (1,3);
UPDATE patients SET city = 'Hồ Chí Minh' WHERE patient_id IN (2,4);
UPDATE patients SET city = 'Đà Nẵng' WHERE patient_id = 5;
ALTER TABLE appointments ADD COLUMN fee NUMERIC(10,2);
UPDATE appointments SET fee = 200000 WHERE appointment_id = 1;
UPDATE appointments SET fee = 300000 WHERE appointment_id = 2;
UPDATE appointments SET fee = 150000 WHERE appointment_id = 3;
UPDATE appointments SET fee = 250000 WHERE appointment_id = 4;
UPDATE appointments SET fee = 180000 WHERE appointment_id = 5;
UPDATE appointments SET fee = 220000 WHERE appointment_id = 6;
UPDATE appointments SET fee = 270000 WHERE appointment_id = 7;
UPDATE appointments SET fee = 190000 WHERE appointment_id = 8;
UPDATE appointments SET fee = 210000 WHERE appointment_id = 9;
UPDATE appointments SET fee = 230000 WHERE appointment_id = 10;
--Tạo Index để tăng tốc truy vấn
--b-tree
create  index phone_idex
on patients (phone);
--hash
create index city_index
on patients using hash (city);
--gin tìm bẹnh nhân theo từ khoá trong mảng sympoms
CREATE INDEX idx_symptoms_gin
    ON patients USING GIN (symptoms);
--GiST: tìm cuộc hẹn theo khoảng phí (fee)GiST: tìm cuộc hẹn theo khoảng phí (fee)
create extension btree_gist
create index fee_index on appointments using gist(fee);
--Tạo Clustered Index trên bảng appointments theo ngày khám
create index appointment_date_index on appointments(appointment_date);
cluster appointments using appointment_date_index;
/*
 Thực hiện các truy vấn trên View:
Tìm top 3 bệnh nhân có tổng phí khám cao nhất
Tính tổng số lượt khám theo bác sĩ
 */
create  view vw_patient_top3
as
    select p.patient_id,p.full_name,p.phone, sum(a.fee) as "total_fee"
        from patients p join appointments a on p.patient_id = a.patient_id
        group by p.patient_id,p.full_name,p.phone
limit 3;
create view vw_doctor
as
    select a.doctor_id, count(a.appointment_id) as "cnt_appointments"
        from appointments a
group by a.doctor_id;
--Tạo View có thể cập nhật để thay đổi city của bệnh nhân:
create view vw_patient_city
as
select p.patient_id, p.full_name, p.city
from patients p
where p.city in ('Hà Nội', 'Đà Nẵng')
with check option ;
