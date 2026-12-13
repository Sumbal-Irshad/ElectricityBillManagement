USE ElectricityBillDB;
GO

SELECT * FROM sys.views;

-- 1. CUSTOMER TABLE
CREATE TABLE CUSTOMER1
(
    cnid VARCHAR(20) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(100) NOT NULL,
    gender VARCHAR(10)
);
GO

-- 2. METER TABLE
CREATE TABLE METER2
(
    meter_id INT IDENTITY(1,1) PRIMARY KEY,
    serial_number VARCHAR(50) UNIQUE NOT NULL,
    Type VARCHAR(20),
    installation_date DATE,
    consumer_id VARCHAR(20) NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',

    FOREIGN KEY (consumer_id)
    REFERENCES CUSTOMER1(cnid)
);
GO

-- 3. ACCOUNT TABLE
CREATE TABLE ACCOUNT3
(
    account_id INT IDENTITY(1,1) PRIMARY KEY,
    balance DECIMAL(10,2) DEFAULT 0,
    open_date DATE,
    consumer_id VARCHAR(20) NOT NULL UNIQUE,

    FOREIGN KEY (consumer_id)
    REFERENCES CUSTOMER1(cnid)
);
GO

-- 4. BILLING ADDRESS TABLE
CREATE TABLE BILLING_ADDRESS4
(
    billing_address_id INT IDENTITY(1,1) PRIMARY KEY,
    consumer_id VARCHAR(20) NOT NULL,
    billing_address VARCHAR(150) NOT NULL,

    FOREIGN KEY (consumer_id)
    REFERENCES CUSTOMER1(cnid)
);
GO

-- 5. CONSUMPTION HISTORY TABLE
CREATE TABLE CONSUMPTION_HISTORY5
(
    consumption_history_id INT IDENTITY(1,1) PRIMARY KEY,
    meter_id INT NOT NULL,
    reading_date DATE NOT NULL,
    previous_reading DECIMAL(10,2) NOT NULL,
    current_reading DECIMAL(10,2) NOT NULL,
    total_units AS (current_reading - previous_reading),

    FOREIGN KEY (meter_id)
    REFERENCES METER2(meter_id),

    CHECK (current_reading >= previous_reading)
);
GO

-- 6. BILL TABLE
CREATE TABLE BILL6
(
    bill_id INT IDENTITY(1,1) PRIMARY KEY,
    amount DECIMAL(10,2) NOT NULL,
    bill_month DATE NOT NULL,
    meter_reading DECIMAL(10,2),
    consumer_id VARCHAR(20) NOT NULL,
    total_units DECIMAL(10,2) NOT NULL,
    payment_due_date DATE NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'Unpaid',

    FOREIGN KEY (consumer_id)
    REFERENCES CUSTOMER1(cnid),

    CHECK (amount >= 0),
    CHECK (total_units >= 0),
    CHECK (payment_status IN ('Paid', 'Unpaid'))
);
GO

-- 7. TARIFF TABLE
CREATE TABLE TARIFF7
(
    tariff_id INT IDENTITY(1,1) PRIMARY KEY,
    category VARCHAR(20) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    service_charges DECIMAL(10,2) DEFAULT 0,

    CHECK (unit_cost >= 0),
    CHECK (service_charges >= 0)
);
GO

-- 8. MAINTENANCE LOG TABLE
CREATE TABLE MAINTENANCE_LOG8
(
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    meter_id INT NOT NULL,
    findings VARCHAR(200),
    date DATE NOT NULL,

    FOREIGN KEY (meter_id)
    REFERENCES METER2(meter_id)
);
GO

-- 9. PAYMENT TABLE
CREATE TABLE PAYMENT9
(
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    bill_id INT NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    Easypaisa VARCHAR(50),
    Transaction_ID VARCHAR(50) UNIQUE,
    payment_date DATE DEFAULT GETDATE(),

    FOREIGN KEY (bill_id)
    REFERENCES BILL6(bill_id)
);
GO

