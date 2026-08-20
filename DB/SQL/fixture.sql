USE app;

-- =====================================================================
-- 1. REFERENCE TABLES
-- =====================================================================

-- Roles — id 1 is the fallback used by user.id_role DEFAULT 1
INSERT INTO role (id, name)
VALUES (1, 'Employee'),
       (2, 'Human Resources'),
       (3, 'Manager'),
       (4, 'Recruiter'),
       (5, 'Administrator');

-- Departments — id 1 is the fallback for users not assigned yet
INSERT INTO department (id, name)
VALUES (1, 'Unassigned'),
       (2, 'Human Resources'),
       (3, 'Management'),
       (4, 'Information Technology'),
       (5, 'Administration');

-- Job types — English equivalents of the French contract types
INSERT INTO job_type (id, name)
VALUES (1, 'Permanent contract'),  -- CDI
       (2, 'Fixed-term contract'), -- CDD
       (3, 'Internship'),          -- Stage
       (4, 'Apprenticeship'),      -- Alternance
       (5, 'Freelance');
-- Freelance

-- Offer statuses — id 1 is the fallback used by job_offer.id_status DEFAULT 1
INSERT INTO offer_status (id, name)
VALUES (1, 'Draft'),
       (2, 'Published'),
       (3, 'On hold'),
       (4, 'Closed'),
       (5, 'Archived'),
       (6, 'Filled');

-- Candidacy statuses — id 1 is the fallback used by candidacy.id_status DEFAULT 1
INSERT INTO candidacy_status (id, name)
VALUES (1, 'Received'),
       (2, 'Under review'),
       (3, 'Interview scheduled'),
       (4, 'Offer sent'),
       (5, 'Rejected'),
       (6, 'Hired'),
       (7, 'Withdrawn');

-- =====================================================================
-- 2. USERS  (passwords are bcrypt placeholders, plain text = "password")
-- =====================================================================

INSERT INTO user (id, firstname, lastname, email, password, id_department, id_role)
VALUES (1, 'Alice', 'Bennett', 'alice.bennett@company.com',
        '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC', 2, 2),
       (2, 'Brian', 'Carter', 'brian.carter@company.com',
        '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC', 2, 4),
       (3, 'Chloe', 'Davis', 'chloe.davis@company.com', '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC',
        3, 3),
       (4, 'Daniel', 'Evans', 'daniel.evans@company.com',
        '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC', 4, 3),
       (5, 'Emma', 'Foster', 'emma.foster@company.com', '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC',
        2, 4),
       (6, 'Frank', 'Green', 'frank.green@company.com', '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC',
        5, 5),
       (7, 'Grace', 'Hall', 'grace.hall@company.com', '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC', 4,
        1),
       (8, 'Henry', 'Irving', 'henry.irving@company.com',
        '$2y$10$e0NRzVJHkQ0zR1s3Xk9dOe2QpM8lF7uYtCv4bHxA1sKpL9mNqW3iC', 1, 1);

-- =====================================================================
-- 3. CANDIDATES
-- =====================================================================

INSERT INTO candidate (id, firstname, lastname, email, phone, address, birthdate, createdAt)
VALUES (1, 'John', 'Smith', 'john.smith@example.com', '+33612000001', '12 Baker Street, London', '1990-03-15 00:00:00',
        '2025-01-08 09:12:00'),
       (2, 'Emily', 'Johnson', 'emily.johnson@example.com', '+33612000002', '45 Rivoli Street, Paris',
        '1992-07-22 00:00:00', '2025-01-11 14:40:00'),
       (3, 'Michael', 'Brown', 'michael.brown@example.com', '+33612000003', '8 Oak Avenue, Manchester',
        '1988-11-02 00:00:00', '2025-01-15 10:05:00'),
       (4, 'Sarah', 'Wilson', 'sarah.wilson@example.com', '+33612000004', '23 Lakeview Road, Lyon',
        '1995-01-30 00:00:00', '2025-01-19 16:22:00'),
       (5, 'David', 'Miller', 'david.miller@example.com', '+33612000005', '77 Elm Street, Dublin',
        '1991-06-18 00:00:00', '2025-02-02 08:55:00'),
       (6, 'Laura', 'Taylor', 'laura.taylor@example.com', '+33612000006', '5 Harbour Lane, Bristol',
        '1993-09-09 00:00:00', '2025-02-06 11:30:00'),
       (7, 'James', 'Anderson', 'james.anderson@example.com', '+33612000007', '19 Mill Road, Nantes',
        '1987-04-25 00:00:00', '2025-02-10 13:47:00'),
       (8, 'Olivia', 'Thomas', 'olivia.thomas@example.com', '+33612000008', '3 Garden Close, Bordeaux',
        '1996-12-12 00:00:00', '2025-02-14 09:18:00'),
       (9, 'Robert', 'Martinez', 'robert.martinez@example.com', '+33612000009', '61 Station Road, Madrid',
        '1989-08-07 00:00:00', '2025-02-20 15:03:00'),
       (10, 'Sophia', 'Clark', 'sophia.clark@example.com', '+33612000010', '14 Chapel Street, Lille',
        '1994-05-28 00:00:00', '2025-03-01 10:44:00'),
       (11, 'William', 'Lewis', 'william.lewis@example.com', '+33612000011', '92 King Street, Edinburgh',
        '1986-02-14 00:00:00', '2025-03-05 12:10:00'),
       (12, 'Ava', 'Walker', 'ava.walker@example.com', '+33612000012', '30 Forest Way, Toulouse', '1998-10-03 00:00:00',
        '2025-03-09 17:35:00');

