## 1. DB 운영 中
<img src="5.CTAS.JPG" width="50%">

```SQL
create tablespace data_tbs datafile '/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf' size 5m;
create table hr.emp tablespace data_tbs as select * from hr.employees;

select count(*) from hr.emp;
```
> Backup 해뒀던 Control 파일은, 지금 생성한 Tablespace 및 Table 정보를 모르는 상황 ( Current Redo Log File 內 존재 )

</br></br></br>


## 2. DB Down 後 Control File 손실
<img src="6.rm.JPG" width="50%">

```SQL
shutdown immediate;

! rm /u01/app/oracle/oradata/ORATEST19C/control01.ctl
```
---
</br></br></br>


## 3. DB Open 시도
<img src="7.startup.JPG" width="50%">

```SQL
startup
```
> ' ORA-00205: error in identifying control file, check alert log for more info ' ERR 발생

</br></br></br>


```SQL
select instance_name, status from v$instance;
```
> nomount 시점까지 DB Open 확인하여, Control File 손상 인지

</br></br></br>


## 4. 
<img src="8.cp.JPG" width="50%">

```SQL
! cp /home/oracle/backup/dontouch/control01.ctl /u01/app/oracle/oradata/ORATEST19C/

! ls /u01/app/oracle/oradata/ORATEST19C/

alter database mount;

select instance_name, status from v$instance;
```
> Control File 백업본으로, Mount 시점까지 DB Open

</br></br></br>


## 5. Recover
<img src="9.recover.JPG" width="50%">

```SQL
recover database using backup controlfile;

auto
```
> 복구에 필요한 Archive Log File 부재로, ERR 발생

</br></br></br>


## 6. Current Redo Log File Check
<img src="10.vim.JPG" width="50%">

```SQL
! vim /u01/app/oracle/diag/rdbms/oratest19c/oratest19c/trace/alert_oratest19c.log
```

> 뒤에서부터 검색하여, 최근에 사용한 Redo Log File 확인 ( Current Redo Log )

</br></br></br>


## 7. Recover 재시도
<img src="11.recover.JPG" width="50%">

```SQL
recover database using backup controlfile;

/u01/app/oracle/oradata/ORATEST19C/redo02.log
```
> Control File 백업본이, 새로 만든 ' data_tbs02.dbf ' 파일을 모르기에 ERR 발생 ( Control File 재생성 필수 인지 )

</br></br></br>


## 8. Control File 재생성
### 8-1. Trace File 생성 後 DB Down
<img src="12.trace.JPG" width="50%">

```SQL
alter database backup controlfile to trace as '/home/oracle/backup/dontouch/control_trace.txt';

shutdown abort;
```
</br></br></br>


### 8-2. Trace File 內 필요 부분 발췌
<img src="13.trace.JPG" width="50%">

```SQL
! vim /home/oracle/backup/dontouch/control_trace.txt
```
```TEXT
CREATE CONTROLFILE REUSE DATABASE "ORATEST1" NORESETLOGS  ARCHIVELOG
    MAXLOGFILES 16
    MAXLOGMEMBERS 3
    MAXDATAFILES 100
    MAXINSTANCES 8
    MAXLOGHISTORY 292
LOGFILE
  GROUP 1 '/u01/app/oracle/oradata/ORATEST19C/redo01.log'  SIZE 200M BLOCKSIZE 512,
  GROUP 2 '/u01/app/oracle/oradata/ORATEST19C/redo02.log'  SIZE 200M BLOCKSIZE 512,
  GROUP 3 '/u01/app/oracle/oradata/ORATEST19C/redo03.log'  SIZE 200M BLOCKSIZE 512
DATAFILE
  '/u01/app/oracle/oradata/ORATEST19C/system01.dbf',
  '/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf',
  '/u01/app/oracle/oradata/ORATEST19C/sysaux01.dbf',
  '/u01/app/oracle/oradata/ORATEST19C/undotbs01.dbf',
  '/u01/app/oracle/oradata/ORATEST19C/data_tbs01.dbf',
  '/u01/app/oracle/oradata/ORATEST19C/users01.dbf'
CHARACTER SET AL32UTF8
;


ALTER DATABASE OPEN;

ALTER TABLESPACE TEMP ADD TEMPFILE '/u01/app/oracle/oradata/ORATEST19C/temp01.dbf' REUSE;
```
> ' REUSE ' == ' temp01.dbf ' 파일이 존재하기에, 재사용

1. `-- STANDBY LOGFILE` 부분 삭제
2. Control 파일이 모르는 `'/u01/app/oracle/product/19.3.0/dbhome_1/dbs/UNNAMED00002'` Data File 부분,
  `'/u01/app/oracle/oradata/ORATEST19C/sysaux01.dbf'` 부분을, DB 운영중에 생성했던 `'/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf'` 정보로 수정
   - DB 비정상 종료 등의 이유로, Control 파일이 모르는 `'/u01/app/oracle/product/19.3.0/dbhome_1/dbs/UNNAMED00002'` Data File 부분이 존재하지 않다면, DB 운영중에 생성했던 `'/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf'` 부분을 수동으로 직접 추가해야 ㅎ <a id="trace_problem"></a>
     - 수동으로 직접 추가한 경우, 마지막에 `alter database open;` 前 `RECOVER DATABASE;` 필수

3. 마지막에 DB 정상 종료를 했기에, `RECOVER DATABASE;` 불필요
</br></br></br>


### 8-3. nomount 시점까지 DB Open 後 발췌한 부분 붙여넣기
<img src="14.open.JPG" width="50%">

```SQL
startup nomount;

select instance_name, status from v$instance;
```
> DB nomount 시점에서, 발췌한 Text 붙여넣기

</br></br></br>


### 8-4. DB Open 後 Temp
#### 8-4-CASE1.
```SQL
alter database open;

ALTER TABLESPACE TEMP ADD TEMPFILE '/u01/app/oracle/oradata/ORATEST19C/temp01.dbf' REUSE;
``` 
</br></br></br>


#### 8-4-CASE2.
<img src="14-2open.JPG" width="50%">

```SQL
recover database;

alter database open;

ALTER TABLESPACE TEMP ADD TEMPFILE '/u01/app/oracle/oradata/ORATEST19C/temp01.dbf' REUSE;
```
> [Control File 재생성 時 ' DATAFILE ' 부분에 수동으로 직접 추가한 경우](#trace_problem) `RECOVER DATABASE;` 필수

</br></br></br>


## 9. 
<img src="15.done.JPG" width="50%">

```SQL
select count(*) from hr.emp2;
select count(*) from hr.emp;
```
> Backup 시점까지와, Backup 이후에 생성한 Table 정상 Backup Check
---
</br></br></br>


---
##
```TEXT
Control File 손실 時
백업본 Control 파일이 알고있는 Data File 정보와,
현재 Data File 정보가 다를 경우에는
Control File 재생성 ( Control 파일이, 알아야 하는 Data 파일명을 알고 있어야 ㅎ )
```
```TEXT
Control File 재생성 時
Trace File 內 Control 파일이 모르는 '/u01/app/oracle/product/19.3.0/dbhome_1/dbs/UNNAMED00002' Data File 부분이 보이지 않는다면,
DB 운영중에 생성했던 '/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf' 부분을 수동으로 직접 추가해야 하고,
마지막에 ' alter database open; ' 前 ' RECOVER DATABASE; ' 필수
```
```TEXT
새로운 Tablespace 생성 및 Data File 추가 등으로 Control File 내용 변동시, 즉시 Control File Backup 및 Trace File 생성 권장
```
---
