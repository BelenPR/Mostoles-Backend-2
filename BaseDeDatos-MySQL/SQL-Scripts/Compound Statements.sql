/*
Las sentencias compuestas o Compound Statement se encuentran definidas en la documentación oficial:
https://dev.mysql.com/doc/refman/9.7/en/sql-compound-statements.html

Una instrucción compuesta es un bloque que puede contener otros bloques; declaraciones de variables, 
manejadores de condiciones y cursores; y estructuras de control de flujo como bucles y pruebas 
condicionales.
*/

/*Estructuras de Control (Flow Control Constructs)

	Son sentencias para el control del Flujo de Ejecución de un Script (Conjunto de sentencias de SQL 
    que tienen relación entre ellas)
    
    1-Sentencias Condicionales: como su nombre indican, evalúa una condición, es decir, una expresión
    que tiene que dar como resultado un valor buleano (boolean) verdadero o falso, para que la ejecución
    del script continúe por una vía u otra.
    
		--> IF-THEN-ELSE
				La sintaxis es:
				IF search_condition THEN statement_list
					[ELSEIF search_condition THEN statement_list] ...
					[ELSE statement_list]
				END IF
		--> CASE: es una alternativa a la sentencia IF-THEN-ELSE recomendable cuando hay que 
            evaluar muchas condiciones
				La sintaxis es:
                CASE case_value
					[WHEN when_value THEN statement_list]
					[WHEN when_value THEN statement_list] 
                     ...
					[ELSE statement_list]
				END CASE
                
	2-Sentencias/Intrucciones Repetitivas o bucles. Estas sentencias, como su nombre indica, posibilitan
	ejecutar un grupo de sentencias mientras se cumpla, o hasta que se cumpla una condicion determinada, 
	o se deje de cumplir.
    
		--> LOOP
				La sintaxis es:
                [begin_label:] LOOP
					statement_list
				END LOOP [end_label]
        --> REPEAT: la condición se evalua al final, así que se ejecuta al menos una vez. Es equivalente
            al do while de java
				La sintaxis es:
                [begin_label:] REPEAT
					statement_list
				UNTIL search_condition
				END REPEAT [end_label]
        --> WHILE: La condición se evalúa antes de entrar al bucle por tanto, puede no entrar en él.
                La sintaxis es:
                [begin_label:] WHILE search_condition DO
					statement_list
				END WHILE [end_label]
*/

/*A modo de ejemplo vamos a crear la función SimpleCompare para ejempliciar la sentencia 
condicional if-then-else, la podemos encontrar en la documentación 
https://dev.mysql.com/doc/refman/9.7/en/if.html
Como la función no utiliza sentencias de SQL vamos a crear una base de datos llamada test para 
ejemplificar:
*/
drop database if exists test;
create database test;
use test;

DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `SimpleCompare`(n int, m int) RETURNS varchar(20) CHARSET utf8mb4
    NO SQL
BEGIN
	declare s varchar(20);
	if n > m 
		then set s = '>';
    elseif n = m
		then set s = '=';
	else
		set s = '<';
    end if;
    
    set s = concat(n, ' ', s, ' ', m);
	RETURN s;	
END$$
DELIMITER ;

-- Lllamada a la función
select `test`.`SimpleCompare`(10, 5);

/* Ejemplo CASE
Definir el siguiente SP que muestra un mensaje en relación con el dia de la semana que se recibe por
parámetro

Para este ejemplo usaremos un procedimiento. Podríamos haber creado una función ya que sólamente se devuelve 
un resultado, si fuesemos a devolver más de un resultado, entonces forzosamente tendríamos que utilizar un
procedimiento.
*/
set @dia = "Viernes";
CALL `test`.`case_example`(@dia, @result);

select @result;

