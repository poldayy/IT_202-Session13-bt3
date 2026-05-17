
USE RikkeiClinicDB;
-- =============================================
-- TẠO BẢNG LOG
-- =============================================

CREATE TABLE Price_Changes_Log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price   DECIMAL(18,2) NOT NULL,
    new_price   DECIMAL(18,2) NOT NULL,
    status      VARCHAR(10) NOT NULL,   -- 'TĂNG GIÁ' / 'GIẢM GIÁ'
    difference  DECIMAL(18,2) NOT NULL,
    changed_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- TRIGGER RÀO CHẮN
-- =============================================

DELIMITER //
CREATE TRIGGER LogPriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chặn giá âm hoặc bằng 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- Chỉ ghi log khi giá thực sự thay đổi
    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
        ELSE
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END //
DELIMITER ;

-- =============================================
-- KIỂM THỬ
-- =============================================

UPDATE Medicines SET price = 20000 WHERE medicine_id = 1;

UPDATE Medicines SET price = 10000 WHERE medicine_id = 1;

UPDATE Medicines SET stock = 200 WHERE medicine_id = 1;

UPDATE Medicines SET price = -5000 WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log;