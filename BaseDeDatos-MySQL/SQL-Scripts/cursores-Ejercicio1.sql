drop database if exists cursores;
create database cursores;
use cursores;

create table alumnos (
	id int unsigned primary key,
    nombre varchar(30),
    apellido1 varchar(30),
    apellido2 varchar(30),
    fecha_nacimiento date
);

insert into cursores.alumnos values 
(1, 'Belén', 'Peñas', 'Rodríguez','1995-2-11'),
(2, 'Irene', 'Utrero', 'Delgado','1995-3-20'),
(3, 'Manuel', 'Peñas', 'Rodríguez','2007-3-13'),
(4, 'Pilar', 'Rodríguez', 'Gutierrez','1968-10-11');

alter table alumnos add column edad int;

-- Función calcular_edad
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `calcular_edad`(fecha date) RETURNS int
    NO SQL
BEGIN
	declare edad int;
    set edad = TIMESTAMPDIFF(YEAR, fecha, CURDATE());
RETURN edad;
END$$
DELIMITER ;

select `cursores`.`calcular_edad`('1995-2-11');

-- Procedimiento actualizar_columna_edad
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad`()
BEGIN
	declare done int default false;
    declare id_alumno int;
    declare fecha_nac date;
    declare años int;
    declare cur1 cursor for select id, fecha_nacimiento from cursores.alumnos;
    
    declare continue handler for not found set done = true;
    
    open cur1;
    
    repeat 
		fetch cur1 into id_alumno, fecha_nac;
        if  not done then
			set años = `cursores`.`calcular_edad`(fecha_nac);
			update cursores.alumnos set edad = años where id = id_alumno;
		end if;
	UNTIL done 
    end repeat;
    
    close cur1;
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad`();
