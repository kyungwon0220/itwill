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


### 행별, ROWID, Object ID, File ID, Block ID, Row Slot ID 조회
```SQL
select rowid,
        dbms_rowid.rowid_object(rowid) as data_object_id,
        dbms_rowid.rowid_relative_fno(rowid) as file_id,
        dbms_rowid.rowid_block_number(rowid) as block_id,
        dbms_rowid.rowid_row_number(rowid) as row_slot_id,
        e.*
from hr.employees e;
```
|ROWID|DATA_OBJECT_ID|FILE_ID|BLOCK_ID|ROW_SLOT_ID|EMPLOYEE_ID|. . .|
---|---:|---:|---:|---:|---:|---|
DAAAT8zABR|75214|3|81715|81|181|. . .|
DAAAT8zABS|75214|3|81715|82|182|. . .|
DAAAT80AAA|75214|3|81716|0|198|. . .|
. . .|. . .|. . .|. . .|. . .|. . .|. . .|
---
</br></br></br>


### 현재 종료되지 않은, 트랜잭션 정보 조회
```SQL
select s.username, s.sid, s.serial#, t.xidusn, t.xidslot, t.xidsqn, t.xid, t.ubafil, t.ubablk, t.used_ublk
from v$session s, v$transaction t
where s.saddr = t.ses_addr;
```
```SQL
select xid,
        to_number(utl_raw.reverse(substr(xid, 1, 4)), 'xxxx') || '.' ||
        to_number(utl_raw.reverse(substr(xid, 5, 4)), 'xxxx') || '.' ||
        to_number(utl_raw.reverse(substr(xid, 9, 8)), 'xxxxxxxx') as dec_xid, /* ' xid ' 10진수로 */
        '0x' || lower(rawtohex(utl_raw.reverse(substr(xid, 1, 4)))) || '.' ||
        substr(lower(rawtohex(utl_raw.reverse(substr(xid, 5, 4)))), 2, 3) || '.' ||
        lower(rawtohex(utl_raw.reverse(substr(xid, 9, 8)))) as dump_xid
from v$transaction;
```
|XID|DEC_XID|DUMP_XID|
---|---|---|
07001C00EF030000|7.28.1007|0x0007.01c.000003ef|
> DEC_XID == {USN}.{Undo Segment 內 34개 中 할당받은 TRN TBL index}.{'wrap#'(재사용 횟수)} ( ' XID ' 10진수 )
---
</br></br></br>


### 16진수 숫자를, 10진수로
```SQL
select to_number('1b', 'xx')
from dual;
-- 27
```
---
</br></br></br>


### 현재 접속중인 Instanct 內 ONLINE 상태인 Undo Segment 조회
```SQL
SELECT n.usn, n.name, s.extents, s.rssize, s.xacts, s.status
FROM v$rollname n, v$rollstat s
WHERE n.usn = s.usn;
```
```TEXT
       USN NAME                              EXTENTS     RSSIZE      XACTS STATUS
---------- ------------------------------ ---------- ---------- ---------- ---------------
         0 SYSTEM                                  7     450560          0 ONLINE
         1 _SYSSMU1_1261223759$                    4    2220032          0 ONLINE
         2 _SYSSMU2_27624015$                      5    3268608          0 ONLINE
         3 _SYSSMU3_2421748942$                    4    2220032          0 ONLINE
         4 _SYSSMU4_625702278$                     7    5365760          0 ONLINE
         5 _SYSSMU5_2101348960$                    4    2220032          0 ONLINE
         6 _SYSSMU6_813816332$                     6    4317184          0 ONLINE
         7 _SYSSMU7_2329891355$                    5    3268608          1 ONLINE
         8 _SYSSMU8_399776867$                     4    2220032          0 ONLINE
         9 _SYSSMU9_1692468413$                    5    3268608          0 ONLINE
        10 _SYSSMU10_930580995$                    5    3268608          0 ONLINE

11 rows selected.
```
---
</br></br></br>


### 특정 Segment 內 Header Block Number 등의 Segment 정보 조회
```SQL
select *
from dba_segments
where segment_name = '_SYSSMU7_2329891355$';
```
```TEXT
OWNER  SEGMENT_NAME           SEGMENT_TYPE TABLESPACE_NAME                HEADER_FILE HEADER_BLOCK      BYTES     BLOCKS    EXTENTS
------ ---------------------- ------------ ------------------------------ ----------- ------------ ---------- ---------- ----------
SYS    _SYSSMU7_2329891355$   TYPE2 UNDO   UNDOTBS1                                 4          224    3276800        400          5
```
---
