# [Preparation](https://youtu.be/9KQczUj-_Ys?list=PLT1Dy2YqI-1U&t=251)
```CMD
su -
tail -1 /etc/passwd
tail /etc/group | grep oracle

yum -y  install oracle-database-preinstall-19c

tail -1 /etc/passwd
tail /etc/group | grep oracle

systemctl disable firewalld
```
<img src="6-1Preparation.JPG" width="50%">

> ' yum -y  install oracle-database-preinstall-19c '

</br></br></br>
<img src="6-2Preparation.JPG" width="50%">

> ' oracle ' User 및 Oracle Group (Oracle DB 설치시 필요) 생성ㄷ 확인
---
</br></br></br>


```CMD
passwd oracle 
```
<img src="6-3Preparation.JPG" width="50%">

> Oracle User PW
---
</br></br></br>


```CMD
mkdir -p /u01/app/oracle
mkdir -p /u01/app/oraInventory
mkdir -p /u01/app/oracle/product/19.3.0/dbhome_1
chown -R oracle:oinstall /u01
chmod -R 775 /u01
```
<img src="6-4Preparation.JPG" width="50%">

> ' root ' 계정에서 Dir 생성

---
</br></br></br>


```CMD
su - oracle
vi .bash_profile
```
> ' oracle ' User 접속 後 환경 설정

</br></br></br>
```TEXT
export ORACLE_BASE=/u01/app/oracle
export ORACLE_HOME=/u01/app/oracle/product/19.3.0/dbhome_1
export ORA_INVENTORY=/u01/app/oraInventory
export ORACLE_SID=oratest19c
export PATH=$PATH:$HOME/bin:$ORACLE_HOME/bin
export LD_LIBRARY_PATH=$ORACLE_HOME/lib:/lib:/usr/lib
export CLASSPATH=$ORACLE_HOME/JRE:$ORACLE_HOME/jlib:$ORACLE_HOME/rdbms/jlib
```
> ' .bash_profile ' 內 최하단에 입력

<img src="6-4Preparation.JPG" width="50%">

</br></br></br>
```CMD
source .bash_profile
```
> 방금 수정한 ' .bash_profile ' 즉시 적용
---
