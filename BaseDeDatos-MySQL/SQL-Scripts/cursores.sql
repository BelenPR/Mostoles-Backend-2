/*Los cursores nos permiten almacenar un conjunto de registros de una o varias tablas relacionadas
en una estructura que podemos ire recorriendo de forma secuencial, es decir, registro a registro
ir realizando operaciones diferentes en dependencia del cumplimiento de determinadas condiciones.

Propiedades de los cursores:
	1- Son Asensitive: el servidor puede o no realizar una copia de la tabla resultante
    2- Read only: son solo de lectura y NO permiten actualizar los registros
    3- Non Scrollable: solamente pueden ser recorridos en una dirección y no podemos saltarnos
    filas. Por lo general, son FORWARD ONLY
    
Operaciones con los cursores:
	1- Declarar el cursor DECLARE: es el primer paso que debemos hacer para trabajar con un cursor.
       La sintaxis es la siguiente:
			DECLARE cursor_name CURSOR FOR select_statement;
	2- Abrir el cursor: una vez declarado hay que abrirlo OPEN. La sintaxis es la siguiente:
			OPEN cursor_name;
	3- FETCH: una vez que el cursor está abierto podemos ir obteniendo cada una de las filas con FETCH.
       La sintaxis es la siguiente:
			FETCH [[NEXT] FROM] cursor_name INTO var_name [, var_name2, ...]
	4- Cuando se está recorriendo un crusor y no quedan más registros 8filaS) por recorrer, se lanza
       el error NOT FOUND, que se corresponde con el valor SQLSTATE '02000'. Por lo cual, cuando estemos
       trabajando con cursores, es necesario declarar un handler para manejar este error. La sintaxis es 
       la siguiente:
       DECLARE CONTINUE HANDLER FOR NOT FOUND ...
	5- CLOSE: cuando hemos terminado de trabajar con un cursor, tenemos que cerrarlo.
*/

/*NUESTRO PRIMER CURSOR
  Va a ir leyendo registros de 2 tablas y va a ir insertando el resultado en una tercera tabla en 
  dependencia del cumplimiento de determinadas condiciones.
  Al procedimiento almacenado SP que contendrá el cursor vamos a llamarlo cursordemo1
*/
-- Paso 1: vamos a crear una nueva base de datos para trabajar con cursores
drop database if exists test_cursores;
create database test_cursores;
use test_cursores;

-- Paso 2: creamos las tablas
create table t1 (
	id int unsigned primary key,
    data varchar(16)
);

create table t2 (
	i int unsigned 
);

create table t3 (
	data varchar(16),
    i int unsigned
);

insert into t1 values (1, 'A'), (2, 'B');

insert into t2 values (10), (20);

-- Paso 3: crear el SP
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursor_demo1`()
BEGIN
	declare done int default false;
    declare a char(16);
    declare b, c int;
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    -- El hanler siguiente es para controlar qué hacer cuando se llegue al final
    -- de los cursores que se genera la condición de error NOT FOUND
    -- Observar que el handler va a continuación de la declaración de los cursores
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    read_loop: loop
		fetch cur1 into b, a;
        fetch cur2 into c;
        /*La condición para salir del bucle consiste en comprobar si se ha llegado o no
        al final de algún cursor, en cuyo caso se generaría la condición NOT FOUND*/
        if done 
			then leave read_loop;
		end if;
        
        if b < c 
			then insert into test_cursores.t3 values (a,b);
		else
			insert into test_cursores.t3 values (a,c);
        end if;
    end loop read_loop;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

CALL `test_cursores`.`cursor_demo1`();
table t3;

/*VAMOS AHORA A HACER EL MISMO EJEMPLO ANTERIOR PERO USANDO EL BUCLE WHILE EN LUGAR DE LOOP*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursor_demo2`()
BEGIN
	declare done int default false;
    declare a char(16);
    declare b, c int;
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    -- El hanler siguiente es para controlar qué hacer cuando se llegue al final
    -- de los cursores que se genera la condición de error NOT FOUND
    -- Observar que el handler va a continuación de la declaración de los cursores
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    WHILE not done do
		fetch cur1 into b, a;
        fetch cur2 into c;
        /*La condición para salir del bucle consiste en comprobar si se ha llegado o no
        al final de algún cursor, en cuyo caso se generaría la condición NOT FOUND*/
        if  not done then
			if b < c 
				then insert into test_cursores.t3 values (a,b);
			else
				insert into test_cursores.t3 values (a,c);
			end if;
		end if;
    end while;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

-- borramos el contenido de la tabla t3 para ver el resultado
truncate table t3;
call cursor_demo2();
table t3;

/*EJERCICIO 1. 1-12-2026
  HACER EL MISMO EJEMPLO ANTERIOR PERO USANDO EL BUCLE UNTIL*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursor_Ej1`()
BEGIN
	declare done int default false;
    declare a char(16);
    declare b, c int;
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    -- El hanler siguiente es para controlar qué hacer cuando se llegue al final
    -- de los cursores que se genera la condición de error NOT FOUND
    -- Observar que el handler va a continuación de la declaración de los cursores
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    repeat 
		fetch cur1 into b, a;
        fetch cur2 into c;
        /*La condición para salir del bucle consiste en comprobar si se ha llegado o no
        al final de algún cursor, en cuyo caso se generaría la condición NOT FOUND*/
        if  not done then
			if b < c 
				then insert into test_cursores.t3 values (a,b);
			else
				insert into test_cursores.t3 values (a,c);
			end if;
		end if;
	UNTIL done 
    end repeat;
    
    close cur1;
    close cur2;
END$$
DELIMITER ;

-- borramos el contenido de la tabla t3 para ver el resultado
truncate table t3;
call cursor_Ej1();
table t3;
