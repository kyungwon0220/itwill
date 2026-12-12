# Scenario 前 DB
<img src="1,2.InitDB.JPG" width="50%">
</br></br></br>

## 0. DB 설치 完
</br></br></br>


## 1. Control File 단일화
```SQL
alter system set control_files = '/u01/app/oracle/oradata/ORATEST19C/control01.ctl' scope = spfile;
```
> DB 설치 後 이중화 되어있는 Control File, 하나만 추적하게

</br></br></br>


## 2. DB 설치 後 No Archive Log 모드에서, Archive Log 모드로
### 2-1. Archive Log File 생성될 위치 설정
```SQL
alter system set log_archive_dest_1="location=/home/oracle/backup/arch1/ mandatory" scope = spfile;
```
</br></br></br>


### 2-2. Archive Log File 名 Format 재설정
```SQL
alter system set log_archive_format = 'arch_%t_%s_%r.arc' scope = spfile;
```
</br></br></br>


### 2-3. Archive Log Mode 변경
```SQL
shutdown immediate;

startup mount;

alter database archivelog;

alter database open;
```
---
</br></br></br>


## 3. DB 운영 中 Cold Backup
<img src="3,4.ColdBackup.jpg" width="50%">

### 3-1. 
```SQL
create tablespace data_tbs datafile '/u01/app/oracle/oradata/ORATEST19C/data_tbs02.dbf' size 5m;
create table hr.emp tablespace data_tbs as select * from hr.employees;

select count (*) from hr.emp2;
```
> DB Install 직후가 아닌, 작업 내용이 존재하는 DB 시점 ( DB 운영 中 시점 )

</br></br></br>


### 3-2. Cold Backup
```SQL
ALTER SYSTEM ARCHIVE LOG CURRENT;

shutdown immediate;
```
> Archive Log File 생성

</br></br></br>


```CMD
mkdir dontouch

cp -v /u01/app/oracle/oradata/ORATEST19C/* /home/oracle/backup/dontouch/
cp -v /home/oracle/backup/arch1/* /home/oracle/backup/dontouch/
```
> Hard Copy

---
</br></br></br>


```SQL
set linesize 200
set pagesize 100

col file_name format a50
col member format a50
```
> SQLPLUS 환경상, 가독성 조정
---
