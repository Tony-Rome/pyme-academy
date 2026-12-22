-- +goose Up

-- ===============================================================
-- 1. Claves únicas compuestas para referencias por academia
-- ===============================================================

ALTER TABLE instruments
    ADD CONSTRAINT instruments_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE genres
    ADD CONSTRAINT genres_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE levels
    ADD CONSTRAINT levels_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE rooms
    ADD CONSTRAINT rooms_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE closures
    ADD CONSTRAINT closures_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE lesson_plans
    ADD CONSTRAINT lesson_plans_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE materials
    ADD CONSTRAINT materials_academy_id_id_key UNIQUE (academy_id, id);

ALTER TABLE consent_types
    ADD CONSTRAINT consent_types_academy_id_id_key UNIQUE (academy_id, id);


-- ===============================================================
-- 2. Incorporar academy_id a tablas dependientes
-- ===============================================================

ALTER TABLE guardianships ADD COLUMN academy_id uuid;
ALTER TABLE teacher_availability ADD COLUMN academy_id uuid;
ALTER TABLE enrollments ADD COLUMN academy_id uuid;
ALTER TABLE attendance ADD COLUMN academy_id uuid;
ALTER TABLE material_assignments ADD COLUMN academy_id uuid;
ALTER TABLE consents ADD COLUMN academy_id uuid;
ALTER TABLE pickup_authorizations ADD COLUMN academy_id uuid;


-- ===============================================================
-- 3. Completar academy_id usando los registros relacionados
-- ===============================================================

UPDATE guardianships g
SET academy_id = s.academy_id
FROM students s
WHERE s.id = g.student_id;

UPDATE teacher_availability ta
SET academy_id = u.academy_id
FROM users u
WHERE u.id = ta.teacher_id;

UPDATE enrollments e
SET academy_id = cg.academy_id
FROM class_groups cg
WHERE cg.id = e.class_group_id;

UPDATE attendance a
SET academy_id = s.academy_id
FROM sessions s
WHERE s.id = a.session_id;

UPDATE material_assignments ma
SET academy_id = m.academy_id
FROM materials m
WHERE m.id = ma.material_id;

UPDATE consents c
SET academy_id = s.academy_id
FROM students s
WHERE s.id = c.student_id;

UPDATE pickup_authorizations pa
SET academy_id = s.academy_id
FROM students s
WHERE s.id = pa.student_id;


-- ===============================================================
-- 4. Exigir academy_id
-- ===============================================================

ALTER TABLE guardianships ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE teacher_availability ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE enrollments ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE attendance ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE material_assignments ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE consents ALTER COLUMN academy_id SET NOT NULL;
ALTER TABLE pickup_authorizations ALTER COLUMN academy_id SET NOT NULL;


-- ===============================================================
-- 5. Referencias de personas
-- ===============================================================

ALTER TABLE invitations
    ADD CONSTRAINT invitations_invited_by_academy_fk
    FOREIGN KEY (academy_id, invited_by)
    REFERENCES users (academy_id, id)
    ON DELETE SET NULL (invited_by);

ALTER TABLE students
    ADD CONSTRAINT students_user_academy_fk
    FOREIGN KEY (academy_id, user_id)
    REFERENCES users (academy_id, id)
    ON DELETE SET NULL (user_id);