/*Ejercico1 27-11-2026: 

Crear una funcion que reciba como parametro un fecha y le extraiga el dia de la semana
y muestre un mensaje en dependencia del dia de la semana en cuestion, es decir, muy 
similar al SP case_example
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `dias_de_la_semana_solucion1`(dia date) RETURNS varchar(50) CHARSET utf8mb4
    DETERMINISTIC
BEGIN
	declare mensaje varchar(50);
    CASE WEEKDAY(dia)
		WHEN 0 THEN set mensaje = 'Hoy es Lunes';
		WHEN 1 THEN set mensaje = 'Hoy es Martes';
		WHEN 2 THEN set mensaje = 'Hoy es Miercoles';
		WHEN 3 THEN set mensaje = 'Hoy es Jueves';
		WHEN 4 THEN set mensaje = 'Hoy es Viernes';
		WHEN 5 THEN set mensaje = 'Hoy es Sabado';
		WHEN 6 THEN set mensaje = 'Hoy es Domingo';
	END CASE;

RETURN mensaje;
END$$
DELIMITER ;

select `test`.`dias_de_la_semana_solucion1`("2026-5-20");

-- Solución de antonio  TRANSFORMARLO DESPUÉS A FUNCIÓN!!!
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `dias_de_la_semana_solucion2`(fecha varchar(20)) 
RETURNS varchar(100) CHARSET utf8mb4
    DETERMINISTIC
BEGIN
	declare dia varchar(50) default " ";
    declare idioma_actual varchar(20);
    SET idioma_actual = (select @@lc_time_names);
    set @@lc_time_names = 'es_ES';
    set dia = DAYNAME(fecha);
    case dia
		when "Lunes" then set diaSemana = "Hoy es Lunes";
        when "Martes" then set diaSemana = "Hoy es Martes";
        when "Miercoles" then set diaSemana = "Hoy es Miercoles";
        when "Jueves" then set diaSemana = "Hoy es Juernes, los nuevos viernes";
        when "Viernes" then set diaSemana = "Hoy es Viernes y el cuerpo lo sabe";
        else set diaSemana = "Es fin de semana";
	end case;
    set @@lc_time_names = idioma_actual;

RETURN diaSemana;
END$$
DELIMITER ;

select `test`.`dias_de_la_semana_solucion2`("2026-5-20");


/*EJEMPLO LOOP
  Crear un SP que incremente el valor de unparámetro de entrada hasta que se alcance el valor 10
*/

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `doiterate`(p1 int)
BEGIN
	/*En este caso ejemplificamos la sintaxis usando etiquetas (label1) 
    aunque éstas no son necesarias*/
	label1: loop
		set p1 =p1 + 1;
        if p1 < 10 then
			iterate label1;
		end if;
        leave label1;
    end loop label1;
    set @xxx = p1;
END$$
DELIMITER ;

set @p11 = 2;
CALL `test`.`doiterate`(@p11);

/*Aquí podemos acceder a la variable xxx ya que no es una variable local que esté limitada 
a dentro del bucle es una variable de sesión (se mantiene activa hasta el fin de la conexión
y se puede acceder a ella dentro de la conexión*/
select @xxx;

/*Otro ejemplo del LOOP
  Crear un SP que incremente el valor de un contador hasta que se alcance un valor tope que
  también se recibe como parámetro. La suma  */
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_loop`(in tope int, out suma int)
BEGIN
	declare contador int default 0;
    set contador = 1;
    set suma = 0;
	bucle: loop
		if contador > tope 
			then leave bucle;
		end if;
        -- Concepto de acumulador
        set suma = suma + contador;
        set contador = contador + 1;
    end loop bucle;
END$$
DELIMITER ;

set @tope = 20;
CALL `test`.`ejemplo_bucle_loop`(@tope, @suma);
select @suma;

/*EJEMPLO DE REPEAT
  Vamos a hacer el mismo ejemplo anterior pero con repeat en vez de loop
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_repeat`(in tope int, out suma int)
BEGIN
	set suma = 0;
	repeat
		set suma = suma +1;
	until suma >= tope
    end repeat;
END$$
DELIMITER ;

set @tope = 5;
CALL `test`.`ejemplo_bucle_repeat`(@tope, @resultado);
select @resultado;


/*EJEMPLO DE WHILE
  Haremos el mismo ejemplo anterior*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_while`(in tope int, out suma int)
BEGIN
    set suma = 0;
    
    while suma <= tope do
    set suma = suma + 1;
    end while;
END$$
DELIMITER ;

set @tope = 8;
CALL `test`.`ejemplo_bucle_while`(@tope, @resultado);
select @resultado;






