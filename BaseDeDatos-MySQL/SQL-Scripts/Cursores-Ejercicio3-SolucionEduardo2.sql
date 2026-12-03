-- Ejercicio 3
/* :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::: */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_lista_emails_alumnos`()
BEGIN
    select group_concat(email separator ';') `Lista de emails`
    from alumnos;
END$$
DELIMITER ;

CALL `cursores`.`crear_lista_emails_alumnos`();