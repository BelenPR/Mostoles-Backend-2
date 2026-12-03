/*
Modifica la tabla alumnos del ejercicio anterior (Cursores - Ejercicio 1) para añadir una
nueva columna email. Una vez que hemos modificado la tabla necesitamos asignarle una
dirección de correo electrónico de forma automática.
Escriba un procedimiento llamado crear_email que dados los parámetros de entrada:
nombre, apellido1, apellido2 y dominio, cree una dirección de email y la devuelva como
salida.
Procedimiento: crear_email
Entrada:
	nombre (cadena de caracteres)
	apellido1 (cadena de caracteres)
	apellido2 (cadena de caracteres)
	dominio (cadena de caracteres)
Salida:
	email (cadena de caracteres)
devuelva una dirección de correo electrónico con el siguiente formato:
El primer carácter del parámetro nombre.
Los tres primeros caracteres del parámetro apellido1.
Los tres primeros caracteres del parámetro apellido2.
El carácter @.
El dominio pasado como parámetro.
Ahora escriba un procedimiento que permita crear un email para todos los alumnos que ya
existen en la tabla. Para esto será necesario crear un procedimiento llamado
actualizar_columna_email que actualice la columna email de la tabla alumnos. Este
procedimiento hará uso del procedimiento crear_email que hemos creado en el paso
anterior.*/
USE cursores;
ALTER TABLE alumnos ADD COLUMN email VARCHAR(50) UNIQUE;

DROP PROCEDURE IF EXISTS crear_email;
DELIMITER $$
CREATE PROCEDURE crear_email(
	IN nombre VARCHAR(20),
    IN apellido1 VARCHAR(20),
    IN apellido2 VARCHAR(20),
    IN dominio VARCHAR(20),
    OUT email VARCHAR(50)
)
BEGIN
	SET email = LOWER(CONCAT(
			SUBSTRING(nombre, 1, 1),
            SUBSTRING(apellido1, 1, 3),
            IF (apellido2 IS NULL, '', SUBSTRING(apellido2, 1, 3)),
            '@',
            dominio
		));
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS actualizar_columna_email;
DELIMITER $$
CREATE PROCEDURE actualizar_columna_email(IN dominio VARCHAR(20))
BEGIN
	DECLARE done BOOLEAN DEFAULT FALSE;
	DECLARE id_ INT UNSIGNED;
    DECLARE nombre_, apellido1_, apellido2_ VARCHAR(20);
    DECLARE new_email VARCHAR(50);
    DECLARE c CURSOR FOR SELECT id, nombre, apellido1, apellido2 FROM alumnos;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000' BEGIN END;
        
    OPEN c;
      
	REPEAT
		FETCH c INTO id_, nombre_, apellido1_, apellido2_;
		
		IF NOT done THEN
			CALL crear_email(nombre_, apellido1_, apellido2_, dominio, new_email);
			UPDATE alumnos SET email = new_email WHERE id = id_;
		END IF;
	UNTIL done
    END REPEAT;
    
    CLOSE c;
END $$
DELIMITER ;

CALL actualizar_columna_email("cursobackend.com");
TABLE alumnos;