-- 10. RECEIPT TABLE
CREATE TABLE RECEIPT10
(
    receipt_id INT IDENTITY(1,1) PRIMARY KEY,
    payment_id INT NOT NULL UNIQUE,
    Receipt VARCHAR(50),
    transaction_log VARCHAR(100),

    FOREIGN KEY (payment_id)
    REFERENCES PAYMENT9(payment_id)
);
GO


-- CUSTOMER
INSERT INTO CUSTOMER1
VALUES
('35201-1234567-1','Ali Khan','03001234567','Rawalakot','Male'),
('35201-7654321-2','Sara Ahmed','03007654321','Rawalpindi','Female');
GO

-- METER
INSERT INTO METER2
(serial_number,Type,installation_date,consumer_id,status)
VALUES
('MTR001','1-Phase','2025-01-10','35201-1234567-1','Active'),
('MTR002','3-Phase','2025-02-10','35201-7654321-2','Active');
GO

-- ACCOUNT
INSERT INTO ACCOUNT3
(balance,open_date,consumer_id)
VALUES
(5000,'2025-01-10','35201-1234567-1'),
(3000,'2025-02-10','35201-7654321-2');
GO

-- BILLING ADDRESS
INSERT INTO BILLING_ADDRESS4
(consumer_id,billing_address)
VALUES
('35201-1234567-1','Rawalakot'),
('35201-7654321-2','Rawalpindi');
GO

-- CONSUMPTION HISTORY
INSERT INTO CONSUMPTION_HISTORY5
(meter_id,reading_date,previous_reading,current_reading)
VALUES
(1,'2026-09-01',1150,1250),
(2,'2026-09-01',2000,2180);
GO

-- BILL
INSERT INTO BILL6
(amount,bill_month,meter_reading,consumer_id,
total_units,payment_due_date)
VALUES
(5200,'2026-09-01',1250,'35201-1234567-1',100,'2026-09-20'),
(9200,'2026-09-01',2180,'35201-7654321-2',180,'2026-09-25');
GO

-- TARIFF
INSERT INTO TARIFF7
(category,unit_cost,service_charges)
VALUES
('Residential',50,200),
('Commercial',60,300);
GO

-- MAINTENANCE LOG
INSERT INTO MAINTENANCE_LOG8
(meter_id,findings,date)
VALUES
(1,'Meter checked successfully','2026-09-05');
GO

-- PAYMENT
INSERT INTO PAYMENT9
(bill_id,payment_method,Easypaisa,Transaction_ID)
VALUES
(1,'Easypaisa','03001234567','TXN001');
GO

-- RECEIPT
INSERT INTO RECEIPT10
(payment_id,Receipt,transaction_log)
VALUES
(1,'REC001','Payment received successfully');
GO

-- CHECK ALL TABLES
SELECT * FROM CUSTOMER1;
SELECT * FROM METER2;
SELECT * FROM ACCOUNT3;
SELECT * FROM BILLING_ADDRESS4;
SELECT * FROM CONSUMPTION_HISTORY5;
SELECT * FROM BILL6;
SELECT * FROM TARIFF7;
SELECT * FROM MAINTENANCE_LOG8;
SELECT * FROM PAYMENT9;
SELECT * FROM RECEIPT10;
GO

-------------------------------------  TRIGGERS ----------------------------------

-- 1. CUSTOMER INSERT TRIGGER
CREATE OR ALTER TRIGGER trg_Customer_Insert
ON CUSTOMER1
AFTER INSERT
AS
BEGIN
    PRINT 'New customer inserted successfully';
END;
GO

-- 2. CUSTOMER UPDATE TRIGGER
CREATE OR ALTER TRIGGER trg_Customer_Update
ON CUSTOMER1
AFTER UPDATE
AS
BEGIN
    PRINT 'Customer information updated successfully';
END;
GO

