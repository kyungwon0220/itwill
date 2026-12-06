--[문제15] employees테이블에서 department_id(부서코드)가 50번 사원들 중에 last_name에 두번째 위치에 "a"글자가 있는 사원들을 조회하세요.
SELECT last_name
FROM HR.EMPLOYEES
--WHERE department_id = 50 AND SUBSTR(last_name, 2, 1) = 'a';
--WHERE department_id = 50 AND last_name LIKE '_a%';
WHERE department_id = 50 AND INSTR(last_name, 'a', 2, 1) = 2;

--[문제17] employees 테이블에 있는 employee_id, last_name, salary, salary를 10% 인상된 급여를 계산하면서 계산된 급여는 소수점은 반올림해서 정수값으로 표현하고 열별칭은 New Salary로 표시하세요.
SELECT employee_id, last_name, salary, ROUND(salary * 1.1) AS "New salary"
FROM HR.EMPLOYEES;

--[문제20] 사원들의 사원번호, 입사한 요일을 출력하세요. 단 요일을 오름차순 정렬해주세요.
SELECT employee_id, hire_date, TO_CHAR(hire_date, 'day') "요일"
FROM HR.EMPLOYEES
ORDER BY TO_CHAR(hire_date-1, 'd'); /* SELECT 절에서 사용한 "요일" 과는 별개로서, 오직 원하는 요일 정렬을 위해서 hire_date -1*/

--[문제21] employees테이블에서  일요일에 입사한 사원의 정보를 조회하세요.
SELECT *
FROM HR.EMPLOYEES
--WHERE TO_CHAR(hire_date, 'day') = '일요일'
WHERE TO_CHAR(hire_date, 'dy') = '일';
