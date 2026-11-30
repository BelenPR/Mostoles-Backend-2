/*Cada vez que se va a ejcutar una consulta, entra en acción un componente del sistema de gestión
 de base de datos denominado Analizador/optimizador de consulta, que estudia el plan de ejecución
 de la consulta, es decir, lo que tiene que hacer para devolvernos lo que se pide, unas veces con
 solo ir al indice será suficiente, otras habrá que unir tablas, etc. pero en cualquier caso, es
 un tiempo que se pierde o se empleea que puede penalizar el rendimiento del sistema.

Los objetos almacendos son un conjunto de sentencias de SQL que ya se guardan compiladas, es decir,
 en el lenguaje que entiende el motor de base de datos, de forma tal que el Analizador de consultas
 no tiene que pensar como ejecutar esas sentencias porque el plan de ejecución ya está guardado, 
 compilado, conjuntamente con todas las demás sentencias.

Tipos de objetos almacenados:
	1-Funciones
    2-Procedimientos almacenados
    
    3-Triggers(Son creados por los DBA y odiados por los programadores). Realmente las reglas de 
    negocio de la empresa se implementan en los triggers. Un trigger es un código que responde a un
    evento (insertar, borrar, actualizar datos de una o varias tablas, y cuando se alcanza una
    condición concreta) que dispara el código)
*/

/*¿Qué es una función almacenada o función definida por el usuario?
  Es un objeto que se crea con la sentencia "create function" y se invoca, es decir, se llama con una 
  clausula select o dentro de una expresión. Una función puede tener 0 o muchos parámetros de entrada,
  y siempre tiene que devolver un valor asociado al nombre de la función.
*/

/*¿Qué es un Procedimiento Almacenado (Stored Procedure o SP)?
  Es un objeto que se crea con la sentencia "CREATE PROCEDURE" y se invoca con la sentencia "CALL". Un SP
  puede tener cero o muchos parámetros de entrada y cero o muchos valores de salida.
*/

/*CREACIÓN DE OBJETOS ALMACENADOS
Los objetos almacenados se guardan a nivel de la base de datos, no a nivel de tabla*/

/*Creación de nuestro primer SP:
  Listar los productos de una gama concreta*/
use jardineria;
/*DELIMITER: para definir un SP es necesario modificar temporalmente el caracter separador que se utiliza
para delimitar las sentencias de SQL, el punto y coma en este caso. No siempre tiene que ser $$ puede ser
cualquier caracter que no estés usando en el SP*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `listar_productos`(in gama varchar(50))
BEGIN
	select * from producto where gama = gama;
END$$
DELIMITER ;
-- Invocación al procedimiento almacenado SP 'listar_ producto'
set @gamaProducto = "Frutales";
call listar_productos(@gamaProducto);

/*Ejercicio1 26-11-2026: Contar los productos que sean de una gama que se recibe como parámetro y 
devolver el resultado*/
-- Invocar el SP contar_productos
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `contar_productos`(in gama varchar(50), out total int)
BEGIN
	select count(*) into total from producto where producto.gama = gama; 
END$$
DELIMITER ;
-- VARIANTE 2# SE GUARDAR EN EL PARÁMETRO DE SALIDA, "TOTAL" EN ESTE CASO
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `contar_productos_variante2`(in gama varchar(50), out total int)
BEGIN
	select total = (select count(*) from producto where producto.gama = gama); 
END$$
DELIMITER ;
-- VARIANTE 3# LA CLAUSULA INTO SE COLOCA AL FINAL
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `contar_productos_variante3`(in gama varchar(50), out total int)
BEGIN
	select count(*) from producto where producto.gama = gama into total; 
END$$
DELIMITER ;


-- Invocando el PS contar_productos
set @resultado = 0;
call contar_productos(@gamaProducto, @resultado);
-- Invocando variante2
CALL `jardineria`.`contar_productos_variante2`(@gamaProducto, @resultado);
-- Invocando variante3
CALL `jardineria`.`contar_productos_variante3`(@gamaProducto, @resultado);


select @resultado `Total de Productos`;
select concat("El total de productos de la gama ", @gamaProducto, " es igual a ", @resultado) `Total de Productos`;

