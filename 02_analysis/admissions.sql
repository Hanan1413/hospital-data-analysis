-- الأسئلة الرئيسية المجاب عليها ?
 
-- كم متوسط مدة الإقامة لكل قسم؟ 


-- كم نسبة المرضى اللي عادوا للتنويم خلال 30 يوم؟

--  كم نسبة المواعيد الملغاة أو التي لم يحضر   لها المريض حسب الحالة  ؟    

--   كم نسبة إشغال الأسرّة في كل جناح تنويم  مقارنة بالسعة الاستيعابية للجناح

 







-- كم متوسط مدة الإقامة لكل قسم؟

SELECT
    d.name AS department_name,
    ROUND(AVG(EXTRACT(EPOCH FROM (a.discharge_date - a.admission_date)) / 86400), 1) AS avg_stay_days
FROM admissions AS a
JOIN beds AS b ON a.bed_id = b.id
JOIN rooms AS r ON b.room_id = r.id
JOIN wards AS w ON r.ward_id = w.id
JOIN departments AS d ON w.department_id = d.id
WHERE a.discharge_date IS NOT NULL
GROUP BY d.name
ORDER BY avg_stay_days DESC;

-- Avrage stay days are
-- Laboratory 7.5 days
-- Orthopedics 7.4 days
-- Neurology 7.4 days


-- كم نسبة المرضى اللي عادوا للتنويم خلال 30 يوم؟

WITH visits AS (
    SELECT
        patient_id,
        admission_date,
        LAG(discharge_date) OVER (
            PARTITION BY patient_id
            ORDER BY admission_date
        ) AS prev_discharge
    FROM admissions
)
SELECT
    ROUND(
        COUNT(DISTINCT CASE
            WHEN prev_discharge IS NOT NULL
             AND admission_date::date - prev_discharge::date BETWEEN 1 AND 30
            THEN patient_id
        END) * 100.0 / NULLIF(COUNT(DISTINCT patient_id), 0),
        2
    ) AS readmission_percentage
FROM visits;

-- Percentage of patients readmitted within 1-30 days of their discharge, out of all admitted patients.
-- Result: 1.43%




-- كم نسبة المواعيد الملغاة أو التي لم يحضر لها المريض حسب الحالة؟

SELECT
    status,
    ROUND(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM appointments), 0), 2) AS percentage
FROM appointments
GROUP BY status
ORDER BY percentage DESC;
-- Appointment status distribution:
-- completed: 83.92% | cancelled: 11.01% | no_show: 5.07%




-- كم نسبة إشغال الأسرّة في كل جناح مقارنةً بالسعة الاستيعابية الكلية للجناح؟

SELECT
    w.id AS ward_id,
    w.name AS ward_name, 
    COUNT(DISTINCT b.id) AS total_beds,
    COUNT(DISTINCT CASE WHEN b.status = 'occupied' THEN b.id END) AS occupied_beds,
    ROUND(
        COUNT(DISTINCT CASE WHEN b.status = 'occupied' THEN b.id END) * 100.0
        / NULLIF(COUNT(DISTINCT b.id), 0),
        2
    ) AS occupancy_percentage
FROM wards AS w
LEFT JOIN rooms AS r ON w.id = r.ward_id
LEFT JOIN beds AS b ON r.id = b.room_id
GROUP BY w.id, w.name
ORDER BY occupancy_percentage DESC;

-- Ward P occupancy is 90%
-- Ward A  occupancy is 72.22%
-- Ward K occupancy is 72.22%