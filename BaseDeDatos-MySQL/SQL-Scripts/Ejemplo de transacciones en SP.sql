drop database if exists transacciones;
create database transacciones;
use transacciones;

drop table if exists t1;
create table t1 (id int not null primary key,
    nombre varchar(45) not null);

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_de_transactions`()
BEGIN
	insert into t1 values (1, "Eliso"), (2, "Elias"), (3, "Julián"), (4, "Belén");
    update t1 set nombre = "Ariel" where id = 3;
    update t1 set id = 1 where id = 2;
END$$
DELIMITER ;

CALL `transacciones`.`ejemplo_de_transactions`();

-- En el marco de una transacción
truncate table t1;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_de_transactions`(out result int)
BEGIN
	
	declare exit handler for sqlexception
    begin
		set result = -1; -- si salta una excepción
        rollback;
    end;
	
    set result = 0; -- todo ok
    
	start transaction;
	insert into t1 values (1, "Eliso"), (2, "Elias"), (3, "Julián"), (4, "Belén");
    update t1 set nombre = "Ariel" where id = 3;
    update t1 set id = 1 where id = 2;
	commit;
END$$
DELIMITER ;

set @result = 0;
CALL `transacciones`.`ejemplo_de_transactions`(@result);

select @result;
SELECT CASE @result
    WHEN -1 THEN 'Error. No se ha podido ejecutar el procedimiento actual.'
    when 0 then 'Todo OK'
    END;
    

/* Cuando el procedimiento almacenado ya devuelve un mensaje */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_de_transactions_2`(out result varchar(45))
BEGIN
	declare exit handler for sqlexception 
    begin
		set result = "Fallo y Rollback";
        rollback;
    end;
    
    set result = "Todo correcto";

	start transaction;
	insert into t1 values (1, "Eliso"), (2, "Elias"), (3, "Julian"), (4, "Belen");
    update t1 set nombre = "Ariel" where id = 3;
    update t1 set id = 1 where id = 2;
	commit;
END$$
DELIMITER ;

set @resultado2 = "";
CALL `transacciones`.`ejemplo_de_transactions_2`(@resultado2);
select @resultado2;

-- Y comprobamos que la tabla t1 esta vacia
table t1;