/*PARÁMETROS DE UN PROCEDIMIENTO ALMACENADO
	
	1- Entrada (IN): Se indica poniendo la palabra IN delante del nombre del parámetro. Los parámetros de
    entrada NO pueden cambiar su valor dentro del procedimiento, es decir, no se pueden modificar. En los
    lenguajes de programación como java, sería equivalente a pasar un parámetro por valor
    2- Salida (OUT): Se indica poniendo la palabra OUT delante del nombre del parámetro. Cuando se invoca 
    el SP empieza con un valor inicial y cuando finaliza la ejecución del SP pueden terminar con un valor 
    diferente. En programación es equivalente a pasar un parámetro por referencia (se pasa la dirección de
    donde está almacenado el valor, en lugar del valor en sí.
    3- Entrada/Salida (INOUT): Es una combinación de los tipos IN y OUT. */
    
/*TIPOS DE VARIABLES EN MYSQL, Y EN SQL EN GENERAL
	1-Variables locales: Se declaran utilizando la palabra reservada DECLARE dentro de un procedimiento
    almacenado (SP), una función, un Trigger, un Cursor, etc. Un ejemplo de sintaxis es:
		DECLARE total INT UNSIGNED DEFAULT 10;
	IMPORTANTE!!! El alcance/ambito/scope de una variable local es el bloque (todo lo que está entre las
    palabras reservadas BEGIN Y END) donde se declara. 
    2-Variables definidas por el usuario en el ambito de la sesión: Se declara precedida del caracter '@'
    y tienen validez/alcance/ambito/scope durante la sesión (cuando finaliza la sesión su valor se pierde)
    3-Variables del sistema: Se utilizan para la configuración de MySQL, y se declaran precedidas de '@@'. 
    No se recomienda utilizar estos caracteres para declarar una variable de sesión. Un ejemplo que hemos 
    utilizado ya para establecer el idioma sería:
		set @@GLOBAL.lc_time_names = 'es_ES';
*/

-- Ejemplo de uso de variable local
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `contar_productos_variante3_con_variable_local`(in gama varchar(50), out total int)
BEGIN
	-- Ejemplo de declaración de una variable local
    declare temporal int unsigned default 0;
	set temporal = (select count(*) from producto where producto.gama = gama);
    
    set total = temporal;
    -- temporal es una variable local que muere tras la ejecución
END$$
DELIMITER ;

/*CREACIÓN DE NUESTRA PRIMERA FUNCIÓN

	La sintaxis de la sentencia CREATE FUNCTION la podemos ver en la documentación oficial 
    https://dev.mysql.com/doc/refman/8.4/en/create-procedure.html
    
    Concretamente: Función que devuelve el total de productos de una gama que se recibe como parámetro
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `contar_productos`(gama varchar(50)) RETURNS int
    DETERMINISTIC
BEGIN
	declare resultado int unsigned default 0;
    set resultado = (select count(*) from pedido p where p.gama = gama);
RETURN resultado;
END$$
DELIMITER ;

/*Para invocar una función NO se utiliza la palabra reservada CALL*/
set @xx = `jardineria`.`contar_productos`("Frutales");

select concat("El resultado de la llamada a la función es: ", @xx);

/*Recordando: una función se puede invocar dentro de una sentencia select y evaluarse en una expresión
también*/
select contar_productos("Ornamentales");
select concat("El total de productos de la gama Ornamentales es ", contar_productos("Ornamentales"));

/*CARACTERÍSTICAS DE LA FUNCIÓN
	Después de la definición del tipo de dato que devuelve la función (RETURNS) tenemos que indicar las
    carasterísticas de la función. Las opciones disponibles son las siguientes:
		1-DETERMINISTIC: Una función es determinista si y solo si devuelve siempre el mismo resultado
        cuando se utilizan los mismos parámetros de entrada.
        2-NOT DETERMINISTIC: Una función es no determinista si no siempre devuelve el mismo resultado
        aunque se utilicen los mismos parámetros de entrada. En muchos sistemas de gestión de base de 
        datos es la característica que se selecciona por defecto si no se establece una característica 
        concreta, pero en MySQL NO, hay que establecer explicitamente una característica para que se
        ejecute.
        3-CONTAINS SQL: Indica que la función contiene sentencias SQL, pero no contiene sentencias de 
        Manipulación de datos (DML o Data Modification Languaje) y también existe el grupo DDL (Data
        Definition Languaje)
        4-NO SQL: Indica que la función no contiene sentencias de SQL
        5-READS SQL DATA: Indica que la función no modifica los datos de la base de datos y que contiene
        sentencias de lectura de datos como la sentencia SELECT
        6-MODIFIES SQL DATA: Indica que la función SÍ puede modificar los datos de las tablas de la base
        de datos, ya que contiene sentencias INSERT, DELETE o UPDATE
        
*/