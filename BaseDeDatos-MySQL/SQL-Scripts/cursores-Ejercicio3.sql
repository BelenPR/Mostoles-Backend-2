DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_lista_emails_alumnos`(out lista_emails varchar(500))
BEGIN
	declare done int default false;
    declare email_alumno varchar(100);
    declare cur1 cursor for select email from cursores.alumnos;
    
    declare continue handler for not found set done = true;
    
    set lista_emails = '';
    
    open cur1;
    
    repeat
        fetch cur1 into email_alumno;
        
        if not done then
            if email_alumno is NOT NULL and TRIM(email_alumno) <> '' then
                if lista_emails = '' then
                    set lista_emails = email_alumno;
                else
                    set lista_emails = CONCAT(lista_emails, ';', email_alumno);
                end if;
            end if;
        end if;
	until done 
    end repeat;
    
    close cur1;
END$$
DELIMITER ;

set @lista_emails = '';
CALL `cursores`.`crear_lista_emails_alumnos`(@lista_emails);
select @lista_emails;
