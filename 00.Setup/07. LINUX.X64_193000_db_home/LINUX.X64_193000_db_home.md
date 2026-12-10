# LINUX.X64_193000_db_home
<img src="7-1LINUX.X64_193000_db_home.JPG" width="50%">

> MobaXterm 內 ' Session '

</br></br></br>
<img src="7-2LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-3LINUX.X64_193000_db_home.JPG" width="50%">

> DB File 설치 File ' LINUX.X64_193000_db_home.zip ' Oracle Linux OS 內 ' oracle ' User ' $ORACLE_HOME ' 경로로 (/u01/app/oracle/product/19.3.0/dbhome_1/) SFTP 전송 ( 드래그 )

</br></br></br>
<img src="7-4LINUX.X64_193000_db_home.JPG" width="50%">

> ' oracle ' 유저로 접속하여, 전송받은 ' unzip -q LINUX.X64_193000_db_home.zip ' File 압축 해제

</br></br></br>
<img src="7-5LINUX.X64_193000_db_home.JPG" width="50%">

> 압축 해제 後 ' ./runInstaller ' 실행

</br></br></br>
<img src="7-6LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-7LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-8LINUX.X64_193000_db_home.JPG" width="50%">

> ' Oracle base ' 경로가 자동으로 ' /u01/app/oracle ' 잡혀있어야, 정상

</br></br></br>
<img src="7-9LINUX.X64_193000_db_home.JPG" width="50%">

> ' Inventory Directory ' 경로가 자동으로 ' /u01/app/oraInventory ' 잡혀 있어야, 정상

</br></br></br>
<img src="7-10LINUX.X64_193000_db_home.JPG" width="50%">

> 잡혀 있어야, 정상

</br></br></br>
<img src="7-11LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-12LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-13LINUX.X64_193000_db_home.JPG" width="50%">

> ' OK '

</br></br></br>
<img src="7-14LINUX.X64_193000_db_home.JPG" width="50%">

> ' Yes '

</br></br></br>
<img src="7-15LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-16LINUX.X64_193000_db_home.JPG" width="50%">

> ' netca '

</br></br></br>
<img src="7-17LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-18LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-19LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-20LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-21LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-22LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-23LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-24LINUX.X64_193000_db_home.JPG" width="50%">

> 방금 ' netca ' 생성한, LISTENER 동작 Check

</br></br></br>
<img src="7-25LINUX.X64_193000_db_home.JPG" width="50%">

> ' dbca '

</br></br></br>
<img src="7-26LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-27LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-28LINUX.X64_193000_db_home.JPG" width="50%">
- ' Global database name ' == DB 名
- ' SID(System IDentifier) ' == 서버가 부르는, Instance 名 ( $ORACLE_SID )
</br></br></br>
<img src="7-29LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-30LINUX.X64_193000_db_home.JPG" width="50%">

> ' Specify Fast Recovery Area ' > ' Next '

</br></br></br>
<img src="7-31LINUX.X64_193000_db_home.JPG" width="50%">

> ' netca ' 생성했었던 LISTENER Check > ' Next '
 
</br></br></br>
<img src="7-32LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-33LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-34LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-35LINUX.X64_193000_db_home.JPG" width="50%">

> ' Add sample schemas to the database ' > ' Next '

</br></br></br>
<img src="7-36LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-37LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-38LINUX.X64_193000_db_home.JPG" width="50%">

> ' Yes ' ( Oracle 권장 기준보다 약한 PW 설정시, 보안상 Warning )

</br></br></br>
<img src="7-39LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-40LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-41LINUX.X64_193000_db_home.JPG" width="50%">

> ' OK '

</br></br></br>
<img src="7-42LINUX.X64_193000_db_home.JPG" width="50%">

> alert_log File 동작 확인 ( 생략 가능 )

</br></br></br>
<img src="7-43LINUX.X64_193000_db_home.JPG" width="50%">
<img src="7-44LINUX.X64_193000_db_home.JPG" width="50%">

> ' sqlplus / as sysdba ' 정상 접속 Check ( 생략 가능 )

---
</br></br></br>


<img src="7-45LINUX.X64_193000_db_home.JPG" width="50%">

> sqlplus 환경에서 나와서, ' oracle ' 유저의 ' $ORACLE_HOME/sqlplus/admin/glogin.sql ' File 수정 ( vi 또는 vim 편집기 )

</br></br></br>
<img src="7-46LINUX.X64_193000_db_home.JPG" width="50%">

> 최하단에, ' set sqlprompt "_user'@'_connect_identifier> " ' 문구 추가 ( 오타 Typo 주의 ! )

</br></br></br>
<img src="7-47LINUX.X64_193000_db_home.JPG" width="50%">
---