-- =====================================================================
-- 4. JOB OFFERS
-- =====================================================================

INSERT INTO job_offer (id, title, description, createdAt, salary, hours, qualification, location, closingAt, id_user,
                       id_job_type, id_status)
VALUES (1, 'Backend Developer',
        'Design and maintain REST APIs, optimise SQL queries and take part in code reviews within a five-person engineering team.',
        '2025-01-05 09:00:00', 48000.00, 35.00, 'Master degree in Computer Science', 'Paris, France',
        '2025-04-30 23:59:00', 2, 1, 2),
       (2, 'Frontend Developer',
        'Build responsive user interfaces, work closely with the design team and improve accessibility across the product.',
        '2025-01-07 09:30:00', 45000.00, 35.00, 'Bachelor degree in Web Development', 'Lyon, France',
        '2025-05-15 23:59:00', 2, 1, 2),
       (3, 'DevOps Engineer',
        'Automate deployment pipelines, manage container orchestration and monitor production infrastructure.',
        '2025-01-20 10:00:00', 55000.00, 35.00, 'Master degree in Systems Engineering', 'Remote', '2025-06-01 23:59:00',
        5, 1, 2),
       (4, 'Data Analyst',
        'Collect and model business data, build dashboards and deliver monthly reporting to the management team.',
        '2025-02-03 08:45:00', 42000.00, 35.00, 'Bachelor degree in Statistics', 'Bordeaux, France',
        '2025-05-31 23:59:00', 5, 2, 2),
       (5, 'Human Resources Assistant',
        'Support the recruitment process, manage administrative onboarding files and help organise internal events.',
        '2025-02-11 11:15:00', 24000.00, 35.00, 'Bachelor degree in Human Resources', 'Paris, France',
        '2025-07-01 23:59:00', 2, 4, 2),
       (6, 'QA Tester Intern',
        'Write and execute functional test plans, report defects and take part in release validation.',
        '2025-01-12 14:00:00', 12000.00, 35.00, 'Ongoing Bachelor degree', 'Lille, France', '2025-03-31 23:59:00', 2, 3,
        4),
       (7, 'UX Designer',
        'Run user interviews, produce wireframes and prototypes, and iterate on the existing design system.',
        '2025-03-02 09:20:00', 60000.00, 25.00, 'Master degree in Interaction Design', 'Remote', '2025-08-31 23:59:00',
        5, 5, 1),
       (8, 'IT Support Technician',
        'Handle level one and two support tickets, prepare employee workstations and maintain internal documentation.',
        '2025-02-25 08:00:00', 30000.00, 35.00, 'Technical diploma in IT Support', 'Toulouse, France',
        '2025-06-30 23:59:00', 5, 2, 2);

-- =====================================================================
-- 5. CANDIDACIES  (cv = stored file path)
-- =====================================================================