-- 3. PREVENT CUSTOMER DELETE
CREATE OR ALTER TRIGGER trg_Prevent_Customer_Delete
ON CUSTOMER1
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1 FROM deleted d
        JOIN METER2 m ON d.cnid = m.consumer_id
    )
    OR EXISTS
    (
        SELECT 1 FROM deleted d
        JOIN BILL6 b ON d.cnid = b.consumer_id
    )
    BEGIN
        PRINT 'Customer with meter or bill records cannot be deleted';
        RETURN;
    END;

    DELETE c
    FROM CUSTOMER1 c
    JOIN deleted d ON c.cnid = d.cnid;

    PRINT 'Customer deleted successfully';
END;
GO

-- 4. BILL INSERT TRIGGER
CREATE OR ALTER TRIGGER trg_Bill_Insert
ON BILL6
AFTER INSERT
AS
BEGIN
    PRINT 'New electricity bill generated';
END;
GO

-- 5. PAYMENT UPDATE TRIGGER
CREATE OR ALTER TRIGGER trg_Payment_Update
ON BILL6
AFTER UPDATE
AS
BEGIN
    IF UPDATE(payment_status)
    BEGIN
        PRINT 'Bill payment status changed';
    END;
END;
GO

---------------------------------- PROCEDURE -----------------------------

-- 1. ADD CUSTOMER
CREATE OR ALTER PROCEDURE usp_AddCustomer
    @cnid VARCHAR(20),
    @name VARCHAR(50),
    @phone VARCHAR(20),
    @address VARCHAR(100),
    @gender VARCHAR(10)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM CUSTOMER1 WHERE cnid = @cnid)
    BEGIN
        PRINT 'Customer already exists';
        RETURN;
    END;

    INSERT INTO CUSTOMER1
    VALUES (@cnid, @name, @phone, @address, @gender);
END;
GO

-- 2. UPDATE CUSTOMER
CREATE OR ALTER PROCEDURE usp_UpdateCustomer
    @cnid VARCHAR(20),
    @phone VARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM CUSTOMER1 WHERE cnid = @cnid)
    BEGIN
        PRINT 'Customer not found';
        RETURN;
    END;

    UPDATE CUSTOMER1
    SET phone = @phone
    WHERE cnid = @cnid;
END;
GO

-- 3. DELETE CUSTOMER
CREATE OR ALTER PROCEDURE usp_DeleteCustomer
    @cnid VARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM CUSTOMER1 WHERE cnid = @cnid)
    BEGIN
        PRINT 'Customer not found';
        RETURN;
    END;

    DELETE FROM CUSTOMER1
    WHERE cnid = @cnid;
END;
GO

-- 4. GENERATE BILL
CREATE OR ALTER PROCEDURE usp_GenerateBill
    @amount DECIMAL(10,2),
    @bill_month DATE,
    @meter_reading DECIMAL(10,2),
    @consumer_id VARCHAR(20),
    @total_units DECIMAL(10,2),
    @payment_due_date DATE
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM CUSTOMER1 WHERE cnid = @consumer_id)
    BEGIN
        PRINT 'Customer not found';
        RETURN;
    END;

    INSERT INTO BILL6
    (amount, bill_month, meter_reading, consumer_id,
     total_units, payment_due_date)
    VALUES
    (@amount, @bill_month, @meter_reading, @consumer_id,
     @total_units, @payment_due_date);

    PRINT 'Bill generated successfully';
END;
GO

-- 5. GET CUSTOMER BILLS
CREATE OR ALTER PROCEDURE usp_GetCustomerBills
    @consumer_id VARCHAR(20)
AS
BEGIN
    SELECT * FROM BILL6
    WHERE consumer_id = @consumer_id;
END;
GO

-- 6. GET UNPAID BILLS
CREATE OR ALTER PROCEDURE usp_GetUnpaidBills
AS
BEGIN
    SELECT * FROM BILL6
    WHERE payment_status = 'Unpaid';
END;
GO

