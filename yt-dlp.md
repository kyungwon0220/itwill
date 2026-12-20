# yt-dlp
## Install
Win10 OS 환경에서, PowerShell ( ' 관리자 권한으로 실행 ' 아ㄴ )
</br></br></br>


```CMD
winget install yt-dlp
winget install --id DenoLand.Deno -e
winget install --id yt-dlp.FFmpeg -e
```
```CMD
deno --version
ffmpeg -version
yt-dlp -v
```
> Check
---
</br></br></br>


## Download ( ' yt-dlp ' 사용법 )
```CMD
yt-dlp -F "영상 URL"
```
> Download 가능한 화질 조회

</br></br></br>


```CMD
yt-dlp -t mp4 -P "D:\" -o "%(playlist_index)02d - %(title)s.%(ext)s" --write-subs --write-auto-subs --sub-langs ko --embed-subs "재생목록 URL"

yt-dlp -t mp4 -P "D:\" -o "%(title)s.%(ext)s" --write-subs --write-auto-subs --sub-langs ko --embed-subs --no-playlist "영상 URL"
```
|Option|Mean|
:---|:---|
`-t` mp4|mp4 파일로 받는데에 필요한 옵션들을 한번에 적용|
`-t` mkv|1080p 초과 화질 Download
||
`-P` "D:/"|' D:\ ' 경로에 Download ( 저장 Dir Path )
`-o` "%(playlist_index)02d - %(title)s.%(ext)s"| ' %(playlist_index)02d ' == 재생목록 內 영상마다 2자리로 넘버링, ' %(title)s ' == 영상 제목, ' %(ext)s ' == 확장자 ( MP4 )
||
--write-subs --sub-langs ko --embed-subs|영상 업로더가 올려준 자막 中 한글로, mp4 영상에 넣ㅇ
--write-auto-subs --sub-langs ko --embed-subs|Youtube 자동 자막 中 한글로, mp4 영상에 넣ㅇ
||
--no-playlist|재생목록 전체가 아닌, 하나의 영상 링크만 지정 Download
> Windows 파일명으로 저장 불가한 문자는, 모양이 비슷한 전각 문자로 치환된다고 ㅎ

</br></br></br>


```CMD
yt-dlp -f ba -x --audio-format mp3 --audio-quality 0 --download-sections "*47:10-1:19:30" --no-playlist -P "D:\" -o "%(title)s.%(ext)s" "영상 URL"
```
> 영상 內 일부 구간의 음성만 추출하여, mp3 형태로 저장

|Option|Mean|
:---|:---|
-f ba|가장 좋은 음질의 소리로
-x --audio-format mp3|' mp3 ' 형식으로 변환 ( 소리만 추출한다는 ' -x ' Option 필수 )
--audio-quality 0|' mp3 ' 內 가장 좋은 음질
--download-sections "*47:10-1:19:30"| 링크상 영상의 ' "*" ' 시간대만 추출
---
</br></br></br>


## Double Check ( 산출물 Check )
### 0.
```CMD
$dir = "D:\"
```
> ' $dir ' == 영상들이 존재하는 Dir Path 지정

</br></br></br>


### 1.
```CMD
Get-ChildItem $dir -Filter *.mp4 -Recurse | ForEach-Object {
    $sec = (ffprobe -v error -show_entries format=duration -of csv=p=0 $_.FullName) -as [double]
    $len = if ($sec) { [TimeSpan]::FromSeconds($sec).ToString('hh\:mm\:ss') } else { '??:??:??' }
    "$len  $($_.Directory.Name)\$($_.Name)"
}
```
|Command|Mean|
:---|:---|
`Get-ChildItem $dir -Filter *.mp4 -Recurse \| ForEach-Object {`| ' $dir ' Path 內 mp4 파일들을 하나씩, ' {} ' 內 Command 수행
`$sec = (ffprobe -v error -show_entries format=duration -of csv=p=0 $_.FullName) -as [double]`|영상 길이를 초단위 숫자로 Read
`$len = if ($sec) { [TimeSpan]::FromSeconds($sec).ToString('hh\:mm\:ss') } else { '??:??:??' }`|읽어온 초를, ' hh:mm:ss ' 형태로 ( 못읽을시, ' ??:??:?? ' 표시 )
`"$len  $($_.Directory.Name)\$($_.Name)"`|' Dir 名\File 名 ' 출력 ( 확장자 포함 )
> 영상들이 존재하는 경로에서 PowerShell Command 수행시, ' $dir ' 생략 가능

</br></br></br>


### 2.
```CMD
yt-dlp --print "%(playlist_index)02d  %(duration>%H:%M:%S)s  %(title)s" "재생목록 URL"
```
> ' 재생목록 URL ' 링크상의, 각각의 영상들의 길이 조회

</br></br></br>


### 3. ' 1. ', ' 2. ' 결과값 비교 ( 영상 길이 )
<img src="yt-dlp.JPG" width="100%">

> 1초 이하 차이는 감안
---
