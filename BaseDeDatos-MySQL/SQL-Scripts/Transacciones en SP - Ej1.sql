drop database if exists cine;
create database cine;
use cine;

create table cuentas (
	id_cuenta int unsigned primary key,
    saldo double
);

create table entradas (
	id_butaca int unsigned primary key,
    nif varchar(9)
);

-- SP comprar_entrada
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `comprar_entrada`(in nif varchar(9), in id_cuenta int, in id_butaca int, out error int)
BEGIN
	declare exit handler for 1264, 1062
    begin
		rollback;
        set error = 1;
	end;
    
    start transaction;

        update cine.cuentas set saldo = (saldo - 5) where cuentas.id_cuenta = id_cuenta;

        if (select saldo from cine.cuentas WHERE cuentas.id_cuenta = id_cuenta) < 0 
			then
				rollback;
				set error = 1;
        else
            insert into cine.entradas values (id_butaca, nif);
			commit;
            set error = 0;
		end if;
END$$
DELIMITER ;

set @error = 0;
CALL `cine`.`comprar_entrada`('012345678', 1, 3, @error);
CALL `cine`.`comprar_entrada`('012345678', 1, 8, @error);
CALL `cine`.`comprar_entrada`('012345678', 2, 3, @error);
CALL `cine`.`comprar_entrada`('012345678', 2, 8, @error);
CALL `cine`.`comprar_entrada`('012345678', 3, 5, @error);

select @error;
SELECT CASE @error
    WHEN 1 THEN 'Error. No se ha podido realizar la venta.'
    when 0 then 'Se efectuó la venta de la entrada'
    END;


/*
1.​ ¿Qué ocurre cuando intentamos comprar una entrada y le pasamos como parámetro
un número de cuenta que no existe en la tabla cuentas?
2.​ ¿Ocurre algún error o podemos comprar la entrada?
*/
/*No ocurre ningún error, nos deja comprar la entrada. Simplemente no hace ningún cambio en la tabla
cuentas, pero añade el registro en la tabla entradas*/


/*
En caso de que exista algún error, ¿cómo podríamos resolverlo?.
*/
/*En caso de no dejar comprar entradas a aquellas personas que no tienen cuenta, la solución sería
la siguiente:*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `comprar_entrada_siendo_usuario`(in nif varchar(9), in id_cuenta int, in id_butaca int, out error int)
BEGIN
	declare exit handler for 1264, 1062
    begin
		rollback;
        set error = 1;
	end;
    
    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1
        FROM cine.cuentas
        WHERE cuentas.id_cuenta = id_cuenta
    ) THEN
        ROLLBACK;
        SET error = 1;

    ELSE
        UPDATE cine.cuentas
        SET saldo = saldo - 5
        WHERE cuentas.id_cuenta = id_cuenta;

        IF (SELECT saldo FROM cine.cuentas
            WHERE cuentas.id_cuenta = id_cuenta) < 0 THEN

            ROLLBACK;
            SET error = 1;

        ELSE
            INSERT INTO cine.entradas
            VALUES (id_butaca, nif);

            COMMIT;
            SET error = 0;

        END IF;
    END IF;
END$$
DELIMITER ;
