CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status VARCHAR(20),
    price_diff DECIMAL(10,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Tạo Trigger
DELIMITER //
CREATE TRIGGER LogMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chặn nếu giá mới không hợp lệ
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ!';
    END IF;
    IF NEW.price != OLD.price THEN
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_diff)
            VALUES (NEW.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
        ELSE
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_diff)
            VALUES (NEW.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END //
DELIMITER ;

-- kiểm thử
-- Giả sử thuốc ID 1 đang có giá 100
UPDATE Medicines SET price = 120 WHERE medicine_id = 1; -- Tăng giá hợp lệ 
UPDATE Medicines SET price = 80 WHERE medicine_id = 1;  -- Giảm giá hợp lệ 
UPDATE Medicines SET stock = 50 WHERE medicine_id = 1;  -- Cập nhật tồn kho
UPDATE Medicines SET price = -5000 WHERE medicine_id = 1; -- Bị chặn, báo lỗi