# Firewalld
```CMD
su -
systemctl stop firewalld
systemctl disable firewalld
```
<img src="4-1Firewalld.JPG" width="50%">

> root 계정 접속

</br></br></br>
<img src="4-2Firewalld.JPG" width="50%">
1. root 계정 접속
2. 방화벽 중지
3. 방화벽 비활성화 ( OS 재시작시에, 방화벽 자동 실행 방지 )
</br></br></br>

```CMD
systemctl status firewalld
```
> 방화벽 상태 Check
---