-- 7. MARK BILL AS PAID
CREATE OR ALTER PROCEDURE usp_MarkBillPaid
    @bill_id INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM BILL6 WHERE bill_id = @bill_id)
    BEGIN
        PRINT 'Bill not found';
        RETURN;
    END;

    UPDATE BILL6
    SET payment_status = 'Paid'
    WHERE bill_id = @bill_id;
END;
GO

-- 8. UPDATE BILL DUE DATE
CREATE OR ALTER PROCEDURE usp_UpdateBillDueDate
    @bill_id INT,
    @new_date DATE
AS
BEGIN
    UPDATE BILL6
    SET payment_due_date = @new_date
    WHERE bill_id = @bill_id;
END;
GO

-- 9. GET CUSTOMER DETAILS
CREATE OR ALTER PROCEDURE usp_GetCustomerDetails
    @cnid VARCHAR(20)
AS
BEGIN
    SELECT * FROM CUSTOMER1
    WHERE cnid = @cnid;
END;
GO

-- 10. GET MONTHLY REPORT
CREATE OR ALTER PROCEDURE usp_GetMonthlyReport
    @bill_month DATE
AS
BEGIN
    SELECT *
    FROM BILL6
    WHERE YEAR(bill_month) = YEAR(@bill_month)
      AND MONTH(bill_month) = MONTH(@bill_month);
END;
GO

