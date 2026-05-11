DELIMITER $$

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_unit_price DECIMAL(18,2);
    DECLARE v_total_money DECIMAL(18,2);

    SELECT stock, price INTO v_current_stock, v_unit_price 
    FROM Medicines 
    WHERE medicine_id = p_medicine_id;

    START TRANSACTION;

    UPDATE Medicines 
    SET stock = stock - p_quantity 
    WHERE medicine_id = p_medicine_id;

    SET v_total_money = v_unit_price * p_quantity;
    UPDATE Patient_Invoices 
    SET total_due = total_due + v_total_money 
    WHERE patient_id = p_patient_id;

    IF v_current_stock < p_quantity THEN
    
        ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE

        COMMIT;
        SET p_message = 'Đã cấp phát thành công';
    END IF;

END $$

DELIMITER ;