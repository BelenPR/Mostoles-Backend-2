/*La sintaxis para el manejo de errores se encuentra en la guia oficial 
https://dev.mysql.com/doc/refman/9.7/en/declare-handler.html
y es la siguiente:

DECLARE handler_action HANDLER
	FOR condition_value [, condition_value] ...
statement

handler_action: {
    CONTINUE
  | EXIT
  | UNDO
}

condition_value: {
    mysql_error_code
  | SQLSTATE [VALUE] sqlstate_value
  | condition_name
  | SQLWARNING
  | NOT FOUND
  | SQLEXCEPTION
}
*/

/*EJEMPLO 1. DECLARE CONTINUE HANDLER: maneja el error o la condición (SQLSTATE '23000') que se 
genera cuando se intenta insertar un registro en una tabla, que generaría una clave (PK) duplicada*/

-- Paso 1 creamos una nueva base de datos para trabajar con estos ejemplos
drop database if exists test2;
create database test2;
use test2;

-- Paso 2 creamos una tabla
create table test2.t (s1 int, primary key (s1));

-- Paso 3 manejar el error como veremos en el siguiente ejemplo:
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handlerdemo`()
BEGIN
	declare continue handler for sqlstate '23000' set @x =1;
    
	set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
END$$
DELIMITER ;

CALL `test2`.`handlerdemo`();
select @x;

/*EJERCICIO 1
  Modificar el SP handlerdemo para manejar una condición llamada "registro duplicado"*/
  DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handler_Ej1`()
BEGIN
	-- Declaramos una condición con nombre
    DECLARE registro_duplicado CONDITION FOR SQLSTATE '23000';

    -- Asociamos el handler a la condición
    DECLARE CONTINUE HANDLER FOR registro_duplicado SET @x = 1;
    
	set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
END$$
DELIMITER ;

CALL `test2`.`handler_Ej1`();
select @x;


/*EJEMPLO 2. HANLER EXIT*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handlerdemo_EXIT`()
BEGIN
	declare exit handler for sqlstate '23000' set @x =6;
    
	set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
END$$
DELIMITER ;

-- Eliminamos los registros de la tabla t previamente para comprobar el resultado
truncate table test2.t;
CALL `test2`.`handlerdemo_EXIT`();
select @x;

/*EJERCICIO 2. Modificar el SP anterior para salir sin hacer nada (Es decir, no ejecutar ninguna
  SQL. Mostrar el valor de la variable de sesión @x*/
  DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `handlerdemo_Ej2`()
BEGIN
	declare exit handler for sqlstate '23000' begin end;
    
	set @x = 1;
    insert into test2.t values (1);
    set @x = 2;
    insert into test2.t values (1);
    set @x = 3;
END$$
DELIMITER ;

CALL `test2`.`handlerdemo_Ej2`();
select @x;

