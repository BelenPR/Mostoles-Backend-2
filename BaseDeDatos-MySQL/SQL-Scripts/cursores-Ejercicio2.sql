alter table alumnos add column email varchar(100);

-- Procedimiento crear_email
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_email`(
    IN nombre VARCHAR(30),
    IN apellido1 VARCHAR(30),
    IN apellido2 VARCHAR(30),
    IN dominio VARCHAR(30),
    OUT email VARCHAR(100)
)
BEGIN
    SET email = LOWER(CONCAT(
        LEFT(nombre, 1),
        LEFT(apellido1, 3),
        IFNULL(LEFT(apellido2, 3), ''),
        '@',
        dominio
    ));
END$$
DELIMITER ;

set @email = '';
CALL `cursores`.`crear_email`('Belén', 'Peñas', 'Rodríguez', 'gmail.com', @email);
select @email;

-- Procedimiento actualizar_columna_email
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_email`(in dominio varchar(30))
BEGIN
	declare done int default false;
    declare id_alumno int;
    declare nombre_alumno varchar(30);
    declare apellido1_alumno varchar(30);
    declare apellido2_alumno varchar(30);
    declare email_alumno varchar(100);
    declare cur1 cursor for select id, nombre, apellido1, apellido2 from cursores.alumnos;
    
    declare continue handler for not found set done = true;

    open cur1;
    
    repeat 
		fetch cur1 into id_alumno, nombre_alumno, apellido1_alumno, apellido2_alumno ;
        if  not done then

			CALL `cursores`.`crear_email`(nombre_alumno, apellido1_alumno, apellido2_alumno, dominio, email_alumno);
			update cursores.alumnos set email = email_alumno where id = id_alumno;

		end if;
	UNTIL done 
    end repeat;
    
    close cur1;
END$$
DELIMITER ;

set @dominio = 'gmail.com';
CALL `cursores`.`actualizar_columna_email`(@dominio);
