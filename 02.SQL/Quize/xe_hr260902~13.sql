--[문제5] employees 테이블에서 급여가 2500 ~ 3500 아닌 사원들의 last_name, salary를 출력해주세요.
SELECT last_name, salary
FROM HR.EMPLOYEES
WHERE NOT(salary >= 2500 AND salary <= 3500)
ORDER BY salary DESC;

--[문제10] employees테이블에서 job_id 가 SA_REP 또는 AD_PRES 사원들 중에 salary값이 10000 초과한 사원들의 정보를 출력해주세요.
SELECT *
FROM HR.EMPLOYEES
WHERE (job_id = 'SA_REP' OR job_id = 'AD_PRES') AND salary > 10000;

--[문제12] 80번 department_id 사원중에 commission_pct 값이 0.2 이고 job_id는 SA_MAN인 사원의 employee_id, last_name, salary를 출력해주세요.
--단 last_name 이름을 기준으로 오름차순정렬해 주세요.
SELECT employee_id, last_name, salary
FROM HR.EMPLOYEES
WHERE department_id = 80 AND commission_pct = 0.2 AND job_id = 'SA_MAN'
ORDER BY 2;

--[문제13] salary가 5000 ~ 12000의 범위에 속하지 않는 모든 사원의 last_name 및 salary를 출력해주세요. 단 salary을 기준으로 내림차순 정렬하세요.
SELECT last_name, salary
FROM HR.EMPLOYEES
WHERE salary NOT BETWEEN 5000 AND 12000
ORDER BY 2 DESC;