ALTER TABLE guardianships
    ADD CONSTRAINT guardianships_guardian_academy_fk
    FOREIGN KEY (academy_id, guardian_user_id)
    REFERENCES users (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE guardianships
    ADD CONSTRAINT guardianships_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE teacher_availability
    ADD CONSTRAINT teacher_availability_teacher_academy_fk
    FOREIGN KEY (academy_id, teacher_id)
    REFERENCES users (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE closures
    ADD CONSTRAINT closures_created_by_academy_fk
    FOREIGN KEY (academy_id, created_by)
    REFERENCES users (academy_id, id)
    ON DELETE SET NULL (created_by);


-- ===============================================================
-- 6. Grupos e inscripciones
-- ===============================================================

ALTER TABLE class_groups
    ADD CONSTRAINT class_groups_instrument_academy_fk
    FOREIGN KEY (academy_id, instrument_id)
    REFERENCES instruments (academy_id, id);

ALTER TABLE class_groups
    ADD CONSTRAINT class_groups_genre_academy_fk
    FOREIGN KEY (academy_id, genre_id)
    REFERENCES genres (academy_id, id);

ALTER TABLE class_groups
    ADD CONSTRAINT class_groups_level_academy_fk
    FOREIGN KEY (academy_id, level_id)
    REFERENCES levels (academy_id, id);

ALTER TABLE class_groups
    ADD CONSTRAINT class_groups_teacher_academy_fk
    FOREIGN KEY (academy_id, teacher_id)
    REFERENCES users (academy_id, id);

ALTER TABLE class_groups
    ADD CONSTRAINT class_groups_room_academy_fk
    FOREIGN KEY (academy_id, default_room_id)
    REFERENCES rooms (academy_id, id);

ALTER TABLE enrollments
    ADD CONSTRAINT enrollments_group_academy_fk
    FOREIGN KEY (academy_id, class_group_id)
    REFERENCES class_groups (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE enrollments
    ADD CONSTRAINT enrollments_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;


-- ===============================================================
-- 7. Planes de clase
-- ===============================================================

ALTER TABLE lesson_plans
    ADD CONSTRAINT lesson_plans_author_academy_fk
    FOREIGN KEY (academy_id, author_id)
    REFERENCES users (academy_id, id);

ALTER TABLE lesson_plans
    ADD CONSTRAINT lesson_plans_instrument_academy_fk
    FOREIGN KEY (academy_id, instrument_id)
    REFERENCES instruments (academy_id, id);

ALTER TABLE lesson_plans
    ADD CONSTRAINT lesson_plans_genre_academy_fk
    FOREIGN KEY (academy_id, genre_id)
    REFERENCES genres (academy_id, id);

ALTER TABLE lesson_plans
    ADD CONSTRAINT lesson_plans_level_academy_fk
    FOREIGN KEY (academy_id, level_id)
    REFERENCES levels (academy_id, id);


-- ===============================================================
-- 8. Sesiones
-- ===============================================================

ALTER TABLE sessions
    ADD CONSTRAINT sessions_group_academy_fk
    FOREIGN KEY (academy_id, class_group_id)
    REFERENCES class_groups (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE sessions
    ADD CONSTRAINT sessions_teacher_academy_fk
    FOREIGN KEY (academy_id, teacher_id)
    REFERENCES users (academy_id, id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_room_academy_fk
    FOREIGN KEY (academy_id, room_id)
    REFERENCES rooms (academy_id, id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_lesson_plan_academy_fk
    FOREIGN KEY (academy_id, lesson_plan_id)
    REFERENCES lesson_plans (academy_id, id)
    ON DELETE SET NULL (lesson_plan_id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_moved_from_academy_fk
    FOREIGN KEY (academy_id, moved_from_session_id)
    REFERENCES sessions (academy_id, id)
    ON DELETE SET NULL (moved_from_session_id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_original_teacher_academy_fk
    FOREIGN KEY (academy_id, original_teacher_id)
    REFERENCES users (academy_id, id);

ALTER TABLE sessions
    ADD CONSTRAINT sessions_closure_academy_fk
    FOREIGN KEY (academy_id, closure_id)
    REFERENCES closures (academy_id, id)
    ON DELETE SET NULL (closure_id);


-- ===============================================================
-- 9. Reagendamientos
-- ===============================================================

ALTER TABLE reschedule_requests
    ADD CONSTRAINT reschedule_session_academy_fk
    FOREIGN KEY (academy_id, session_id)
    REFERENCES sessions (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE reschedule_requests
    ADD CONSTRAINT reschedule_requested_by_academy_fk
    FOREIGN KEY (academy_id, requested_by)
    REFERENCES users (academy_id, id);

ALTER TABLE reschedule_requests
    ADD CONSTRAINT reschedule_room_academy_fk
    FOREIGN KEY (academy_id, proposed_room_id)
    REFERENCES rooms (academy_id, id);

ALTER TABLE reschedule_requests
    ADD CONSTRAINT reschedule_decided_by_academy_fk
    FOREIGN KEY (academy_id, decided_by)
    REFERENCES users (academy_id, id);


-- ===============================================================
-- 10. Asistencia
-- ===============================================================

ALTER TABLE attendance
    ADD CONSTRAINT attendance_session_academy_fk
    FOREIGN KEY (academy_id, session_id)
    REFERENCES sessions (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE attendance
    ADD CONSTRAINT attendance_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE attendance
    ADD CONSTRAINT attendance_marked_by_academy_fk
    FOREIGN KEY (academy_id, marked_by)
    REFERENCES users (academy_id, id)
    ON DELETE SET NULL (marked_by);


-- ===============================================================
-- 11. Materiales y asignaciones
-- ===============================================================

ALTER TABLE materials
    ADD CONSTRAINT materials_uploaded_by_academy_fk
    FOREIGN KEY (academy_id, uploaded_by)
    REFERENCES users (academy_id, id);

ALTER TABLE material_assignments
    ADD CONSTRAINT material_assignments_material_academy_fk
    FOREIGN KEY (academy_id, material_id)
    REFERENCES materials (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE material_assignments
    ADD CONSTRAINT material_assignments_group_academy_fk
    FOREIGN KEY (academy_id, class_group_id)
    REFERENCES class_groups (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE material_assignments
    ADD CONSTRAINT material_assignments_session_academy_fk
    FOREIGN KEY (academy_id, session_id)
    REFERENCES sessions (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE material_assignments
    ADD CONSTRAINT material_assignments_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;


-- ===============================================================
-- 12. Solicitudes de reemplazo
-- ===============================================================

ALTER TABLE substitution_requests
    ADD CONSTRAINT substitution_session_academy_fk
    FOREIGN KEY (academy_id, session_id)
    REFERENCES sessions (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE substitution_requests
    ADD CONSTRAINT substitution_proposed_by_academy_fk
    FOREIGN KEY (academy_id, proposed_by)
    REFERENCES users (academy_id, id);

ALTER TABLE substitution_requests
    ADD CONSTRAINT substitution_teacher_academy_fk
    FOREIGN KEY (academy_id, proposed_teacher_id)
    REFERENCES users (academy_id, id);

ALTER TABLE substitution_requests
    ADD CONSTRAINT substitution_decided_by_academy_fk
    FOREIGN KEY (academy_id, decided_by)
    REFERENCES users (academy_id, id);


-- ===============================================================
-- 13. Consentimientos
-- ===============================================================

ALTER TABLE consents
    ADD CONSTRAINT consents_type_academy_fk
    FOREIGN KEY (academy_id, consent_type_id)
    REFERENCES consent_types (academy_id, id);

ALTER TABLE consents
    ADD CONSTRAINT consents_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE consents
    ADD CONSTRAINT consents_given_by_academy_fk
    FOREIGN KEY (academy_id, given_by)
    REFERENCES users (academy_id, id);


-- ===============================================================
-- 14. Autorizaciones de retiro
-- ===============================================================

ALTER TABLE pickup_authorizations
    ADD CONSTRAINT pickup_student_academy_fk
    FOREIGN KEY (academy_id, student_id)
    REFERENCES students (academy_id, id)
    ON DELETE CASCADE;

ALTER TABLE pickup_authorizations
    ADD CONSTRAINT pickup_created_by_academy_fk
    FOREIGN KEY (academy_id, created_by)
    REFERENCES users (academy_id, id);


-- ===============================================================
-- 15. Auditoría
-- ===============================================================

ALTER TABLE audit_log
    ADD CONSTRAINT audit_actor_academy_fk
    FOREIGN KEY (academy_id, actor_id)
    REFERENCES users (academy_id, id)
    ON DELETE SET NULL (actor_id);


-- +goose Down

-- Se eliminan primero las claves foráneas compuestas.

ALTER TABLE audit_log DROP CONSTRAINT audit_actor_academy_fk;

ALTER TABLE pickup_authorizations
    DROP CONSTRAINT pickup_created_by_academy_fk,
    DROP CONSTRAINT pickup_student_academy_fk;

ALTER TABLE consents
    DROP CONSTRAINT consents_given_by_academy_fk,
    DROP CONSTRAINT consents_student_academy_fk,
    DROP CONSTRAINT consents_type_academy_fk;

ALTER TABLE substitution_requests
    DROP CONSTRAINT substitution_decided_by_academy_fk,
    DROP CONSTRAINT substitution_teacher_academy_fk,
    DROP CONSTRAINT substitution_proposed_by_academy_fk,
    DROP CONSTRAINT substitution_session_academy_fk;

ALTER TABLE material_assignments
    DROP CONSTRAINT material_assignments_student_academy_fk,
    DROP CONSTRAINT material_assignments_session_academy_fk,
    DROP CONSTRAINT material_assignments_group_academy_fk,
    DROP CONSTRAINT material_assignments_material_academy_fk;

ALTER TABLE materials
    DROP CONSTRAINT materials_uploaded_by_academy_fk;

ALTER TABLE attendance
    DROP CONSTRAINT attendance_marked_by_academy_fk,
    DROP CONSTRAINT attendance_student_academy_fk,
    DROP CONSTRAINT attendance_session_academy_fk;

ALTER TABLE reschedule_requests
    DROP CONSTRAINT reschedule_decided_by_academy_fk,
    DROP CONSTRAINT reschedule_room_academy_fk,
    DROP CONSTRAINT reschedule_requested_by_academy_fk,
    DROP CONSTRAINT reschedule_session_academy_fk;

ALTER TABLE sessions
    DROP CONSTRAINT sessions_closure_academy_fk,
    DROP CONSTRAINT sessions_original_teacher_academy_fk,
    DROP CONSTRAINT sessions_moved_from_academy_fk,
    DROP CONSTRAINT sessions_lesson_plan_academy_fk,
    DROP CONSTRAINT sessions_room_academy_fk,
    DROP CONSTRAINT sessions_teacher_academy_fk,
    DROP CONSTRAINT sessions_group_academy_fk;

ALTER TABLE lesson_plans
    DROP CONSTRAINT lesson_plans_level_academy_fk,
    DROP CONSTRAINT lesson_plans_genre_academy_fk,
    DROP CONSTRAINT lesson_plans_instrument_academy_fk,
    DROP CONSTRAINT lesson_plans_author_academy_fk;

ALTER TABLE enrollments
    DROP CONSTRAINT enrollments_student_academy_fk,
    DROP CONSTRAINT enrollments_group_academy_fk;

ALTER TABLE class_groups
    DROP CONSTRAINT class_groups_room_academy_fk,
    DROP CONSTRAINT class_groups_teacher_academy_fk,
    DROP CONSTRAINT class_groups_level_academy_fk,
    DROP CONSTRAINT class_groups_genre_academy_fk,
    DROP CONSTRAINT class_groups_instrument_academy_fk;

ALTER TABLE closures DROP CONSTRAINT closures_created_by_academy_fk;

ALTER TABLE teacher_availability
    DROP CONSTRAINT teacher_availability_teacher_academy_fk;

ALTER TABLE guardianships
    DROP CONSTRAINT guardianships_student_academy_fk,
    DROP CONSTRAINT guardianships_guardian_academy_fk;

ALTER TABLE students DROP CONSTRAINT students_user_academy_fk;
ALTER TABLE invitations DROP CONSTRAINT invitations_invited_by_academy_fk;

-- Se eliminan las columnas agregadas.

ALTER TABLE pickup_authorizations DROP COLUMN academy_id;
ALTER TABLE consents DROP COLUMN academy_id;
ALTER TABLE material_assignments DROP COLUMN academy_id;
ALTER TABLE attendance DROP COLUMN academy_id;
ALTER TABLE enrollments DROP COLUMN academy_id;
ALTER TABLE teacher_availability DROP COLUMN academy_id;
ALTER TABLE guardianships DROP COLUMN academy_id;

-- Se eliminan las claves únicas agregadas.

ALTER TABLE consent_types DROP CONSTRAINT consent_types_academy_id_id_key;
ALTER TABLE materials DROP CONSTRAINT materials_academy_id_id_key;
ALTER TABLE sessions DROP CONSTRAINT sessions_academy_id_id_key;
ALTER TABLE lesson_plans DROP CONSTRAINT lesson_plans_academy_id_id_key;
ALTER TABLE closures DROP CONSTRAINT closures_academy_id_id_key;
ALTER TABLE rooms DROP CONSTRAINT rooms_academy_id_id_key;
ALTER TABLE levels DROP CONSTRAINT levels_academy_id_id_key;
ALTER TABLE genres DROP CONSTRAINT genres_academy_id_id_key;
ALTER TABLE instruments DROP CONSTRAINT instruments_academy_id_id_key;
