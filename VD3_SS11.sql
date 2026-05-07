USE RikkeiClinicDB;

/* Xác định dữ liệu đầu vào và đầu ra. 
   Đầu vào dùng tham số In , dữ liệu đầu ra dùng out 
*/

/* Đề xuất loại tham số phù hợp để vừa nhận dữ liệu, vừa trả về kết quả tính toán?
 DECIMAL(18,2) phù hợp cho chi phí và số tiền thanh toán
 VARCHAR(20) phù hợp cho loại bệnh nhân
 VARCHAR(100) phù hợp cho thông báo trạng thái trả về
*/
/* Đưa ra giải pháp và các bước thực hiện
Bước 1 : Kiểm tra dữ liệu đầu vào:
Nếu p_total_cost < 0 thì tiền phải thu = 0
=> Thông báo lỗi
Bước 2 : Nếu dữ liệu hợp lệ:
BHYT → trả 20%
VIP → giảm 10%
THUONG → trả 100%
Bước 3 : Gán thông báo: 'Đã tính toán xong'
*/

-- Triển khai mã nguồn theo các bước thực hiện
DELIMITER $$

CREATE PROCEDURE CalculateHospitalFee(
    IN p_total_cost DECIMAL(18,2),
    IN p_patient_type VARCHAR(20),
    OUT p_final_amount DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    -- Kiểm tra chi phí không hợp lệ
    IF p_total_cost < 0 THEN
        SET p_final_amount = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Bệnh nhân BHYT
        IF p_patient_type = 'BHYT' THEN
            SELECT p_total_cost * 0.2
            INTO p_final_amount;

        -- Bệnh nhân VIP
        ELSEIF p_patient_type = 'VIP' THEN
            SELECT p_total_cost * 0.9
            INTO p_final_amount;

        -- Bệnh nhân thường
        ELSEIF p_patient_type = 'THUONG' THEN
            SELECT p_total_cost
            INTO p_final_amount;
        END IF;
        SET p_message = 'Đã tính toán xong';
    END IF;
END $$
DELIMITER ;

-- Kiểm thử: sử dụng 4 câu lệnh để gọi thủ tục với 
-- các dữ liệu để thực hiện kiểm thử cho các trường hợp BHYT, VIP, THUONG 
-- và chặn + thông báo lỗi đúng khi dữ liệu tổng chi phí là âm

CALL CalculateHospitalFee(
    1000000,
    'BHYT',
    @final_amount,
    @message
);
SELECT @final_amount, @message;

CALL CalculateHospitalFee(
    1000000,
    'VIP',
    @final_amount,
    @message
);

SELECT @final_amount, @message;

CALL CalculateHospitalFee(
    1000000,
    'THUONG',
    @final_amount,
    @message
);

SELECT @final_amount, @message;

CALL CalculateHospitalFee(
    -500000,
    'VIP',
    @final_amount,
    @message
);

SELECT @final_amount, @message;