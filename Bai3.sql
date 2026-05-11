DROP PROCEDURE IF EXISTS DispenseMedicine;

DELIMITER //
CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    INOUT p_status VARCHAR(255) 
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    START TRANSACTION;

    SELECT stock_quantity, price INTO v_stock, v_price 
    FROM Medicines WHERE medicine_id = p_medicine_id;

    IF v_stock < p_quantity THEN
        SET p_status = 'Lỗi: Số lượng tồn kho không đủ';
        ROLLBACK;
    ELSE
        UPDATE Medicines 
        SET stock_quantity = stock_quantity - p_quantity 
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices 
        SET total_due = total_due + (p_quantity * v_price) 
        WHERE patient_id = p_patient_id;
        
        SET p_status = 'Đã cấp phát thành công';
        COMMIT;
    END IF;
END //
DELIMITER ;

SET @message = '';
CALL DispenseMedicine(1, 101, 10, @message);
SELECT @message AS Status_Result; 
-- Hiển thị "Lỗi: Số lượng tồn kho không đủ"