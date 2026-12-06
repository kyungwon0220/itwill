### 현재 DB Open 시점 조회
```SQL
select status from v$instance;
```
|STATUS|
|:---|
MOUNTED|
---
</br></br></br>


### Recover 대상 File 조회 <a id="sql-select_recover_file"></a>
```SQL
select * from v$recover_file;
```
|FILE#|ONLINE|ONLINE_STATUS|ERROR|CHANGE#|TIME|CON_ID|
---:|:---|:---|:---|---:|:---|---:|
7|ONLINE|ONLINE|FILE NOT FOUND|0|(NULL)|0|
---
</br></br></br>


### Control 파일이 갖고있는, Data File 정보
```SQL
select a.file#, b.name tbs_name, a.name file_name, a.checkpoint_change#, a.status
from v$datafile a, v$tablespace b
where a.ts# = b.ts#;
```
|FILE#|TBS_NAME|FILE_NAME|CHECKPOINT_CHANGE#|STATUS|
---:|:---|:---|---:|:---|
1|SYSTEM|/u01/app/oracle/oradata/ORA19C/system01.dbf|3200050|SYSTEM|
---
</br></br></br>


### Control 파일이 갖고있는, Data File Backup 정보
```SQL
select a.file#, a.name, a.checkpoint_change#, b.status, b.change#, to_char(b.time, 'yyyy-mm-dd hh24:mi:ss') backup_time
from v$datafile a, v$backup b /* ' v$backup ' == Archive Mode View */
where a.file# = b.file#;
```
- ' CHANGE# ' == 백업시 Checkpoint 시점
- ' TIME ' == 백업 시각
- ' BACKUP_TIME ' == ' 0 ' == Online Backup 이력 없다는 의미
---
</br></br></br>


### 현재 DB Checkpoint 조회
```SQL
select name, log_mode, checkpoint_change#, scn_to_timestamp(checkpoint_change#), current_scn from v$database; /* DB Checkpoint 정보 */
```
|NAME|LOG_MODE|CHECKPOINT_CHANGE#|SCN_TO_TIMESTAMP(CHECKPOINT_CHANGE#)|CURRENT_SCN|
:---|:---|:---|---:|---:|
ORA19C|NOARCHIVELOG|2236840|26/10/31 04:13:33.000000000|2285811|
- CHECKPOINT_CHANGE# : 마지막에 발생한, Check Point SCN ( Dirty 버퍼를 Write 작업한, 마지막 시점 )
- SCN_TO_TIMESTAMP(CHECKPOINT_CHANGE#) : ' CHECKPOINT_CHANGE# ' 발생 시각
- CURRENT_SCN : 현재 SCN
---
</br></br></br>


### Data File Checkpoint 조회
```SQL
select file#, name, status, checkpoint_change#, scn_to_timestamp(checkpoint_change#) from v$datafile; /* Control File 내용이며, ' scn_to_timestamp ' == DB Open 시점부터 조회 가능 */
```
---
</br></br></br>


### 현재 Redo 정보 조회
```SQL
select a.group#, a.sequence#, b.member, a.bytes/1024/1024 mb, a.members, a.archived, a.status, a.first_change#, to_char(first_time,'yyyy-mm-dd hh24:mi:ss') first_time, a.next_change#, to_char(next_time, 'yyyy-mm-dd hh24:mi:ss') next_time
from v$log a, v$logfile b
where a.group# = b.group#; /* 현재 Redo 정보 조회 */
```
|GROUP#|SEQUENCE#|MEMBER|MB|MEMBER|ARCHIVED|STATUS|FIRST_CHANGE#|FIRST_TIME|NEXT_CHANGE#|NEXT_TIME|
---:|---:|:---|---:|---:|:---|:---|---:|:---|---:|:---|
2|6|/u01/app/oracle/oradata/ORA19C/redo02.log|200|1|NO|INACTIVE|2135883|2026-11-01 16:03:22|2236839|2026-11-01 16:08:07|
1|7|/u01/app/oracle/oradata/ORA19C/redo01.log|200|1|NO|CURRENT|2236839|2026-11-01 16:08:07|18446744073709551615|(null)|
---
</br></br></br>


### 특정 세그먼트가, 어느 Data 파일에 있는지 조회
```SQL
select f.file_name
from dba_extents e, dba_data_files f
where e.file_id = f.file_id
and e.segment_name = 'EMP' /* 대문자 입력 필수 */
and e.owner = 'HR'; /* 대문자 입력 필수 */
```
|FILE_NAME|
:---|
/u01/app/oracle/oradata/ORA19C/users01.dbf|
---
</br></br></br>


### 특정 세그먼트의 Extent 수 조회 ( Data 파일별 )
```SQL
select f.tablespace_name, f.file_name, count(*)
from dba_extents e, dba_data_files f
where e.file_id = f.file_id
and e.segment_name = 'EMP' /* 대문자 입력 필수 */
and e.owner = 'HR' /* 대문자 입력 필수 */
group by f.tablespace_name, f.file_name;
```
|TABLESPACE_NAME|FILE_NAME|COUNT(*)|
:---|:---|---:|
USERS|/u01/app/oracle/oradata/ORA19C/users01.dbf|1|
---
</br></br></br>


### Export 작업중 JOB 조회
```SQL
select * from dba_datapump_jobs;
```
|OWNERNAME|JOB_NAME|OPERATION|JOB_MODE|STATE|DEGREE|ATTACHED_SESSIONS|DATAPUMP_SESSION|
:---|:---|:---|:---|:---|---:|---:|---:|
SYSTEM|JOB1|EXPORT|FULL|NOT RUNNING|0|0|0|
---
</br></br></br>


### Child Cursor 생성된 이유 조회
```SQL
select * /* address, child_address, child_number, bind_length_upgradeable */
from v$sql_shared_cursor /* Child Cursor 생성 이유 조회 */
where sql_id = '83wz5jugta7r1';
```
---
</br></br></br>


### Session 內 Wait 발생 누적 횟수 조회
```SQL
select sid, event, total_waits, time_waited
from v$session_event
where sid in (select sid from v$session where username='HR');
```
- ' TOTAL_WAITS ' == 전체 대기 횟수
- ' TIME_WAITED ' == 전체 대기 시간(1/100초 단위)
---
</br></br></br>


### 특정 Session 內 마지막에 수행된 SQL 문장 조회
```SQL
select sql_text
from v$sql
where address = (select prev_sql_addr from v$session where sid = 283);
--SELECT HR.SEQ_1.NEXTVAL FROM DUAL
```
```TEXT
declare             v_value number; begin             for i in 1..100000 loop                   select hr.seq_1.nextval into v_value from dual;             end loop; end;
```
> 예를들면, ' row cache lock ' 유발하는 Session 內 마지막 수행한 SQL 문장을 조회 해보니, 마지막에 Sequence ' .NEXTVAL ' 수행
```SQL
select * from dba_sequences where sequence_owner = 'HR' and sequence_name ='SEQ_1';
-- SEQUENCE_OWNER  SEQUENCE_NAME         MIN_VALUE  MAX_VALUE INCREMENT_BY C O CACHE_SIZE LAST_NUMBER S E S S K
-- --------------- -------------------- ---------- ---------- ------------ - - ---------- ----------- - - - - -
-- HR              SEQ_1                         1 1.0000E+28            1 N N         0            1 N N N N N
```
> 해당 Sequence 조회 해보니, 시퀀스가 NOCACHE 생성되어, ' .NEXTVAL ' 수행시마다 ' row cache lock ' 발생
---
</br></br></br>
