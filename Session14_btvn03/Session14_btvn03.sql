USE session14_btvn01;
/*
Xác định dữ liệu đầu vào và đầu ra. Đề xuất loại tham số phù hợp để vừa nhận dữ liệu, vừa trả về thông báo trạng thái? 
Đưa ra giải pháp (áp dụng kiểm soát giao dịch) và các bước thực hiện. 
Triển khai mã nguồn theo các bước thực hiện.
Kiểm thử: sử dụng 2 câu lệnh gọi truyền dữ liệu để thực hiện kiểm thử cho trường hợp Cấp phát hợp lệ và chặn + thông báo lỗi đúng khi dữ liệu số lượng vượt quá tồn kho.

- Trả lời :
INPUT: em chuyền vào 3 tham số p_patient_id kiểu dữ liệu INT, p_medicine_id kiểu dữ liệu INT, p_stock kiểu dữ liệu INT
OUTPUT: trả về thông báo em dùng OUT message kiểu dữ liệu VARCHAR(225)
- giải pháp 
kiểm soát giao dịch em dùng TRANSACTION 
B1: bắt đầu TRANSACTION
B2: kiểm tra xem số lượng chuyền vô ( phải nhỏ hơn số lượng kho thuốc)
	Nếu mà lớn hơn dùng ROLLBACK để em hủy thao tác 
    Hiện lỗi
B3: thỏa mã B2
- Trừ đi số lượng cấp phát tương ứng trong kho thuốc. tại id mình muốn trừ số lượng kho
- 'Công nợ': Lấy số lượng nhân với đơn giá thuốc và cộng dồn vào tổng công nợ của bệnh nhân. tại id mình muốn thêm công nợ mới vô công nợ cũ.
- commit 
- thông báo thành công
*/
DELIMITER $$
CREATE PROCEDURE dispensing_medication (IN p_patient_id INT, IN p_medicine_id INT, IN p_stock INT, OUT message VARCHAR(225))
BEGIN 
	DECLARE save_price DECIMAL(18,2);
	DECLARE save_stock INT;
    START TRANSACTION;
	-- check số lượng 
	SELECT stock INTO save_stock
	FROM medicines
	WHERE medicine_id = p_medicine_id;
    
	IF save_stock < p_stock THEN 
		ROLLBACK;
        SET message = 'Lỗi: Số lượng tồn kho không đủ';
	ELSE 
	-- 'Kho': Trừ đi số lượng cấp phát tương ứng trong kho thuốc.
	UPDATE medicines
	SET stock = stock - p_stock
	WHERE medicine_id = p_medicine_id;

	-- lấy giá thuốc 
	SELECT price INTO save_price
	FROM medicines
	WHERE medicine_id = p_medicine_id;
	-- 'Công nợ': Lấy số lượng nhân với đơn giá thuốc và cộng dồn vào tổng công nợ của bệnh nhân. 
	UPDATE patient_invoices
	SET total_due = total_due + ( p_stock * save_price )
	WHERE patient_id = p_patient_id;
	COMMIT;
     SET message = 'Đã cấp phát thành công';
	END IF;
END $$ 
DELIMITER ;
-- test
CALL dispensing_medication(1, 1, 2, @msg);
SELECT @msg;

CALL dispensing_medication(1, 1, 1000, @msg);
SELECT @msg;