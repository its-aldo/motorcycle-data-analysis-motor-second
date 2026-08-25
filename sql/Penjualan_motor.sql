create DATABASE penjualan_motor;
use penjualan_motor;

#data mentah
create table motor_second_raw(
model varchar(100),
tahun int,
harga int,
transmisi varchar(30),
odometer int,
jenis varchar(30),
pajak int,
kosumsiBBM decimal(10,2),
mesin int
);

describe motor_second_raw;

select * from motor_second_raw;

#data profiling
select count(*) as total_rows from motor_second_raw;

select distinct model from motor_second_raw order by model;

select distinct transmisi from motor_second_raw;

select distinct jenis from motor_second_raw;

#mencari invalid value
select * from motor_second_raw where mesin <= 0 or pajak <= 0;

SET SQL_SAFE_UPDATES = 0;
UPDATE motor_second_raw 
SET 
  mesin = CASE WHEN mesin <= 0 THEN NULL ELSE mesin END,
  pajak = CASE WHEN pajak <= 0 THEN NULL ELSE pajak END
WHERE mesin <= 0 OR pajak <= 0;
SET SQL_SAFE_UPDATES = 1;

#mencari missing values
select * from motor_second_raw where mesin is null or pajak is null;

#membersihkan spasi berlebih
create table motor_second_clean as
select
trim(model) as model,
tahun,
harga,
trim(transmisi) as transmisi,
odometer,
trim(jenis) as jenis,
pajak,	
kosumsiBBM,
mesin
from motor_second_raw;

#menangani missing values

##mengisi nilai yang hilang berdasarkan tipe modelnya
set sql_safe_updates = 0;
update motor_second_clean
set mesin = case
when model = 'Revo' then 110
when model = 'Vario 125' then 125
end
where mesin is null;
set sql_safe_updates = 1;

##mengisi nilai yang hilang berdasarkan rata-rata pajak berdasarkan jenis
set sql_safe_updates = 0;
update motor_second_clean as m
join (
select jenis, ROUND(avg(pajak), 0) as rata_rata_pajak
from motor_second_clean
where pajak is not null
group by jenis
) as subquery on m.jenis = subquery.jenis
set m.pajak = subquery.rata_rata_pajak
where m.pajak is null;
set sql_safe_updates = 1;

#mengecek duplikat
select model, tahun, harga, transmisi, odometer, jenis, pajak, kosumsiBBM, mesin, count(*) as jumlah
from motor_second_clean
group by
model, tahun, harga, transmisi, odometer, jenis, pajak, kosumsiBBM, mesin
having count(*) > 1;
#tidak ada duplikat

#Validasi data
select * from motor_second_clean;
##Validasi tahun
select *
from motor_second_clean
where tahun < 2000 or tahun > 2026;

##validasi harga
select *
from motor_second_clean
where harga <= 0;

##validasi odometer
select *
from motor_second_clean
where odometer <= 0;

##validasi pajak
select *
from motor_second_clean
where pajak <= 0;

##validasi kosumsi bbm
select *
from motor_second_clean
where kosumsiBBM <= 0;

##validasi kosumsi mesin
select *
from motor_second_clean
where mesin <= 0;

#eksplorasi data analisis
##statistik harga
select
min(harga) as harga_terendah,
max(harga) as harga_termahal,
avg(harga) as rata_rata_harga
from motor_second_clean;

##rata-rata harga berdasarkan jenis motor
select
jenis,
count(*) as jumlah,
min(harga) as harga_terendah,
max(harga) as harga_termahal,
avg(harga) as rata_rata_harga
from motor_second_clean
group by jenis
order by rata_rata_harga desc;

##model motor paling banyak
select model, count(*) as jumlah
from motor_second_clean
group by model
order by jumlah desc;

##rata-rata harga berdasarkan transmisi
select transmisi,count(*) as jumlah_motor, ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_clean
group by transmisi
order by rata_rata_harga desc;

