DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_department_id INT,
    OUT p_bed_id INT
)
BEGIN

    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE department_id = p_department_id
      AND patient_id IS NULL
    LIMIT 1;

END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE AdmitPatient(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_time DATETIME,
    IN p_department_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_bed_id INT;
    DECLARE v_exist INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'System error during admission process';
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_exist
    FROM Beds
    WHERE patient_id = p_patient_id;

    IF v_exist > 0 THEN

        ROLLBACK;

        SET p_message = 'Tu choi: Benh nhan dang luu tru';

    ELSE

        SELECT COUNT(*)
        INTO v_exist
        FROM Departments
        WHERE department_id = p_department_id;

        IF v_exist = 0 THEN

            ROLLBACK;

            SET p_message = 'Tu choi: Khoa khong ton tai';

        ELSE

            CALL FindAvailableBed(
                p_department_id,
                v_bed_id
            );

            IF v_bed_id IS NULL THEN

                ROLLBACK;

                SET p_message = 'Tu choi: Khoa hien da het giuong';

            ELSE

                INSERT INTO Appointments(
                    patient_id,
                    doctor_id,
                    appointment_time
                )
                VALUES(
                    p_patient_id,
                    p_doctor_id,
                    p_appointment_time
                );

                UPDATE Beds
                SET patient_id = p_patient_id
                WHERE bed_id = v_bed_id;

                COMMIT;

                SET p_message = 'Nhap vien thanh cong';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;



CALL AdmitPatient(
    1,
    2,
    '2026-05-20 09:00:00',
    1,
    @msg
);

SELECT @msg;



CALL AdmitPatient(
    2,
    2,
    '2026-05-20 10:00:00',
    99,
    @msg
);

SELECT @msg;



CALL AdmitPatient(
    1,
    3,
    '2026-05-20 11:00:00',
    1,
    @msg
);

SELECT @msg;



CALL AdmitPatient(
    3,
    2,
    '2026-05-20 12:00:00',
    999,
    @msg
);

SELECT @msg;