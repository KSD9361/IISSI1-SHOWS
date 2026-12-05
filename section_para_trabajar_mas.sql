USE shows_db;


-- Vender entradas ----------------------
DELIMITER //
CREATE OR REPLACE FUNCTION f_get_tickets(p_seat_id INT, p_performance_id INT ) RETURNS DECIMAL(5,2)
READS SQL DATA 
BEGIN 
	RETURN ( 
	SELECT p.price
	FROM seats s 
	JOIN performances pe ON pe.performance_id = p_performance_id
	JOIN shows sh ON sh.show_id = pe.show_id
	JOIN prices p ON p.show_type_id = sh.show_type_id AND p.area_id = s.area_id 
	WHERE s.seat_id = p_seat_id
	);
	
END //

DELIMITER ;
SELECT f_get_tickets(1, 1);

DELIMITER //
CREATE OR REPLACE PROCEDURE f_sell_tickets(
	p_seat_id INT,
	p_performance_id INT,
	p_channel VARCHAR (64) 
	)
BEGIN 
		DECLARE v_price DECIMAL(8,2);
		
		
	
		IF EXISTS (SELECT 1 FROM tickets t WHERE p_seat_id = seat_id 
			AND p_performance_id = t.performance_id ) THEN 
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Seat already sold';
			
		
			
		END IF;
		
		SET  v_price= f_get_tickets(p_seat_id , p_performance_id);
		
		IF v_price IS NULL THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'There are no prices for this area';
		
		END IF;
		
		IF p_channel = 'Invitación' THEN
		   SET v_price = 0;
		END if;
		
	
	INSERT INTO tickets (performance_id, seat_id, purchase_datetime, channel, purchase_price)
	VALUES (p_performance_id, p_seat_id, NOW(), p_channel, v_price)
		;
END //

DELIMITER ;

CALL f_sell_tickets(12, 1, 'Web');         
CALL f_sell_tickets(2, 1, 'Invitación');   
CALL f_sell_tickets(1, 1, 'Web');         


-- ###################################################################

-- Localidades libres ################################################

DELIMITER //

CREATE OR REPLACE FUNCTION f_free_seats(p_performance_id INT) RETURNS INT 
READS SQL DATA 
BEGIN 
	DECLARE v_seats_for_sale INT;
	DECLARE v_seats_sold INT;
	DECLARE v_free_seats INT;
-- does this seat have a price ?
-- a price depends on area and show_type

	SELECT COUNT(*) INTO v_seats_for_sale
		FROM seats s 
		JOIN performances pe ON pe.performance_id = p_performance_id
		JOIN shows sh ON sh.show_id = pe.show_id
		JOIN prices p ON p.show_type_id = sh.show_type_id AND p.area_id = s.area_id 
		WHERE pe.performance_id = p_performance_id
	;
	
	
	
	SELECT COUNT(*) FROM tickets WHERE  performance_id = p_performance_id INTO v_seats_sold;
	
	RETURN v_seats_for_sale - v_seats_sold;
	
END // 
DELIMITER ; 
	
SELECT f_free_seats(1);



SELECT 
	pe.performance_id,
	sh.show_id,
	sh.name,
	f_free_seats(pe.performance_id) AS free_seats 
FROM performances pe
JOIN shows sh ON sh.show_id= pe.show_id 
ORDER BY pe.start_datetime;

-- ###############################################################################

-- Programar representaciones ####################################################


DELIMITER //
CREATE OR REPLACE PROCEDURE p_schedule_performance( 
	IN p_show_id INT,
	IN p_start_datetime DATETIME
	)
BEGIN 

		if EXISTS (SELECT 1 FROM performances WHERE p_show_id = show_id 
		   AND DATE(p_start_datetime)= DATE(start_datetime)) then 
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RN01 breached, the show already has a performance that day';
			
		END if; 
		
		
		INSERT into performances (show_id, start_datetime) 
		VALUES (p_show_id, p_start_datetime);
END //

CREATE OR REPLACE PROCEDURE p_schedule_performances(
	IN p_show_id INT,
	IN p_start_datetime DATETIME,
	IN num_days INT )
BEGIN 
	DECLARE v_day INT DEFAULT 0; -- Otherwise it sets to null and the comparision doesnt run
	
	DECLARE exit handler FOR SQLEXCEPTION 
	begin
		ROLLBACK;
		RESIGNAL;
	END;
	
	START TRANSACTION;
	while v_day < num_days DO 
			call p_schedule_performance(p_show_id, (p_start_datetime + INTERVAL v_day DAY));
		 	SET v_day = v_day + 1;
	END while;
	COMMIT;
	
END //

DELIMITER ;	   


SELECT COUNT(*) FROM performances;
CALL p_schedule_performances(7, '2024-12-01 20:00:00', 3);
SELECT COUNT(*) FROM performances;      