##analisis tahun - (rata-rata harga motor)
select tahun, count(*) as jumlah_motor, ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_clean
group by tahun
order by tahun;

##analisis umur motor
select *, 2026 - tahun as umur_motor
from motor_second_clean;

create view motor_second_analis as
select model, tahun, 2026 - tahun as umur_motor, harga, transmisi, odometer, jenis, pajak, kosumsiBBM, mesin
from motor_second_clean;

select * from motor_second_analis;

#analisis rata-rata harga berdasarkan umur motor
select umur_motor, count(*) as jumlah_motor, ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_analis
group by umur_motor
order by umur_motor;
###motor semakin tua semakin murah

#analisis rata-rata harga berdasarkan odometer
select
case
when odometer < 10000 then '< 10k'
when odometer < 30000 then '10k - 30k'
when odometer < 50000 then '30k - 50k'
else '>50k'
end kategori_odometer
, count(*) as jumlah_motor, ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_analis
group by kategori_odometer
order by rata_rata_harga;

#analisis efisiensi BBM
select jenis, ROUND(avg(kosumsiBBM), 2) as rata_rata_kosumsi
from motor_second_analis
group by jenis
order by rata_rata_kosumsi desc;

select model, ROUND(avg(kosumsiBBM), 2) as rata_rata_kosumsi
from motor_second_analis
group by model
order by rata_rata_kosumsi desc;

#analisis kapasitas mesin
select mesin, count(*) as jumlah_motor, ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_analis
group by mesin
order by mesin desc;
#mesin dengan kapasitas lebih besar memiliki harga paling tinggi

#analisis model terbaik
select
model,
count(*) as jumlah_motor,
ROUND(avg(harga), 2) as rata_rata_harga,
ROUND(avg(odometer), 0) as rata_rata_odometer,
ROUND(avg(kosumsiBBM), 2) as rata_rata_kosumsi_BBM
from motor_second_analis
group by model
order by rata_rata_harga desc;

#rangking motor berdasarkan jenis
select
jenis,
model,
harga,
RANK() OVER(partition by jenis order by harga desc) as rangking
from motor_second_analis;

#cari motor terbaik
with rangking_motor as (
select
jenis,
model,
harga,
RANK() OVER(partition by jenis order by harga desc) as rangking
from motor_second_analis
)
select
jenis,
model,
harga
from rangking_motor
where rangking = 1;

select * from motor_second_clean;

#kategori berdasarkan harga
select
model,
harga,
case
when harga < 8000 then 'Murah'
when harga < 15000 then 'Sedang'
else 'Mahal'
end as kategori
from motor_second_clean;

select
case
when harga < 8000 then 'Murah'
when harga < 15000 then 'Sedang'
else 'Mahal'
end as kategori,
count(*) as jumlah_motor
from motor_second_clean
group by kategori;

#KPI
#total motor
select count(*) as jumlah_motor 
from motor_second_clean;

#rata-rata harga
select ROUND(avg(harga), 2) as rata_rata_harga
from motor_second_clean;

#rata-rata odometer
select ROUND(avg(odometer), 0) as rata_rata_odometer
from motor_second_clean;

#rata-rata konsumsi bahan bakar
select ROUND(avg(kosumsiBBM), 2) as rata_rata_kosumsi_BBM
from motor_second_clean;

#model paling umum
select
model,
count(*) as jumlah
from motor_second_clean
group by model
order by jumlah desc
limit 1;

select
model,
count(*) as jumlah_motor,
ROUND(avg(harga), 2) as rata_rata_harga,
ROUND(avg(odometer), 0) as rata_rata_odometer,
ROUND(avg(kosumsiBBM), 2) as rata_rata_kosumsi_BBM
from motor_second_analis
group by model
order by rata_rata_harga,
rata_rata_odometer,
rata_rata_kosumsi_BBM desc;