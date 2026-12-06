### SGA(System Global Area) <a id="sga"></a>
<img src="./mdIMG/SGA.jpg" width="50%">

- Total System Global Area
  - <img src="./mdIMG/ShowSGA.jpg" width="50%">
- Fixed Size
  - Background 프로세스가 엑세스하는, DB 및 Instance 상태에 대한 일반적인 정보 ( 오라클이 내부적으로 사용하는 메모리 영역으로서, 오라클사에서 내부를 공개하지 않았다고 한다 )
- Variable Size = Shared Pool + Large Pool + Java Pool + Streams Pool
  - <img src="./mdIMG/VariableSize.jpg" width="50%">

    - Shared Pool
      - ' shared_pool_size ' 파라미터로, 동적 크기 조정 가능 ( ISSYS_MODIFIABLE == IMMEDIATE (Dynamic Parameter) )
        - ```SQL
          SHOW PARAMETER shared_pool_size;
          ```
          > VLAUE == ' 0 ' 의미는, 크기를 오라클이 자동 관리하겠다는 의미
      - Shared Pool 內 ' Shared Reserved Pool ( 예약 영역 ) ' == Shared Pool 5% 크기를 ORA-04031 ERR 방지 목적으로 예비 메모리로 사용
        - ```SQL
          select a.ksppinm parameter, b.ksppstvl value
          from x$ksppi a, x$ksppcv b
          where a.indx = b.indx and a.ksppinm in ('shared_pool_reserved_size', '_shared_pool_reserved_pct', '_shared_pool_reserved_min_alloc');
          --shared_pool_reserved_size	15099494 /* Shared Pool 5% */
          --_shared_pool_reserved_pct	5
          --_shared_pool_reserved_min_alloc	4400 /* ' Shared Reserved Pool ( 예약 영역 ) ' 사용 기준 */


          select current_size/1024/1024 mb, current_size*0.05 rsize from v$sga_dynamic_components where component = 'shared pool';
          --MB      RSIZE
          ------------ ----------
          --304 15938355.2
          ```
          - Free Chunk 못찾고, 이가 _shared_pool_reserved_min_alloc 값(4400byte) 이상일시 Reserved Pool 사용
      - Shared Pool 內 Free Chunk 찾기 위해서는, Shared Pool Latch 잡아야 한다 ( 기본적으로, 하나의 인스턴스당 하나의 Latch 존재 )
        - 9i Version 부터는, CPU 4개 이상이면서 Shared Pool 크기가 250MB 이상일시, 최대 6개의 Sub Pool 생성하여 관리 가능
          - ```SQL
            select a.ksppinm parameter, b.ksppstvl value
            from x$ksppi a, x$ksppcv b
            where a.indx = b.indx and a.ksppinm = '_kghdsidx_count'; /* Hidden Parameter 조회 */
            --_kghdsidx_count	1


            select name, gets from v$latch_children where name = 'shared pool';
            --shared pool	8
            --shared pool	8
            --shared pool	8
            --shared pool	8
            --shared pool	8
            --shared pool	8
            --shared pool	679398 /* 최대 7개중, 현재 사용중인 1개의 Shared Pool Latch */
            ```
      - <img src="./mdIMG/SharedPool.jpg" width="50%">

        > 다양한 유형의 프로그램 데이터를 캐시 해두는 영역
      - ```SQL
        --exec dbms_shared_pool.keep('hr.comm_pkg');
        --exec dbms_shared_pool.unkeep('hr.comm_pkg');


        select * from v$db_object_cache where kept = 'YES' and type in ('PACKAGE', 'PROCEDURE', 'FUNCTION', 'TRIGGER');
        ```
        > 만들어둔 ' hr.commp_pkg ' 패키지를 메모리에 Keep
        - Data Dictionary Cache (Row Cache) <a id="data-dictionary-cache"></a>
          - Semantic Check ( 의미 분석 체크 ) 및 실행 계획 생성(Hard Parsing) 時 디스크 I/O 줄이기 위해서, ' Data Dictionary ' 정보를 Row 단위로 올려놓은 Memory 공간
            - User, Object, Table, Segment, Column, Index, Sequence, View, Function, Procedure, Package, Trigger, 등 일련의 정보들
          - Dictionary Object 보호하는 ' Row Cache Lock ' 존재
              - DDL, DCL 작업시, Dictionary 정보 변경이 필요한데, 특히 Sequence ' row cache lock ' 時 빈번하게 발생
                - ```SQL
                  select h.address, h.saddr, s.sid, h.lock_mode
                  from v$rowcache_parent h, v$rowcache_parent w, v$session s
                  where h.address = w.address
                  and w.saddr = (select saddr from v$session where event = 'row cache lock' and rownum = 1)
                  and h.saddr = s.saddr
                  and h.lock_mode > 0;
                  --ADDRESS          SADDR                   SID  LOCK_MODE
                  ------------------ ---------------- ---------- ----------
                  --00000000657D4070 0000000072816E98        276          5 /* 'LOCK_MODE ' == ' 5 ' == SSX(Shared Sub eXclusive) Lock Mode */
                  --
                  --ADDRESS          SADDR                   SID  LOCK_MODE
                  ------------------ ---------------- ---------- ----------
                  --00000000657D4070 00000000725700B8          4          5
                  ```
                  > 'row cache lock' 조회 예제 코드
            - ```SQL
              select cache#, parameter from v$rowcache;
              ```
              > Dictionary Cache 內 Dictionary 정보들 ( 상세 내용은 Oracle 미공개 )
            - ```SQL
              select table_name from dba_tables where tablespace_name = 'SYSTEM';
              ```
              > System Tablespace 內 Dictionary 테이블들 (이런 정보들로, Oracle 관리)
            - ```SQL
              SELECT header_file, header_block, header_block + 1 root_block FROM dba_segments WHERE segment_name = 'SYSTEM';
              ```
              > Segment ' HEADER_BLOCK ' 다음 Number Block == Root Block Number
          - Library Cache == 클라이언트가 수행한 SQL, PL / SQL 대한 정보, 실행 계획을 갖고있는 메모리로, Semantic Check, LCO 종속 정보 생성, 실행 계획 생성시 등에 활용 <a id="library-cache"></a>
            - Library Cache 탐색시, 9i Version 까지는 ' Library Cache Latch ', 10g Versioin 부터는 ' Mutex ' 획득 필수
              - ' Latch : Library Cache Event ' == Latch 획득 실패시 대기 ( 9i Version )
              - ' Library Cache : Mutex x Event ' == Latch 대신, Mutex 형태 時 ( 10g Version )
            - Shared SQL Area : SQL, PL / SQL 문장 정보, 실행 계획
              - ' handle + LCO(Library Cache Object) ' 형식
                - handle == SQL 문장
                - LCO == Dependency(종속 정보), Data Block(실행 계획), p_code, child Table(Cursor)
            - ```SQL
              SELECT SQL_ID, SQL_TEXT, PARSE_CALLS, LOADS, EXECUTIONS, PLAN_HASH_VALUE, HASH_VALUE, INVALIDATIONS
              FROM v$sql
              ```
              > Shared Pool 內 Library Cache 內 ' SQL 문장 '
              - ' PARSE_CALLS ' == Library Cache 요청한 횟수 ( ' EXCUTIONS ' 같이 증가 )
              - ' EXCUTIONS ' == 실행 계획을 통해, Block I/O 발생 ( 실행 횟수 ( ' PARSE_CALLS ' 같이 증가 ) )
              - ' LOADS ' == Library Cache 요청 했으나, 없을시 HARD PARSING 발생하며 증가하는 횟수 ( 실행 계획 생성 )
              - ' PLAN_HASH_VALUE ' == 실행 계획 고유값 ( 이가 같다는 뜻은, 실행 계획이 같다는 의미 ) <a id="plan_hash_value"></a>
              - ' INVALIDATIONS ' == 기존 실행 계획을 사용할수 없는 ' 무효화 ' 時 == ' 1 '
                - 무효화된 실행 계획은, 새로 생성해야 하기에, PK 제약 조건 추가 등의 작업은 주의 ( 관련된 모든 Table LCO 실행 계획을 무효화, 새로 Hard 파싱해야 하기에 )
    - Large Pool
      - ' large_pool_size ' 파라미터로, 동적 크기 조정 가능 ( ISSYS_MODIFIABLE == IMMEDIATE (Dynamic Parameter) )
        - ```SQL
          SELECT * FROM v$parameter WHERE NAME = 'large_pool_size';
          ```
          > VLAUE == ' 0 ' 의미는, 크기를 오라클이 자동 관리하겠다는 의미
      - Oracle Shared Server 환경시 UGA(User Global Area) 생성 ( 차후 네트워크 진도에서 배울 예정 )
      - RMAN 이용하여 백업, 복구 작업 수행시 사용하는 Memory 영역
      - 병렬 쿼리(Parallel Query) 작업 수행시 사용 ( 차후 튜닝 진도에서 배울 예정 )
    - <img src="./mdIMG/JavaPool,StreamsPool.png" width="50%">
    <!--StreamsPool? ![](https://www.oracle.com/kr/integration/goldengate/features/) -->
</br></br></br>
- Database Buffer Cache ( Data Buffer Cache ) <a id="database-buffer-cache"></a>
  - Semantic 체크시 ( 의미 분석 체크 ) 사용하는, ' Data Files ' 內 ' Data Dictionary ' Data Block 복사본을 저장하는 메모리 영역 ( 디스크와의 물리적 I/O 부담 저감 )
  - 모든 유저가, Sever 프로세스를 통해 Access 가능
  - 동적 크기 조정 가능
  - <img src="./mdIMG/DatabaseBufferCache.png" width="50%">
</br></br></br>
- Redo Buffers
  - Redo Log Buffer
    - DB Data Block 모든 변경 사항을 기록한, 복구 목적으로 구성된 메모리
    - Redo Entry ( 변경 사항 )
      - 복구 목적으로서, 변경 사항을 재구성하거나, 재실행할 정보 ( Undo 세그먼트의 Header Block, Undo Block, 실제 변경할 Data Block )
      - DML(INSERT, UPDATE, DELETE, MERGE), DDL(CREATE, ALTER, DROP, ' SELECT * FOR UPDATE ') 사용시 자동 생성
    - ' log_buffer ' Parameter (Static Parameter) 이용하여, 크기 조정 가능
---
</br></br></br>


### ASMM(Automatic Shared Memory Management) == 10g Version 등장 기능
- ' sga_target ' 파라미터에 값을 설정시, ' MMAN ' Background 프로세스가 Memory Advisor 통해서, ' shared_pool_size ', ' db_cache_size ', ' java_pool_size ', ' large_pool_size ', 'streams_pool_size ' [SGA](SGA.md#sga) 영역을 자동 관리
  - ' sga_target ' 값은, ' sga_max_size ' Parameter 값보다 작거나 같게 설정하면 된다
  - [초기 파라미터 파일](InitializationParameterFileAndParameter.md#initial-parameter-file"), ' Server Parameter File ( spfile ) ' 권장
  - ' db_kkeep_cache_size ', ' db_recycle_cache_size ', ' db_2k_cache_size ', ' db_4k_cache_size ', ' db_8k_cache_size ', ' db_16k_cache_size ', ' db_32k_cache_size ', ' log_buffer ' SGA 영역은 수동으로 관리 필수
<!-- <img src="./mdIMG/ASMM.jpg" width="50%">
> https://youtu.be/sAl4bcItBAs?list=PLT1Dy2YqI-1U&t=5685 -->

---
</br></br></br>


### AMM(Automatic Memory Management)
- 작업 로드에 따라 [PGA](261012.md#pga), [SGA](SGA.md#sga) 크기 조정을 자동 수행
  - ' sga_target ', ' pga_aggregate_target '
  - ' memory_target ' 값을 설정해야 한다
  - ' memory_max_target ' == 오라클이 사용할수 있는 최대 메모리
---
