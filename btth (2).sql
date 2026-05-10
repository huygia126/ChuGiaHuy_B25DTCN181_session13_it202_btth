/*
Phần A
1. Thời điểm & sự kiện kích hoạt
Dùng:BEFORE INSERT trên bảng Service_Usages.

Lý do:
Cần kiểm tra ví trước khi lưu dữ liệu
Nếu ví lỗi thì chặn luôn INSERT
Có thể gán actual_price trước khi lưu xuống DB
2. Các biến cần DECLARE
DECLARE v_price DECIMAL(18,2);
DECLARE v_balance DECIMAL(18,2);
DECLARE v_status VARCHAR(20);

Ý nghĩa:
v_price
-> lưu giá dịch vụ
v_balance
-> lưu số dư ví
v_status
-> lưu trạng thái ví
*/

-- phần B
DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN

    DECLARE v_price DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_status VARCHAR(20);

    SELECT price
    INTO v_price
    FROM Services
    WHERE service_id = NEW.service_id;

    SELECT balance, status
    INTO v_balance, v_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;
    
    IF v_status = 'Inactive' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';

    END IF;
    IF v_balance < v_price THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';

    END IF;

    SET NEW.actual_price = v_price;
    UPDATE Wallets
    SET balance = balance - v_price
    WHERE patient_id = NEW.patient_id;
END //
DELIMITER ;

-- kiểm thử
-- Giao dịch hợp lệ
INSERT INTO Service_Usages
(
    patient_id,
    service_id
)
VALUES
(
    1,
    1
);
-- Kiểm tra ví sau khi trừ tiền 
SELECT * FROM Wallets
WHERE patient_id = 1;

-- thẻ bị khóa 
INSERT INTO Service_Usages
(
    patient_id, service_id
)
VALUES
(
    3, 1
);

-- cháy ví
INSERT INTO Service_Usages
(
    patient_id,
    service_id
)
VALUES
(
    2, 1
);








