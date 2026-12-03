/*Vamos a utilizar el proceso almacenado SP actualizar_columna_edad*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad_con_en_el_marco_de_una_transaction`()
BEGIN
	declare done int default false;
    declare id_alumno int;
    declare fecha_nac date;
    declare años int;
    declare cur1 cursor for select id, fecha_nacimiento from cursores.alumnos;
    
    declare continue handler for not found set done = true;
    declare exit handler for sqlexception, sqlwarning
    begin
		rollback;
	end;
    open cur1;
    
    bucle: loop
		fetch cur1 into id_alumno, fecha_nac;
        if done then
			leave bucle;
		end if;
        start transaction;
        set años = `cursores`.`calcular_edad`(fecha_nac);
        update cursores.alumnos set edad = años where id = id_alumno;
        commit;
    end loop bucle;
    
    close cur1;
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad_con_en_el_marco_de_una_transaction`();
