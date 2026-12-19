## 0. Scenario 前 DB
### 0-1. DB 설치 完
</br></br></br>


<img src="0.Scenario前DB.jpg" width="75%">

### 0-2. DB 설치 後 No Archive Log 모드에서, Archive Log 모드로
#### Archive Log File 생성될 위치 설정
```SQL
alter system set log_archive_dest_1="location=/home/oracle/backup/arch1/ mandatory" scope = spfile;
```
</br></br></br>


#### Archive Log File 名 Format 재설정
```SQL
alter system set log_archive_format = 'arch_%t_%s_%r.arc' scope = spfile;
```
</br></br></br>


#### Archive Log Mode 변경
```SQL
shutdown immediate;

startup mount;

alter database archivelog;

alter database open;
```
---
</br></br></br>


## 1. pfile 생성
<img src="1.pfile.png" width="75%">

```SQL
select status from v$instance;

create pfile from spfile;
```
</br></br></br>


## 2. spfile 비활성화
<img src="2.spfileDisable.png" width="75%">

```SQL
shutdown immediate;

! mv /u01/app/oracle/product/19.3.0/dbhome_1/dbs/spfileoratest19c.ora /u01/app/oracle/product/19.3.0/dbhome_1/dbs/spfileoratest19c.bak
```
</br></br></br>


## 3. Control File 이중화
### 3-1. pfile 수정
<img src="3-1.vim.png" width="75%">

```SQL
! vim /u01/app/oracle/product/19.3.0/dbhome_1/dbs/initoratest19c.ora
```
</br></br></br>


### 3-2. cp
<img src="3-2.cp.png" width="75%">

```SQL
! cp -v /u01/app/oracle/oradata/ORATEST19C/control01.ctl /home/oracle/backup/control02.ctl
```
> DB Down 상태에서

</br></br></br>


## 4. pfile 기반으로 DB Open
<img src="4.dbOpen.png" width="75%">

```SQL
startup

show parameter spfile;
show parameter control_files;
```
</br></br></br>


## 5. Control File 한개 손실 後 Checkpoint 유발
<img src="5.rm.png" width="75%">

```SQL
! rm /u01/app/oracle/oradata/ORATEST19C/control01.ctl

! ls /u01/app/oracle/oradata/ORATEST19C/control*

alter system switch logfile;
alter system checkpoint;
```
</br></br></br>


## 6. DB Down
<img src="6.shutdown.png" width="75%">

```SQL
shutdown immediate;

shutdown abort;
```
> 다중화된 Control File 中 일부가 손상되어, Control File 기록 불가 ERR 발생 ( DB 정상 Down 불가 )

</br></br></br>


## 7.
<img src="6.shutdown.png" width="75%">

```SQL
! cp -v /home/oracle/backup/control02.ctl /u01/app/oracle/oradata/ORATEST19C/control01.ctl

! ls /u01/app/oracle/oradata/ORATEST19C/control*
```
> 정상적으로 사용중이던, 최신 Control 파일을 손실된 위치로 복사

</br></br></br>


## 8. DB Open
<img src="8.startup.png" width="75%">

```SQL
startup
```
---
