

-- Итоговая работа

--1. Выведите название самолетов, которые имеют менее 50 посадочных мест?

select a.model, a.aircraft_code, count(s.seat_no)
from aircrafts a 
join seats s on a.aircraft_code = s.aircraft_code
group by a.aircraft_code
having count(s.seat_no) <50

--2. Выведите процентное изменение ежемесячной суммы бронирования билетов, округленной до сотых.

select date_trunc('month', book_date), sum(total_amount),
 round(((sum(total_amount) - lag(sum(total_amount)) over (order by date_trunc('month', book_date))) / lag(sum(total_amount)) over (order by date_trunc('month', book_date))) * 100, 2) as "Процентное изменение"
from bookings 
group by 1 

--3. Выведите названия самолетов не имеющих бизнес - класс. Решение должно быть через функцию array_agg.

select a.model, b.array_agg
from (
select aircraft_code, array_agg(fare_conditions) 
from seats s
group by 1
having 'Business' != all(array_agg(fare_conditions))) as  b
join aircrafts a on a.aircraft_code = b.aircraft_code

--ИЛИ

select a.model, b.array_agg
from (
select aircraft_code, array_agg(fare_conditions) 
from seats s
group by 1
having not 'Business' = any(array_agg(fare_conditions))) as  b
join aircrafts a on a.aircraft_code = b.aircraft_code

--4. Вывести накопительный итог количества мест в самолетах по каждому аэропорту на каждый день, учитывая только те самолеты, которые летали пустыми и только те дни, где из одного аэропорта таких самолетов вылетало более одного.
--В результате должны быть код аэропорта, дата, количество пустых мест в самолете и накопительный итог.







--5. Найдите процентное соотношение перелетов по маршрутам от общего количества перелетов

 select a.airport_name,a1.airport_name, round(count(*) * 100.0 / sum(count(*)) over (), 2) "Процентное соотношение"
 from flights f
 join airports a on f.departure_airport = a.airport_code
 join airports a1 on f.arrival_airport = a1.airport_code
 group by flight_no,a.airport_name,a1.airport_name
 order by "Процентное соотношение" 

--6. Выведите количество пассажиров по каждому коду сотового оператора, если учесть, что код оператора - это три символа после +7

select substring(contact_data ->> 'phone',3,3), count(t.passenger_id) 
from tickets t
group by 1
order by 1

--7.Классифицируйте финансовые обороты (сумма стоимости перелетов) по маршрутам:
-- До 50 млн - low
-- От 50 млн включительно до 150 млн - middle
-- От 150 млн включительно - high

select a.case as "Маршруты", count(a.sum) as "Количество"
from (
select f.flight_no, sum(tf.amount),
  case when sum(amount) < 50000000 then 'low'
       when sum(amount) >= 50000000 and  sum(amount) < 150000000 then 'middle'
       else 'high'
       end 
from flights f 
 join ticket_flights tf using (flight_id)
 group by flight_no) a
group by 1

--8. Вычислите медиану стоимости перелетов, медиану размера бронирования и отношение медианы бронирования к медиане стоимости перелетов, округленной до сотых

select a.median_flight, b.median_booking, round((b.median_booking / a.median_flight)::numeric, 2) as "Отношение"
from (
 select percentile_cont(0.5) within group (order by amount) as median_flight
 from ticket_flights) a,
	 (
 select percentile_cont(0.5) within group (order by total_amount) as median_booking
 from bookings) b
 
 --9. Найдите значение минимальной стоимости полета 1 км для пассажиров. То есть нужно найти расстояние между аэропортами и с учетом стоимости перелетов получить искомый результат
 -- Для поиска расстояния между двумя точками на поверхности Земли используется модуль earthdistance.
 --Для работы модуля earthdistance необходимо предварительно установить модуль cube.
 --Установка модулей происходит через команду: create extension название_модуля.

select 
round(min(tf.amount / (earth_distance(ll_to_earth(dep.latitude, dep.longitude),
ll_to_earth(arr.latitude, arr.longitude)) / 1000.0))::numeric,2) "Мин_стоимость_за_1км"
from flights f
join airports dep on f.departure_airport = dep.airport_code
join airports arr on f.arrival_airport = arr.airport_code
join ticket_flights tf using (flight_id)
where earth_distance(ll_to_earth(dep.latitude, dep.longitude), ll_to_earth(arr.latitude, arr.longitude)) > 0









