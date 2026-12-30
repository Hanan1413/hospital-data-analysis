-- =========================================
-- فحص جودة بيانات المستشفى
-- Hospital Analytics
-- PostgreSQL
-- =========================================

-- 1. فحص عدد السجلات في جدول التنويم

SELECT COUNT(*) AS total_admissions
FROM admissions;

-- 2. فحص القيم المفقودة

SELECT
    COUNT(*) AS total_records,
    COUNT(patient_id) AS available_patient_ids,
    COUNT(*) - COUNT(patient_id) AS missing_patient_ids
FROM admissions;

-- 3. فحص التكرارات المحتملة


-- 3. فحص التكرارات المحتملة: نفس المريض بنفس تاريخ التنويم

SELECT
    patient_id,
    admission_date,
    COUNT(*) AS duplicate_count
FROM admissions
GROUP BY patient_id, admission_date
HAVING COUNT(*) > 1;

-- 4. فحص صحة التواريخ

SELECT *
FROM admissions
WHERE discharge_date < admission_date;

-- 5. فحص السجلات دون مريض مرتبط

SELECT a.*
FROM admissions a
LEFT JOIN patients p
    ON a.patient_id = p.id
WHERE p.id IS NULL;
