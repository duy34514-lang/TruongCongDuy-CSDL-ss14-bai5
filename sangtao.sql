USE RikkeiClinicDB;

delimiter //
create procedure beds_empty (in p_dept_id int, out v_bed_id int)
begin
    set v_bed_id = null;
    select bed_id
    into v_bed_id
    from Beds
    where patient_id is null
    and dept_id = p_dept_id
    limit 1
    for update;
end //
delimiter ;

delimiter //

create procedure hospital_admission (
    in p_patient_id int,
    in p_doctor_id int,
    in p_appointment_date datetime,
    in p_dept_id int
)
begin
    declare v_bed_id int;
    declare v_exists_patient int;
    declare v_new_appointment_id int;

    start transaction;
    select exists(
        select 1
        from Beds
        where patient_id = p_patient_id
        )
    into v_exists_patient;
    if v_exists_patient = 1 then
        rollback;
        signal sqlstate '45000'
        set message_text = 'Tu choi: Benh nhan dang luu tru';
    end if;

    call beds_empty(p_dept_id, v_bed_id);
    if v_bed_id is null then
        rollback;
        signal sqlstate '45000'
        set message_text = 'Tu choi: Khoa hien da het giuong';
    end if;

    insert into Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
    values(v_new_appointment_id,p_patient_id,p_doctor_id,p_appointment_date,'Pending');
    update Beds
    set patient_id = p_patient_id
    where bed_id = v_bed_id;
    commit;
end //

delimiter ;