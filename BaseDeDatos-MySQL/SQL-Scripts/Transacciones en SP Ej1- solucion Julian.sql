/*
	Transacciones en SP - Ejercicio # 1
    
	Crea una base de datos llamada cine que contenga dos tablas con las siguientes columnas.
	Tabla cuentas:
		● id_cuenta: entero sin signo (clave primaria).
		● saldo: real sin signo.
	Tabla entradas:
		● id_butaca: entero sin signo (clave primaria).
		● nif: cadena de 9 caracteres.
*/
DROP DATABASE IF EXISTS cine;
CREATE DATABASE cine;
USE cine;        

DROP TABLE IF EXISTS cuentas;
CREATE TABLE cuentas(
	`id_cuenta` INT UNSIGNED,
    `saldo` REAL UNSIGNED,
    PRIMARY KEY (`id_cuenta`)
);

DROP TABLE IF EXISTS entradas;
CREATE TABLE entradas(
	`id_butaca` INT UNSIGNED,
    `nif` VARCHAR(9),
    PRIMARY KEY (`id_butaca`)
);

/*
	Una vez creada la base de datos y las tablas deberá crear un procedimiento llamado
	comprar_entrada con las siguientes características.

	El procedimiento recibe 3 parámetros de entrada (nif, id_cuenta, id_butaca) y devolverá
	como salida un parámetro llamado error que tendrá un valor igual a 0 si la compra de la
	entrada se ha podido realizar con éxito y un valor igual a 1 en caso contrario.
	El procedimiento de compra realiza los siguientes pasos:
	1. Inicia una transacción.
	2. Actualiza la columna saldo de la tabla cuentas cobrando 5 euros a la cuenta con el
		id_cuenta adecuado.
	3. Inserta una una fila en la tabla entradas indicando la butaca (id_butaca) que acaba
		de comprar el usuario (nif).
	4. Comprueba si ha ocurrido algún error en las operaciones anteriores. Si no ocurre
		ningún error entonces aplica un COMMIT a la transacción y si ha ocurrido algún
		error aplica un ROLLBACK.
	
    Deberá manejar los siguientes errores que puedan ocurrir durante el proceso.
	ERROR 1264 (Out of range value)
	ERROR 1062 (Duplicate entry for PRIMARY KEY)
    
    Preguntas:
	1. ¿Qué ocurre cuando intentamos comprar una entrada y le pasamos como parámetro
	un número de cuenta que no existe en la tabla cuentas?
    
	2. ¿Ocurre algún error o podemos comprar la entrada?
	En caso de que exista algún error, ¿cómo podríamos resolverlo?.
		Para comprobar el error usamos ROW_COUNT a la hora de actualizar que cuenta el numero de filas. Si el resultado es 0 ponemos el valor de error a 0 y hacemos rollback
		
        IF ROW_COUNT() != 1 THEN
			SET fail = 1;
			ROLLBACK;
		ELSE
			INSERT INTO entradas VALUES (butaca,nif);
			COMMIT;
        END IF;
        
    Procedimiento creado:
    
    DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `comprar_entrada`(IN nif VARCHAR(9),IN id_c INT,IN butaca INT, OUT fail INT)
BEGIN
	
    DECLARE saldo_cuenta REAL;
    DECLARE precio REAL DEFAULT 5;
    DECLARE EXIT HANDLER FOR 1264, 1062
    BEGIN
		
        SET fail = 1;
        ROLLBACK;
    
    END;
	SET fail = 0;
    SET saldo_cuenta = (SELECT saldo FROM cuentas WHERE id_cuenta = id_c);
    
    START TRANSACTION;
		
        UPDATE cuentas SET saldo = saldo_cuenta - precio WHERE cuentas.id_cuenta = id_c;
        IF ROW_COUNT() != 1 THEN
			SET fail = 1;
			ROLLBACK;
		ELSE
			INSERT INTO entradas VALUES (butaca,nif);
			COMMIT;
        END IF;
        
	END$$
	DELIMITER ;


*/
CALL comprar_entrada('12345678A',3,14,@result);

SELECT 
    CASE @result
        WHEN 1 THEN 'No se ha podido ejecutar el SP'
        WHEN 0 THEN 'Todo OK'
    END as `Resultado`; 