INSERT INTO candidacy (id, cv, createdAt, id_status, id_user, id_candidate)
VALUES (1, '/uploads/cv/2025/01/john_smith_backend_developer.pdf', '2025-01-09 09:30:00', 4, 2, 1),
       (2, '/uploads/cv/2025/01/emily_johnson_backend_developer.pdf', '2025-01-12 10:15:00', 3, 2, 2),
       (3, '/uploads/cv/2025/01/michael_brown_backend_developer.pdf', '2025-01-16 11:00:00', 5, 2, 3),
       (4, '/uploads/cv/2025/01/sarah_wilson_frontend_developer.pdf', '2025-01-20 14:25:00', 3, 2, 4),
       (5, '/uploads/cv/2025/02/david_miller_frontend_developer.pdf', '2025-02-03 09:10:00', 1, 2, 5),
       (6, '/uploads/cv/2025/02/laura_taylor_devops_engineer.pdf', '2025-02-07 15:45:00', 6, 5, 6),
       (7, '/uploads/cv/2025/02/james_anderson_devops_engineer.pdf', '2025-02-11 08:20:00', 5, 5, 7),
       (8, '/uploads/cv/2025/02/olivia_thomas_data_analyst.pdf', '2025-02-15 13:05:00', 2, 5, 8),
       (9, '/uploads/cv/2025/02/robert_martinez_data_analyst.pdf', '2025-02-21 16:40:00', 3, 5, 9),
       (10, '/uploads/cv/2025/03/sophia_clark_hr_assistant.pdf', '2025-03-02 10:00:00', 1, 2, 10),
       (11, '/uploads/cv/2025/01/william_lewis_qa_tester_intern.pdf', '2025-01-18 09:55:00', 5, 2, 11),
       (12, '/uploads/cv/2025/01/ava_walker_qa_tester_intern.pdf', '2025-01-22 11:35:00', 6, 2, 12),
       (13, '/uploads/cv/2025/03/john_smith_it_support_technician.pdf', '2025-03-04 08:45:00', 2, 2, 1),
       (14, '/uploads/cv/2025/02/sarah_wilson_devops_engineer.pdf', '2025-02-18 17:10:00', 5, 5, 4),
       (15, '/uploads/cv/2025/03/james_anderson_it_support_technician.pdf', '2025-03-07 12:25:00', 1, 2, 7);

-- =====================================================================
-- 6. LINK TABLE — which candidacy targets which job offer
-- =====================================================================

INSERT INTO job_offer_candidacy (id_job_offer, id_candidacy)
VALUES (1, 1),
       (1, 2),
       (1, 3),
       (2, 4),
       (2, 5),
       (3, 6),
       (3, 7),
       (3, 14),
       (4, 8),
       (4, 9),
       (5, 10),
       (6, 11),
       (6, 12),
       (8, 13),
       (8, 15);

-- =====================================================================
-- 7. INTERVIEWS
-- =====================================================================

INSERT INTO interview (id, date, id_candidacy, id_user)
VALUES (1, '2025-01-23 10:00:00', 1, 2),
       (2, '2025-01-23 14:00:00', 1, 4),
       (3, '2025-01-28 09:30:00', 2, 2),
       (4, '2025-02-04 11:00:00', 4, 3),
       (5, '2025-02-19 15:00:00', 6, 5),
       (6, '2025-02-21 10:30:00', 6, 4),
       (7, '2025-03-05 14:30:00', 9, 5),
       (8, '2025-02-05 09:00:00', 12, 2),
       (9, '2025-02-25 16:00:00', 14, 5);

-- =====================================================================
-- 8. ASSESSMENTS  (score between 0 and 20)
-- =====================================================================

INSERT INTO assessment (id, review, score, createdAt, id_candidacy, id_user)
VALUES (1, 'Strong technical background and clear communication. Solid understanding of relational databases.', 17,
        '2025-01-23 17:00:00', 1, 4),
       (2, 'Good general profile but limited experience with the required framework. Worth a second interview.', 13,
        '2025-01-28 12:00:00', 2, 2),
       (3, 'Application did not match the seniority expected for the role.', 7, '2025-01-17 09:00:00', 3, 2),
       (4, 'Excellent portfolio and very good sense of accessibility. Team fit confirmed by the manager.', 16,
        '2025-02-04 16:30:00', 4, 3),
       (5, 'Outstanding infrastructure knowledge and hands-on automation experience. Recommended for hiring.', 19,
        '2025-02-21 15:00:00', 6, 4),
       (6, 'Motivated candidate but missing container orchestration skills required on day one.', 9,
        '2025-02-12 10:00:00', 7, 5),
       (7, 'Clear analytical thinking, good SQL level. Reporting experience remains theoretical.', 14,
        '2025-03-05 17:30:00', 9, 5),
       (8, 'Rigorous and methodical during the test case exercise. Converted into a permanent contract.', 18,
        '2025-02-05 12:00:00', 12, 2),
       (9, 'Profile better suited to a frontend position than to an infrastructure role.', 10, '2025-02-25 18:00:00',
        14, 5);