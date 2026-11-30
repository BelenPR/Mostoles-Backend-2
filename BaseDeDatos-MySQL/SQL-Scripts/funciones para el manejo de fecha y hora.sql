/*En la documentación oficial de MySQL 9.7 https://dev.mysql.com/doc/refman/9.7/en/date-and-time-functions.html
 * 
 * Utilizaremos la base de datos jardinería
 */
use jardineria;

-- Para recuperar la fecha actual con formato canonico (año-mes-dia)
select CURDATE(); 

-- Sumar 31 días a la fecha actual
select DATE_ADD(CURDATE(), INTERVAL 31 DAY);

-- Recuperar el nombre del día de hoy
select DAYNAME(CURDATE());

-- Para poder mostrar el nombre de los días de la semana y los meses del año en un idioma concreto:
-- Primero recuperamos el valor de la variable que nos permite establecer el idioma
select @@lc_time_names;
-- En segundo lugar, para establecer el idioma a español de España:
set @@lc_time_names = 'es_ES';

/*Utilizando la base de datos jardinería, recuperar los pedidos quqe se han efectuado en los 
 *últimos 5 días del mes (del mes en que se ha hecho el pedido)*/
use jardineria;
-- Solución 1, considerando la fecha_pedido de la tabla pedido:
select * from pedido where fecha_pedido >= DATE_SUB(last_day(fecha_pedido), INTERVAL 5 day);
-- Solución 2, utilizando el operador between
select * from pedido where fecha_pedido BETWEEN DATE_SUB(last_day(fecha_pedido), INTERVAL 5 day) and last_day(fecha_pedido);
-- Solución 3, utilizando datediff()
select * from pedido where DATEDIFF(last_day(fecha_pedido), fecha_pedido) <= 5; 




