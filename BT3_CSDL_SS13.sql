-- Dung database 
USE RikkeiClinicDB;

-- Tao bang log
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT,
    old_price DECIMAL(10, 2),
    new_price DECIMAL(10, 2),
    change_type VARCHAR(20),
    price_diff DECIMAL(10, 2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tao trigger
DELIMITER //

CREATE TRIGGER Trg_WatchPriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
	-- Tao bien luu su chenh lech gia
    DECLARE v_diff DECIMAL(10, 2);

    -- 1. Chan gia ko hop le
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- 2. Neu gia thay doi
    IF NEW.price <> OLD.price THEN
      -- Tinh toan
        IF NEW.price > OLD.price THEN
            SET v_diff = NEW.price - OLD.price;
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_diff)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', v_diff);
        ELSE
            SET v_diff = OLD.price - NEW.price;
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_diff)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', v_diff);
        END IF;
    END IF;
END //

DELIMITER ;

-- Tao test case
-- 1
UPDATE Medicines SET price = 120000 WHERE medicine_id = 1;
-- 2
UPDATE Medicines SET price = 90000 WHERE medicine_id = 1;
-- 3
UPDATE Medicines SET stock_quantity = 50 WHERE medicine_id = 1;
-- 4
UPDATE Medicines SET price = -5000 WHERE medicine_id = 1;
-- Ktra bang
SELECT * FROM Price_Changes_Log;
