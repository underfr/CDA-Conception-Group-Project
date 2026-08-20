/*------------------
  Database Structure
------------------*/

CREATE DATABASE IF NOT EXISTS app CHARSET utf8mb4;

USE app;

CREATE TABLE IF NOT EXISTS role
(
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS department
(
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS job_type
(
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS offer_status
(
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS candidacy_status
(
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS candidate
(
    id        INT PRIMARY KEY AUTO_INCREMENT,
    firstname VARCHAR(50)         NOT NULL,
    lastname  VARCHAR(50)         NOT NULL,
    email     VARCHAR(100) UNIQUE NOT NULL,
    phone     VARCHAR(20) UNIQUE  NOT NULL,
    address   VARCHAR(50)         NOT NULL,
    birthdate DATETIME            NOT NULL,
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS user
(
    id            INT PRIMARY KEY AUTO_INCREMENT,
    firstname     VARCHAR(50)  NOT NULL,
    lastname      VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password      VARCHAR(100) NOT NULL,
    id_department INT          NOT NULL,
    id_role       INT          NOT NULL DEFAULT 1,
    CONSTRAINT fk_user_role FOREIGN KEY (id_role) REFERENCES role (id),
    CONSTRAINT fk_user_department FOREIGN KEY (id_department) REFERENCES department (id)
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS job_offer
(
    id            INT PRIMARY KEY AUTO_INCREMENT,
    title         VARCHAR(50)    NOT NULL UNIQUE,
    description   TEXT           NOT NULL,
    createdAt     DATETIME                DEFAULT CURRENT_TIMESTAMP,
    salary        DECIMAL(15, 2) NOT NULL,
    hours         DECIMAL(15, 2) NOT NULL,
    qualification VARCHAR(50)    NOT NULL,
    location      VARCHAR(100),
    closingAt     DATETIME                DEFAULT NULL,
    nb_positions  INT            NOT NULL DEFAULT 1,
    id_user       INT            NOT NULL,
    id_job_type   INT            NOT NULL,
    id_status     INT            NOT NULL DEFAULT 1,
    CONSTRAINT fk_job_offer_user FOREIGN KEY (id_user) REFERENCES user (id),
    CONSTRAINT fk_job_offer_job_type FOREIGN KEY (id_job_type) REFERENCES job_type (id),
    CONSTRAINT fk_job_offer_status FOREIGN KEY (id_status) REFERENCES offer_status (id)
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS candidacy
(
    id           INT PRIMARY KEY AUTO_INCREMENT,
    cv           VARCHAR(255) NOT NULL,
    createdAt    DATETIME              DEFAULT CURRENT_TIMESTAMP,
    id_status    INT          NOT NULL DEFAULT 1,
    id_user      INT          NOT NULL,
    id_candidate INT          NOT NULL,
    CONSTRAINT fk_candidacy_status FOREIGN KEY (id_status) REFERENCES candidacy_status (id),
    CONSTRAINT fk_candidacy_user FOREIGN KEY (id_user) REFERENCES user (id),
    CONSTRAINT fk_candidacy_candidate FOREIGN KEY (id_candidate) REFERENCES candidate (id)
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS job_offer_candidacy
(
    id_job_offer INT NOT NULL,
    id_candidacy INT NOT NULL,
    PRIMARY KEY (id_candidacy, id_job_offer),
    CONSTRAINT fk_job_offer_candidacy_job_offer FOREIGN KEY (id_job_offer) REFERENCES job_offer (id),
    CONSTRAINT fk_job_offer_candidacy_candidacy FOREIGN KEY (id_candidacy) REFERENCES candidacy (id)
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS interview
(
    id           INT PRIMARY KEY AUTO_INCREMENT,
    date         DATETIME DEFAULT CURRENT_TIMESTAMP,
    id_candidacy INT NOT NULL,
    id_user      INT NOT NULL,
    CONSTRAINT fk_interview_candidacy FOREIGN KEY (id_candidacy) REFERENCES candidacy (id),
    CONSTRAINT fk_interview_user FOREIGN KEY (id_user) REFERENCES user (id)
    ) engine = InnoDB;

CREATE TABLE IF NOT EXISTS assessment
(
    id           INT PRIMARY KEY AUTO_INCREMENT,
    review       TEXT NOT NULL,
    score        INT  NOT NULL CHECK ( score BETWEEN 0 AND 20),
    createdAt    DATETIME DEFAULT CURRENT_TIMESTAMP,
    id_candidacy INT  NOT NULL,
    id_user      INT  NOT NULL,
    CONSTRAINT fk_assessment_candidacy FOREIGN KEY (id_candidacy) REFERENCES candidacy (id),
    CONSTRAINT fk_assessment_user FOREIGN KEY (id_user) REFERENCES user (id)
    ) engine = InnoDB;

CREATE INDEX idx_candidacy_created ON candidacy (createdAt);
CREATE INDEX idx_candidacy_status ON candidacy (id_status);
CREATE INDEX idx_job_offer_created ON job_offer (createdAt);
CREATE INDEX idx_interview_date ON interview (date);

/*----------------
      Rules
----------------*/
/*---------------------------------------------------
Only an authorised user (Recruiter) may own a job offer.
The fallback role 'Employee' (id = 1) is not allowed.
---------------------------------------------------*/
SELECT jo.id AS offer_id, jo.title, u.email, r.name AS role_name
FROM job_offer jo
         JOIN user u ON u.id = jo.id_user
         JOIN role r ON r.id = u.id_role
WHERE r.name NOT IN ('Recruiter');

/*------------------------------------------------------------------
A candidacy may only target a published offer.
No application on a draft, on hold, closed, filled or archived offer.
------------------------------------------------------------------*/
SELECT c.id AS candidacy_id, ca.email, jo.title, os.name AS offer_status
FROM candidacy c
         JOIN candidate ca ON ca.id = c.id_candidate
         JOIN job_offer_candidacy joc ON joc.id_candidacy = c.id
         JOIN job_offer jo ON jo.id = joc.id_job_offer
         JOIN offer_status os ON os.id = jo.id_status
WHERE os.name <> 'Published';

/*------------------------------------------------------------------
The candidate must be of age (18) when applying, except
for an Internship or an Apprenticeship where the minimum age is 16.
------------------------------------------------------------------*/
SELECT c.id                                           AS candidacy_id,
       ca.email,
       ca.birthdate,
       jt.name                                        AS job_type,
       TIMESTAMPDIFF(YEAR, ca.birthdate, c.createdAt) AS age_when_applying
FROM candidacy c
         JOIN candidate ca ON ca.id = c.id_candidate
         JOIN job_offer_candidacy joc ON joc.id_candidacy = c.id
         JOIN job_offer jo ON jo.id = joc.id_job_offer
         JOIN job_type jt ON jt.id = jo.id_job_type
WHERE (jt.name IN ('Internship', 'Apprenticeship')
    AND TIMESTAMPDIFF(YEAR, ca.birthdate, c.createdAt) < 16)
   OR (jt.name NOT IN ('Internship', 'Apprenticeship')
    AND TIMESTAMPDIFF(YEAR, ca.birthdate, c.createdAt) < 18);

/*------------------------------------------------------------------
A recruiter cannot hold two overlapping interviews (standard slot: one hour).
------------------------------------------------------------------*/
SELECT i1.id_user AS recruiter_id,
       i1.id      AS interview_1,
       i1.date    AS date_1,
       i2.id      AS interview_2,
       i2.date    AS date_2
FROM interview i1
         JOIN interview i2
              ON i1.id_user = i2.id_user
                  AND i1.id < i2.id
                  AND ABS(TIMESTAMPDIFF(MINUTE, i1.date, i2.date)) < 60;

/*------------------------------------------------------------------
A user cannot assess a candidacy whose interview they did not conduct.
------------------------------------------------------------------*/
SELECT a.id AS assessment_id, a.id_user AS assessor_id, a.id_candidacy
FROM assessment a
WHERE NOT EXISTS (SELECT 1
                  FROM interview i
                  WHERE i.id_candidacy = a.id_candidacy
                    AND i.id_user = a.id_user);

/*----------------
  KPI Request
----------------*/

/*------------------------------------------------------------------
Volume of offers published per month, and change against
the previous month. Measures sourcing activity.
------------------------------------------------------------------*/
SELECT DATE_FORMAT(createdAt, '%Y-%m') AS month,
       COUNT(*)                        AS nb_offers,
       COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY DATE_FORMAT(createdAt, '%Y-%m'))
                                       AS change_vs_previous_month
FROM job_offer
GROUP BY month
ORDER BY month;

/*------------------------------------------------------------------
Offer attractiveness: number of applications received
per offer, with ranking.
------------------------------------------------------------------*/
SELECT jo.id                                               AS offer_id,
       jo.title,
       jt.name                                             AS job_type,
       jo.location,
       COUNT(joc.id_candidacy)                             AS nb_applications,
       RANK() OVER (ORDER BY COUNT(joc.id_candidacy) DESC) AS ranking
FROM job_offer jo
         JOIN job_type jt ON jt.id = jo.id_job_type
         LEFT JOIN job_offer_candidacy joc ON joc.id_job_offer = jo.id
GROUP BY jo.id, jo.title, jt.name, jo.location
ORDER BY nb_applications DESC;

/*------------------------------------------------------------------
Global recruitment split and weight of each stage.
------------------------------------------------------------------*/
SELECT cs.name                                                  AS candidacy_status,
       COUNT(c.id)                                              AS nb_applications,
       ROUND(100.0 * COUNT(c.id) / SUM(COUNT(c.id)) OVER (), 2) AS share_pct
FROM candidacy c
         JOIN candidacy_status cs ON cs.id = c.id_status
GROUP BY cs.name
ORDER BY nb_applications DESC;

/*------------------------------------------------------------------
Time-to-hire: number of days between the publication of
the offer and the hiring decision, per filled offer.
------------------------------------------------------------------*/
SELECT jo.id                                         AS offer_id,
       jo.title,
       MIN(jo.createdAt)                             AS published_at,
       MAX(a.createdAt)                              AS decided_at,
       DATEDIFF(MAX(a.createdAt), MIN(jo.createdAt)) AS time_to_hire_days
FROM job_offer jo
         JOIN job_offer_candidacy joc ON joc.id_job_offer = jo.id
         JOIN candidacy c ON c.id = joc.id_candidacy
         JOIN candidacy_status cs ON cs.id = c.id_status AND cs.name = 'Hired'
         JOIN assessment a ON a.id_candidacy = c.id
GROUP BY jo.id, jo.title
ORDER BY time_to_hire_days DESC;

/*------------------------------------------------------------------
Pay policy: average and median salary offered, per job
type and per owning department.
------------------------------------------------------------------*/
WITH base AS (SELECT jt.name AS job_type,
                     d.name  AS department,
                     jo.salary
              FROM job_offer jo
                       JOIN job_type jt ON jt.id = jo.id_job_type
                       JOIN `user` u ON u.id = jo.id_user
                       JOIN department d ON d.id = u.id_department),
     ranked AS (SELECT job_type,
                       department,
                       salary,
                       COUNT(*) OVER (PARTITION BY job_type, department)              AS nb_offers,
                    ROUND(AVG(salary) OVER (PARTITION BY job_type, department), 2) AS avg_salary,
                       MIN(salary) OVER (PARTITION BY job_type, department)           AS min_salary,
                    MAX(salary) OVER (PARTITION BY job_type, department)           AS max_salary,
                    ROW_NUMBER() OVER (PARTITION BY job_type, department
                           ORDER BY salary)                                           AS rn
                FROM base)
SELECT job_type,
       department,
       nb_offers,
       avg_salary,
       min_salary,
       max_salary,
       ROUND(AVG(CASE
                     WHEN rn IN ((nb_offers + 1) DIV 2, (nb_offers + 2) DIV 2)
                         THEN salary END), 2) AS median_salary
FROM ranked
GROUP BY job_type, department, nb_offers, avg_salary, min_salary, max_salary
ORDER BY job_type, department;