--------------------------------  FUNCTIONs ----------------------------
--1:
CREATE  FUNCTION fn_CalculateBillAmount
(
    @units DECIMAL(10,2),
    @tariff_id INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @amount DECIMAL(10,2);

    SELECT @amount = (@units * unit_cost) + service_charges
    FROM TARIFF7
    WHERE tariff_id = @tariff_id;

    RETURN ISNULL(@amount, 0);
END;
GO

-- 2:
CREATE  FUNCTION fn_CustomerUnpaidAmount
(
    @cnid VARCHAR(20)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @amount DECIMAL(10,2);

    SELECT @amount = SUM(amount)
    FROM BILL6
    WHERE consumer_id = @cnid
    AND payment_status = 'Unpaid';

    RETURN ISNULL(@amount, 0);
END;
GO

-- 3:
CREATE  FUNCTION fn_CustomerTotalUnits
(
    @cnid VARCHAR(20)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @units DECIMAL(10,2);

    SELECT @units = SUM(total_units)
    FROM BILL6
    WHERE consumer_id = @cnid;

    RETURN ISNULL(@units, 0);
END;
GO

-- 4:
CREATE  FUNCTION fn_GetBillStatus
(
    @bill_id INT
)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @status VARCHAR(20);

    SELECT @status = payment_status
    FROM BILL6
    WHERE bill_id = @bill_id;

    RETURN ISNULL(@status, 'Not Found');
END;
GO

-- 5:
CREATE FUNCTION fn_BillsByCustomer
(
    @cnid VARCHAR(20)
)
RETURNS TABLE
AS
RETURN
(
    SELECT * FROM BILL6
    WHERE consumer_id = @cnid
);
GO

-- 6:
CREATE  FUNCTION fn_AllUnpaidBills()
RETURNS TABLE
AS
RETURN
(
    SELECT * FROM BILL6
    WHERE payment_status = 'Unpaid'
);
GO

-- 7:
CREATE  FUNCTION fn_BillsByMonth
(
    @bill_month DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT * FROM BILL6
    WHERE YEAR(bill_month) = YEAR(@bill_month)
    AND MONTH(bill_month) = MONTH(@bill_month)
);
GO

-- 8:
CREATE OR ALTER FUNCTION fn_CustomerBillHistory
(
    @cnid VARCHAR(20)
)
RETURNS @Result TABLE
(
    bill_id INT,
    bill_month DATE,
    amount DECIMAL(10,2),
    total_units DECIMAL(10,2),
    payment_status VARCHAR(20)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT bill_id, bill_month, amount,
           total_units, payment_status
    FROM BILL6
    WHERE consumer_id = @cnid;

    RETURN;
END;
GO

-- 9:
CREATE  FUNCTION fn_CustomersByMinimumUsage
(
    @minimum_units DECIMAL(10,2)
)
RETURNS @Result TABLE
(
    cnid VARCHAR(20),
    name VARCHAR(50),
    total_units DECIMAL(10,2)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT c.cnid, c.name, SUM(b.total_units)
    FROM CUSTOMER1 c
    JOIN BILL6 b ON c.cnid = b.consumer_id
    GROUP BY c.cnid, c.name
    HAVING SUM(b.total_units) >= @minimum_units;

    RETURN;
END;
GO

-- 10:
CREATE FUNCTION fn_CustomerPaymentSummary
(
    @cnid VARCHAR(20)
)
RETURNS @Result TABLE
(
    cnid VARCHAR(20),
    name VARCHAR(50),
    payment_count INT,
    total_paid_amount DECIMAL(10,2)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT c.cnid, c.name,
           COUNT(p.payment_id),
           ISNULL(SUM(
               CASE WHEN p.payment_id IS NOT NULL
               THEN b.amount ELSE 0 END
           ), 0)
    FROM CUSTOMER1 c
    LEFT JOIN BILL6 b ON c.cnid = b.consumer_id
    LEFT JOIN PAYMENT9 p ON b.bill_id = p.bill_id
    WHERE c.cnid = @cnid
    GROUP BY c.cnid, c.name;

    RETURN;
END;
GO
--------------------------------------
-- 1. 
CREATE VIEW vw_CustomerDetails
AS
SELECT 
    c.cnid,
    c.name,
    c.phone,
    c.address,
    m.serial_number,
    m.status
FROM CUSTOMER1 c
LEFT JOIN METER2 m
ON c.cnid = m.consumer_id;
GO

-- 2. 
CREATE VIEW vw_BillDetails
AS
SELECT
    b.bill_id,
    c.name,
    b.bill_month,
    b.total_units,
    b.amount,
    b.payment_status
FROM BILL6 b
JOIN CUSTOMER1 c
ON b.consumer_id = c.cnid;
GO

-- 3. 
CREATE VIEW vw_PaymentDetails
AS
SELECT
    p.payment_id,
    c.name,
    b.bill_id,
    p.payment_method,
    p.Transaction_ID,
    p.payment_date
FROM PAYMENT9 p
JOIN BILL6 b
ON p.bill_id = b.bill_id
JOIN CUSTOMER1 c
ON b.consumer_id = c.cnid;
GO
-----------------
CREATE VIEW vw_CustomerDetails
AS
SELECT c.cnid, c.name, c.phone, c.address,
       m.serial_number, m.status
FROM CUSTOMER1 c
LEFT JOIN METER2 m
ON c.cnid = m.consumer_id;
GO


--------------------------------------
-- TESTING QUERIES

-- 1. VIEW TESTING
SELECT * FROM vw_CustomerDetails;
SELECT * FROM vw_BillDetails;
SELECT * FROM vw_PaymentDetails;

-- 2. FUNCTION TESTING
SELECT dbo.fn_CustomerUnpaidAmount('35201-1234567-1');
SELECT dbo.fn_CustomerTotalUnits('35201-1234567-1');
SELECT dbo.fn_GetBillStatus(1);

-- 3. TABLE VALUED FUNCTION TESTING
SELECT * FROM dbo.fn_BillsByCustomer('35201-1234567-1');
SELECT * FROM dbo.fn_AllUnpaidBills();
SELECT * FROM dbo.fn_BillsByMonth('2026-12-01');

-- 4. STORED PROCEDURE TESTING
EXEC usp_GetUnpaidBills;
EXEC usp_GetCustomerDetails @cnid = '35201-1234567-1';
EXEC usp_GetMonthlyReport @bill_month = '2026-12-01';
GO



