--1. Obtén los clientes de brasil 
select * from customer where country = 'Brazil'

--2. Obtén los empleados que son agentes de ventas 
select * from employee where title = 'Sales Support Agent'

--3. Obtén las canciones de ‘AC/DC’ 
select * from track where composer = 'AC/DC'

select * from track as t
join album on track.album_id = album.album_id
join artist on album.artist_id = artist.artist_id
where artist.name = 'AC/DC'
--4. Obtén los campos de los clientes que no sean de USA: Nombre completo, ID, País 
select customer_id as id, first_name ||' '|| last_name as nombre_completo, country as pais 
from customer where country != 'USA'

--5. Obtén los empleados que son agentes de ventas: Nombre completo, Dirección (Ciudad, Estado, País) y email 
select last_name ||' '|| first_name as nombre_completo, address ||', '|| city ||', '|| state ||', '|| country as direccion, email 
from employee where title = 'Sales Support Agent'

--6. Obtén una lista con los países no repetidos a los que se han emitido facturas 
select distinct billing_country from invoice
order by billing_country

--7. Obtén una lista con los estados de USA no repetidos de donde son los clientes y cuántos clientes en cada uno. 
select state, count(*) as num_clientes from customer where country = 'USA'
group by state
order by num_clientes desc

--8. Cuántos artículos tiene la factura 37 
select count(*) as numero_p from invoice_line where invoice_id = 37

--9. Cuántas canciones tiene ‘AC/DC’ 
select count(*) as numero_canciones from track 
join album on track.album_id = album.album_id
join artist on album.artist_id = artist.artist_id
where artist.name = 'AC/DC'

--10. Cuántos artículos tiene cada factura 
select invoice_id, sum(quantity) as sumatorio from invoice_line
group by invoice_id
order by sumatorio desc


--11. Cuántas facturas hay de cada país 
select billing_country, count(*) as factura from invoice
group by billing_country
order by factura

--12. Cuántas facturas ha habido en 2009 y 2011 
select extract(year from invoice_date)as anio, count(*) from invoice 
where extract(year from invoice_date) in(2009,2011)
group by anio

--13. Cuántas facturas ha habido entre 2009 y 2011 
select * from invoice where invoice_date >= '2019-01-01' and invoice_date <= '2011-12-31' 

--14. Cuántas clientes hay de España y de Brasil 
select country, count(*) from customer where country in('Brazil', 'Spain')
group by country

--15. Obtén las canciones que su título empieza por ‘You’ 
select * from track where name like 'You%'
 
-- SEGUNDA PARTE: 

-- 1. Facturas de Clientes de Brasil, Nombre del cliente, Id de factura, fecha de la factura y el país de la factura.
SELECT c.first_name || ' ' || c.last_name AS cliente,
       i.invoice_id, i.invoice_date, i.billing_country
FROM customer c
JOIN invoice i ON i.customer_id = c.customer_id
WHERE c.country = 'Brazil'
ORDER BY i.invoice_id;

-- 2. Obtén cada factura asociada a cada agente de ventas con su nombre completo.
SELECT e.first_name || ' ' || e.last_name AS agente,
       i.invoice_id, i.invoice_date, i.total
FROM employee e
JOIN customer c ON c.support_rep_id = e.employee_id
JOIN invoice  i ON i.customer_id    = c.customer_id
ORDER BY i.invoice_id;

-- 3. Obtén el nombre del cliente, el país, el nombre del agente y el total. 
SELECT c.first_name || ' ' || c.last_name AS cliente,
       c.country AS pais,
       e.first_name || ' ' || e.last_name AS agente,
       i.total
FROM customer c
JOIN employee e ON e.employee_id = c.support_rep_id
JOIN invoice  i ON i.customer_id = c.customer_id
ORDER BY i.invoice_id;


-- 4. Obtén cada artículo de la factura con el nombre de la canción. 
SELECT il.invoice_line_id, il.invoice_id,
       t.name AS cancion, il.unit_price, il.quantity
FROM invoice_line il
JOIN track t ON t.track_id = il.track_id
ORDER BY il.invoice_line_id;

-- 5. Muestra todas las canciones con su nombre, formato, álbum y género. 
SELECT t.name   AS cancion,
       mt.name  AS formato,
       al.title AS album,
       g.name   AS genero
FROM track t
LEFT JOIN media_type mt ON mt.media_type_id = t.media_type_id
LEFT JOIN album      al ON al.album_id      = t.album_id
LEFT JOIN genre      g  ON g.genre_id       = t.genre_id
ORDER BY t.track_id;

-- 6. Cuántas canciones hay en cada playlist. 
SELECT p.playlist_id, p.name AS playlist,
       COUNT(pt.track_id) AS num_canciones
FROM playlist p
LEFT JOIN playlist_track pt ON pt.playlist_id = p.playlist_id
GROUP BY p.playlist_id, p.name
ORDER BY num_canciones DESC, p.playlist_id;

-- 7. Cuánto ha vendido cada empleado. 
SELECT e.employee_id,
       e.first_name || ' ' || e.last_name AS agente,
       COUNT(i.invoice_id) AS num_facturas,
       ROUND(SUM(i.total), 2) AS total_vendido
FROM employee e
JOIN customer c ON c.support_rep_id = e.employee_id
JOIN invoice  i ON i.customer_id    = c.customer_id
GROUP BY e.employee_id, agente
ORDER BY total_vendido DESC;

-- 8. ¿Quién ha sido el agente de ventas que más ha vendido en 2009?. 
SELECT e.first_name || ' ' || e.last_name AS agente,
       ROUND(SUM(i.total), 2) AS total_vendido
FROM employee e
JOIN customer c ON c.support_rep_id = e.employee_id
JOIN invoice  i ON i.customer_id    = c.customer_id
WHERE EXTRACT(YEAR FROM i.invoice_date) = 2009
GROUP BY agente
ORDER BY total_vendido DESC
LIMIT 1;

-- 9. ¿Cuáles son los 3 grupos que más han vendido?.
SELECT ar.name AS grupo,
       SUM(il.quantity) AS canciones_vendidas,
       ROUND(SUM(il.unit_price * il.quantity), 2) AS total_vendido
FROM artist ar
JOIN album       al ON al.artist_id = ar.artist_id
JOIN track       t  ON t.album_id   = al.album_id
JOIN invoice_line il ON il.track_id = t.track_id
GROUP BY ar.artist_id, ar.name
ORDER BY total_vendido DESC
LIMIT 3;