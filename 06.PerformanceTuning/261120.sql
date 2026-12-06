select a.ksppinm parameter, b.ksppstvl value
from x$ksppi a, x$ksppcv b
where a.indx = b.indx and a.ksppinm in ('shared_pool_reserved_size', '_shared_pool_reserved_pct', '_shared_pool_reserved_min_alloc');
--shared_pool_reserved_size	15099494 /* Shared Pool 5% */
--_shared_pool_reserved_pct	5
--_shared_pool_reserved_min_alloc	4400

select current_size/1024/1024 mb, current_size*0.05 rsize from v$sga_dynamic_components where component = 'shared pool';
--288	15099494.4




--exec.dbms_shared_pool.unkeep('hr.comm_pkg');
--exec.dbms_shared_pool.keep('hr.comm_pkg');

select * from v$db_object_cache where kept = 'YES' and type in ('PACKAGE', 'PROCEDURE', 'FUNCTION', 'TRIGGER');




create sequence hr.seq_1 nocache;

declare
            v_value number;
begin
            for i in 1..100000 loop
                  select hr.seq_1.nextval into v_value from dual;
            end loop;
end;
/

select h.address, h.saddr, s.sid, h.lock_mode
from v$rowcache_parent h, v$rowcache_parent w, v$session s
where h.address = w.address
and w.saddr = (select saddr from v$session where event = 'row cache lock' and rownum = 1)
and h.saddr = s.saddr
and h.lock_mode > 0;
--ADDRESS          SADDR                   SID  LOCK_MODE
------------------ ---------------- ---------- ----------
--00000000657D4070 0000000072816E98        276          5
--
--ADDRESS          SADDR                   SID  LOCK_MODE
------------------ ---------------- ---------- ----------
--00000000657D4070 00000000725700B8          4          5




select a.ksppinm parameter, b.ksppstvl value
from x$ksppi a, x$ksppcv b
where a.indx = b.indx
and a.ksppinm = '_db_block_hash_latches'; /* Cache Buffers Cahins Latch 개수 조회 예제 코드 */

select a.ksppinm parameter, b.ksppstvl value
from x$ksppi a, x$ksppcv b
where a.indx = b.indx
and a.ksppinm = '_db_block_hash_buckets'; /* Hash Bucket 개수 조회 예제 코드 */
